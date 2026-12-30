--!strict
--[[
	Blows: impact frames made of nothing but somebody's three colours: for shared scenes, and for a character who has no
	set of their own yet. Owner: SCENES. A set of your own (Characters/Gotham/Stage/Impacts) is always better.
]]

local ClientTypes = require("../ClientTypes")
local Marks = require("./Marks")

type Picture = ClientTypes.Picture
type Body = ClientTypes.Body

local IVORY, EBONY = Color3.fromRGB(246, 238, 220), Color3.fromRGB(22, 19, 27)

local Blows = {}

function Blows.colors(body: Body?): (Color3, Color3, Color3)
	if not body then
		return IVORY, IVORY, EBONY
	end
	local c = body.Character.Colors
	return Color3.fromRGB(table.unpack(c.Main)),
		Color3.fromRGB(table.unpack(c.Accent)),
		Color3.fromRGB(table.unpack(c.Ink)):Lerp(EBONY, 0.4)
end

-- One blow: ink on paper, its negative in the colour of whoever strikes, then the colour alone.
function Blows.hit(body: Body?, point: ClientTypes.Spot): { Picture }
	local main, accent, ink = Blows.colors(body)
	return {
		{
			Paper = IVORY,
			Ink = ink,
			Edge = IVORY,
			Point = point,
			Draw = Marks.all({ Marks.lines(ink), Marks.burst({ ink, main, IVORY }, 0.8) }),
		},
		{
			Paper = ink,
			Ink = main,
			Edge = ink,
			Eyes = IVORY,
			Point = point,
			Zoom = 1.25,
			Roll = 6,
			Draw = Marks.all({ Marks.squares(accent, { Size = 0.2 }), Marks.cracks(IVORY) }),
		},
		{
			Paper = accent,
			Ink = ink,
			Edge = IVORY,
			Point = point,
			Draw = Marks.lines(ink, { Inner = 0.9, Wide = 0.15, Count = 26 }),
		},
	}
end

-- Two against each other: the picture is cut in two halves, one in the colour of each.
function Blows.collide(a: Body?, b: Body?, point: ClientTypes.Spot): { Picture }
	local mainA, _, inkA = Blows.colors(a)
	local mainB, _, inkB = Blows.colors(b)
	local list = Blows.hit(a, point)
	list[2] = {
		Paper = mainA,
		Ink = EBONY,
		Edge = IVORY,
		Point = point,
		Seconds = 0.1,
		Draw = Marks.all({
			function(canvas, x, y)
				canvas:Block(1, x + 2.6, y, 5.2, 6, -14, mainB)
				canvas:Block(7, x, y, 0.07, 6, -14, IVORY)
			end,
			Marks.lines(EBONY, { Inner = 0.8 }),
			Marks.burst({ EBONY, IVORY }, 0.45),
		}),
	}
	list[3].Paper, list[3].Ink = inkA:Lerp(inkB, 0.5), IVORY
	list[3].Edge = mainB
	list[3].Draw = Marks.all({
		Marks.cracks(IVORY, { Count = 11, Wide = 0.1 }),
		Marks.squares(mainA, { Size = 0.24, Out = true }),
	})
	return list
end

-- Two worlds meet over everybody's heads: nobody is in these pictures, only the line between two colours.
function Blows.seam(a: Body?, b: Body?): { Picture }
	local mainA, _, inkA = Blows.colors(a)
	local mainB, _, inkB = Blows.colors(b)
	local function halves(left: Color3, right: Color3, line: Color3, wide: number): ClientTypes.Drawing
		return function(canvas)
			canvas:Block(1, 2.6, 0, 5.2, 6, 14, right)
			canvas:Block(1, -2.6, 0, 5.2, 6, 14, left)
			canvas:Block(12, 0, 0, wide, 6, 14, line)
		end
	end
	return {
		{
			Paper = EBONY,
			Ink = EBONY,
			Cast = {},
			Draw = Marks.all({
				halves(inkA, inkB, IVORY, 0.05),
				Marks.squares(mainA, { Size = 0.3, Out = true, Layer = 6 }),
			}),
		},
		{
			Paper = mainA,
			Ink = EBONY,
			Cast = {},
			Draw = Marks.all({
				halves(mainA, mainB, IVORY, 0.16),
				Marks.cracks(IVORY, { Count = 12, Wide = 0.1, Layer = 14 }),
				Marks.lines(EBONY, { Inner = 0.7, Layer = 8 }),
			}),
			Seconds = 0.1,
		},
	}
end

return Blows
