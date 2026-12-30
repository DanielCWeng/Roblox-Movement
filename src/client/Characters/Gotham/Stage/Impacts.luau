--!strict
--[[
	His impact frames: brass and violet paper, marker spikes like his signature, the double exclamation mark and the arrow of
	an analysis board. `hit` is what a blow of his looks like; `slam` what falls from above.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Marks = require("../../../Scenes/Marks")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing

local BRASS, VIOLET = Color3.fromRGB(235, 176, 58), Color3.fromRGB(98, 62, 190)
local INK, CREAM = Color3.fromRGB(26, 17, 48), Color3.fromRGB(250, 240, 220)

local Impacts = {}

-- "!!" as thick marker strokes, leaning like handwriting.
local function brilliant(x: number, y: number, size: number, color: Color3, under: Color3): Drawing
	return function(canvas)
		for side = -1, 1, 2 do
			local cx = x + side * 0.17 * size
			for pass, tint in { under, color } do
				local fat, layer = (if pass == 1 then 0.05 else 0) * size, Canvas.FRONT + 1 + pass
				canvas:Spike(
					layer,
					cx + 0.1 * size,
					y + 0.42 * size,
					258,
					0.78 * size + fat,
					0.3 * size + fat * 2,
					tint
				)
				canvas:Block(
					layer,
					cx + 0.12 * size,
					y + 0.44 * size,
					0.27 * size + fat * 2,
					0.1 * size + fat * 2,
					-12,
					tint
				)
				canvas:Block(
					layer,
					cx - 0.08 * size,
					y - 0.46 * size,
					0.17 * size + fat * 2,
					0.17 * size + fat * 2,
					-12,
					tint
				)
			end
		end
	end
end

function Impacts.hit(by: number, part: string): { Picture }
	local point = { Of = by, Part = part }
	return {
		{
			Paper = CREAM,
			Ink = INK,
			Edge = CREAM,
			EdgeWidth = 0.16,
			Point = point,
			Draw = Marks.all({ Marks.lines(INK, { Inner = 0.62 }), Marks.burst({ INK, BRASS, CREAM }, 0.62) }),
		},
		{
			Paper = INK,
			Ink = BRASS,
			Edge = INK,
			Eyes = CREAM,
			Point = point,
			Zoom = 1.25,
			Roll = -7,
			Draw = Marks.all({ Marks.squares(VIOLET, { Size = 0.2 }), Marks.cracks(CREAM, { Count = 9 }) }),
		},
		{
			Paper = VIOLET,
			Ink = INK,
			Edge = CREAM,
			EdgeWidth = 0.08,
			Point = point,
			Seconds = 0.1,
			Draw = Marks.all({
				Marks.lines(INK, { Inner = 0.9, Wide = 0.14, Count = 28 }),
				Marks.burst({ BRASS, CREAM }, 0.4),
				brilliant(1.05, 0.38, 0.8, CREAM, INK),
			}),
		},
	}
end

return Impacts
