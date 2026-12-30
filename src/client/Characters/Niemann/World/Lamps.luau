--!strict
--[[
	Lamps: the four round lamps. Dark, warm for the round that is on, green for one he has won, red for one he has lost; and the
	word on it changes as well, for everybody who can't tell red from green. "WLR-" is what the server says they show.
]]

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Glitter = require("../Glitter")
local Marquee = require("../Marquee")
local Sign = require("../Sign")

type Add = (size: Vector3, at: CFrame, color: Color3, options: Build.Options?) -> BasePart
export type Lamps = { Glass: { BasePart }, Words: { TextLabel }, Shows: string }

local ATTRIBUTE = "ShowLamps"
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local INK = Color3.fromRGB(30, 18, 50)
local LOOKS: { [string]: { Color: Color3, Word: string?, Ink: Color3, On: boolean } } = {
	["-"] = { Color = Color3.fromRGB(70, 48, 116), Ink = Color3.fromRGB(214, 194, 240), On = false },
	R = { Color = Color3.fromRGB(255, 214, 120), Ink = INK, On = true },
	W = { Color = Color3.fromRGB(96, 214, 140), Word = "WON", Ink = INK, On = true },
	L = { Color = Color3.fromRGB(226, 74, 78), Word = "LOST", Ink = INK, On = true },
}

local Lamps = {}

-- A row of them. add: makes a part, seen from the middle of the row, whose front is -z.
function Lamps.new(count: number, wide: number, apart: number, add: Add): Lamps
	local lamps: Lamps = { Glass = {}, Words = {}, Shows = "" }
	local flat = CFrame.Angles(0, math.pi / 2, 0)
	for i = 1, count do
		-- Seen from the front, +x is on the left.
		local x = ((count + 1) / 2 - i) * apart
		add(
			Vector3.new(wide * 0.12, wide * 1.18, wide * 1.18),
			CFrame.new(x, 0, wide * 0.06) * flat,
			Glitter.Gold,
			{ Shape = "Cylinder" } :: any
		)
		lamps.Glass[i] = add(
			Vector3.new(wide * 0.12, wide, wide),
			CFrame.new(x, 0, 0) * flat,
			Marquee.Dark,
			{ Shape = "Cylinder" } :: any
		)
		-- A cylinder's end can't carry words: they hang on a clear pane in front of it.
		local pane = add(
			Vector3.new(wide * 0.86, wide * 0.62, 0.05),
			CFrame.new(x, 0, -wide * 0.08),
			Marquee.Dark,
			{ Transparency = 1 }
		)
		lamps.Words[i] = Sign.write(pane, tostring(i), Glitter.Ivory, { Glow = 1.2 })
	end
	Lamps.show(lamps, string.rep("-", count))
	return lamps
end

-- on false: the one that is on just now blinks.
function Lamps.show(lamps: Lamps, shows: string, on: boolean?)
	local key = shows .. tostring(on)
	if lamps.Shows == key then
		return
	end
	lamps.Shows = key
	for i, glass in lamps.Glass do
		local letter = if i <= #shows then shows:sub(i, i) else "-"
		local look = LOOKS[if letter == "R" and on == false then "-" else letter] or LOOKS["-"]
		glass.Color = look.Color
		glass.Material = if look.On then NEON else SMOOTH
		lamps.Words[i].Text = look.Word or tostring(i)
		lamps.Words[i].TextColor3 = look.Ink
	end
end

-- What the server says about the show whose room is there.
function Lamps.read(room: Vector3): string?
	local found: string?, near = nil, math.huge
	for _, body in Bodies.all() do
		local shows = body.Model:GetAttribute(ATTRIBUTE)
		local far = (body.Root.Position - room).Magnitude
		if type(shows) == "string" and far < near then
			found, near = shows, far
		end
	end
	return found
end

return Lamps
