--!strict
--[[
	Flock: its friends. Small birds out of a few parts each, moved all at once. Whoever has a flock says in every picture where
	each bird is, then Show. Three kinds: "Fine" is eight parts and looks at you, "Plain" is four and has no eyes, "Sits" is three
	and has no wings: for the hundreds that only watch. In a folder they are its own parts, otherwise the pool's.
]]

local Build = require("../../Model/Build")
local Pool = require("../../Fx/Pool")

export type Flock = {
	Count: number,
	-- at: the middle of its body, -z ahead. wings: radians up or down, nil = folded. nod: radians its head goes down.
	Put: (i: number, at: CFrame, wings: number?, nod: number?) -> (),
	Hide: (i: number) -> (),
	Show: () -> (),
	Give: () -> (),
}
export type Kind = "Fine" | "Plain" | "Sits"
type Spec = { Kind: Pool.Kind, Size: Vector3, Color: string, Place: CFrame, Head: boolean? }

local Flock = {}

Flock.Stands = 0.62 -- studs from the floor to the middle of a bird of size 1

local COATS = {
	{ Body = Color3.fromRGB(128, 142, 172), Head = Color3.fromRGB(86, 98, 130), Wing = Color3.fromRGB(176, 188, 212) },
	{ Body = Color3.fromRGB(92, 100, 124), Head = Color3.fromRGB(60, 66, 88), Wing = Color3.fromRGB(122, 132, 160) },
	{
		Body = Color3.fromRGB(222, 226, 236),
		Head = Color3.fromRGB(206, 212, 226),
		Wing = Color3.fromRGB(244, 246, 250),
	},
	{ Body = Color3.fromRGB(150, 122, 108), Head = Color3.fromRGB(118, 92, 82), Wing = Color3.fromRGB(196, 170, 152) },
	{ Body = Color3.fromRGB(140, 152, 180), Head = Color3.fromRGB(74, 86, 116), Wing = Color3.fromRGB(196, 206, 226) },
}
local SHARED = {
	Eye = Color3.fromRGB(255, 138, 48),
	Neck = Color3.fromRGB(70, 160, 128),
	Beak = Color3.fromRGB(60, 56, 64),
	Tail = Color3.fromRGB(52, 58, 76),
}
local HEAD = CFrame.new(0, 0.42, -0.52) -- the head turns round this place when it nods
local WING = Vector3.new(1.1, 0.07, 0.6)
local SHOULDER = Vector3.new(0.2, 0.2, 0) -- on each side
local function wingFolded(side: number): CFrame
	-- Along the body, on edge: its length to the back, and there a little down and in.
	return CFrame.fromMatrix(
		Vector3.new(side * 0.33, 0.1, 0.1),
		Vector3.zAxis,
		Vector3.xAxis * side,
		Vector3.yAxis * side
	) * CFrame.Angles(0, side * 0.2, -0.22)
end

local PLAIN: { Spec } = {
	{ Kind = "Ball", Size = Vector3.new(0.74, 0.7, 1.35), Color = "Body", Place = CFrame.Angles(0.24, 0, 0) },
	{
		Kind = "Ball",
		Size = Vector3.new(0.42, 0.5, 0.46),
		Color = "Head",
		Place = CFrame.new(0, 0.12, -0.02),
		Head = true,
	},
}
local FINE: { Spec } = {
	{ Kind = "Ball", Size = Vector3.new(0.5, 0.56, 0.52), Color = "Neck", Place = CFrame.new(0, 0.24, -0.46) },
	{ Kind = "Block", Size = Vector3.new(0.36, 0.07, 0.66), Color = "Tail", Place = CFrame.new(0, 0.02, 0.86) },
	{
		Kind = "Ball",
		Size = Vector3.new(0.47, 0.15, 0.15),
		Color = "Eye",
		Place = CFrame.new(0, 0.17, -0.1),
		Head = true,
	},
	{
		Kind = "Block",
		Size = Vector3.new(0.09, 0.09, 0.24),
		Color = "Beak",
		Place = CFrame.new(0, 0.1, -0.34),
		Head = true,
	},
}

local EYE = FINE[3]
local KINDS: { [Kind]: { Specs: { Spec }, Wings: number } } = {
	Plain = { Specs = PLAIN, Wings = 2 },
	Sits = { Specs = { PLAIN[1], PLAIN[2], EYE }, Wings = 0 },
	Fine = { Specs = { PLAIN[1], PLAIN[2], table.unpack(FINE) }, Wings = 2 },
}

-- size: 1 is a bird of a stud and a half.
function Flock.new(count: number, size: number, kind: Kind?, folder: Instance?): Flock
	local parts: { BasePart } = {}
	local frames: { CFrame } = {}
	local chosen: Kind = kind or "Fine"
	local specs, wingsEach = KINDS[chosen].Specs, KINDS[chosen].Wings
	local each = #specs + wingsEach
	local folded = { wingFolded(-1), wingFolded(1) }
	local function make(shape: Pool.Kind, partSize: Vector3, color: Color3)
		if folder then
			local part = Build.part(shape, partSize, Pool.Away, color, { Anchored = true, Shadow = false })
			part.Parent = folder
			table.insert(parts, part)
		else
			table.insert(parts, Pool.take(shape, partSize, Pool.Away, { Color = color }))
		end
	end
	for i = 1, count do
		local coat: any = COATS[(i * 7) % #COATS + 1]
		for _, spec in specs do
			make(spec.Kind, spec.Size * size, coat[spec.Color] or (SHARED :: any)[spec.Color])
		end
		for _ = 1, wingsEach do
			make("Block", WING * size, coat.Wing)
		end
	end
	for i = 1, #parts do
		frames[i] = Pool.Away
	end
	local function sized(place: CFrame): CFrame
		return CFrame.new(place.Position * size) * place.Rotation
	end
	local head = sized(HEAD)

	local flock = {} :: Flock
	flock.Count = count
	function flock.Put(i, at, wings, nod)
		local first = (i - 1) * each
		local headAt = at * head * CFrame.Angles(-(nod or 0), 0, 0)
		for k, spec in specs do
			frames[first + k] = (if spec.Head then headAt else at) * sized(spec.Place)
		end
		for k = 1, wingsEach do
			local side = k * 2 - 3
			frames[first + #specs + k] = if wings
				then at * CFrame.new(Vector3.new(SHOULDER.X * side, SHOULDER.Y, SHOULDER.Z) * size) * CFrame.Angles(
					0,
					0,
					wings * side
				) * CFrame.new(side * WING.X / 2 * size, 0, 0)
				else at * sized(folded[k])
		end
	end
	function flock.Hide(i)
		for k = (i - 1) * each + 1, i * each do
			frames[k] = Pool.Away
		end
	end
	function flock.Show()
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	function flock.Give()
		for _, part in parts do
			if folder then
				part:Destroy()
			else
				Pool.give(part)
			end
		end
		table.clear(parts)
		table.clear(frames)
	end
	return flock
end

-- How far up the wings are at this moment, for a bird that flaps. Every bird has its own beat.
function Flock.flap(seconds: number, i: number, beats: number?): number
	return 0.25 + math.sin(seconds * (beats or 26) + i * 1.9) * 0.95
end

-- A bird on the floor: mostly it stands and stares, now and then it pecks. Returns how far its head is down.
function Flock.nod(seconds: number, i: number): number
	local beat = (seconds * 0.55 + i * 0.37) % 1
	return if beat < 0.3 then math.abs(math.sin(beat / 0.3 * math.pi * 2)) * 1.3 else 0
end

return Flock
