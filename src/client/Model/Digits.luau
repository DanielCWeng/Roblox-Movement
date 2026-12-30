--!strict
--[[
	Digits: numbers of glowing bars, as on a tournament clock. Owner: CORE_KIT. For scenes and scenery; numbers over heads
	and on the screen are text.
]]

local Build = require("./Build")
local Pool = require("../Fx/Pool")

export type Digits = {
	Model: Model,
	Width: number,
	-- at: the middle of the number; it is read from the side its CFrame looks to. nil puts it away.
	Show: (Digits, value: number | string, at: CFrame?) -> (),
	Tint: (Digits, color: Color3) -> (),
}

--       a
--     f   b
--       g
--     e   c
--       d
local LIT: { [string]: string } = {
	["0"] = "abcdef",
	["1"] = "bc",
	["2"] = "abged",
	["3"] = "abgcd",
	["4"] = "fgbc",
	["5"] = "afgcd",
	["6"] = "afgedc",
	["7"] = "abc",
	["8"] = "abcdefg",
	["9"] = "abcdfg",
	["-"] = "g",
	[" "] = "",
}
-- Middle and direction of each bar in a digit of height 1; width 0.5.
local BARS: { [string]: { any } } = {
	a = { 0, 0.44, true },
	g = { 0, 0, true },
	d = { 0, -0.44, true },
	f = { -0.22, 0.22, false },
	b = { 0.22, 0.22, false },
	e = { -0.22, -0.22, false },
	c = { 0.22, -0.22, false },
}
local STEP, THICK = 0.68, 0.11

-- dark: the colour of bars that are not lit, nil hides them. plate: the board behind the number, nil for none.
local Digits = {}

function Digits.new(
	places: number,
	height: number,
	color: Color3,
	parent: Instance,
	dark: Color3?,
	plate: Color3?
): Digits
	local model = Instance.new("Model")
	model.Name = "Digits"
	model.Parent = parent
	local bars: { { Part: BasePart, Offset: CFrame, Place: number, Name: string } } = {}
	local width = places * STEP * height
	for place = 1, places do
		local x = (place - (places + 1) / 2) * STEP * height
		for name, bar in BARS do
			local long, thick = 0.36 * height, THICK * height
			local size = if bar[3] then Vector3.new(long, thick, thick) else Vector3.new(thick, long, thick)
			local part = Build.part("Block", size, Pool.Away, color, {
				Material = Enum.Material.Neon,
				Anchored = true,
				Shadow = false,
			})
			part.Parent = model
			-- Read from the side the CFrame looks to: its left is the reader's right.
			local offset = CFrame.new(-(x + bar[1] * height), bar[2] * height, 0)
			table.insert(bars, { Part = part, Offset = offset, Place = place, Name = name })
		end
	end
	local board: BasePart? = nil
	if plate then
		local size = Vector3.new(width + height * 0.3, height * 1.45, THICK * height * 0.8)
		board = Build.part("Block", size, Pool.Away, plate, { Anchored = true, Shadow = false });
		(board :: BasePart).Parent = model
	end
	local on = color
	local digits: any = { Model = model, Width = width }
	function digits.Show(_, value: number | string, at: CFrame?)
		local text = if type(value) == "number" then tostring(math.floor(value + 0.5)) else value
		text = string.rep(" ", places - #text) .. text
		if board then
			board.CFrame = if at then at * CFrame.new(0, 0, THICK * height) else Pool.Away
		end
		for _, bar in bars do
			if not at then
				bar.Part.CFrame = Pool.Away
				continue
			end
			local isLit = string.find(LIT[string.sub(text, bar.Place, bar.Place)] or "", bar.Name, 1, true) ~= nil
			bar.Part.CFrame = if isLit or dark then at * bar.Offset else Pool.Away
			bar.Part.Color = if isLit then on else (dark or on)
		end
	end
	function digits.Tint(_, tint: Color3)
		on = tint
	end
	return digits
end

return Digits
