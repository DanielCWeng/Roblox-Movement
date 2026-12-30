--!strict
--[[
	Theme: the game's colours and fonts by name, with the second set for players who mix up red and green. Everything drawn
	by Kit/Make may name a colour instead of giving one; ScreensSystem draws everything again when the setting changes.
]]

local Build = require("../../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Settings = require("../../Modes/Settings")

local Art = Config.Art

-- Mixtures that ART.md describes in words. Never grey: towards Ivory or towards Ebony.
local EXTRA: { [string]: { number } } = {
	Paper = { 233, 221, 198 }, -- a second sheet on top of a scoresheet
	Rule = { 206, 189, 160 }, -- its ruled lines
	WalnutDark = { 84, 52, 37 }, -- the dark squares of a dark board
	MapleEdge = { 226, 188, 138 },
	MapleDark = { 166, 121, 74 },
	BrassEdge = { 244, 206, 124 },
	BrassDark = { 176, 126, 40 },
	Quiet = { 104, 82, 66 }, -- small print on paper
	Lost = { 247, 236, 190 }, -- health that has just gone
	Shade = { 18, 16, 21 }, -- the empty part of a bar
	Display = { 196, 214, 190 }, -- the glass of a digital clock
}

local Theme = {}

export type Tint = string | Color3

function Theme.color(tint: Tint): Color3
	if typeof(tint) == "Color3" then
		return tint
	end
	local name = tint :: string
	local safe = if Settings.get("ColorBlind") then (Art.ColorsForColorBlind :: any)[name] else nil
	local found = safe or (Art.Colors :: any)[name] or EXTRA[name]
	assert(found, `no colour called {name}`)
	return Build.rgb(found)
end

local fonts: { [string]: Font } = {}
for name, font in Art.Fonts :: any do
	fonts[name] = Font.new(font.Family, (Enum.FontWeight :: any)[font.Weight])
end

function Theme.font(name: string): Font
	return fonts[name]
end

-- Ebony or Ivory, whichever can be read on this colour.
function Theme.inkOn(tint: Tint): string
	local color = Theme.color(tint)
	return if color.R * 0.3 + color.G * 0.59 + color.B * 0.11 > 0.5 then "Ebony" else "Ivory"
end

-- A character's Main, Accent and Ink. Main and Accent are bright enough to stand on Ink.
function Theme.character(character: any): { Main: Color3, Accent: Color3, Ink: Color3 }
	local colors = character.Colors
	return { Main = Build.rgb(colors.Main), Accent = Build.rgb(colors.Accent), Ink = Build.rgb(colors.Ink) }
end

return Theme
