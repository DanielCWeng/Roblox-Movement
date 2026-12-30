--!strict
--[[
	Glasses: round frames on the round toy head. The eyes are painted on the lenses, so that every expression and every blink
	is seen: a face behind them needs Glasses.EyeOut and Glasses.BrowUp (Model/Face).
]]

local Build = require("./Build")

export type Look = {
	Frame: Color3,
	Lens: Color3,
	Width: number?, -- of one round, in studs
}

local HEAD_RADIUS = 0.6
local APART, UP = 0.262, 0.055 -- where the middle of each round is: the eyes of Model/Face, a little farther out
local RIM = 0.05
local DEPTH = 0.1 -- half of it stands out of the head
local EAR = 0.14 -- how far back the temples reach

local Glasses = {}

Glasses.EyeOut = 0.066
Glasses.BrowUp = 0.055

-- Hangs on nothing yet: Build.attach(glasses, head, CFrame.identity).
function Glasses.make(look: Look): Model
	local width = look.Width or 0.47
	local parts: { BasePart } = {}
	local function add(part: BasePart)
		table.insert(parts, part)
	end
	local turned = math.asin(APART / HEAD_RADIUS)
	for side = -1, 1, 2 do
		local round = CFrame.Angles(0, -turned * side, 0) * CFrame.new(0, UP, -HEAD_RADIUS)
		local flat = round * Build.turn(90, 0, 0)
		add(Build.disc(width, DEPTH, flat, look.Frame, { Name = "Rim", Shadow = false }))
		add(Build.disc(width - RIM * 2, DEPTH + 0.01, flat, look.Lens, { Name = "Lens", Shadow = false }))
		-- The temple starts at the outer edge of its round and ends over the ear.
		local hinge = round * Vector3.new(width / 2 * side, 0.04, 0.02)
		local ear = Vector3.new(0.625 * side, UP + 0.05, EAR)
		local middle, length = (hinge + ear) / 2, (ear - hinge).Magnitude
		add(
			Build.part(
				"Block",
				Vector3.new(0.05, 0.075, length + 0.04),
				CFrame.lookAt(middle, ear),
				look.Frame,
				{ Name = "Temple", Shadow = false }
			)
		)
	end
	add(
		Build.part(
			"Block",
			Vector3.new(0.12, 0.05, 0.06),
			CFrame.new(0, UP + 0.06, -(HEAD_RADIUS + 0.035)),
			look.Frame,
			{ Name = "Bridge", Shadow = false }
		)
	)
	return Build.model("Glasses", parts)
end

return Glasses
