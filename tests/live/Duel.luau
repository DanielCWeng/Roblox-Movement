--[[
	Two players on their own machines, with a network between them, for the live tests of Control/ and Body/.
	Everything is written down in every frame: where each body is on its own machine, on the server, and as the other player
	sees it, so that a test can ask about speeds, distances, directions and delays.
]]

local roblox = require("@lune/roblox")

local Cast = require("../../tools/viewer/lib/Cast")
local Instances = require("../../tools/viewer/lib/Instances")
local Parts = require("../../tools/viewer/lib/Parts")
local Stage = require("../../tools/viewer/lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local PROPS = Instances.Fields.props

export type Seen = { t: number, at: any, yaw: number, camera: number, kind: string?, cast: string?, look: any }

local Duel = {}
Duel.__index = Duel

local Side = {} -- one of the two
Side.__index = Side

local function yawOf(look: any): number
	return math.deg(math.atan2(-look.X, -look.Z))
end

-- The short way from one direction to another, in degrees.
function Duel.turn(a: number, b: number): number
	return (b - a + 180) % 360 - 180
end

--[[
	options: ping (seconds, round trip), fps, fpsB, jitter, loss, lock, distance, characters ({ "Gotham", "Magnus" }), and what Stage
	takes. A stands at 0, 0 and looks along -z at B.
]]
function Duel.new(options: any?): any
	local o = options or {}
	local stage = Stage.new({
		players = {
			{ name = "A", ping = o.ping or 0, fps = o.fps },
			{ name = "B", ping = o.pingB or o.ping or 0, fps = o.fpsB or o.fps },
		},
		jitter = o.jitter,
		loss = o.loss,
		echo = o.echo,
		streaming = o.streaming,
		set = o.set or { "Place.Empty=true" },
	})
	local self = setmetatable({ stage = stage, cast = Cast.find(stage), t0 = 0, errors = 0 }, Duel)
	local characters = o.characters or { "Gotham", "Gotham" }
	local gap = o.distance or 20
	self.a = self:side("A", characters[1], CFrame.new(0, 0, 0))
	self.b = self:side("B", characters[2], CFrame.new(0, 0, -gap) * CFrame.Angles(0, math.pi, 0))
	stage:advance(0.6 + (o.ping or 0) + (o.streaming or 0))
	for _, side in { self.a, self.b } do
		side.player:aim(if side == self.a then Vector3.new(0, 0, -100) else Vector3.new(0, 0, 100))
		side.player:lock(o.lock == true)
	end
	stage:advance(0.3)
	self:watch()
	return self
end

function Duel:side(name: string, character: string, at: any): any
	local player = self.stage:player(name)
	local fighter = self.cast:become(player, character, at)
	return setmetatable({
		duel = self,
		name = name,
		player = player,
		fighter = fighter,
		own = {} :: { Seen }, -- the own body on the own machine
		server = {} :: { Seen },
		seen = {} :: { Seen }, -- this body on the other one's screen
		messages = {} :: { any }, -- what the own machine heard, with t
	}, Side)
end

function Duel:watch()
	self.t0 = self.stage:now()
	for _, side in { self.a, self.b } do
		side.own, side.server, side.seen, side.messages = {}, {}, {}, {}
	end
	if self.watching then
		return
	end
	self.watching = true
	local other = { [self.a.player.client] = self.b, [self.b.player.client] = self.a }
	local mine = { [self.a.player.client] = self.a, [self.b.player.client] = self.b }
	for client, side in mine do
		for _, channel in { "Fight", "Body", "Vitals" } do
			self.stage:module(side.player, "Shared.Net").listen(channel, function(message)
				table.insert(side.messages, { t = self:now(), channel = channel, m = message })
			end)
		end
		side.modules = {
			Own = self.stage:module(side.player, "Control.Own"),
			Overlay = self.stage:module(side.player, "Control.Overlay"),
			Motion = self.stage:module(side.player, "Control.Motion"),
			Predict = self.stage:module(side.player, "Control.Predict"),
			Movement = self.stage:module(side.player, "Control.Movement"),
			Bodies = self.stage:module(side.player, "Client.Bodies"),
			Camera = self.stage:module(side.player, "View.Camera"),
		}
	end
	self.stage.tracer = function(machine)
		local t = self.stage:now() - self.t0
		if machine == self.stage.server then
			for _, side in { self.a, self.b } do
				local root = side.fighter.Root
				if root.Parent then
					local cf = root[PROPS].CFrame
					table.insert(side.server, { t = t, at = cf.Position, yaw = yawOf(cf.LookVector) })
				end
			end
			return
		end
		local side, foe = mine[machine], other[machine]
		if not side then
			return
		end
		local m = side.modules
		local body = m.Own.Body
		if body and body.Root.Parent then
			local cf = body.Root[PROPS].CFrame
			table.insert(side.own, {
				t = t,
				at = cf.Position,
				yaw = yawOf(cf.LookVector),
				camera = math.deg(machine.core.yaw),
				kind = m.Motion.kind(),
				cast = if m.Own.Cast then m.Own.Cast.MoveId else nil,
				frame = m.Own.castFrame(),
				velocity = Parts.assembly(body.Root).velocity,
			})
		end
		local seen = m.Bodies.get(foe.fighter.Id)
		if seen and seen.Root.Parent then
			table.insert(foe.seen, {
				t = t,
				at = m.Overlay.position(seen),
				real = seen.Root[PROPS].CFrame.Position,
				yaw = yawOf(seen.Root[PROPS].CFrame.LookVector),
			})
		end
	end
end

function Duel:run(seconds: number)
	self.stage:advance(seconds)
end

function Duel:now(): number
	return self.stage:now() - self.t0
end

-- Script errors on any of the machines so far, as text; empty if there were none.
function Duel:problems(): string
	local found = {}
	for _, machine in { self.stage.server, self.a.player.client, self.b.player.client } do
		for _, entry in machine.logs do
			if entry.level == "error" then
				table.insert(found, `{machine.name} at {entry.t}: {entry.text}`)
			end
		end
	end
	return table.concat(found, "\n")
end

-- Everything a machine heard, as text: for looking at a fight that went wrong.
function Duel.text(side: any, skip: { [string]: boolean }?): string
	local lines = {}
	for _, entry in side.messages do
		local m = entry.m
		if skip and skip[m.Kind] then
			continue
		end
		local words = {}
		for key, value in m do
			if key ~= "Kind" and type(value) ~= "table" then
				table.insert(words, `{key}={if type(value) == "number" then math.round(value * 100) / 100 else value}`)
			end
		end
		table.sort(words)
		table.insert(lines, string.format("%.3f %s %s  %s", entry.t, entry.channel, m.Kind, table.concat(words, " ")))
	end
	return table.concat(lines, "\n")
end

------------------------------------------------------------------------------------------------
-- One side
------------------------------------------------------------------------------------------------

function Side:script(text: string)
	self.player:script(text)
end

-- What was written down at that time (or the last thing before it).
function Side:at(list: string, t: number): any
	local found = self[list][1]
	for _, one in self[list] do
		if one.t > t + 1e-6 then
			break
		end
		found = one
	end
	return found
end

-- Flat studs covered between two times.
function Side:covered(list: string, from: number, to: number): number
	local a, b = self:at(list, from).at, self:at(list, to).at
	return (Vector3.new(b.X, 0, b.Z) - Vector3.new(a.X, 0, a.Z)).Magnitude
end

-- Flat speeds between each two frames: { t, speed }.
function Side:speeds(list: string, from: number, to: number): { any }
	local out, last = {}, nil
	for _, one in self[list] do
		if last and one.t >= from and one.t <= to and one.t > last.t then
			local way = one.at - last.at
			table.insert(out, { t = one.t, speed = Vector3.new(way.X, 0, way.Z).Magnitude / (one.t - last.t) })
		end
		last = one
	end
	return out
end

-- The first time something is true for the notes of a list.
function Side:first(list: string, test: (any) -> boolean): number?
	for _, one in self[list] do
		if test(one) then
			return one.t
		end
	end
	return nil
end

return Duel
