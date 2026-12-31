--!strict
--[[
	Body: the cow as somebody to look at. Black and white, a pink muzzle, half-closed eyes, a brass bell, and for the one with a
	rider a chequered cloth on her back. She is made of nine joints; everything else is fixed to one of them, so moving her means
	placing nine parts. Poses are written like everybody's (Anim/Clip), only with other joints: see Moves next door.

	Space: her feet are at the origin, she looks along -z, x is to her right. Her back is 4.2 studs high.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")

export type Pose = { [string]: { number } } -- rx, ry, rz in degrees, then x, y, z in studs, by the name of the joint
export type Cow = {
	Model: Model,
	Back: number, -- studs from the floor to where one sits
	Place: (at: CFrame, pose: Pose) -> (), -- at: the floor under her
	Mouth: () -> Vector3,
	Joint: (name: string) -> BasePart,
	Lids: (share: number) -> (), -- 0 wide awake, 1 asleep
	Show: (on: boolean) -> (),
}
export type Options = {
	Simple: boolean?, -- for herds: a third of the parts
	Cloth: Color3?, -- she carries somebody: the colour of the cloth
	Coat: number?, -- which spots, 1 to 3
	Bell: boolean?,
}

local WHITE = Color3.fromRGB(250, 246, 238)
local BLACK = Color3.fromRGB(42, 38, 48)
local PINK = Color3.fromRGB(246, 176, 178)
local NOSTRIL = Color3.fromRGB(196, 116, 124)
local HORN = Color3.fromRGB(226, 208, 176)
local HOOF = Color3.fromRGB(74, 64, 70)
local BRASS = Color3.fromRGB(248, 196, 88)
local STRAP = Color3.fromRGB(150, 62, 52)
local EYE = Color3.fromRGB(28, 24, 32)
local LID = Color3.fromRGB(74, 66, 80) -- a little lighter than her coat, or nobody sees how unimpressed she is
local METAL = Enum.Material.Metal

-- Where each joint turns, and what it hangs on.
local JOINTS: { { Name: string, On: string?, At: Vector3 } } = {
	{ Name = "Body", At = Vector3.new(0, 3, 0) },
	{ Name = "Neck", On = "Body", At = Vector3.new(0, 3.5, -2) },
	{ Name = "Head", On = "Neck", At = Vector3.new(0, 4.5, -3) },
	{ Name = "Jaw", On = "Head", At = Vector3.new(0, 4.05, -3.5) },
	{ Name = "Tail", On = "Body", At = Vector3.new(0, 3.9, 2.5) },
	{ Name = "FrontLeft", On = "Body", At = Vector3.new(-0.78, 2.2, -1.55) },
	{ Name = "FrontRight", On = "Body", At = Vector3.new(0.78, 2.2, -1.55) },
	{ Name = "BackLeft", On = "Body", At = Vector3.new(-0.78, 2.3, 1.7) },
	{ Name = "BackRight", On = "Body", At = Vector3.new(0.78, 2.3, 1.7) },
}
local LEGS = { "FrontLeft", "FrontRight", "BackLeft", "BackRight" }

-- Spots: joint, middle, size, and how much they are turned. They stand out of the white by a hair.
type Spot = { Vector3 | number }
local COATS: { { Spot } } = {
	{
		{ Vector3.new(-1.0, 3.55, -0.9), Vector3.new(0.86, 1.3, 1.5), 8 },
		{ Vector3.new(-0.85, 3.95, -0.4), Vector3.new(0.7, 0.62, 1.2), -14 },
		{ Vector3.new(1.0, 3.1, 0.5), Vector3.new(0.86, 1.5, 1.4), -10 },
		{ Vector3.new(0.8, 3.75, 1.3), Vector3.new(0.92, 0.96, 1.2), 16 },
		{ Vector3.new(-1.0, 2.9, 1.75), Vector3.new(0.86, 1.1, 1.0), 12 },
		{ Vector3.new(1.0, 3.7, -1.7), Vector3.new(0.86, 0.9, 0.7), 20 },
	},
	{
		{ Vector3.new(1.0, 3.5, -0.8), Vector3.new(0.86, 1.4, 1.7), -8 },
		{ Vector3.new(-1.0, 3.2, 0.9), Vector3.new(0.86, 1.6, 1.8), 10 },
		{ Vector3.new(0, 4.0, 1.4), Vector3.new(1.5, 0.52, 1.2), 0 },
		{ Vector3.new(-1.0, 3.4, -1.7), Vector3.new(0.86, 0.8, 0.7), -20 },
	},
	{
		{ Vector3.new(0, 3.9, -0.3), Vector3.new(1.7, 0.76, 1.6), 0 },
		{ Vector3.new(-1.0, 3.1, 0.2), Vector3.new(0.86, 1.2, 1.5), 14 },
		{ Vector3.new(1.0, 3.0, 1.5), Vector3.new(0.86, 1.3, 1.2), -12 },
		{ Vector3.new(1.0, 3.5, -1.2), Vector3.new(0.86, 1.0, 1.1), 8 },
	},
}

local at, turn = CFrame.new, Build.turn

local Body = {}

Body.Back = 4.3

local function angles(p: { number }?): CFrame
	if not p then
		return CFrame.identity
	end
	return CFrame.new(p[4] or 0, p[5] or 0, p[6] or 0)
		* CFrame.Angles(math.rad(p[1] or 0), math.rad(p[2] or 0), math.rad(p[3] or 0))
end

function Body.new(parent: Instance, maid: ClientTypes.Maid, options: Options?): Cow
	local o: Options = options or {}
	local simple = o.Simple == true
	local model = Instance.new("Model")
	model.Name = "Cow"
	local carriers: { [string]: BasePart } = {}
	local rest: { [string]: CFrame } = {}
	for _, joint in JOINTS do
		local place = CFrame.new(joint.At)
		local carrier = Build.part("Block", Vector3.one * 0.1, place, WHITE, {
			Name = "Cow" .. joint.Name,
			Transparency = 1,
			Anchored = true,
		})
		carrier.Parent = model
		carriers[joint.Name] = carrier
		rest[joint.Name] = place
	end
	local shown: { BasePart } = {}
	local function add(
		joint: string,
		shape: Build.Shape,
		size: Vector3,
		where: CFrame,
		color: Color3,
		material: Enum.Material?
	): BasePart
		local part = Build.part(shape, size, where, color, {
			Material = material,
			Reflectance = if material == METAL then 0.12 else 0,
		})
		part.Parent = model
		Build.weld(carriers[joint], part)
		table.insert(shown, part)
		return part
	end
	local v = Vector3.new

	-- The barrel: a cross of three blocks, so that its edges are broken, and rounder ends.
	add("Body", "Block", v(2.0, 2.36, 4.7), at(0, 3.02, 0.1), WHITE)
	add("Body", "Block", v(2.6, 1.7, 4.5), at(0, 3.0, 0.1), WHITE)
	if not simple then
		add("Body", "Block", v(2.3, 2.06, 5.0), at(0, 3.0, 0.1), WHITE)
		add("Body", "Block", v(1.7, 1.5, 0.5), at(0, 2.75, -2.5) * turn(-12, 0, 0), WHITE) -- the chest
		add("Body", "Block", v(1.2, 0.3, 0.9), at(0, 4.15, 2.0), WHITE) -- the hips
	end
	for i, spot in COATS[o.Coat or 1] do
		if simple and i > 3 then
			break
		end
		add("Body", "Block", spot[2] :: Vector3, at(spot[1] :: Vector3) * turn(spot[3] :: number, 0, 0), BLACK)
	end

	for i, name in LEGS do
		local joint = JOINTS[i + 5].At
		local dark = (i + (o.Coat or 1)) % 3 == 0
		add(name, "Block", v(0.78, 1.9, 0.86), at(joint.X, 1.35, joint.Z), if dark then BLACK else WHITE)
		add(name, "Block", v(0.86, 0.42, 0.96), at(joint.X, 0.21, joint.Z), HOOF)
		if not simple then
			add(name, "Block", v(0.96, 1.0, 1.16), at(joint.X, 2.15, joint.Z), if dark then BLACK else WHITE)
			add(name, "Block", v(0.84, 0.16, 0.92), at(joint.X, 0.5, joint.Z), WHITE)
		end
	end

	add("Neck", "Block", v(1.2, 1.5, 1.9), at(0, 3.85, -2.4) * turn(38, 0, 0), WHITE)
	if not simple then
		add("Neck", "Block", v(1.26, 0.9, 1.0), at(0, 4.35, -2.35) * turn(38, 0, 0), BLACK)
	end

	-- The head: a long face with a white blaze between two dark sides, and a muzzle as wide as it.
	add("Head", "Block", v(1.36, 1.3, 1.3), at(0, 4.7, -3.35), BLACK)
	add("Head", "Block", v(0.44, 1.34, 1.34), at(0, 4.71, -3.36), WHITE)
	add("Head", "Block", v(1.0, 0.8, 0.8), at(0, 4.42, -4.05), WHITE)
	add("Head", "Block", v(1.34, 0.74, 0.6), at(0, 4.36, -4.5), PINK)
	for side = -1, 1, 2 do
		add("Head", "Block", v(0.18, 0.16, 0.1), at(0.34 * side, 4.48, -4.8), NOSTRIL)
		add("Head", "Block", v(0.2, 0.66, 0.2), at(0.52 * side, 5.55, -3.1) * turn(-6, 0, -26 * side), HORN)
		-- Ears that hang a little: nothing here is worth pricking them up for.
		add("Head", "Block", v(0.86, 0.4, 0.2), at(1.05 * side, 5.0, -3.0) * turn(0, 14 * side, -18 * side), BLACK)
		add("Head", "Block", v(0.34, 0.42, 0.42), at(0.56 * side, 5.0, -3.9), WHITE)
		add("Head", "Block", v(0.24, 0.28, 0.3), at(0.64 * side, 4.94, -3.99), EYE)
		if not simple then
			add("Head", "Block", v(0.6, 0.24, 0.12), at(1.08 * side, 4.98, -3.1) * turn(0, 14 * side, -18 * side), PINK)
			add("Head", "Block", v(0.16, 0.24, 0.16), at(0.6 * side, 5.86, -3.14) * turn(-14, 0, 4 * side), HORN)
			add("Head", "Block", v(0.09, 0.1, 0.05), at(0.6 * side, 5.0, -4.15), WHITE)
		end
	end
	local lids: { BasePart } = {}
	local lidRest: { CFrame } = {}
	for side = -1, 1, 2 do
		local lid = add("Head", "Block", v(0.42, 0.26, 0.48), at(0.58 * side, 5.12, -3.93), LID)
		table.insert(lids, lid)
		table.insert(lidRest, rest.Head:ToObjectSpace(CFrame.new(0.58 * side, 5.12, -3.93)))
	end
	if not simple then
		add("Head", "Block", v(0.5, 0.34, 0.4), at(0, 5.42, -3.5) * turn(20, 0, 0), WHITE) -- a tuft between the horns
		add("Head", "Block", v(0.4, 0.2, 0.3), at(0.1, 5.3, -3.86) * turn(34, 0, -8), WHITE)
		-- A yellow tag in one ear, a rook on it.
		add("Head", "Block", v(0.26, 0.3, 0.05), at(1.24, 4.78, -3.16) * turn(0, 14, -18), Color3.fromRGB(250, 204, 82))
	end
	add("Jaw", "Block", v(1.14, 0.3, 0.92), at(0, 3.92, -4.24), PINK)
	if not simple then
		add("Jaw", "Block", v(0.8, 0.12, 0.6), at(0, 4.1, -4.2), Color3.fromRGB(150, 62, 74))
	end

	add("Tail", "Block", v(0.18, 1.7, 0.18), at(0, 3.1, 2.72), WHITE)
	add("Tail", "Block", v(0.34, 0.56, 0.34), at(0, 2.05, 2.72), BLACK)

	if o.Bell ~= false then
		add("Neck", "Block", v(1.32, 0.22, 1.36), at(0, 3.62, -2.62) * turn(52, 0, 0), STRAP)
		add("Neck", "Block", v(0.62, 0.62, 0.56), at(0, 3.0, -3.02) * turn(8, 0, 0), BRASS, METAL)
		add("Neck", "Block", v(0.78, 0.18, 0.7), at(0, 2.68, -3.06) * turn(8, 0, 0), BRASS, METAL)
	end

	local cloth = o.Cloth
	if cloth then
		-- A saddle cloth of chessboard squares: over her back and down both sides.
		local dark, light = cloth, WHITE
		add("Body", "Block", v(2.16, 0.16, 1.9), at(0, 4.26, 0.1), dark)
		for side = -1, 1, 2 do
			add("Body", "Block", v(0.14, 1.2, 1.9), at(1.36 * side, 3.5, 0.1) * turn(0, 0, 3 * side), dark)
			add("Body", "Block", v(0.18, 0.12, 1.96), at(1.4 * side, 2.88, 0.1), BRASS, METAL)
			for row = 0, 1 do
				for column = 0, 2 do
					if (row + column) % 2 == 0 then
						add(
							"Body",
							"Block",
							v(0.05, 0.54, 0.56),
							at((1.43 + 0.02 * row) * side, 3.78 - row * 0.58, -0.48 + column * 0.6)
								* turn(0, 0, 3 * side),
							light
						)
					end
				end
			end
		end
	end
	model.Parent = parent
	maid:Add(model)

	local places: { [string]: CFrame } = {}
	local on = true
	local cow = {} :: any
	cow.Model = model
	cow.Back = Body.Back
	function cow.Place(floor: CFrame, pose: Pose)
		for _, joint in JOINTS do
			local below = if joint.On then places[joint.On] else floor
			local offset = if joint.On then rest[joint.On]:ToObjectSpace(rest[joint.Name]) else rest[joint.Name]
			local place = below * offset * angles(pose[joint.Name])
			places[joint.Name] = place
			carriers[joint.Name].CFrame = place
		end
	end
	function cow.Mouth(): Vector3
		return (carriers.Jaw.CFrame * CFrame.new(0, 0, -1)).Position
	end
	function cow.Joint(name: string): BasePart
		return carriers[name]
	end
	function cow.Lids(share: number)
		for i, lid in lids do
			-- They come down from above the eye; half way is how she looks at most things.
			Build.move(lid, lidRest[i] * CFrame.new(0, 0.2 - 0.32 * share, 0))
		end
	end
	function cow.Show(wanted: boolean)
		if on ~= wanted then
			on = wanted
			for _, part in shown do
				part.LocalTransparencyModifier = if wanted then 0 else 1
			end
		end
	end
	cow.Lids(0.55)
	cow.Place(CFrame.identity, {})
	return cow
end

return Body
