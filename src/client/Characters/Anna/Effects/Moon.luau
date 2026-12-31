--!strict
-- Over the Moon: a moon that wasn't there a second ago, a cow in front of it, and on the floor the shadow of a cow.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")

type Cue = ClientTypes.Cue

local BIG = 15 -- studs across
local CRATERS = { { -2.6, 2.2, 3.4 }, { 3.0, -1.2, 2.6 }, { 0.4, -4.2, 2.0 }, { -4.4, -1.8, 1.7 } }

local function overTheMoon(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 18
	local land = startup + (if move then (move.Params :: any).LandFrames else 46)
	local radius: number = if move and move.Hit and move.Hit.Shape then (move.Hit.Shape :: any).Radius else 11
	local leap: any = if move and move.Motion then (move.Motion :: any)[1] or move.Motion else {}
	cue:Wait(startup - 2)
	local floor = Look.floor(Hands.feet(body))
	Fx.dust(floor, 7)
	Fx.crack(floor, 5)
	Look.turf(floor, -body.Root.CFrame.LookVector, 8)
	Look.sound("MoonJump", body.Root)

	local moon =
		Pool.take("Cylinder", Vector3.one * 0.05, Pool.Away, { Color = Look.Moon, Material = Enum.Material.Neon })
	local craters = {}
	for i in CRATERS do
		craters[i] = Pool.take("Cylinder", Vector3.one * 0.05, Pool.Away, { Color = Color3.fromRGB(236, 214, 150) })
	end
	local shade = Pool.take("Cylinder", Vector3.one * 0.05, Pool.Away, { Color = Look.Spot, Transparency = 0.45 })
	local rim = {}
	for i = 1, 16 do
		rim[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 2 == 0 then Look.Milk else Look.Sky,
			Material = Enum.Material.Neon,
		})
	end
	cue.Maid:Add(function()
		Pool.give(moon)
		Pool.give(shade)
		for _, part in craters do
			Pool.give(part)
		end
		for _, part in rim do
			Pool.give(part)
		end
	end)
	-- It hangs beyond the highest point of the jump and looks back at where she came from.
	local way = Look.flat(body.Root.CFrame.LookVector)
	local far = (leap.Distance or 34) * 0.5 + 6
	local hangs = floor + way * far + Vector3.new(0, (leap.Height or 26) + 3, 0)
	local flight = land - startup
	Hands.draw(body, flight + 3, function(frame)
		local t = frame / flight
		local size = BIG * Look.pop(t * 4) * math.clamp((1.05 - t) * 3.4, 0, 1)
		local face = CFrame.lookAlong(hangs, way) * CFrame.Angles(0, math.pi / 2, 0)
		moon.Size = Vector3.new(0.6, math.max(0.05, size), math.max(0.05, size))
		moon.CFrame = face
		for i, crater in CRATERS do
			local s = size / BIG
			craters[i].Size = Vector3.new(0.7, math.max(0.05, crater[3] * s), math.max(0.05, crater[3] * s))
			craters[i].CFrame = face * CFrame.new(0, crater[2] * s, crater[1] * s)
		end
		-- The nearer she is the smaller and darker her shadow, and the ring round it is as far as she reaches.
		local under = Look.floor(Hands.feet(body))
		local near = math.clamp(t, 0, 1)
		local wide = 12 - 6 * near
		shade.Size = Vector3.new(0.08, wide, wide)
		shade.Transparency = 0.7 - 0.4 * near
		shade.CFrame = CFrame.new(under + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		for i, part in rim do
			local angle = i / #rim * math.pi * 2 + t * 1.5
			part.Size = Vector3.new(radius * 0.3, 0.12, 0.34)
			part.CFrame = CFrame.new(under + Vector3.new(0, 0.14, 0))
				* CFrame.Angles(0, angle, 0)
				* CFrame.new(0, 0, -radius)
		end
	end, function()
		for _, part in { moon, shade } do
			part.CFrame = Pool.Away
		end
		for _, list in { craters, rim } do
			for _, part in list do
				part.CFrame = Pool.Away
			end
		end
	end)
end

local function lands(cue: Cue)
	local floor = Look.floor(Hands.feet(cue.Body))
	Fx.crack(floor, 9)
	Fx.dust(floor, 11)
	Fx.debris(floor, 14, 34)
	Look.turf(floor, -cue.Body.Root.CFrame.LookVector, 14)
	Fx.ring(Fx.down(floor + Vector3.new(0, 0.4, 0)), 22, 0.28, Look.Moon)
	Fx.ring(Fx.down(floor + Vector3.new(0, 0.6, 0)), 14, 0.36, Look.Milk)
	Look.sound("MoonLands", floor)
end

local function flattened(cue: Cue)
	local victim = cue.Victim
	if victim then
		Fx.star(victim.Root.Position, 7, Look.Moon)
	end
end

return { OverTheMoon = overTheMoon, MoonLanding = lands, OverTheMoonHit = flattened }
