--!strict
--[[
	Three Moves Ahead: three lanterns over somebody's head, in a row. Each one goes out when its bearer has done something; what they do with the
	last one is their own choice. The lights outlive his cast, so they are kept here and not in its maid.
]]

local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Lamps = require("../Lamps")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue
type Hung = { Lamps: { any }, Left: number, Dark: { number }, Stop: () -> () }

local HIGH, APART, SIZE = 4.1, 1.5, 2 -- studs over the middle of the body; between two of them; how big
local DARK = Color3.fromRGB(58, 60, 84)
local ARRIVES = 0.18

local hung: { [string]: Hung } = {}

local function key(cue: Cue, victim: number): string
	return `{cue.Body.Id}/{victim}`
end

local function lightsOn(cue: Cue)
	local victim = Bodies.get(cue.Data.Victim)
	if not victim then
		return
	end
	local name = key(cue, victim.Id)
	if hung[name] then
		hung[name].Stop()
	end
	local lamps = {}
	for i = 1, cue.Data.Lights do
		lamps[i] = Lamps.new(Look.Gold)
	end
	local from = Hands.at(cue.Body, "Right")
	local seconds = cue.Data.Seconds
	local one: Hung = { Lamps = lamps, Left = #lamps, Dark = {}, Stop = function() end }
	hung[name] = one
	Look.sound("LightsOn", victim.Root)
	one.Stop = Timeline.add(seconds + 1, function(t)
		local now = t * (seconds + 1)
		local hidden = not victim.Model.Parent or Doubles.isCovered(victim)
		local camera = workspace.CurrentCamera
		local side = if camera then camera.CFrame.RightVector else Vector3.xAxis
		for i, lamp in lamps do
			if hidden then
				Lamps.place(lamp, Pool.Away, 1)
				continue
			end
			local comes = math.clamp((now - (i - 1) * 0.07) / ARRIVES, 0, 1)
			local home = victim.Root.Position + Vector3.new(0, HIGH, 0) + side * (i - (#lamps + 1) / 2) * APART
			local at = from:Lerp(home, comes) + Vector3.new(0, 3 * comes * (1 - comes), 0)
			local isLit = i <= one.Left
			lamp.Flame.Color = if isLit then Look.Gold else DARK
			-- In the last seconds they burn lower: whoever stands still has nearly made it.
			local low = math.clamp((now - seconds + 2) / 2, 0, 1)
			Lamps.place(
				lamp,
				CFrame.lookAlong(at, side:Cross(Vector3.yAxis)),
				SIZE * (if isLit then 1 - 0.3 * low else 0.78)
			)
		end
	end, function()
		if hung[name] == one then
			hung[name] = nil
		end
		for _, lamp in lamps do
			Lamps.away(lamp)
		end
	end)
end

local function lightOut(cue: Cue)
	local victim = Bodies.get(cue.Data.Victim)
	local one = victim and hung[key(cue, victim.Id)]
	if not (victim and one) then
		return
	end
	local lamp = one.Lamps[one.Left]
	one.Left = cue.Data.Left
	Look.sound("LightOut", victim.Root, { Pitch = 1.3 - 0.15 * one.Left })
	if lamp then
		Fx.star(lamp.Flame.Position, 1.8, Look.Gold)
	end
	if one.Left <= 0 then
		one.Stop()
	end
end

local function lightsOver(cue: Cue)
	local victim = Bodies.get(cue.Data.Victim)
	local one = hung[key(cue, cue.Data.Victim)]
	if one then
		one.Stop()
	end
	if victim and cue.Data.How == "Waited" then
		-- They have outwaited him: the lights go up and away.
		Look.sound("Waited", victim.Root)
		Fx.squares(CFrame.lookAlong(victim.Root.Position + Vector3.new(0, HIGH, 0), Vector3.yAxis), 9, 9, Look.Gold)
	end
end

local function squareCloses(cue: Cue)
	local data = cue.Data
	local spot, seconds, side = data.At :: Vector3, data.Frames / 60, data.Radius * 1.7
	local victim = Bodies.get(data.Victim)
	Look.warns(spot, side / 1.8, seconds, victim ~= nil and victim.IsLocal)
	Look.sound("SquareWarns", spot)
	Timeline.add(seconds, function() end, function()
		Look.box(spot, side, 10, 0.5)
		Look.box(spot, side * 0.6, 14, 0.4, Look.Paper)
		Look.sound("Closes", spot, { Pitch = 0.75 })
		Fx.crack(spot, side * 0.6)
		Fx.dust(spot, 5)
	end)
end

-- Three points in the air, with two fingers: left, right and above, so that who they are meant for stays in the middle.
local SETS = { 8, 11, 14 }
local SPOTS = { Vector3.new(-2.3, 0.3, 0), Vector3.new(2.3, 0.6, 0), Vector3.new(0, 2.4, 0) }
local function points(cue: Cue)
	local before = 0
	for i, at in SETS do
		cue:Wait(at - before)
		before = at
		local hand = Hands.at(cue.Body, "Right")
		Look.stamp(CFrame.lookAlong(hand, cue.Body.Root.CFrame.LookVector) * CFrame.new(SPOTS[i]), 1.8, 0.3)
		Look.sound("Counts", hand, { Pitch = 1 + i * 0.16 })
	end
end

return {
	ThreeAhead = points,
	EverybodysThree = points,
	LightsOn = lightsOn,
	LightOut = lightOut,
	LightsOver = lightsOver,
	SquareCloses = squareCloses,
}
