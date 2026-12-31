--[[
	The colours of the map (Config.Place.Paints): calm and of a middle brightness, so that fighters are the strongest thing in
	the picture. docs/v3/ART.md, section 2. How it comes out with light and shadow: `viewer contrast`.
]]

local Art = require("../../src/shared/Config/Art")
local Place = require("../../src/shared/Config/Place")

local PAINTS = Place.Paints
local GROUNDS = { "Street", "Lawn", "Light", "Dark", "Plaster" }
local LAMPS = { Lamp = true, ColdLamp = true }
local MOST_COLOUR = 32 -- of any large face
local MOST_ON_THE_GROUND = 14

local function linear(value: number): number
	local share = value / 255
	return if share <= 0.04045 then share / 12.92 else ((share + 0.055) / 1.055) ^ 2.4
end

local function curve(value: number): number
	return if value > 0.008856 then value ^ (1 / 3) else 7.787 * value + 16 / 116
end

-- CIE Lab: brightness 0 to 100, and how far from grey.
local function look(color: { number }): (number, number)
	local r, g, b = linear(color[1]), linear(color[2]), linear(color[3])
	local x = curve((r * 0.4124 + g * 0.3576 + b * 0.1805) / 0.9505)
	local y = curve(r * 0.2126 + g * 0.7152 + b * 0.0722)
	local z = curve((r * 0.0193 + g * 0.1192 + b * 0.9505) / 1.089)
	return 116 * y - 16, math.sqrt((500 * (x - y)) ^ 2 + (200 * (y - z)) ^ 2)
end

return function(T)
	T.describe("The colours of the map", function()
		T.it("have every name of the palette", function()
			for name in Art.Colors do
				T.truthy(PAINTS[name], name)
			end
		end)
		T.it("are muted, and never stronger than the palette fighters and effects use", function()
			for name, color in PAINTS do
				local _, strength = look(color)
				T.truthy(LAMPS[name] or strength <= MOST_COLOUR, `{name}: {strength}`)
				if Art.Colors[name] then
					local _, full = look(Art.Colors[name])
					T.truthy(strength <= math.max(full, 6), `{name} is stronger than in the palette`)
				end
			end
		end)
		T.it("keep the ground calm: neither dark nor glaring, hardly any colour", function()
			for _, name in GROUNDS do
				local light, strength = look(PAINTS[name])
				T.truthy(light >= 55 and light <= 88, `{name}: brightness {light}`)
				T.truthy(strength <= MOST_ON_THE_GROUND, `{name}: {strength}`)
			end
			local street, lawn = look(PAINTS.Street), look(PAINTS.Lawn)
			T.truthy(math.abs(street - lawn) <= 12, "streets and blocks are far apart")
		end)
		T.it("leave the Board a chessboard", function()
			local light, dark = look(PAINTS.Light), look(PAINTS.Dark)
			T.truthy(light - dark >= 22 and light - dark <= 40, `{light - dark}`)
		end)
	end)
end
