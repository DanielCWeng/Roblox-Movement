--!strict
--[[
	Domains: opens, runs and closes them, and Fischer's way in. Owner: CORE_KIT.
	The rules of one domain are in the character's Kit.Domain; its looks are in client/Characters/<Id>/World.
	The solid rooms are in Interiors, two owners at once in Clash.
]]

local Awakenings = require("./Awakenings")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local Events = require("../Events")
local FightTypes = require("./FightTypes")
local Fighters = require("./Fighters")
local Hits = require("./Hits")
local Interiors = require("./Interiors")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Place = require("../World/Place")
local Scenes = require("./Scenes")
local Tell = require("./Tell")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Fighter = FightTypes.Fighter
type Domain = FightTypes.Domain

-- Before it opens: a caster whose gesture is still running.
type WindUp = { Owner: Fighter, Cast: FightTypes.Cast, Scene: Scenes.Scene, Room: Interiors.Room }

export type Open = {
	Domain: Domain,
	Room: Interiors.Room,
	Homes: { [Fighter]: { At: CFrame, Arena: string } }, -- where everybody came from
	Shell: CFrame, -- on the map
	ShellArena: string,
	Health: number,
	EnteredAt: { [Fighter]: number },
	State: "Scene" | "Live" | "Closing",
	HadVictims: boolean,
	EmptySince: number?,
}

local RULES = Config.Fight.Domain
local CLASH = Config.Fight.Clash
local SHELL_REACH = 2.5 -- how close somebody has to be to walk in

local Domains = {}

local winding: { [Fighter]: WindUp } = {}
local open: { [Domain]: Open } = {}
local releasedAt: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any
local lastStruck: { [Fighter]: Fighter } = setmetatable({}, { __mode = "k" }) :: any -- by attacker

-- Set by Clash: two gestures at once.
Domains.Meet = nil :: ((a: Fighter, b: Fighter, room: Interiors.Room) -> ())?

------------------------------------------------------------------------------------------------
-- Who is where
------------------------------------------------------------------------------------------------

function Domains.of(fighter: Fighter): Domain?
	for domain in open do
		if domain.Owner == fighter or table.find(domain.Inside, fighter) then
			return domain
		end
	end
	return nil
end

local function announce(state: Open, endsAt: number, player: Player?)
	local domain = state.Domain
	local ids = {}
	for i, fighter in domain.Inside do
		ids[i] = fighter.Id
	end
	Net.tell("Scene", if player then { player } else nil, {
		Kind = "Domain",
		Slot = domain.Slot,
		Fighter = domain.Owner.Id,
		Center = domain.Center,
		Shell = state.Shell,
		Inside = ids,
		EndsAt = endsAt,
	})
end

local function secondsLeft(domain: Domain): number
	return math.max(0, domain.EndsAt - Fighters.time(domain.Owner))
end

-- Whom it takes: nearest first, but the one the owner struck last plays the victim's part.
local function collect(owner: Fighter): ({ Fighter }, boolean)
	local found, spared = {}, false
	for _, fighter in Fighters.near(owner.Arena, owner.Root.Position, RULES.CastRadius) do
		if fighter ~= owner and Fighters.canHurt(owner, fighter) and not Scenes.isLocked(fighter) then
			if os.clock() - (releasedAt[fighter] or -math.huge) < RULES.MinSecondsBetweenPerVictim then
				spared = true
			elseif #found < RULES.MaxVictims then
				table.insert(found, if fighter == lastStruck[owner] then 1 else #found + 1, fighter)
			end
		end
	end
	return found, spared
end

------------------------------------------------------------------------------------------------
-- Closing
------------------------------------------------------------------------------------------------

local function sendHome(state: Open, fighter: Fighter)
	local home = state.Homes[fighter]
	state.Homes[fighter] = nil
	if home and Fighters.get(fighter.Id) == fighter then
		Fighters.setSafe(fighter, false)
		Fighters.setArena(fighter, home.Arena)
		releasedAt[fighter] = os.clock()
		if not fighter.State.dead then
			Fighters.place(fighter, Place.freeSpot(home.At))
			Fighters.protect(fighter, RULES.SafeSecondsAfter)
		end
	end
end

local function close(state: Open, reason: string)
	if state.State == "Closing" then
		return
	end
	local domain = state.Domain
	local wasLive = state.State == "Live"
	state.State = "Closing"
	for fighter in state.Homes do
		Fighters.setSafe(fighter, true)
	end
	local rules = domain.Owner.Kit.Domain
	if rules and rules.Closed then
		rules.Closed(domain, reason)
	end
	if wasLive then
		Awakenings.pause(domain.Owner, -secondsLeft(domain))
	end
	Awakenings.tell(domain.Owner)
	Net.tell("Scene", nil, { Kind = "DomainEnd", Slot = domain.Slot, Reason = reason })
	Events.DomainClosed:Fire(domain, reason)
	task.delay(RULES.CloseSeconds, function()
		for fighter in table.clone(state.Homes) do
			sendHome(state, fighter)
		end
		open[domain] = nil
		domain.Maid:Clean()
		Interiors.close(state.Room)
	end)
end

------------------------------------------------------------------------------------------------
-- Opening
------------------------------------------------------------------------------------------------

-- The domain itself. The fighters are still wherever they are; nothing of it works before `goLive`.
function Domains.create(owner: Fighter, victims: { Fighter }, room: Interiors.Room, shell: CFrame, arena: string): Open
	local plan = owner.Character.Domain :: any
	local maid: any = Trove.new()
	local state: Open
	local domain: Domain = {
		Id = plan.Id,
		Slot = room.Slot,
		Owner = owner,
		Inside = table.clone(victims),
		Center = room.Center,
		EndsAt = Fighters.time(owner) + plan.Seconds,
		Params = plan.Params or {},
		Memory = {},
		Maid = maid,
		Close = function(_, reason)
			close(state, reason)
		end,
		Show = function(self, cue, data)
			Net.tell("Scene", nil, { Kind = "DomainShow", Slot = self.Slot, Cue = cue, Data = data })
		end,
		SetFloor = function(self, radius)
			Interiors.resize(room, radius)
			self:Show("Floor", { Radius = radius })
		end,
		Affects = function(_, fighter)
			local params = fighter.Character.Passive.Params
			local immune = params and params.DomainImmuneSeconds
			if not immune then
				return 1
			end
			local since = Fighters.time(fighter) - (state.EnteredAt[fighter] or Fighters.time(fighter))
			return if since < immune then 0 else params.AfterImmunity or 1
		end,
	}
	state = {
		Domain = domain,
		Room = room,
		Homes = {},
		Shell = shell,
		ShellArena = arena,
		Health = RULES.ShellHealth,
		EnteredAt = {},
		State = "Scene",
		HadVictims = #victims > 0,
		EmptySince = nil,
	}
	open[domain] = state
	Interiors.shell(maid, shell, arena, owner, function(_, damage)
		if state.State ~= "Live" then
			return
		end
		state.Health -= damage
		domain:Show("ShellHit", { Share = math.max(0, state.Health / RULES.ShellHealth) })
		if state.Health <= 0 then
			close(state, "Broken")
		end
	end)
	return state
end

-- Remembers where somebody stood and puts them on their mark. feet: nil keeps them where they are inside already.
function Domains.bringIn(state: Open, fighter: Fighter, feet: CFrame?)
	if not state.Homes[fighter] then
		state.Homes[fighter] = { At = Fighters.feet(fighter), Arena = fighter.Arena }
	end
	Fighters.setArena(fighter, `Domain{state.Room.Slot}`)
	state.EnteredAt[fighter] = Fighters.time(fighter)
	if feet then
		Fighters.place(fighter, feet)
	end
end

-- Everybody can move, the time runs. The clock of the awakening stands still inside.
function Domains.goLive(state: Open)
	local domain = state.Domain
	local seconds = (domain.Owner.Character.Domain :: any).Seconds
	state.State = "Live"
	domain.EndsAt = Fighters.time(domain.Owner) + seconds
	Awakenings.pause(domain.Owner, seconds)
	announce(state, Tell.now() + seconds)
	Events.DomainOpened:Fire(domain)
end

function Domains.startRules(state: Open)
	local rules = state.Domain.Owner.Kit.Domain
	if rules and rules.Opened then
		rules.Opened(state.Domain)
	end
end

local function expand(windUp: WindUp)
	local owner, scene = windUp.Owner, windUp.Scene
	local victims = collect(owner)
	EvalBar.domainOpened(owner.Eval)
	if owner.Character.Awakening.Opens == "Domain" then
		EvalBar.spend(owner.Eval, owner.Eval.value) -- it was paid with the meter itself
	end
	local state = Domains.create(owner, victims, windUp.Room, scene.Origin, owner.Arena)
	scene.Ended = function(reason)
		if state.State == "Scene" then
			close(state, reason)
		end
	end
	scene:Join(victims)
	Awakenings.pause(owner, scene.EndsAt - Tell.now())
	announce(state, scene.EndsAt + (owner.Character.Domain :: any).Seconds)
	scene:Mark("Swap")
	-- The shell grows into whatever stands around the caster.
	Place.breakAt(scene.Origin.Position + Vector3.new(0, 2, 0), RULES.ShellRadius, 3, nil)
	for i, fighter in table.clone(scene.Cast) do
		Domains.bringIn(state, fighter, Interiors.mark(windUp.Room, i))
	end
	scene:Mark("Rule")
	Domains.startRules(state)
	scene:Mark("Return")
	Domains.goLive(state)
end

-- Somebody else's gesture, close enough for the two boards to meet.
local function rival(owner: Fighter): WindUp?
	for other, windUp in winding do
		local apart = (other.Root.Position - owner.Root.Position).Magnitude
		if other ~= owner and apart <= CLASH.Range and Fighters.canHurt(owner, other) then
			return windUp
		end
	end
	return nil
end

local function drop(windUp: WindUp, reason: string)
	winding[windUp.Owner] = nil
	windUp.Scene:Stop(reason)
end

-- A gesture that led to nothing, through no fault of the owner: they may try again soon, and the meter stays.
local function callOff(owner: Fighter, room: Interiors.Room)
	Interiors.close(room)
	EvalBar.domainCancelled(owner.Eval, Fighters.time(owner), Config.Fight.Awakening)
	Awakenings.tell(owner)
end

--[[
	Answered from inside: somebody opened theirs in the domain of somebody else. Nobody can be in two rooms, so the one that
	stands breaks, everybody is back on the map, and there the two boards meet.
]]
local function overrule(state: Open, owner: Fighter, against: Fighter, room: Interiors.Room)
	close(state, "Overruled")
	while open[state.Domain] do
		task.wait()
	end
	local both = true
	for _, fighter in { owner, against } do
		both = both and Fighters.get(fighter.Id) == fighter and not fighter.State.dead and not Domains.of(fighter)
	end
	if both and Domains.Meet then
		Domains.Meet(owner, against, room)
	else
		callOff(owner, room)
	end
end

-- The behaviour of every move of the kind "Domain".
function Domains.perform(cast: FightTypes.Cast)
	local owner = cast.Fighter
	local around = Domains.of(owner)
	local room = Interiors.open()
	local scene = room
		and Scenes.play(
			owner.Character.Id,
			"Domain",
			{ owner },
			Fighters.feet(owner),
			{ WindUp = true, Domain = room.Slot }
		)
	if not (room and scene) then
		if room then
			Interiors.close(room)
		end
		return
	end
	local windUp: WindUp = { Owner = owner, Cast = cast, Scene = scene, Room = room }
	winding[owner] = windUp
	cast.Maid:Add(function()
		if winding[owner] == windUp then -- the gesture was broken off
			drop(windUp, "Broken")
			Interiors.close(room)
			EvalBar.domainCancelled(owner.Eval, Fighters.time(owner), Config.Fight.Awakening)
			if not Awakenings.isAwake(owner) then
				EvalBar.spend(owner.Eval, owner.Eval.value * (1 - RULES.CancelKeepsEval))
			end
			Awakenings.tell(owner)
		end
	end)
	cast:Startup()
	local other = rival(owner)
	winding[owner] = nil
	if around then
		local state = open[around]
		scene:Stop("Clash")
		if other then
			drop(other, "Clash")
			Interiors.close(other.Room)
		end
		if state and state.State == "Live" then
			task.spawn(overrule, state, owner, if other then other.Owner else around.Owner, room)
		else
			callOff(owner, room) -- it fell apart around them during the gesture
		end
	elseif other and Domains.Meet then
		drop(other, "Clash")
		scene:Stop("Clash")
		Interiors.close(other.Room)
		task.spawn(Domains.Meet, owner, other.Owner, room)
	else
		task.spawn(expand, windUp)
	end
end

-- For the button: a reason why not now, before anybody has made a gesture.
function Domains.refusal(owner: Fighter): string?
	if not Interiors.hasRoom() then
		return "DomainsFull"
	end
	local around = Domains.of(owner)
	if around then
		return if around.Owner == owner then "DomainUsed" else nil
	end
	local victims, spared = collect(owner)
	return if spared and #victims == 0 then "JustCameBack" else nil
end
Awakenings.DomainRefusal = Domains.refusal

------------------------------------------------------------------------------------------------
-- While it runs
------------------------------------------------------------------------------------------------

-- Fischer reached the shell of this domain.
function Domains.enter(domain: Domain, intruder: Fighter)
	local state = open[domain]
	if not state or state.State ~= "Live" then
		return
	end
	local owner = domain.Owner
	local cast = { owner, intruder, domain.Inside[1] }
	-- The room's own marks, not where the owner happens to stand: the door of the scene is part of the picture
	-- and has to stand inside the room even if the owner is looking at a wall.
	local origin = state.Room.Center * CFrame.new(0, 0, RULES.MarkDistance / 2)
	local scene = Scenes.play(intruder.Character.Id, "BreakIn", cast, origin, { ShortLocks = { intruder } })
	if not scene then
		return
	end
	domain.EndsAt += if scene.Short then 0 else scene.EndsAt - Tell.now()
	local mark = origin * CFrame.new(0, 0, -RULES.MarkDistance)
	local feet = Interiors.inside(state.Room, mark.Position)
	local stands = Fighters.feet(owner).Position
	local toOwner = Vector3.new(stands.X, feet.Y, stands.Z)
	if (toOwner - feet).Magnitude < 1 then
		toOwner = Vector3.new(origin.X, feet.Y, origin.Z)
	end
	Domains.bringIn(state, intruder, CFrame.lookAt(feet, toOwner))
	table.insert(domain.Inside, intruder)
	announce(state, Tell.now() + secondsLeft(domain))
	domain:Show("Intruder", { Fighter = intruder.Id })
end

local function letIn(state: Open)
	local at = state.Shell.Position
	for _, fighter in Fighters.near(state.ShellArena, at, RULES.ShellRadius + SHELL_REACH + 4) do
		local params = fighter.Character.Passive.Params
		if params and params.DomainImmuneSeconds and not Domains.of(fighter) then
			local to = at - fighter.Root.Position
			to = Vector3.new(to.X, 0, to.Z)
			local walksIn = to.Magnitude > 0.1 and fighter.Aim.Move:Dot(to.Unit) > 0.5
			if walksIn and to.Magnitude <= RULES.ShellRadius + SHELL_REACH then
				Domains.enter(state.Domain, fighter)
			end
		end
	end
end

local function keepInside(state: Open)
	for fighter in state.Homes do
		if fighter.State.dead then
			continue
		end
		local at, center = fighter.Root.Position, state.Room.Center.Position
		local away = Vector3.new(at.X - center.X, 0, at.Z - center.Z).Magnitude
		if away > state.Room.Radius + 1 or at.Y < center.Y - 8 then
			local spot = Interiors.inside(state.Room, at)
			Fighters.place(fighter, CFrame.lookAt(spot, center + Vector3.new(0, 0, 0.01)))
		end
	end
end

local function step(state: Open, dt: number)
	local domain = state.Domain
	if domain.Owner.State.dead or Fighters.get(domain.Owner.Id) ~= domain.Owner then
		close(state, "OwnerFell")
		return
	elseif state.State ~= "Live" then
		return
	elseif secondsLeft(domain) <= 0 then
		close(state, "TimeUp")
		return
	end
	if state.HadVictims and #domain.Inside == 0 then
		state.EmptySince = state.EmptySince or os.clock()
		if os.clock() - state.EmptySince :: number >= RULES.EmptySeconds then
			close(state, "Empty")
			return
		end
	end
	keepInside(state)
	letIn(state)
	local rules = domain.Owner.Kit.Domain
	if rules and rules.Step then
		rules.Step(domain, dt)
	end
end

function Domains.step(dt: number)
	for _, state in table.clone(open) :: { [Domain]: Open } do
		if state.State ~= "Closing" then
			step(state, dt)
		end
	end
end

local function leave(fighter: Fighter)
	for domain in open do
		local index = table.find(domain.Inside, fighter)
		if index then
			table.remove(domain.Inside, index)
		end
	end
end

Hits.DomainRule = function(blow)
	local domain = Domains.of(blow.Victim)
	local rules = domain and domain.Owner.Kit.Domain
	if domain and rules and rules.Hit and Domains.of(blow.Attacker) == domain then
		rules.Hit(domain, blow)
	end
end

Events.Acted:Connect(function(fighter, what)
	local domain = Domains.of(fighter)
	local rules = domain and domain.Owner.Kit.Domain
	if domain and rules and rules.Acted and (open[domain] :: Open).State == "Live" then
		rules.Acted(domain, fighter, what)
	end
end)

Events.HitLanded:Connect(function(blow)
	if blow.Outcome == "Hit" then
		lastStruck[blow.Attacker] = blow.Victim
	end
end)
Events.KnockedOut:Connect(leave)
Events.FighterRemoved:Connect(function(fighter)
	leave(fighter)
	for _, state in open do
		state.Homes[fighter] = nil
	end
end)
-- Whoever arrives later has to see the shells that already stand.
Events.FighterSpawned:Connect(function(fighter)
	if fighter.Player then
		for domain, state in open do
			if state.State == "Live" then
				announce(state, Tell.now() + secondsLeft(domain), fighter.Player)
			end
		end
	end
end)

return Domains
