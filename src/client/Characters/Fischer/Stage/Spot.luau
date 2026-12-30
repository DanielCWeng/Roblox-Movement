--!strict
--[[
	Spot: one lamp on a cable, its cone, and the round patch it leaves on the floor.
		local spot = Spot.new(parent, maid, { Height = 15, Radius = 4.6 })
		spot(floor, 1)         -- power 0 to 1; the lamp itself stays
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Furniture = require("../Furniture")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")

export type Options = { Height: number, Radius: number, NoLamp: boolean?, NoShaft: boolean? }

-- The shaft is wedges from the axis outwards, only on the +z side of the floor given: turned away from the camera, so that the
-- light stands behind whoever is in it and not in front of their face.
local PLANES = 9
local PATCHES = { { 1, 0.9 }, { 0.93, 0.86 }, { 0.84, 0.84 }, { 0.6, 0.88 } } -- share of the radius, transparency
local SHAFT = 0.978 -- transparency of one plane
local BEHIND = 1.5 -- studs from the middle to the axis of the shaft: a chair's back must not stand in it
local LAMP = 2.2 -- studs wide
local NEON = Enum.Material.Neon

local Spot = {}

function Spot.new(parent: Instance, maid: ClientTypes.Maid, options: Options): (floor: CFrame, power: number) -> ()
	local model = Instance.new("Model")
	model.Name = "Spot"
	maid:Add(model)
	local high, radius = options.Height, options.Radius
	local home: { { Part: BasePart, At: CFrame, Clear: number } } = {}
	local function add(part: BasePart, at: CFrame, clear: number)
		part.Transparency = clear
		part.Parent = model
		table.insert(home, { Part = part, At = at, Clear = clear })
	end
	local look: Build.Options = { Material = NEON, Anchored = true, Shadow = false }
	for i, patch in PATCHES do
		local lies = CFrame.new(0, 0.02 + 0.015 * i, 0) * Build.turn(0, 0, 90)
		add(
			Build.part(
				"Cylinder",
				Vector3.new(0.02, 2 * radius * patch[1], 2 * radius * patch[1]),
				Pool.Away,
				Look.Lamp,
				look
			),
			lies,
			patch[2]
		)
	end
	for i = 1, if options.NoShaft then 0 else PLANES do
		local size = Vector3.new(0.03, high, radius)
		local at = CFrame.new(0, high / 2, BEHIND)
			* CFrame.Angles(0, math.pi / 2 + i / (PLANES + 1) * math.pi, 0)
			* CFrame.new(0, 0, -radius / 2)
		add(Build.part("Wedge", size, Pool.Away, Look.Lamp, look), at, SHAFT)
	end
	model.Parent = parent

	local lamp: Model? = nil
	if not options.NoLamp then
		local hung = Furniture.hangingLamp(parent, 20, LAMP)
		maid:Add(hung)
		lamp = hung
	end
	local shine = Instance.new("SpotLight")
	shine.Face = Enum.NormalId.Bottom
	shine.Angle = math.deg(math.atan(radius / high)) * 2 + 14
	shine.Range = high * 1.7
	shine.Color = Look.Lamp
	shine.Shadows = true
	local holder = Build.part(
		"Block",
		Vector3.one * 0.1,
		Pool.Away,
		Look.Lamp,
		{ Transparency = 1, Anchored = true, Shadow = false }
	)
	holder.Parent = model
	shine.Parent = holder

	local was: boolean?
	return function(floor, power)
		for _, one in home do
			one.Part.CFrame = floor * one.At
			one.Part.Transparency = 1 - (1 - one.Clear) * power
		end
		holder.CFrame = floor * CFrame.new(0, high, 0)
		shine.Brightness = 9 * power
		if lamp then
			lamp:PivotTo(floor * CFrame.new(0, high + 20.6, 0))
			local on = power > 0.05
			if on ~= was then
				was = on
				Furniture.switch(lamp, "Bulb", on)
			end
		end
	end
end

-- A weak light from the side of the camera, for the faces: the lamps of these scenes hang straight overhead.
function Spot.fill(stage: ClientTypes.Stage, from: Vector3, power: number)
	if stage.Close then
		local holder = Build.part("Block", Vector3.one * 0.1, stage.Origin * CFrame.new(from), Look.Lamp, {
			Transparency = 1,
			Anchored = true,
			Shadow = false,
		})
		local light = Instance.new("PointLight")
		light.Color, light.Brightness, light.Range, light.Shadows = Look.White, 2.4 * power, 22, false
		light.Parent = holder
		holder.Parent = stage.Folder
		stage.Maid:Add(holder)
	end
end

return Spot
