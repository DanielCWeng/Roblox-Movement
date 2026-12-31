--[[
	One player at a real keyboard, and what comes of every press: what the buttons say, what this screen begins (pose,
	effects, sounds), what the server does, and who is hurt. For questions like "does this move show up at all?".
]]

local roblox = require("@lune/roblox")

local Cast = require("../../tools/viewer/lib/Cast")
local Instances = require("../../tools/viewer/lib/Instances")
local Stage = require("../../tools/viewer/lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local INFO = Instances.Fields.info

local TAP = 0.05
local AFTER = 1.2 -- seconds: a blow that comes late still belongs to its press
local COUNT_EVERY = 0.4

local Keyboard = {}
Keyboard.__index = Keyboard

-- What a press led to. Everything by name; empty lists if nothing happened.
export type Deed = {
	Button: string,
	Says: string, -- the move this button stood for, by the HUD
	Seen: { string }, -- moves this screen began
	Started: { string }, -- moves the server began
	Refused: { string },
	Poses: { string },
	Effects: { string }, -- effect functions that ran
	Silent: { string }, -- cues for which there is no function
	Sounds: { string },
	Drawn: number, -- the most parts that hung in the air at once, beyond what was there before
	Damage: number,
	Outcomes: { string },
	Took: number, -- seconds until the move was over
}

Keyboard.Keys = { M1 = "M1", Skill1 = "1", Skill2 = "2", Skill3 = "3", Skill4 = "4", Special = "R", Awaken = "G" }
Keyboard.Buttons = { "M1", "Skill1", "Skill2", "Skill3", "Skill4", "Special" }

-- options: ping, jitter, loss, and what Stage takes.
function Keyboard.new(options: { [string]: any }?): any
	local o = options or {}
	local set = table.clone(o.set or {})
	table.insert(set, "Place.Empty=true")
	table.insert(set, "Game.LonelyServer.FewerThan=0") -- nobody comes out to spar unless they are asked
	local players = table.clone(o.players or {})
	table.insert(players, 1, { name = "Ann", ping = o.ping, screen = o.screen, fps = o.fps })
	local stage = Stage.new({
		players = players,
		ping = o.ping,
		jitter = o.jitter,
		loss = o.loss,
		set = set,
		title = o.title,
		project = o.project,
		idle = o.idle,
	})
	local self = setmetatable({
		stage = stage,
		cast = Cast.find(stage),
		me = stage:player("Ann"),
		lag = (o.ping or 0.05) + (o.jitter or 0),
	}, Keyboard)
	self:listen()
	return self
end

function Keyboard:server(name: string): any
	return self.stage:module("server", name) or error(`the server has no {name}`)
end

function Keyboard:client(name: string, player: any?): any
	return self.stage:module(player or self.me, name) or error(`the client has no {name}`)
end

-- Runs code as the server would. Returns what it returns.
function Keyboard:run(fn: (...any) -> any, ...: any): any
	return self.cast:onServer(fn, ...)
end

function Keyboard:wait(seconds: number)
	self.stage:advance(seconds)
end

-- Until it holds, at most so long. Returns the seconds it took, or nil.
function Keyboard:waitFor(most: number, holds: () -> any): number?
	local began = self.stage:now()
	while not holds() do
		if self.stage:now() - began > most then
			return nil
		end
		self.stage:advance(1 / 30)
	end
	return self.stage:now() - began
end

function Keyboard:fighter(): any
	return self.cast:of(self.me)
end

------------------------------------------------------------------------------------------------
-- Writing down
------------------------------------------------------------------------------------------------

local function fresh(button: string): Deed
	return {
		Button = button,
		Says = "",
		Seen = {},
		Started = {},
		Refused = {},
		Poses = {},
		Effects = {},
		Silent = {},
		Sounds = {},
		Drawn = 0,
		Damage = 0,
		Outcomes = {},
		Took = 0,
	}
end

function Keyboard:listen()
	self.deed = fresh("")
	local bodies = self:client("Client.Bodies")
	local function mine(body: any): boolean
		return body ~= nil and body == bodies.mine()
	end
	local events = self:client("Client.Events")
	events.CastSeen:Connect(function(body, move)
		if mine(body) then
			table.insert(self.deed.Seen, move)
		end
	end)
	events.Refused:Connect(function(_, reason)
		table.insert(self.deed.Refused, reason)
	end)
	local animator, cues, sounds = self:client("Anim.Animator"), self:client("Moves.Cues"), self:client("Sound.Sounds")
	local play = animator.play
	animator.play = function(body, pose, layer, ...)
		if mine(body) and layer == "Action" then
			table.insert(self.deed.Poses, pose)
		end
		return play(body, pose, layer, ...)
	end
	local run = cues.run
	cues.run = function(plan)
		local known = run(plan)
		if mine(plan.Body) then
			table.insert(if known then self.deed.Effects else self.deed.Silent, plan.Name)
		end
		return known
	end
	local sound = sounds.play
	sounds.play = function(name, ...)
		table.insert(self.deed.Sounds, name)
		return sound(name, ...)
	end
	local server = self:server("Server.Events")
	server.MoveStarted:Connect(function(cast)
		if cast.Fighter == self:fighter() then
			table.insert(self.deed.Started, cast.MoveId)
		end
	end)
	server.HitLanded:Connect(function(blow)
		if blow.Attacker == self:fighter() then
			table.insert(self.deed.Outcomes, blow.Outcome)
		end
	end)
	server.Hurt:Connect(function(victim, amount)
		if victim == self.foe then
			self.deed.Damage += amount
		end
	end)
end

-- Parts in the air: everything drawn that belongs to no body and isn't put away.
function Keyboard:drawn(): number
	local count = 0
	Instances.eachDescendant(self.me.client:service("Workspace"), function(d)
		if d:IsA("BasePart") and d.Transparency < 1 and d.Position.Y > -200 and d.Position.Y < 400 then
			count += 1
		elseif d[INFO].name == "Trail" or d[INFO].name == "Beam" or d[INFO].name == "ParticleEmitter" then
			count += 1
		end
	end)
	return count
end

------------------------------------------------------------------------------------------------
-- Doing
------------------------------------------------------------------------------------------------

function Keyboard:clear()
	for _, fighter in table.clone(self.cast.fighters.all()) do
		if fighter ~= self:fighter() then
			self:run(self.cast.fighters.remove, fighter)
		end
	end
	self.foe = nil
end

-- A new body, and somebody `studs` in front of it if `foe` names a character.
function Keyboard:become(character: string, foe: string?, studs: number?)
	self:clear()
	self.cast:become(self.me, character, CFrame.new(0, 0, 0))
	if foe then
		self.foe = self.cast:opponent(CFrame.new(0, 0, 0), studs or 5, foe, "Foe")
	end
	self:wait(0.4 + self.lag)
	self.me:aim(Vector3.new(0, 0, -100))
	self:wait(0.1)
end

-- Both back to where they began, healed and with nothing to wait for.
function Keyboard:again(studs: number, high: number?)
	local fighter = self:fighter()
	local scenes = self:server("Fight.Scenes")
	self:waitFor(8, function() -- a blow may have had a picture of its own
		return not scenes.isLocked(fighter)
	end)
	self:run(function()
		local config = self:server("Shared.Config")
		table.clear(fighter.Cooldowns.readyAt)
		fighter.State.hp = fighter.State.maxHp
		if self.foe then
			local foe = self.foe
			foe.State.hp = foe.State.maxHp
			if foe.Cast then
				foe.Cast:Stop("Test")
			end
			self:server("Shared.Core.FighterState").clearStun(foe.State)
			self:server("Shared.Core.FighterState").escapeRagdoll(foe.State, self.cast.fighters.time(foe))
			foe.Guard.meter = 0
			self.cast.fighters.place(foe, CFrame.lookAt(Vector3.new(0, 0, -studs), Vector3.zero))
			self.cast.fighters.endProtection(foe)
		end
		self.cast.fighters.place(fighter, CFrame.new(0, high or 0, 0))
		return config
	end)
	self:wait(self.lag + (if high then 0.02 else 0.3))
end

-- What the button stands for now, by the numbers the HUD draws.
function Keyboard:says(button: string): string
	local vitals = self:client("Client.Vitals").read()
	if button == "Special" then
		return if vitals.Special then vitals.Special.Move else "-"
	end
	local index = tonumber(string.match(button, "^Skill(%d)$"))
	return if index and vitals.Slots[index] then vitals.Slots[index].Move else "-"
end

-- One press, watched for so long at most: soon after the move is over there is nothing more to see.
function Keyboard:press(button: string, seconds: number): Deed
	local deed = fresh(button)
	deed.Says = self:says(button)
	local before = self:drawn()
	self.deed = deed
	self.me:press(Keyboard.Keys[button], TAP)
	local began, over = self.stage:now(), nil
	local nextCount = began
	local scenes = self:server("Fight.Scenes")
	while self.stage:now() - began < math.min(seconds, (over or seconds) + AFTER) do
		self.stage:advance(0.05)
		if self.stage:now() >= nextCount then -- it takes a while
			nextCount = self.stage:now() + COUNT_EVERY
			deed.Drawn = math.max(deed.Drawn, self:drawn() - before)
		end
		if self:fighter().Cast or scenes.isLocked(self:fighter()) then -- some blows only land after a picture of their own
			over = nil
		elseif #deed.Started > 0 and not over then
			over = self.stage:now() - began
		end
	end
	deed.Took = over or 0
	return deed
end

function Keyboard.text(deed: Deed): string
	return string.format(
		"%-8s says %-16s seen %-28s server %-28s hurt %-5.1f %-10s parts %-4d %s effects %s sounds %s",
		deed.Button,
		deed.Says,
		table.concat(deed.Seen, "+"),
		table.concat(deed.Started, "+"),
		deed.Damage,
		table.concat(deed.Outcomes, ","),
		deed.Drawn,
		if #deed.Refused > 0 then "REFUSED " .. table.concat(deed.Refused, ",") else "",
		table.concat(deed.Effects, ","),
		table.concat(deed.Sounds, ",")
	)
end

-- Every script error and warning so far, on any machine.
function Keyboard:problems(): string
	local list = {}
	local machines = { self.stage.server }
	for _, player in self.stage.players do
		table.insert(machines, player.client)
	end
	for _, machine in machines do
		for _, entry in machine.logs do
			if entry.level == "error" or entry.level == "warn" then
				table.insert(list, `[{machine.name}] {entry.text}`)
			end
		end
	end
	return table.concat(list, "\n")
end

return Keyboard
