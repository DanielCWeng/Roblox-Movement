--!strict
--[[
	Sums: what somebody has cut into the trees of the Deep Dark Forest. Two rows of glowing strokes, the question above and the answer
	below, and the answer is always wrong. Now and then one changes its mind, and is wrong in another way.
]]

local Build = require("../../../Model/Build")
local Look = require("../Look")

export type Sum = {
	Parts: { { Part: BasePart, At: CFrame } }, -- seen from the bark
	Answer: { { Part: BasePart, At: CFrame, Name: string } },
	Right: number, -- the one thing it never says
	Says: number,
	Stays: boolean, -- two and two are five, today and tomorrow
}

local QUESTIONS: { { any } } = {
	{ "2", "+", "2" },
	{ "3", "+", "3" },
	{ "7", "-", "4" },
	{ "2", "+", "5" },
	{ "9", "-", "8" },
	{ "4", "+", "4" },
	{ "6", "-", "1" },
	{ "8", "-", "6" },
	{ "1", "+", "1" },
}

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
	["+"] = "g|",
	["-"] = "g",
	["="] = "=_",
}
-- Middle and direction of each stroke in a sign of height 1. Cut with a knife: none of them is quite straight.
local STROKES: { [string]: { number } } = { -- x, y, degrees, length
	a = { 0, 0.45, 4, 0.42 },
	g = { 0, 0, -3, 0.42 },
	d = { 0, -0.45, 3, 0.42 },
	f = { -0.22, 0.23, 87, 0.44 },
	b = { 0.22, 0.23, 93, 0.44 },
	e = { -0.22, -0.23, 92, 0.44 },
	c = { 0.22, -0.23, 88, 0.44 },
	["|"] = { 0, 0, 91, 0.46 },
	["="] = { 0, 0.13, 3, 0.4 },
	["_"] = { 0, -0.13, -2, 0.4 },
}
local ORDER = { "a", "b", "c", "d", "e", "f", "g" }
local STEP, THICK, ROW = 0.72, 0.12, 1.25
local HIDDEN = CFrame.new(0, 0, 3) -- in the wood

local Sums = {}

Sums.Count = #QUESTIONS

local function wrongly(right: number, says: number): number
	local try = (says + 3) % 10
	return if try == right then (try + 1) % 10 else try
end

-- Which of them, how tall a sign is, and a way to make parts. Its strokes are read from the side its CFrame looks to.
function Sums.new(
	which: number,
	high: number,
	add: (size: Vector3, at: CFrame, color: Color3, glows: boolean) -> BasePart
): Sum
	local question = QUESTIONS[(which - 1) % #QUESTIONS + 1]
	local first, second = tonumber(question[1]) :: number, tonumber(question[3]) :: number
	local right = if question[2] == "+" then first + second else first - second
	local sum: Sum = { Parts = {}, Answer = {}, Right = right, Says = right, Stays = which == 1 }
	local function stroke(name: string, column: number, row: number, color: Color3): (BasePart, CFrame)
		local s = STROKES[name]
		-- Its left is the reader's right.
		local at = CFrame.new(-(column * STEP + s[1]) * high, (row * ROW + s[2]) * high, 0)
			* CFrame.Angles(0, 0, -math.rad(s[3]))
		return add(Vector3.new(s[4] * high, THICK * high, 0.3), at, color, true), at
	end
	for column, sign in question do
		for name in string.gmatch(LIT[sign], ".") do
			local part, at = stroke(name, column - 2, 0.5, Look.Paper)
			table.insert(sum.Parts, { Part = part, At = at })
		end
	end
	for name in string.gmatch(LIT["="], ".") do
		local part, at = stroke(name, -0.55, -0.5, Look.Paper)
		table.insert(sum.Parts, { Part = part, At = at })
	end
	for _, name in ORDER do
		local part, at = stroke(name, 0.5, -0.5, Look.Ember)
		table.insert(sum.Answer, { Part = part, At = at, Name = name })
	end
	sum.Says = if sum.Stays then 5 else wrongly(right, right)
	return sum
end

function Sums.change(sum: Sum)
	sum.Says = wrongly(sum.Right, sum.Says)
end

-- bark: the middle of the sum on the tree.
function Sums.place(sum: Sum, bark: CFrame)
	for _, one in sum.Parts do
		one.Part.CFrame = bark * one.At
	end
	local lit = LIT[tostring(sum.Says)]
	for _, one in sum.Answer do
		one.Part.CFrame = bark * one.At * (if string.find(lit, one.Name, 1, true) then CFrame.identity else HIDDEN)
	end
end

return Sums
