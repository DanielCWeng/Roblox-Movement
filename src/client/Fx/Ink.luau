--!strict
--[[
	Ink: flat shapes that hang in the air for a moment: stars, spikes, frames, plates, arrows.
	Thin wedges and blocks from the Pool. A spike is two wedges back to back, so it has a real point.
]]

local Pool = require("./Pool")

local Ink = {}

local THIN = 0.06

export type Shape = { Parts: { BasePart }, Place: (CFrame, number, number) -> (), Fade: (number) -> () }

local HALF_A = CFrame.Angles(0, 0, 0)
local HALF_B = CFrame.Angles(0, 0, math.pi)

--[[
	A flat triangle. Place(frame, length, width): its base lies on the frame, its point goes along the frame's -z, it is
	seen from the frame's x.
]]
function Ink.spike(look: Pool.Look): Shape
	local a = Pool.take("Wedge", Vector3.new(THIN, 0.1, 0.1), CFrame.identity, look)
	local b = Pool.take("Wedge", Vector3.new(THIN, 0.1, 0.1), CFrame.identity, look)
	Pool.join({ a, b })
	return {
		Parts = { a, b },
		Place = function(frame, length, width)
			local size = Vector3.new(THIN, math.max(width / 2, 0.02), math.max(length, 0.05))
			a.Size, b.Size = size, size
			local middle = frame * CFrame.new(0, 0, -length / 2)
			a.CFrame = middle * CFrame.new(0, width / 4, 0) * HALF_A
			b.CFrame = middle * CFrame.new(0, -width / 4, 0) * HALF_B
		end,
		Fade = function(transparency)
			a.Transparency, b.Transparency = transparency, transparency
		end,
	}
end

-- A frame whose -z is `direction` and whose x looks at the eye: for flat things that should be seen from everywhere.
function Ink.facing(at: Vector3, direction: Vector3, eye: Vector3): CFrame
	local z = -direction.Unit
	local toEye = eye - at
	local x = toEye - z * toEye:Dot(z)
	x = if x.Magnitude > 0.01 then x.Unit else z:Cross(Vector3.yAxis).Unit
	return CFrame.fromMatrix(at, x, z:Cross(x), z)
end

-- Four spikes from one point, seen from the eye. Place(frame looking at the eye with x, radius, thickness).
function Ink.star(look: Pool.Look): Shape
	local spikes = {}
	local parts = {}
	for i = 1, 4 do
		spikes[i] = Ink.spike(look)
		table.move(spikes[i].Parts, 1, 2, #parts + 1, parts)
	end
	Pool.join(parts)
	return {
		Parts = parts,
		Place = function(frame, radius, thick)
			for i, spike in spikes do
				local long = if i % 2 == 0 then radius else radius * 0.62
				spike.Place(frame * CFrame.Angles(math.rad(90 * i), 0, 0), long, thick)
			end
		end,
		Fade = function(transparency)
			for _, spike in spikes do
				spike.Fade(transparency)
			end
		end,
	}
end

-- A square frame of four bars in the plane across the frame's z. Place(frame, side, bar width).
function Ink.frame(look: Pool.Look): Shape
	local bars = {}
	for i = 1, 4 do
		bars[i] = Pool.take("Block", Vector3.one * 0.1, CFrame.identity, look)
	end
	Pool.join(bars)
	return {
		Parts = bars,
		Place = function(frame, side, wide)
			for i, bar in bars do
				bar.Size = Vector3.new(side + wide, wide, THIN)
				bar.CFrame = frame * CFrame.Angles(0, 0, math.rad(90 * i)) * CFrame.new(0, side / 2, 0)
			end
		end,
		Fade = function(transparency)
			for _, bar in bars do
				bar.Transparency = transparency
			end
		end,
	}
end

-- A shape and its dark edge: what thins one out thins both.
function Ink.join(shape: Shape, edge: Shape?)
	if edge then
		local parts = table.clone(shape.Parts)
		table.move(edge.Parts, 1, #edge.Parts, #parts + 1, parts)
		Pool.join(parts)
	end
end

function Ink.release(shape: Shape)
	for _, part in shape.Parts do
		Pool.give(part)
	end
end

return Ink
