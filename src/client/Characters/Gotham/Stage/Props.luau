--!strict
-- What several of his shots use: the ring light behind his head, bubbles that fly, the window of a webcam.

local Build = require("../../../Model/Build")
local Chat = require("../Chat")
local ClientTypes = require("../../../ClientTypes")
local Pool = require("../../../Fx/Pool")

type Maid = ClientTypes.Maid

local CREAM = Color3.fromRGB(255, 236, 210)
local INK = Color3.fromRGB(24, 16, 42)
local RED = Color3.fromRGB(215, 40, 45)

local Props = {}

Props.Cream, Props.Ink, Props.Red = CREAM, INK, RED

function Props.smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Props.out(t: number): number
	return 1 - (1 - math.clamp(t, 0, 1)) ^ 3
end

-- Comes in fast and goes a little too far.
function Props.over(t: number): number
	t = math.clamp(t, 0, 1) - 1
	return 1 + 2.7 * t * t * t + 1.7 * t * t
end

-- power 0 to 1. at: the middle of the ring, looking along its axis.
function Props.halo(folder: Instance, maid: Maid): (at: CFrame, radius: number, power: number) -> ()
	local model = Instance.new("Model")
	model.Name = "RingLight"
	model.Parent = folder
	maid:Add(model)
	local parts: { { Part: BasePart, Ring: number, Turn: number } } = {}
	for ring = 0, 2 do
		for i = 1, 36 do
			local part = Build.part(
				"Block",
				Vector3.one,
				Pool.Away,
				if ring == 0 then CREAM else Color3.fromRGB(255, 214, 170),
				{
					Material = Enum.Material.Neon,
					Anchored = true,
					Shadow = false,
				}
			)
			part.Parent = model
			table.insert(parts, { Part = part, Ring = ring, Turn = i / 36 * math.pi * 2 })
		end
	end
	return function(at, radius, power)
		for _, one in parts do
			local out = radius + one.Ring * radius * 0.13
			local thick = radius * (if one.Ring == 0 then 0.13 else 0.14)
			one.Part.Size = Vector3.new(math.pi * 2 * out / 36 * 1.05, thick, 0.12)
			one.Part.CFrame = if power <= 0.01
				then Pool.Away
				else at * CFrame.Angles(0, 0, one.Turn) * CFrame.new(0, out, 0.05 * one.Ring)
			one.Part.Transparency = if one.Ring == 0 then 1 - power else 1 - power * (0.55 - 0.22 * one.Ring)
		end
	end
end

export type Flier = { Place: (at: Vector3, size: number, fade: number) -> () }

-- `words` bubbles you can read and `dots` you can't, that are given back when the shot ends.
function Props.swarm(words: number, dots: number, maid: Maid): { Flier }
	local fliers: { Flier } = {}
	for _ = 1, words do
		local bubble = Chat.take()
		maid:Add(function()
			Chat.give(bubble)
		end)
		table.insert(fliers, { Place = bubble.Place })
	end
	for i = 1, dots do
		local dot = Chat.dot(1)
		maid:Add(function()
			Pool.give(dot)
		end)
		table.insert(fliers, {
			Place = function(at, size, fade)
				dot.Size = Vector3.new(1.1, 0.7, 0.08) * math.max(0.02, size)
				dot.CFrame = CFrame.new(at) * CFrame.Angles(0, i, 0)
				dot.Transparency = fade
			end,
		})
	end
	return fliers
end

-- A window round the picture itself: hangs in front of the lens, `open` 0 to 1.
function Props.webcam(folder: Instance, maid: Maid): (lens: CFrame, fov: number, open: number) -> ()
	local model = Instance.new("Model")
	model.Name = "Webcam"
	model.Parent = folder
	maid:Add(model)
	local function add(color: Color3, neon: boolean?): BasePart
		local part = Build.part("Block", Vector3.one, Pool.Away, color, {
			Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = model
		return part
	end
	local sides = { add(INK), add(INK), add(INK), add(INK) }
	local edges = { add(Chat.Violet, true), add(Chat.Violet, true), add(Chat.Violet, true), add(Chat.Violet, true) }
	local lamp = add(RED, true)
	return function(lens, fov, open)
		-- Half the height of the picture one stud away; wide enough for any screen.
		local tall = math.tan(math.rad(fov / 2))
		local w, h = tall * 1.42 * open, tall * 0.8 * open
		local far, big = -1, tall * 3
		local function place(part: BasePart, x: number, y: number, sx: number, sy: number, z: number)
			part.Size = Vector3.new(sx, sy, 0.01)
			part.CFrame = lens * CFrame.new(x, y, far + z)
		end
		place(sides[1], -(w + big), 0, big * 2, big * 4, 0)
		place(sides[2], w + big, 0, big * 2, big * 4, 0)
		place(sides[3], 0, h + big, big * 4, big * 2, 0)
		place(sides[4], 0, -(h + big), big * 4, big * 2, 0)
		local line = tall * 0.022
		place(edges[1], -w, 0, line, h * 2 + line, 0.01)
		place(edges[2], w, 0, line, h * 2 + line, 0.01)
		place(edges[3], 0, h + line * 1.6, w * 2 + line, line * 4.2, 0.01)
		place(edges[4], 0, -h, w * 2 + line, line, 0.01)
		place(lamp, -w + line * 3, h + line * 1.6, line * 2, line * 2, 0.02)
	end
end

return Props
