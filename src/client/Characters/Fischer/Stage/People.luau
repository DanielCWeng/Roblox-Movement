--!strict
--[[
	People: the ones without a face who came to look at him. Press with a camera in front of the head, and an audience that
	sits, gets up and claps. A handful of blocks each, bent by hand every frame.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")

type Maid = ClientTypes.Maid

export type Guest = {
	-- up: 0 sits, 1 stands. hands: studs between the palms, nil: on the knees or hanging.
	Place: (floor: CFrame, up: number, hands: number?) -> (),
	Hide: () -> (),
}
export type Press = { Place: (floor: CFrame, flash: number) -> (), Hide: () -> () }

local STANDS, SITS = 2.35, 1.35 -- height of the hips
local STEPS_FORWARD = 0.85 -- the feet stay, the hips come over them
local BLACK = Color3.fromRGB(26, 26, 30)
local NEON = Enum.Material.Neon

local People = {}

local function bone(part: BasePart, floor: CFrame, from: Vector3, to: Vector3)
	local a, b = floor * from, floor * to
	part.CFrame = CFrame.lookAt((a + b) / 2, b, floor.LookVector + floor.UpVector * 0.01)
	part.Size = Vector3.new(part.Size.X, part.Size.Y, (b - a).Magnitude + 0.24)
end

local function maker(
	parent: Instance,
	maid: Maid,
	name: string
): (Build.Shape, Vector3, Color3, Enum.Material?) -> BasePart
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	maid:Add(model)
	return function(shape, size, color, material)
		local part = Build.part(shape, size, Pool.Away, color, { Anchored = true, Material = material })
		part.Parent = model
		return part
	end
end

local function hide(parts: { BasePart }): () -> ()
	return function()
		for _, part in parts do
			part.CFrame = Pool.Away
		end
	end
end

-- shade: 0 a shadow, 1 as light as the hall allows. Everybody's coat is a little different.
function People.guest(parent: Instance, maid: Maid, coat: Color3, chair: Color3): Guest
	local make = maker(parent, maid, "Guest")
	local parts: { [string]: BasePart } = {
		Body = make("Block", Vector3.new(1.75, 2, 0.95), coat),
		Head = make("Block", Vector3.new(1.02, 1.12, 1.02), coat:Lerp(Look.Ivory, 0.16)),
		Hair = make("Block", Vector3.new(1.12, 0.42, 1.12), Build.darker(coat, 0.5)),
		Seat = make("Block", Vector3.new(2.1, 0.24, 1.9), chair),
		Back = make("Block", Vector3.new(2.1, 2.5, 0.24), chair),
	}
	for _, side in { "Left", "Right" } do
		parts[side .. "Thigh"] = make("Block", Vector3.new(0.78, 0.74, 1), Build.darker(coat, 0.25))
		parts[side .. "Shin"] = make("Block", Vector3.new(0.68, 0.68, 1), Build.darker(coat, 0.25))
		parts[side .. "Upper"] = make("Block", Vector3.new(0.56, 0.56, 1), coat)
		parts[side .. "Lower"] = make("Block", Vector3.new(0.52, 0.52, 1), coat)
	end
	local all = {}
	for _, part in parts do
		table.insert(all, part)
	end
	return {
		Place = function(floor, up, hands)
			local hips = SITS + (STANDS - SITS) * up
			local forward = -STEPS_FORWARD * up
			local lean = math.rad(-22) * 4 * up * (1 - up) -- one leans forward to get up
			local body = floor * CFrame.new(0, hips, forward) * CFrame.Angles(lean, 0, 0)
			local own = floor:ToObjectSpace(body)
			parts.Body.CFrame = body * CFrame.new(0, 1, 0)
			parts.Head.CFrame = body * CFrame.new(0, 2.6, -0.04)
			parts.Hair.CFrame = body * CFrame.new(0, 3.06, 0.05)
			parts.Seat.CFrame = floor * CFrame.new(0, 0.95, 0)
			parts.Back.CFrame = floor * CFrame.new(0, 2.1, 0.95)
			for i, side in { "Left", "Right" } do
				local x = if i == 1 then -1 else 1
				local hip, foot = Vector3.new(0.44 * x, hips, forward), Vector3.new(0.46 * x, 0.2, -1.1)
				local knee = Vector3.new(0.48 * x, 1.32 + 0.02 * up, -1.28 + 0.12 * up)
				bone(parts[side .. "Thigh"], floor, hip, knee)
				bone(parts[side .. "Shin"], floor, knee, foot)
				local shoulder = own * Vector3.new(1.05 * x, 1.75, 0)
				local hand = if hands
					then own * Vector3.new((0.14 + hands / 2) * x, 1.35, -1.25)
					else own * Vector3.new(0.75 * x, 0.35 - 0.3 * up, -1 + 0.85 * up)
				local elbow = own * Vector3.new(1.3 * x, 0.85, if hands then -0.35 else 0.15)
				bone(parts[side .. "Upper"], floor, shoulder, elbow)
				bone(parts[side .. "Lower"], floor, elbow, hand)
			end
		end,
		Hide = hide(all),
	}
end

-- Hat, coat, and a camera where the face would be. flash: how bright its lamp is, 0 to 1.
function People.press(parent: Instance, maid: Maid, index: number): Press
	local make = maker(parent, maid, "Press")
	local coat = Color3.fromRGB(44, 46, 54):Lerp(BLACK, index % 3 * 0.35)
	local home: { [BasePart]: CFrame } = {}
	local function put(shape: Build.Shape, size: Vector3, at: CFrame, color: Color3, material: Enum.Material?): BasePart
		local part = make(shape, size, color, material)
		home[part] = at
		return part
	end
	local lies = Build.turn(0, 90, 0)
	local tall = 1 + (index * 5 % 4) * 0.035
	for x = -1, 1, 2 do
		put("Block", Vector3.new(0.8, 2.2, 0.8), CFrame.new(0.46 * x, 1.1, 0), Build.darker(coat, 0.2))
		put("Block", Vector3.new(0.55, 0.55, 1.7), CFrame.new(0.82 * x, 4.35, -0.68) * Build.turn(16, 26 * x, 0), coat)
		put("Block", Vector3.new(0.5, 0.5, 0.46), CFrame.new(0.46 * x, 4.68, -1.34), Color3.fromRGB(92, 78, 70))
	end
	put("Block", Vector3.new(2, 2.7, 1.1), CFrame.new(0, 3.05, 0), coat)
	put("Block", Vector3.new(1, 1.1, 1), CFrame.new(0, 5, 0), coat)
	put(
		"Cylinder",
		Vector3.new(0.12, 1.75, 1.75),
		CFrame.new(0, 5.42, 0) * Build.turn(0, 0, 90),
		Build.darker(coat, 0.35)
	)
	put(
		"Cylinder",
		Vector3.new(0.55, 1.12, 1.12),
		CFrame.new(0, 5.7, 0) * Build.turn(0, 0, 90),
		Build.darker(coat, 0.35)
	)
	put("Block", Vector3.new(1.05, 0.72, 0.6), CFrame.new(0, 4.86, -1.05), BLACK)
	put("Cylinder", Vector3.new(0.4, 0.5, 0.5), CFrame.new(0, 4.82, -1.5) * lies, Look.Grey, Enum.Material.Metal)
	local dish = put(
		"Cylinder",
		Vector3.new(0.18, 0.96, 0.96),
		CFrame.new(0.78, 5.35, -1.1) * lies,
		Look.Grey,
		Enum.Material.Metal
	)
	local bulb = put("Ball", Vector3.one * 0.5, CFrame.new(0.78, 5.35, -1.28), Look.White, NEON)
	local halos = {}
	for i = 1, 2 do
		local halo =
			put("Cylinder", Vector3.new(0.02, 1, 1), CFrame.new(0.78, 5.35, -1.36 - 0.02 * i) * lies, Look.White, NEON)
		halo.CastShadow = false
		halos[i] = halo
	end
	local all = {}
	for part in home do
		table.insert(all, part)
	end
	return {
		Place = function(floor, flash)
			local at = floor * CFrame.new(0, 5 * (tall - 1), 0)
			for part, where in home do
				part.CFrame = at * where
			end
			local lit = flash > 0.02
			bulb.Material = if lit then NEON else Enum.Material.SmoothPlastic
			bulb.Color = if lit then Look.White else Look.Grey
			dish.Color = Look.Grey:Lerp(Look.White, flash)
			for i, halo in halos do
				local size = (0.9 + i * 0.75) * (0.4 + 0.6 * flash)
				halo.Size = Vector3.new(0.02, size, size)
				halo.Transparency = 1 - flash * (0.62 - 0.22 * i)
			end
		end,
		Hide = hide(all),
	}
end

return People
