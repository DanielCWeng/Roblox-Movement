--!strict
--[[
	Canvas: a sheet of paper right in front of the lens, to draw flat pictures on. Owner: SCENES.
	x goes right and y up from the middle of the picture; 1 is half its height, so the edges are at y = -1 and 1 and, on a
	wide screen, at about x = -1.8 and 1.8. Drawn anew every frame: whatever isn't drawn again is gone.
	Layers: 0 is the paper, higher ones lie on top. Figures (Scenes/Figures) are between BEHIND and FRONT.
]]

local ClientTypes = require("../ClientTypes")
local Pool = require("../Fx/Pool")

export type Canvas = ClientTypes.Canvas

local PAPER, STEP = 2.2, 0.03 -- studs from the lens; between two layers
local THIN = 0.002
local NEON = Enum.Material.Neon -- the only one that no light changes
local TWO_WEDGES = { CFrame.identity, CFrame.Angles(0, 0, math.pi) }

local Canvas = {
	BEHIND = 9, -- the last layer behind the figures
	FRONT = 44, -- the first one in front of them
}

-- How far from the lens a layer is.
function Canvas.depth(layer: number): number
	return PAPER - layer * STEP
end

function Canvas.new(maid: ClientTypes.Maid): (Canvas, (lens: CFrame, fov: number) -> (), () -> ())
	local parts: { [string]: { BasePart } } = { Block = {}, Wedge = {}, Cylinder = {} }
	local used: { [string]: number } = { Block = 0, Wedge = 0, Cylinder = 0 }
	local eye, tall = CFrame.identity, 1

	local function put(kind: Pool.Kind, size: Vector3, at: CFrame, color: Color3, clear: number?)
		used[kind] += 1
		local part = parts[kind][used[kind]]
		if not part then
			part = Pool.take(kind, size, at, { Color = color, Material = NEON })
			parts[kind][used[kind]] = part
		end
		part.Size, part.CFrame, part.Color, part.Transparency = size, at, color, clear or 0
	end

	-- A place on the sheet, with z towards the lens, and what 1 measures there.
	local function on(layer: number, x: number, y: number, turn: number): (CFrame, number)
		local depth = Canvas.depth(layer)
		local unit = depth * tall
		return eye * CFrame.new(x * unit, y * unit, -depth) * CFrame.Angles(0, 0, math.rad(turn)), unit
	end

	local canvas: Canvas = {
		Fill = function(_, color, clear)
			local at, unit = on(0, 0, 0, 0)
			put("Block", Vector3.new(unit * 7, unit * 3, THIN), at, color, clear)
		end,
		Block = function(_, layer, x, y, wide, high, turn, color, clear)
			local at, unit = on(layer, x, y, turn)
			put("Block", Vector3.new(wide * unit, high * unit, THIN), at, color, clear)
		end,
		Disc = function(_, layer, x, y, radius, color)
			local at, unit = on(layer, x, y, 0)
			put(
				"Cylinder",
				Vector3.new(THIN, radius * 2 * unit, radius * 2 * unit),
				at * CFrame.Angles(0, math.pi / 2, 0),
				color
			)
		end,
		-- A pointed stroke: its base, `wide`, lies in the middle of x, y; its point is `long` away in the direction `turn`.
		Spike = function(_, layer, x, y, turn, long, wide, color)
			local at, unit = on(layer, x, y, turn)
			local size = Vector3.new(THIN, wide / 2 * unit, long * unit)
			-- x of the sheet is the way of the point: -z of the wedge.
			local middle = at * CFrame.new(long / 2 * unit, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0)
			for i, half in TWO_WEDGES do
				local side = if i == 1 then 1 else -1
				put("Wedge", size, middle * CFrame.new(0, side * wide / 4 * unit, 0) * half, color)
			end
		end,
	}

	local function begin(lens: CFrame, fov: number)
		eye, tall = lens, math.tan(math.rad(fov / 2))
		for kind in used do
			used[kind] = 0
		end
	end
	local function finish()
		for kind, list in parts do
			for i = used[kind] + 1, #list do
				list[i].CFrame = Pool.Away
			end
		end
	end
	maid:Add(function()
		for _, list in parts do
			for _, part in list do
				Pool.give(part)
			end
		end
	end)
	return canvas, begin, finish
end

return Canvas
