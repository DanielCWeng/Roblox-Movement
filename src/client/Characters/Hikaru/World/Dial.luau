--!strict
--[[
	Dial: the tournament clock the size of a building that stands on the horizon of One Plus Zero. Its long hand shows the lowest
	clock in the room and lifts the flag in the last seconds, as on a real one; the flag falls, and at the end the dial breaks.
]]

local Build = require("../../../Model/Build")
local Look = require("../Look")
local Quality = require("../../../Fx/Quality")

type Piece = { Part: BasePart, At: CFrame, Out: Vector3 } -- At: from the middle of the dial, which looks along -z
export type Dial = {
	At: CFrame,
	Scale: number,
	Pieces: { Piece },
	Hands: { [string]: Piece },
	Flag: { Piece },
	Seconds: number, -- what the long hand points at now
	FellAt: number?,
	Gone: boolean,
}

local NEON = Enum.Material.Neon
local PAPER, MINT, AMBER = Look.Paper, Look.Mint, Look.Amber
local FACE = { Color3.fromRGB(26, 66, 72), Color3.fromRGB(19, 48, 56), Color3.fromRGB(13, 33, 42) }
local TICK = Color3.fromRGB(96, 168, 166)
local RADIUS = 75
local LIFTS = 10 -- seconds before the end in which the hand pushes the flag up
local FLAG_AT = CFrame.Angles(0, 0, math.rad(7)) * CFrame.new(0, RADIUS * 0.83, -1.6) -- just before the twelve

local Dial = {}

Dial.Radius = RADIUS

-- Clockwise for whoever looks at it, from the twelve on. The face looks along -z, so its right is -x.
local function sized(offset: CFrame, scale: number): CFrame
	return offset.Rotation + offset.Position * scale
end

local function turned(share: number): CFrame
	return CFrame.Angles(0, 0, share * math.pi * 2)
end

-- at: the middle, looking at the people. under: how far down the floor is; what lies below it isn't built.
function Dial.build(folder: Instance, at: CFrame, under: number, scale: number): Dial
	local low = under / scale
	local dial: Dial =
		{ At = at, Scale = scale, Pieces = {}, Hands = {}, Flag = {}, Seconds = 60, FellAt = nil, Gone = false }
	local function add(size: Vector3, offset: CFrame, color: Color3, shape: Build.Shape?): Piece
		local own = sized(offset, scale)
		local part = Build.part(shape or "Block", size * scale, at * own, color, {
			Material = NEON,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		local piece = { Part = part, At = own, Out = own.Position }
		return piece
	end
	local function keep(piece: Piece)
		table.insert(dial.Pieces, piece)
	end

	for i, color in FACE do
		local wide = RADIUS * 2 * ({ 1, 0.8, 0.56 })[i]
		keep(
			add(Vector3.new(0.6, wide, wide), CFrame.new(0, 0, 1.2 - i * 0.3) * Build.turn(0, 90, 0), color, "Cylinder")
		)
	end
	local detailed = Quality.limits().Detail >= 0.6
	local around = if detailed then 72 else 40
	for i = 1, around do
		local turn = turned(i / around)
		local long = math.pi * 2 * RADIUS / around
		if (turn * Vector3.new(0, RADIUS, 0)).Y < -low - 4 then
			continue
		end
		keep(add(Vector3.new(long * 1.04, 2.6, 1.6), turn * CFrame.new(0, RADIUS, -0.4), PAPER))
		-- The second edge.
		keep(add(Vector3.new(long * 1.1, 0.5, 0.5), turn * CFrame.new(0, RADIUS + 4.4, 0), MINT))
	end
	for i = 0, 59 do
		local turn = turned(i / 60)
		local isHour, isQuarter = i % 5 == 0, i % 15 == 0
		if (turn * Vector3.new(0, RADIUS, 0)).Y < -low or not (isHour or detailed) then
			continue
		end
		local long = if isQuarter then 15 elseif isHour then 10 else 3.4
		local wide = if isQuarter then 3.6 elseif isHour then 2.2 else 0.7
		keep(
			add(
				Vector3.new(wide, long, 0.8),
				turn * CFrame.new(0, RADIUS - 5 - long / 2, -0.4),
				if isHour then PAPER else TICK
			)
		)
	end
	keep(add(Vector3.new(1.4, 11, 11), CFrame.new(0, 0, -2.2) * Build.turn(0, 90, 0), PAPER, "Cylinder"))
	keep(add(Vector3.new(1.6, 5, 5), CFrame.new(0, 0, -2.4) * Build.turn(0, 90, 0), AMBER, "Cylinder"))
	dial.Hands.Hour = add(Vector3.new(4.2, 46, 0.8), CFrame.new(0, 17, -1.2), PAPER)
	dial.Hands.Minute = add(Vector3.new(2.6, 74, 0.8), CFrame.new(0, 27, -1.7), PAPER)
	dial.Hands.Tick = add(Vector3.new(0.8, 86, 0.5), CFrame.new(0, 22, -2), MINT)
	dial.Flag = {
		add(Vector3.new(0.9, 15, 0.7), CFrame.new(0, -7.5, 0), AMBER),
		add(Vector3.new(0.7, 7, 8), CFrame.new(-4.2, -11.5, 0) * Build.turn(0, 90, 0), AMBER, "Wedge"),
	}
	Dial.show(dial, 60, 0)
	return dial
end

-- How far the flag has swung up, as a share of a quarter turn.
local function lifted(dial: Dial, now: number): number
	local fell = dial.FellAt
	if fell then
		local t = now - fell
		-- Falls, and swings out.
		return math.exp(-5 * t) * math.cos(16 * t)
	end
	return math.clamp(1 - dial.Seconds / LIFTS, 0, 1)
end

-- seconds: what the clock says. now: a time that runs, for everything that ticks.
function Dial.show(dial: Dial, seconds: number, now: number)
	if dial.Gone then
		return
	end
	-- Hands of this size don't jump.
	dial.Seconds += (seconds - dial.Seconds) * 0.12
	if seconds > LIFTS then
		dial.FellAt = nil
	end
	local minute = -dial.Seconds / 60
	local whole = math.floor(now)
	local tick = (whole + math.min(1, (now - whole) * 6)) / 60 -- a jerk, then it waits
	local shares: { [string]: number } = { Hour = -1 / 12 + minute / 12, Minute = minute, Tick = tick }
	for name, share in shares do
		local hand = dial.Hands[name]
		hand.Part.CFrame = dial.At * turned(share) * hand.At
	end
	local swing = sized(FLAG_AT, dial.Scale) * CFrame.Angles(0, 0, -lifted(dial, now) * math.pi / 2)
	for _, piece in dial.Flag do
		piece.Part.CFrame = dial.At * swing * piece.At
	end
end

function Dial.fall(dial: Dial, now: number)
	dial.FellAt = now
end

-- Breaks from the middle outwards. seconds: since it began.
function Dial.crack(dial: Dial, seconds: number)
	dial.Gone = true
	local function throw(piece: Piece, i: number)
		local far = piece.Out.Magnitude / (RADIUS * dial.Scale)
		local own = math.max(0, seconds - far * 0.18)
		piece.Part.CFrame = dial.At
			* CFrame.new(piece.Out * own * 0.5 + Vector3.new(0, -120 * own * own, -own * (26 + i % 5 * 9)))
			* piece.At
			* CFrame.Angles(own * (i % 3 - 1) * 2.4, own * (i % 4 - 1.5) * 1.6, 0)
	end
	for i, piece in dial.Pieces do
		throw(piece, i)
	end
	for _, name in { "Hour", "Minute", "Tick" } do
		throw(dial.Hands[name], #name)
	end
	for _, piece in dial.Flag do
		piece.Part.CFrame = dial.At
			* sized(FLAG_AT, dial.Scale)
			* CFrame.new(0, -160 * seconds * seconds, -4)
			* piece.At
	end
end

return Dial
