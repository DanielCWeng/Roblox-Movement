--!strict
-- The bell on its strap, and in the saddle the cow herself.

local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")

type Cue = ClientTypes.Cue

local HALF = Vector3.new(0.45, 0, 0)

local function swings(cue: Cue)
	local bell = cue.Body.Costume.Bell
	if bell and bell:IsA("BasePart") then
		Fx.trail(bell, -HALF, HALF, Look.Brass, 0.2, cue.Maid)
	end
end

local function rings(size: number)
	return function(cue: Cue)
		local victim = cue.Victim
		if victim then
			local at = victim.Root.Position + Vector3.new(0, 0.8, 0)
			local way = Look.flat(at - cue.Body.Root.Position)
			-- What a bell does to the air: two rings, one after the other.
			Fx.ring(CFrame.lookAlong(at, way), size, 0.2, Look.Brass)
			Fx.ring(CFrame.lookAlong(at + way * 0.6, way), size * 1.5, 0.3, Look.Milk)
			Fx.squares(CFrame.lookAlong(at, way), math.floor(size), 20, Look.Brass)
		end
	end
end

local function noseOf(cue: Cue): CFrame
	local own = Company.of(cue.Body)
	return if own
		then own.Cow.Joint("Head").CFrame * CFrame.new(0, -0.3, -1.7)
		else cue.Body.Root.CFrame * CFrame.new(0, 1, -4)
end

local function snorts(cue: Cue)
	cue:Wait(3)
	Look.snort(noseOf(cue))
end

local function stamps(frame: number, size: number)
	return function(cue: Cue)
		cue:Wait(frame)
		local floor = Look.floor((cue.Body.Root.CFrame * CFrame.new(0, 0, -4)).Position)
		Fx.dust(floor, size)
		Look.turf(floor, cue.Body.Root.CFrame.LookVector, math.floor(size * 1.6))
	end
end

local function bumps(size: number)
	return function(cue: Cue)
		local victim = cue.Victim
		if victim then
			local at = victim.Root.Position + Vector3.new(0, 0.4, 0)
			Fx.star(at, size, Look.Milk)
			Fx.squares(
				CFrame.lookAlong(at, Look.flat(at - cue.Body.Root.Position)),
				math.floor(size * 2),
				22,
				Look.Spot
			)
		end
	end
end

return {
	M1_1 = swings,
	M1_2 = swings,
	M1_3 = swings,
	M1_4 = swings,
	M1_Uppercut = swings,
	M1_Downslam = swings,
	M1_1Hit = rings(2.4),
	M1_2Hit = rings(2.4),
	M1_3Hit = rings(3),
	M1_4Hit = rings(5),
	M1_UppercutHit = rings(4),
	M1_DownslamHit = rings(5),

	["M1_1:Riding"] = snorts,
	["M1_2:Riding"] = snorts,
	["M1_3:Riding"] = stamps(13, 4),
	["M1_4:Riding"] = snorts,
	["M1_Uppercut:Riding"] = snorts,
	["M1_Downslam:Riding"] = stamps(16, 6),
	["M1_1:RidingHit"] = bumps(2.6),
	["M1_2:RidingHit"] = bumps(2.6),
	["M1_3:RidingHit"] = bumps(3.2),
	["M1_4:RidingHit"] = bumps(5),
	["M1_Uppercut:RidingHit"] = bumps(4),
	["M1_Downslam:RidingHit"] = bumps(5),
}
