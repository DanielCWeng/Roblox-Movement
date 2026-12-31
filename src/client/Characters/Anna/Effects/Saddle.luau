--!strict
-- Getting on, getting off, and coming off.

local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Own = require("../../../Control/Own")

type Cue = ClientTypes.Cue

-- Her buttons change under her fingers with the jump, not when the server has answered.
local function foresee(cue: Cue, style: string?)
	local cast = Own.Cast
	if not cue.Mine or not cast or cue.Body.Model:GetAttribute("Awake") == true then
		return
	end
	task.spawn(function()
		while Own.Cast == cast and Own.castFrame() <= cast.Move.Startup do
			task.wait()
		end
		if Own.Cast ~= cast then
			return
		end
		local character = cue.Body.Character
		Own.expectStyle(
			style,
			table.clone(if style then (character.Styles :: any)[style].Slots else character.Slots),
			if style then "HopOff" else character.Special
		)
	end)
end

local function hopOn(cue: Cue)
	foresee(cue, "Riding")
	local body, move = cue.Body, cue.Move
	Company.come(body, (if move then move.Startup else 16) / 60)
	Look.sound("HopOn", body.Root)
	cue:Wait(7)
	Fx.dust(Look.floor(Hands.feet(body)), 2.4)
end

local function mounted(cue: Cue)
	local floor = Look.floor(Hands.feet(cue.Body))
	Fx.dust(floor, 4)
	Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), 9, 0.26, Look.Sky)
	Look.sound("Mounted", cue.Body.Root)
end

local function dismount(cue: Cue)
	local body = cue.Body
	if cue.Data.How == "Thrown" then
		Company.startle(body)
		Fx.star(body.Root.Position + Vector3.new(0, 2, 0), 5, Look.Milk)
		Fx.squares(CFrame.new(body.Root.Position) * CFrame.Angles(math.pi / 2, 0, 0), 10, 22, Look.Sky)
		Look.sound("Thrown", body.Root)
	end
end

local function hopOff(cue: Cue)
	foresee(cue, nil)
	Look.sound("HopOff", cue.Body.Root)
	cue:Wait(15)
	Fx.dust(Look.floor(Hands.feet(cue.Body)), 2.4)
end

return { HopOn = hopOn, Mounted = mounted, Dismount = dismount, HopOff = hopOff }
