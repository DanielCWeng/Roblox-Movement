--!strict
--[[
	Scenes: the server's half of a cutscene: who is locked, full or short, the marks, the clean end.
	Timings come from Character.Scenes and Config.Fight.Scenes; the pictures are the client's business.

	The server never waits for a client. It acts on its own clock at the marks, whatever anybody's screen shows.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local FightTypes = require("./FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("./Fighters")
local MoveBudget = require("../Body/MoveBudget")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Push = require("../Body/Push")
local Rules = require("./Rules")
local SceneRules = require("@game/ReplicatedStorage/Shared/Core/SceneRules")
local SlowMotion = require("../Body/SlowMotion")
local Tell = require("./Tell")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter

export type Scene = {
	Id: number,
	Owner: string,
	Name: string,
	Cast: { Fighter }, -- the first one stands at the origin
	Origin: CFrame,
	Short: boolean,
	EndsAt: number, -- server time
	Mark: (Scene, name: string) -> (), -- yields until this moment; the thread is cancelled if the scene is stopped
	-- After a wind-up: these are taken along, and from now on everybody in it is locked and safe.
	Join: (Scene, victims: { Fighter }) -> (),
	Stop: (Scene, reason: string) -> (),
	Returned: (() -> ())?, -- set by whoever plays it: everybody has just been let go, a moment before the last picture
	Ended: ((reason: string) -> ())?, -- set by whoever plays it: "Done", "CasterLeft", "NobodyLeft" or what Stop was given
}

export type Options = {
	Domain: number?, -- the slot whose world it opens
	WindUp: boolean?, -- starts with the caster alone, who can still be hit; Join takes the others in
	Short: boolean?, -- decided by somebody else
	ShortLocks: { Fighter }?, -- in the short version only these are locked and shown it
	Show: boolean?, -- pictures only: somebody else already holds them, and goes on doing so
	Holds: Fighter?, -- their move only waits for the end of the scene; everybody else's is over
	Audience: { Player }?, -- see it like a victim, without being in it
}

type Waiting = { At: number, Thread: thread }
type State = {
	Scene: Scene,
	Timing: Types.SceneTiming,
	StartedAt: number,
	Domain: number?,
	Locked: { Fighter },
	Holds: Fighter?,
	Back: boolean, -- everybody has been let go
	Waiting: { Waiting },
	Over: boolean,
}

local RULES = Config.Fight.Scenes
local LOCK_SECONDS = 60 -- longer than any scene; the end of the scene takes it back

local Scenes = {}

local running: { [Scene]: State } = {}
local lastId = 0

local seen: { [Player]: { [string]: boolean } } = {}
local lastFull: { [any]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any

local function timingOf(owner: string, name: string): Types.SceneTiming
	local timing = if owner == "Shared" then (RULES.Shared :: any)[name] else Characters.get(owner).Scenes[name]
	assert(timing, `there is no scene {owner}.{name}`)
	return timing
end

local function lengthOf(state: State): number
	return if state.Scene.Short then state.Timing.Short else state.Timing.Full
end

------------------------------------------------------------------------------------------------
-- Full or short
------------------------------------------------------------------------------------------------

-- When this caster had each scene in full. A signature cut may well be the first scene of their life.
local function fullOnes(caster: Fighter): { [string]: number }
	local who = (caster.Player or caster) :: any
	local mine: { [string]: number } = lastFull[who] or {}
	lastFull[who] = mine
	return mine
end

local function decideShort(owner: string, name: string, cast: { Fighter }): boolean
	local caster = cast[1]
	local key = `{owner}.{name}`
	local mine = fullOnes(caster)
	local now = os.clock()
	local settings, new = {}, false
	for i, fighter in cast do
		local player = fighter.Player
		if player and Rules.SceneSetting then
			table.insert(settings, Rules.SceneSetting(player))
		end
		if i > 1 and not (player and seen[player] and seen[player][key]) then
			new = true
		end
	end
	local isFinisher = name == "Finisher"
	local victim = cast[2]
	return not SceneRules.isFull({
		Settings = settings,
		Victims = #cast - 1,
		NewToSomebody = new,
		SinceFull = now - (mine[key] or -math.huge),
		IsFinisher = isFinisher,
		SinceFullFinisher = now - (mine.AnyFinisher or -math.huge),
		InDuel = string.sub(caster.Arena, 1, 4) == "Duel",
		DecidesDuel = victim ~= nil and Rules.DecidesDuel ~= nil and Rules.DecidesDuel(victim),
	}, RULES)
end

-- Once it is certain that they all see it. A gesture that is broken off must not cost somebody the full version.
local function remember(owner: string, name: string, cast: { Fighter }, short: boolean)
	local caster = cast[1]
	if not short then
		local mine = fullOnes(caster)
		mine[`{owner}.{name}`] = os.clock()
		if name == "Finisher" then
			mine.AnyFinisher = os.clock()
		end
	end
	for _, fighter in cast do
		if fighter.Player then
			local own: { [string]: boolean } = seen[fighter.Player] or {}
			seen[fighter.Player] = own
			own[`{owner}.{name}`] = true
		end
	end
end

------------------------------------------------------------------------------------------------
-- Locking and telling
------------------------------------------------------------------------------------------------

local function lock(state: State, fighter: Fighter)
	if fighter == state.Holds then
		SlowMotion.hold(fighter)
	elseif fighter.Cast then
		fighter.Cast:Stop("Scene")
	end
	Push.stop(fighter)
	FighterState.clearStun(fighter.State)
	FighterState.lock(fighter.State, Fighters.time(fighter), LOCK_SECONDS)
	Fighters.setSafe(fighter, true)
	table.insert(state.Locked, fighter)
end

local function unlock(state: State)
	for _, fighter in state.Locked do
		if Fighters.get(fighter.Id) == fighter then
			FighterState.unlock(fighter.State)
			SlowMotion.release(fighter)
			MoveBudget.forgive(fighter, 1)
			Fighters.setSafe(fighter, false)
			if not fighter.State.dead then
				Fighters.protect(fighter, Config.Fight.Domain.SafeSecondsAfter)
			end
		end
	end
	table.clear(state.Locked)
end

local function tellPlay(state: State, fighters: { Fighter }, audience: { Player }?)
	local scene = state.Scene
	local ids, inside = {}, {}
	for i, fighter in scene.Cast do
		ids[i] = fighter.Id
		if fighter.Player then
			inside[fighter.Player] = true
		end
	end
	local function send(player: Player, viewer: string)
		Net.tell("Scene", { player }, {
			Kind = "Play",
			Scene = scene.Id,
			Owner = scene.Owner,
			Name = scene.Name,
			Cast = ids,
			Origin = scene.Origin,
			At = state.StartedAt,
			Short = scene.Short,
			Viewer = viewer,
			Domain = state.Domain,
		})
	end
	for _, fighter in fighters do
		if fighter.Player then
			send(fighter.Player, if fighter == scene.Cast[1] then "Caster" else "Victim")
		end
	end
	for _, player in (audience or {}) :: { Player } do
		if not inside[player] then
			inside[player] = true
			send(player, "Victim")
		end
	end
	for _, player in Tell.audience(scene.Cast[1], state.Timing.Seen or RULES.BystanderRadius) do
		if not inside[player] then
			send(player, "Watcher")
		end
	end
end

local function finish(state: State, reason: string)
	if state.Over then
		return
	end
	state.Over = true
	running[state.Scene] = nil
	for _, waiting in state.Waiting do
		if waiting.Thread ~= coroutine.running() then
			task.cancel(waiting.Thread)
		end
	end
	unlock(state)
	if reason ~= "Done" then
		Net.tell("Scene", nil, { Kind = "Stop", Scene = state.Scene.Id, Reason = reason })
	end
	if state.Scene.Ended then
		state.Scene.Ended(reason)
	end
	Events.SceneEnded:Fire(state.Scene.Name, state.Scene.Cast)
end

------------------------------------------------------------------------------------------------
-- Playing
------------------------------------------------------------------------------------------------

function Scenes.isLocked(fighter: Fighter): boolean
	return FighterState.isLocked(fighter.State, Fighters.time(fighter))
end

--[[
	owner: a character id, or "Shared". Locks and protects everybody in cast, unless it begins with a wind-up.
	Returns nil if one of them can't be locked. The first one stands at `place` (the feet) and looks along it.
]]
function Scenes.play(owner: string, name: string, cast: { Fighter }, place: CFrame, options: Options?): Scene?
	local how: Options = options or {}
	for _, fighter in cast do
		if fighter.State.dead or (Scenes.isLocked(fighter) and not how.Show) then
			return nil
		end
	end
	lastId += 1
	local timing = timingOf(owner, name)
	local short = if how.Short ~= nil then how.Short else decideShort(owner, name, cast)
	local state: State
	local scene: Scene = {
		Id = lastId,
		Owner = owner,
		Name = name,
		Cast = table.clone(cast),
		Origin = place,
		Short = short,
		EndsAt = 0,
		Mark = function(_, mark)
			local marks = if state.Scene.Short then timing.ShortMarks else timing.Marks
			assert(marks[mark], `{owner}.{name} has no mark called {mark}`)
			local at = state.StartedAt + marks[mark]
			if state.Over then
				task.defer(task.cancel, coroutine.running())
				coroutine.yield()
			elseif Tell.now() < at then
				table.insert(state.Waiting, { At = at, Thread = coroutine.running() })
				coroutine.yield()
			end
		end,
		Join = function(self, victims)
			table.move(victims, 1, #victims, #self.Cast + 1, self.Cast)
			self.Short = decideShort(owner, name, self.Cast)
			self.EndsAt = state.StartedAt + lengthOf(state)
			for _, fighter in self.Cast do
				lock(state, fighter)
			end
			remember(owner, name, self.Cast, self.Short)
			tellPlay(state, self.Cast)
			Events.SceneStarted:Fire(name, self.Cast)
		end,
		Stop = function(_, reason)
			finish(state, reason)
		end,
	}
	state = {
		Scene = scene,
		Timing = timing,
		StartedAt = Tell.now(),
		Domain = how.Domain,
		Locked = {},
		Holds = how.Holds,
		Back = false,
		Waiting = {},
		Over = false,
	}
	scene.EndsAt = state.StartedAt + lengthOf(state)
	running[scene] = state
	local involved: { Fighter } = if short and how.ShortLocks then how.ShortLocks :: any else cast
	if not how.WindUp then
		if not how.Show then
			for _, fighter in involved do
				lock(state, fighter)
			end
		end
		remember(owner, name, involved, short)
		Events.SceneStarted:Fire(name, scene.Cast)
	end
	tellPlay(state, involved, how.Audience)
	return scene
end

-- Only when nobody else has to watch it: everything up to the hand-back happens now.
local function skip(player: Player)
	for scene, state in running do
		local involved, others = false, false
		for _, fighter in scene.Cast do
			if fighter.Player == player then
				involved = true
			elseif fighter.Player then
				others = true
			end
		end
		local windUp = state.Timing.WindUp or 0
		local passed = Tell.now() - state.StartedAt
		if involved and not others and passed >= windUp then
			local to = SceneRules.returnAt(state.Timing, scene.Short, RULES.HandBack)
			if passed < to then
				state.StartedAt -= to - passed
				for _, waiting in state.Waiting do
					waiting.At -= to - passed
				end
				scene.EndsAt = state.StartedAt + lengthOf(state)
				tellPlay(state, scene.Cast)
			end
		end
	end
end

local function step(state: State, now: number)
	local scene = state.Scene
	local caster = scene.Cast[1]
	-- The finisher's victim falls at the mark; the winner still has to turn away.
	if Fighters.get(caster.Id) ~= caster or caster.State.dead then
		finish(state, "CasterLeft")
		return
	end
	for i = #scene.Cast, 2, -1 do
		local victim = scene.Cast[i]
		if Fighters.get(victim.Id) ~= victim then
			table.remove(scene.Cast, i)
			if #scene.Cast == 1 then
				finish(state, "NobodyLeft")
				return
			end
		end
	end
	for i = #state.Waiting, 1, -1 do
		local waiting = state.Waiting[i]
		if waiting and now >= waiting.At then
			table.remove(state.Waiting, i)
			task.spawn(waiting.Thread)
		end
	end
	if state.Over then
		return
	end
	if not state.Back and now >= state.StartedAt + SceneRules.returnAt(state.Timing, scene.Short, RULES.HandBack) then
		state.Back = true
		unlock(state)
		if scene.Returned then
			scene.Returned()
		end
	end
	if now >= scene.EndsAt then
		finish(state, "Done")
	end
end

function Scenes.step()
	local now = Tell.now()
	for _, state in running do
		if not state.Over then
			step(state, now)
		end
	end
end

function Scenes.watchPlayers()
	Net.listen("Ask", function(player, message)
		if message.Name == "SkipScene" then
			skip(player)
		end
	end)
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		seen[player] = nil
	end)
end

return Scenes
