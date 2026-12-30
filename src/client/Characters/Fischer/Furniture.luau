--!strict
-- Furniture: what stands about in his emotes and scenes: press cameras on tripods, lamps on a cable, glasses of orange juice.

local Build = require("../../Model/Build")
local Look = require("./Look")
local Pool = require("../../Fx/Pool")

local METAL, NEON, GLASS = Enum.Material.Metal, Enum.Material.Neon, Enum.Material.Glass
local BLACK, STEEL = Color3.fromRGB(32, 32, 36), Color3.fromRGB(150, 156, 164)
local JUICE = Color3.fromRGB(242, 146, 38)
local at, turn = CFrame.new, Build.turn

local Furniture = {}

local function stand(name: string, parts: { BasePart }, parent: Instance): Model
	local model = Build.model(name, parts)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end
	model:PivotTo(Pool.Away)
	model.Parent = parent
	return model
end

-- A camera of 1972 on three legs, looking towards -z. The pivot is on the floor. Its lamp is the part called Lamp.
function Furniture.camera(parent: Instance): Model
	local parts = {
		Build.part("Block", Vector3.new(0.9, 0.8, 1.5), at(0, 4.2, 0), BLACK),
		Build.part(
			"Cylinder",
			Vector3.new(0.7, 0.62, 0.62),
			at(0, 4.2, -1.05) * turn(0, 90, 0),
			STEEL,
			{ Material = METAL }
		),
		Build.part("Cylinder", Vector3.new(0.06, 0.5, 0.5), at(0, 4.2, -1.41) * turn(0, 90, 0), Look.Ink),
		Build.disc(0.95, 0.24, at(-0.02, 4.95, 0.35) * turn(0, 0, 90), BLACK),
		Build.disc(0.95, 0.24, at(-0.02, 4.95, -0.5) * turn(0, 0, 90), BLACK),
		Build.part("Block", Vector3.new(0.5, 0.4, 0.3), at(0.72, 4.6, -0.6), BLACK),
		Build.part(
			"Block",
			Vector3.new(0.42, 0.32, 0.06),
			at(0.72, 4.6, -0.77),
			Look.Lamp,
			{ Material = NEON, Name = "Lamp" }
		),
	}
	for i = 0, 2 do
		local leg = CFrame.Angles(0, i / 3 * math.pi * 2, 0) * at(0, 1.95, 0.75) * turn(-20, 0, 0)
		table.insert(parts, Build.part("Block", Vector3.new(0.14, 4.1, 0.14), leg, STEEL, { Material = METAL }))
	end
	return stand("PressCamera", parts, parent)
end

-- Hangs from its pivot, `cable` studs down; the bulb is the part called Bulb.
function Furniture.hangingLamp(parent: Instance, cable: number, wide: number): Model
	local parts = {
		Build.part("Block", Vector3.new(0.08, cable, 0.08), at(0, -cable / 2, 0), BLACK),
		Build.disc(wide * 0.94, 0.08, at(0, -cable - wide * 0.4, 0), Look.Lamp, { Material = NEON, Name = "Bulb" }),
	}
	for i = 1, 4 do
		local width = wide * (0.25 + 0.75 * (i / 4) ^ 0.8)
		table.insert(parts, Build.disc(width, wide * 0.1, at(0, -cable - wide * 0.1 * (i - 0.5), 0), BLACK))
	end
	return stand("HangingLamp", parts, parent)
end

function Furniture.switch(lamp: Model, part: string, on: boolean)
	local bulb = lamp:FindFirstChild(part, true) :: BasePart?
	if bulb then
		bulb.Material = if on then NEON else Enum.Material.SmoothPlastic
		bulb.Color = if on then Look.Lamp else Look.Grey:Lerp(Look.Ink, 0.5)
	end
end

export type Glass = { Place: (at: CFrame, full: number) -> (), Remove: () -> () }

-- The pivot is the bottom. full: 0 to 1.
function Furniture.glass(parent: Instance): Glass
	local glass =
		Build.disc(0.62, 1, CFrame.identity, Color3.fromRGB(214, 228, 236), { Material = GLASS, Transparency = 0.6 })
	local juice = Build.disc(0.52, 0.8, CFrame.identity, JUICE)
	for _, part in { glass, juice } do
		part.Anchored = true
		part.Parent = parent
	end
	return {
		Place = function(where, full)
			local lie = Build.turn(0, 0, 90)
			glass.CFrame = where * at(0, 0.5, 0) * lie
			juice.Size = Vector3.new(math.max(0.02, 0.84 * full), 0.5, 0.5)
			juice.CFrame = where * at(0, 0.06 + 0.42 * full, 0) * lie
			juice.Transparency = if full <= 0.02 then 1 else 0
		end,
		Remove = function()
			glass:Destroy()
			juice:Destroy()
		end,
	}
end

function Furniture.table(parent: Instance, height: number, wide: number): Model
	return stand("SideTable", {
		Build.disc(wide, 0.14, at(0, height - 0.07, 0), Look.Wood, { Material = Enum.Material.Wood }),
		Build.disc(0.22, height - 0.2, at(0, height / 2, 0), STEEL, { Material = METAL }),
		Build.disc(wide * 0.6, 0.12, at(0, 0.06, 0), STEEL, { Material = METAL }),
	}, parent)
end

return Furniture
