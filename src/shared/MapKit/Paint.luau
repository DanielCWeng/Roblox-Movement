--!strict
--[[
	Paint: the colours and materials the map may use. Owner: MAP. docs/v3/ART.md, sections 2 and 3.

	A paint is a palette name with a shade: "Maple" is the colour itself, "Maple+" and "Maple++" are 15 and 30 % towards
	Ivory, "Maple-" and "Maple--" 20 and 40 % towards Ink. Nothing on the map has any other colour, so a new palette
	repaints the whole place.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")

local M = Enum.Material

local Paint = {}

local function rgb(color: { number }): Color3
	return Color3.fromRGB(color[1], color[2], color[3])
end

local IVORY, INK = rgb(Config.Art.Colors.Ivory), rgb(Config.Art.Colors.Ink)

local SHADES: { [string]: { any } } = {
	[""] = { IVORY, 0 },
	["+"] = { IVORY, 0.15 },
	["++"] = { IVORY, 0.3 },
	["-"] = { INK, 0.2 },
	["--"] = { INK, 0.4 },
}

-- What a colour is made of when nobody says otherwise.
local MATERIALS: { [string]: Enum.Material } = {
	Walnut = M.Wood,
	Maple = M.Wood,
	Felt = M.Fabric,
	Brass = M.Metal,
	Plaster = M.SmoothPlastic,
}
local BRASS_SHINE = 0.12

local colors: { [string]: Color3 } = {}
for name, color in Config.Art.Colors :: { [string]: { number } } do
	colors[name] = rgb(color)
end
colors.Plaster = rgb(Config.Place.Paints.Plaster)
colors.Lamp = rgb(Config.Place.Paints.Lamp)
colors.ColdLamp = rgb(Config.Place.Paints.ColdLamp)

local mixed: { [string]: Color3 } = {}

local function split(paint: string): (string, string)
	local name, shade = string.match(paint, "^(%a+)([%+%-]*)$")
	assert(name and colors[name] and SHADES[shade :: string], `there is no paint called {paint}`)
	return name, shade :: string
end

-- One shade darker, two at most.
function Paint.darker(paint: string): string
	local name, shade = split(paint)
	local next = ({ ["++"] = "+", ["+"] = "", [""] = "-", ["-"] = "--", ["--"] = "--" })[shade]
	return name .. next
end

function Paint.color(paint: string): Color3
	local known = mixed[paint]
	if known then
		return known
	end
	local name, shade = split(paint)
	local mix = SHADES[shade]
	local color = colors[name]:Lerp(mix[1], mix[2])
	mixed[paint] = color
	return color
end

function Paint.material(paint: string): Enum.Material
	return MATERIALS[(split(paint))] or M.SmoothPlastic
end

function Paint.shine(paint: string, material: Enum.Material): number
	return if (split(paint)) == "Brass" and material == M.Metal then BRASS_SHINE else 0
end

-- Neighbouring boards differ a little: amount from -1 to 1 is a few percent darker or lighter.
function Paint.vary(color: Color3, amount: number): Color3
	return color:Lerp(if amount > 0 then IVORY else INK, math.abs(amount) * Config.Place.Paints.Vary)
end

return Paint
