--[[
	Presses: puts one player into a situation, presses one button, and compares what their screen began with what the server did.
	One bench is one character; it is used for many presses, each with a new body, on whatever connection. The situations are in
	PressCases, what counts as wrong is in PressJudge.
]]

local roblox = require("@lune/roblox")

local Cast = require("../../tools/viewer/lib/Cast")
local Judge = require("./PressJudge")
local Stage = require("../../tools/viewer/lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local FRAME = 1 / 60
local TAP = 2 * FRAME
local LONGEST = 9 -- seconds that a press is watched
local QUIET = 0.25 -- seconds without anything going on, after which it is over

local KEYS = {
	M1 = "MouseButton1",
	Skill1 = "One",
	Skill2 = "Two",
	Skill3 = "Three",
	Skill4 = "Four",
	Special = "R",
	Awaken = "G",
	Dash = "Q",
	Block = "F",
	Jump = "Space",
}

-- Nothing of these changes what a press does, and they take most of the time.
local IDLE = {
	"CosmeticsSystem",
	"DuelMusicSystem",
	"EmoteSystem",
	"NearbySystem",
	"WatchCameraSystem",
	"MusicSystem",
	"AmbienceSystem",
	"BackdropSystem",
	"BoardsSystem",
	"BreakSystem",
	"ClockworkSystem",
	"CraterSystem",
	"CrowdSystem",
	"CueSystem",
	"ExpressSystem",
	"FarDetailSystem",
	"PromptSystem",
	"PropsSystem",
	"SubwaySystem",
	"LonelySystem",
	"PendulumSystem",
	"SecretSystem",
	"SparringSystem",
}
local LOOKS = { "ScreensSystem", "AnimatorSystem" }

local Presses = {}
Presses.__index = Presses

-- By the ping in milliseconds.
Presses.Connections = {
	["0"] = { ping = 0 },
	["60"] = { ping = 0.06, jitter = 0.005 },
	["120"] = { ping = 0.12, jitter = 0.015, loss = 0.01 },
	["200"] = { ping = 0.2, jitter = 0.04, loss = 0.03 },
}
Presses.Buttons = { "M1", "Skill1", "Skill2", "Skill3", "Skill4", "Special", "Awaken", "Dash", "Block" }

--[[
	options: character, ping, jitter, loss, foe (a character without a player), looks (true: with poses and the
	interface, which cost most of the time)
]]
function Presses.new(options: any): any
	local set = { "Place.Empty=true", "Fight.Cuts.EverySeconds=0", "Fight.Cuts.SameEverySeconds=0" }
	local idle = table.clone(IDLE)
	if not options.looks then
		table.move(LOOKS, 1, #LOOKS, #idle + 1, idle)
	end
	local stage = Stage.new({
		idle = idle,
		players = { "A" },
		set = set,
	})
	local self = setmetatable({
		stage = stage,
		cast = Cast.find(stage),
		player = stage:player("A"),
		character = options.character,
		foeCharacter = options.foe or "Dummy",
		scenes = "Off", -- what the player has chosen in the settings: "Full", "Short", "Off"
		lag = 0,
		log = {},
		full = {}, -- by button: what the awakened moves do on open ground
	}, Presses)
	self:connect()
	self:line(options)
	return self
end

-- The connection from now on: ping (seconds, there and back), jitter, loss.
function Presses:line(options: any)
	local ping, jitter = options.ping or 0, options.jitter or 0
	self.player.client.ping = ping
	self.stage.world.options.jitter, self.stage.world.options.loss = jitter, options.loss
	self.lag = ping / 2 + jitter
end

function Presses:server(name: string): any
	return self.stage:module("server", name) or error(`the server has no {name}`)
end

function Presses:client(name: string): any
	return self.stage:module(self.player, name) or error(`the client has no {name}`)
end

-- Runs code as the server would. Returns what it returns.
function Presses:run(fn: (...any) -> any, ...: any): any
	return self.cast:onServer(fn, ...)
end

function Presses:note(what: string, entry: any)
	entry.what, entry.t = what, self.stage:now()
	table.insert(self.log, entry)
end

------------------------------------------------------------------------------------------------
-- Listening
------------------------------------------------------------------------------------------------

-- Puts something before a function of a module, on whichever machine the module lives.
local function before(module: any, name: string, act: (...any) -> ())
	local old = module[name]
	module[name] = function(...)
		act(...)
		if old then
			return old(...)
		end
		return nil
	end
end

function Presses:connect()
	local m = {
		Own = self:client("Control.Own"),
		Input = self:client("Control.Input"),
		Predict = self:client("Control.Predict"),
		Report = self:client("Control.Report"),
		Movement = self:client("Control.Movement"),
		Camera = self:client("View.Camera"),
		Player = self:client("Scenes.ScenePlayer"),
		Events = self:client("Client.Events"),
		Cooldowns = self:client("Shared.Core.Cooldowns"),
		MoveClass = self:client("Shared.Core.MoveClass"),
		MovePhase = self:client("Shared.Core.MovePhase"),
	}
	self.m = m
	self.s = {
		Fighters = self:server("Fight.Fighters"),
		Hits = self:server("Fight.Hits"),
		Moves = self:server("Fight.Moves"),
		Scenes = self:server("Fight.Scenes"),
		Statuses = self:server("Fight.Statuses"),
		Awakenings = self:server("Fight.Awakenings"),
		Domains = self:server("Fight.Domains"),
		Ragdoll = self:server("Body.Ragdoll"),
		Rules = self:server("Fight.Rules"),
		Tell = self:server("Fight.Tell"),
		Events = self:server("Server.Events"),
		Config = self:server("Shared.Config"),
		Cooldowns = self:server("Shared.Core.Cooldowns"),
	}
	local function mine(body: any): boolean
		return m.Own.Body ~= nil and body == m.Own.Body
	end
	before(m.Report, "button", function(button, down, seq)
		self:note("sent", { button = button, down = down, seq = seq })
	end)
	before(m.Predict, "Dash", function(kind, _direction, id)
		self:note("ownDash", { kind = kind, id = id })
	end)
	before(m.Predict, "Expected", function(id, move, victim)
		self:note("touch", { id = id, move = move, victim = victim.Id })
	end)
	m.Events.CastSeen:Connect(function(body, move, id)
		if mine(body) then
			self:note("seen", { move = move, id = id })
		end
	end)
	m.Events.CastOver:Connect(function(body, id, reason)
		if mine(body) then
			self:note("over", { id = id, reason = reason })
		end
	end)
	m.Events.Refused:Connect(function(button, reason)
		self:note("no", { button = button, reason = reason })
	end)
	m.Events.HitSeen:Connect(function(hit)
		self:note("hitSeen", { attacker = hit.Attacker, victim = hit.Victim, move = hit.Move, outcome = hit.Outcome })
	end)

	local play = self.s.Scenes.play
	self.s.Scenes.play = function(owner, name, ...)
		local scene = play(owner, name, ...)
		self.scene = if scene
			then { Owner = owner, Name = name, Short = scene.Short, At = self.stage:now() }
			else self.scene
		return scene
	end
	self:run(function()
		self.s.Rules.SceneSetting = function()
			return self.scenes
		end
		before(self.s.Tell, "near", function(fighter, message)
			if fighter == self.me then
				self:heardNear(message)
			end
		end)
		before(self.s.Tell, "vitals", function(fighter, message)
			if fighter == self.me and (message.Kind == "Refuse" or message.Kind == "Confirm") then
				self:note(string.lower(message.Kind), { seq = message.Seq, reason = message.Reason })
			end
		end)
		before(self.s.Tell, "body", function(fighter, message)
			if fighter == self.me and message.Kind == "Stun" and message.Frames > 0 then
				self:note("stunned", { reason = message.Reason })
			end
		end)
		self.s.Events.HitLanded:Connect(function(blow)
			self:note("blow", {
				mine = blow.Attacker == self.me,
				atMe = blow.Victim == self.me,
				move = blow.MoveId,
				outcome = blow.Outcome,
				damage = blow.Damage,
			})
		end)
	end)
	local wasTaken, wasHeld = false, false
	self.stage.tracer = function(machine)
		if machine ~= self.player.client then
			return
		end
		local taken, held = m.Camera.isTaken(), m.Movement.Halted
		if taken ~= wasTaken or held ~= wasHeld then
			wasTaken, wasHeld = taken, held
			self:note("hands", { camera = not taken, free = not held })
		end
		if m.Own.Blocking ~= self.blocking then
			self.blocking = m.Own.Blocking
			self:note("block", { on = self.blocking })
		end
	end
end

local KEPT = { Start = "start", Turn = "turn", End = "ended", Dash = "dash", Awaken = "awaken" }

function Presses:heardNear(message: any)
	local what = KEPT[message.Kind]
	if what then
		self:note(what, {
			seq = message.Seq,
			move = message.Move,
			id = message.Cast,
			kind = message.Dash,
			reason = message.Reason,
		})
	end
end

------------------------------------------------------------------------------------------------
-- The people
------------------------------------------------------------------------------------------------

-- Two new bodies, facing each other. kit: "Normal" or "Awake". Nothing is left of the press before.
function Presses:fresh(kit: string, distance: number?)
	local gap = distance or 4.5
	self.scenes = "Off"
	self:run(function()
		for _, fighter in table.clone(self.s.Fighters.all()) do
			if not fighter.Player then
				self.s.Fighters.remove(fighter)
			end
		end
	end)
	self.me = self.cast:become(self.player, self.character, CFrame.new(0, 0, 0))
	self.foe = self.cast:spawn({
		Character = self.foeCharacter,
		Name = "Foe",
		At = CFrame.new(0, 0, -gap) * CFrame.Angles(0, math.pi, 0),
	})
	self:run(function()
		self.s.Fighters.endProtection(self.me)
		self.s.Fighters.endProtection(self.foe)
		if kit == "Awake" then
			self.s.Awakenings.give(self.me)
		end
	end)
	self.stage:advance(0.2 + 2 * self.lag)
	self:till(function() -- a lost packet is sent again, and the new body comes that much later
		local model = self.player:character()
		return model ~= nil and model:FindFirstChild("HumanoidRootPart") ~= nil
	end, 2)
	self.player:aim(Vector3.new(0, 0, -100))
	-- A body that has just appeared is protected on both sides until everybody knows it.
	self:till(function()
		local body = self.m.Own.Body
		return body ~= nil and body.Id == self.me.Id and not self.m.Movement.isAirborne()
	end, 2)
	self.stage:advance(0.15)
	self.log = {}
end

function Presses:frames(count: number)
	self.stage:advance(count * FRAME)
end

-- Until something is true, looked at in every frame. Returns whether it came true.
function Presses:till(test: () -> boolean, seconds: number?): boolean
	local last = self.stage:now() + (seconds or 4)
	while not test() do
		if self.stage:now() >= last then
			return false
		end
		self:frames(1)
	end
	return true
end

-- Holds a button for some frames.
function Presses:tap(button: string, frames: number?)
	self.player:press(KEYS[button], (frames or 2) * FRAME)
end

function Presses:hold(button: string)
	self.player:hold(KEYS[button])
end

function Presses:release(button: string)
	self.player:release(KEYS[button])
end

function Presses:key(key: string)
	self.player:press(key, TAP)
end

-- Frames until the own fighter may act again, as far as the player's screen knows.
function Presses:framesOfStun(): number
	local state, now = self.m.Own.State, self.m.Own.time()
	return math.max(state.stunUntil, state.getUpUntil, state.lockedUntil) * 60 - now * 60
end

function Presses:framesOfCast(): number
	local cast = self.m.Own.Cast
	return if cast then self.m.MovePhase.length(cast.Move) + cast.Extra - self.m.Own.castFrame() else 0
end

-- When the last shot of the scene that began last gives the camera back.
function Presses:sceneEnds(): number
	local scene = self.scene
	local owner = if scene.Owner == "Shared" then "Scenes.SharedScenes" else `Characters.{scene.Owner}.Scenes`
	local list = self:client("Shared.Core.ShotList").of(self:client(owner)[scene.Name], scene.Short)
	local last = list[#list]
	return scene.At + last.From + (if last.Shot.From then last.Seconds else 0)
end

-- A plain blow against the player, from their opponent.
function Presses:strikeMe(hit: any?)
	self:run(function()
		self.s.Hits.deal(self.foe, self.me, hit or { Damage = 3, Stun = 24, Stop = 0 }, { MoveId = "M1_1" })
	end)
end

function Presses:fillMeter()
	self.cast:fillMeter(self.me)
	self:run(function()
		self.s.Awakenings.tell(self.me)
	end)
	self.stage:advance(2 * self.lag + 0.05)
end

------------------------------------------------------------------------------------------------
-- The press
------------------------------------------------------------------------------------------------

local function busy(self: any): boolean
	local own = self.m.Own
	return self.me.Cast ~= nil
		or own.Cast ~= nil
		or own.Dash ~= nil
		or self.s.Scenes.isLocked(self.me)
		or self.m.Player.isPlaying()
		or not own.canAct()
end

--[[
	Presses the button now and watches until nothing is going on any more. Returns what PressJudge needs to know.
]]
function Presses:watch(button: string, case: any): Judge.Trial
	local own, me = self.m.Own, self.me
	local logs = #self.stage.server.logs + #self.player.client.logs
	local pressedAt = self.stage:now() + FRAME
	local health = self.foe.State.hp
	local ready: { [string]: boolean } = {}
	for _, id in me.Slots do
		ready[id] = self:cooldownLeft(id) <= 0
	end
	ready[me.Special] = self:cooldownLeft(me.Special) <= 0
	for i = 0, (case.Presses or 1) - 1 do
		self.player:at(i * (case.Every or 6) * FRAME, function()
			self:tap(button)
		end)
	end
	local quietSince = self.stage:now()
	local ends = pressedAt + LONGEST
	local least = pressedAt + (case.Least or 0.45) + 2 * self.lag
	while self.stage:now() < ends do
		self:frames(1)
		if case.Meanwhile then
			case.Meanwhile(self, math.round((self.stage:now() - pressedAt) / FRAME))
		end
		if busy(self) then
			quietSince = self.stage:now()
		elseif self.stage:now() > least and self.stage:now() - quietSince > QUIET + 2 * self.lag then
			break
		end
	end
	local errors = {}
	for _, machine in { self.stage.server, self.player.client } do
		for _, entry in machine.logs do
			if entry.level ~= "info" and entry.t >= pressedAt - 0.1 then
				table.insert(errors, entry.text)
			end
		end
	end
	local gone, shownGone = {}, {}
	for id, was in ready do
		if was and self:cooldownLeft(id) > 0.2 then
			table.insert(gone, id)
		end
		if self.m.Cooldowns.remaining(own.Cooldowns, id, own.time()) > self:cooldownLeft(id) + 0.3 then
			table.insert(shownGone, id)
		end
	end
	local damage = health - self.foe.State.hp
	return {
		button = button,
		at = pressedAt,
		log = self.log,
		lag = self.lag,
		errors = if #self.stage.server.logs + #self.player.client.logs > logs then errors else {},
		gone = gone,
		shownGone = shownGone,
		damage = damage,
		full = if case.Whole then self.full[button] else nil,
	}
end

-- What the awakened move of this button does on open ground, when nothing comes between.
function Presses:measure(button: string)
	self:fresh("Awake")
	local health = self.foe.State.hp
	self:watch(button, {})
	self.full[button] = health - self.foe.State.hp
end

-- One case with one button. nil: it can't be set up for this button.
function Presses:try(case: any, kit: string, button: string): Judge.Trial?
	if case.Whole and not self.full[button] then
		self:measure(button)
	end
	self:fresh(kit, case.Distance)
	if case.Before and case.Before(self, button) == false then
		return nil
	end
	return self:watch(button, case)
end

function Presses:cooldownLeft(move: string): number
	local key = self.m.MoveClass.cooldownKey(self.me.Character, move)
	return self.s.Cooldowns.remaining(self.me.Cooldowns, key, self.s.Fighters.time(self.me))
end

return Presses
