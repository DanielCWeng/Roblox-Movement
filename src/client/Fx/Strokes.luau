--!strict
--[[
	Strokes: what a hit draws in the air: star, lines, square ring, plates, paper.
	The order and the sizes are in docs/v3/ART.md, section 5.
]]

local Build = require("../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Floor = require("./Floor")
local Ink = require("./Ink")
local Paper = require("./Paper")
local Pool = require("./Pool")
local Quality = require("./Quality")
local Timeline = require("./Timeline")

local IVORY = Build.rgb(Config.Art.Colors.Ivory)
local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local SKY = Build.rgb(Config.Art.Colors.Sky)
local NEON = Enum.Material.Neon
local FRAME = 1 / 60

local random = Random.new()

type Weight = {
	Star: number,
	Lines: number,
	LineCount: number,
	Ring: number,
	Paper: number,
	Dust: number,
	Crack: number,
}
local WEIGHTS: { [string]: Weight } = {
	Tiny = { Star = 2, Lines = 3, LineCount = 3, Ring = 0, Paper = 3, Dust = 0, Crack = 0 },
	Light = { Star = 3, Lines = 5, LineCount = 5, Ring = 4, Paper = 6, Dust = 2.5, Crack = 0 },
	Medium = { Star = 4.5, Lines = 8, LineCount = 7, Ring = 7, Paper = 12, Dust = 4, Crack = 6 },
	Heavy = { Star = 7, Lines = 14, LineCount = 10, Ring = 14, Paper = 24, Dust = 7, Crack = 12 },
}
local NEAR_FLOOR = 5 -- a hit this low also marks the ground

local OUTLINE_FROM = 0.35 -- detail
local STAR_ARM, RING_BAR = 0.17, 0.06 -- how thick they are drawn, as a share of their size

local PIECE, LEAST_PIECES, MOST_PIECES = 27, 4, 13 -- degrees of a crescent for each piece of it
local BOWL = math.rad(42) -- its outer edge is turned up: flat in its plane it is but a line to whoever stands behind it
local CORE_FROM, CORE = 1.2, 0.36 -- one this wide has room for a light core, so much of its width

local Strokes = {}

local function out(t: number): number
	return 1 - (1 - t) ^ 3
end

-- The dark edge is the first thing to go when the picture is full.
local function hasOutline(at: Vector3): boolean
	return Quality.at(at) >= OUTLINE_FROM
end

function Strokes.star(at: Vector3, size: number, color: Color3?)
	local back = if hasOutline(at) then Ink.star({ Color = EBONY }) else nil
	local front = Ink.star({ Color = color or IVORY, Material = NEON })
	Ink.join(front, back)
	local roll = random:NextNumber(0, math.pi / 2)
	local seconds = 5 * FRAME
	Timeline.add(seconds, function(t)
		local eye = workspace.CurrentCamera.CFrame.Position
		local to = eye - at
		if to.Magnitude < 0.1 then
			return
		end
		-- x towards the eye; pulled a little closer so that it isn't inside the victim
		local frame = CFrame.lookAt(at + to.Unit * math.min(1.6, to.Magnitude / 3), eye)
			* CFrame.Angles(0, math.pi / 2, 0)
			* CFrame.Angles(roll, 0, 0)
		local gone = math.clamp((t * 5 - 2) / 3, 0, 1) -- two frames full, then it closes to a line
		local radius = size / 2 * (1 + 0.25 * gone)
		local thick = size * STAR_ARM * (1 - gone)
		front.Place(frame, radius, math.max(thick, 0.02))
		if back then
			back.Place(frame * CFrame.new(-0.08, 0, 0), radius * 1.14, math.max(thick * 1.55, 0.02))
		end
	end, function()
		Ink.release(front)
		if back then
			Ink.release(back)
		end
	end)
end

-- Thin wedges that shoot along at.LookVector, inside a narrow cone.
function Strokes.streaks(at: CFrame, count: number, length: number, color: Color3)
	local detail = Quality.at(at.Position, length < 4)
	for i = 1, math.ceil(count * detail) do
		local spike = Ink.spike({ Color = if i % 3 == 0 then IVORY else color, Material = NEON })
		local cone = random:NextNumber(0.05, 0.5)
		local frame = at
			* CFrame.Angles(0, 0, random:NextNumber(0, math.pi * 2))
			* CFrame.Angles(cone, 0, 0)
			* CFrame.new(0, 0, -random:NextNumber(0, length * 0.15))
		local long = length * random:NextNumber(0.55, 1)
		local wide = 0.16 + length * 0.045
		Timeline.add(random:NextInteger(5, 8) * FRAME, function(t)
			local grown = out(t)
			local start = frame * CFrame.new(0, 0, -long * 0.75 * t)
			local eye = workspace.CurrentCamera.CFrame.Position
			spike.Place(
				Ink.facing(start.Position, start.LookVector, eye),
				math.max(long * (0.35 + 0.65 * grown) * (1 - t * 0.55), 0.1),
				wide * (1 - t)
			)
		end, function()
			Ink.release(spike)
		end)
	end
end

-- A square ring across at.LookVector. It grows to `size` studs and gets thinner until it is gone.
function Strokes.ring(at: CFrame, size: number, seconds: number, color: Color3)
	if Quality.at(at.Position, size < 5) == 0 then
		return
	end
	local front = Ink.frame({ Color = color, Material = NEON })
	local back = if hasOutline(at.Position) then Ink.frame({ Color = EBONY }) else nil
	Ink.join(front, back)
	local frame = at * CFrame.Angles(0, 0, math.pi / 4)
	Timeline.add(seconds, function(t)
		local side = size * 0.72 * (0.25 + 0.75 * out(t))
		local wide = math.max(size * RING_BAR * (1 - t), 0.02)
		front.Place(frame * CFrame.Angles(0, 0, 0.5 * out(t)), side, wide)
		if back then
			back.Place(frame * CFrame.Angles(0, 0, 0.5 * out(t)) * CFrame.new(0, 0, 0.05), side + wide, wide * 0.8)
		end
	end, function()
		Ink.release(front)
		if back then
			Ink.release(back)
		end
	end)
end

-- Paper squares that fly along at.LookVector and up, then sail down.
function Strokes.squares(at: CFrame, count: number, speed: number, color: Color3)
	local detail = Quality.at(at.Position, count < 6)
	local floor = Paper.floor(at.Position)
	for i = 1, math.ceil(count * detail) do
		local wide = random:NextNumber(0.15, 0.5)
		local way = at.LookVector * random:NextNumber(0.2, 1) + random:NextUnitVector() * 0.6
		Paper.throw({
			At = at.Position,
			Velocity = way * speed + Vector3.new(0, speed * random:NextNumber(0.2, 0.7), 0),
			Size = Vector3.new(wide, 0.04, wide),
			Color = if i % 3 == 0 then IVORY else color,
			Floor = floor,
		})
	end
end

-- Chips of wood or stone: heavier, they jump once.
function Strokes.debris(at: Vector3, count: number, speed: number, color: Color3?)
	local detail = Quality.at(at)
	local floor, ground = Paper.floor(at)
	local base = color or (if ground then ground.Color else EBONY)
	for _ = 1, math.ceil(count * detail) do
		local size = random:NextNumber(0.25, 0.85)
		local side = random:NextUnitVector()
		Paper.throw({
			At = at + Vector3.new(side.X, 0.4, side.Z),
			Velocity = Vector3.new(side.X * 0.8, random:NextNumber(0.6, 1.3), side.Z * 0.8) * speed,
			Size = Vector3.new(size, size * random:NextNumber(0.4, 0.8), size * random:NextNumber(0.6, 1)),
			Color = base:Lerp(EBONY, random:NextNumber(0, 0.35)),
			Material = if color or not ground then nil else ground.Material,
			Flutter = 0,
			Rest = 1.1,
			Floor = floor,
		})
	end
end

--[[
	The crescent that something swung leaves in the air. at: the middle of the turn, its y the axis; it opens towards -z.
	from, to: degrees round the axis, 0 = straight ahead, to the left of it positive. It draws itself along the way of the
	swing, thick in the middle. core: the colour of a light line inside it.
]]
function Strokes.crescent(
	at: CFrame,
	radius: number,
	from: number,
	to: number,
	width: number,
	seconds: number,
	color: Color3,
	core: Color3?,
	delay: number?
): () -> ()
	local detail = Quality.at(at.Position)
	if detail == 0 then
		return function() end
	end
	local pieces = math.clamp(math.ceil(math.abs(to - from) / PIECE), LEAST_PIECES, MOST_PIECES)
	local layers = if core and width >= CORE_FROM and detail >= OUTLINE_FROM then 2 else 1
	local parts: { BasePart } = {}
	for i = 1, pieces * layers do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if core and i > pieces then core else color,
			Material = NEON,
		})
	end
	local sweep = math.rad(to - from)
	local long = math.abs(sweep) * radius / pieces * 1.12
	return Timeline.add(seconds, function(t)
		local head = math.min(1, t * 3.2)
		local tail = math.clamp((t - 0.3) / 0.7, 0, 1) ^ 1.6
		for i, part in parts do
			local isCore = i > pieces
			local share = ((i - 1) % pieces + 0.5) / pieces
			local thick = width * math.sin(share * math.pi) ^ 0.7 * (1 - tail) * (if isCore then CORE else 1)
			if share > head or share < tail * 0.8 or thick < 0.03 then
				part.CFrame = Pool.Away
				continue
			end
			local angle = math.rad(from) + sweep * share
			part.Size = Vector3.new(long, if isCore then 0.13 else 0.07, thick) -- the core shows on both sides
			part.CFrame = at * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -radius) * CFrame.Angles(BOWL, 0, 0)
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end, delay)
end

--[[
	The full stack of a hit. `at` is the point of contact, its LookVector the way the blow goes. The hitstop is the server's,
	the shake of victim and camera is done by MovePlayer.
]]
function Strokes.impact(at: CFrame, weight: string, color: Color3)
	local w = WEIGHTS[weight] or WEIGHTS.Light
	local detail = Quality.at(at.Position, weight == "Tiny")
	if detail == 0 then
		return
	end
	Strokes.star(at.Position, w.Star)
	Strokes.streaks(at, w.LineCount, w.Lines, color)
	local floor = Paper.floor(at.Position, NEAR_FLOOR + 1.5)
	Timeline.add(FRAME, function() end, function()
		if w.Ring > 0 then
			Strokes.ring(at, w.Ring, 8 * FRAME, color)
		end
	end, FRAME)
	Timeline.add(FRAME, function() end, function()
		Strokes.squares(at, w.Paper, 8 + w.Star * 2, color)
		if floor and w.Dust > 0 then
			Floor.dust(Vector3.new(at.X, floor, at.Z), w.Dust)
		end
		if floor and w.Crack > 0 then
			Floor.crack(Vector3.new(at.X, floor + 0.2, at.Z), w.Crack / 2)
			Strokes.debris(Vector3.new(at.X, floor, at.Z), w.Crack * 0.6, 12 + w.Crack)
		end
	end, 2 * FRAME)
end

-- Four square plates in front of the blocker slide apart. `at` looks from the blocker to the attacker.
function Strokes.blocked(at: CFrame, color: Color3?)
	if Quality.at(at.Position) == 0 then
		return
	end
	local plates: { { Part: BasePart, X: number, Y: number } } = {}
	for i = 0, 3 do
		local x, y = (i % 2) * 2 - 1, math.floor(i / 2) * 2 - 1
		table.insert(plates, {
			Part = Pool.take("Block", Vector3.new(1.15, 1.15, 0.12), at, {
				Color = if (x * y) > 0 then color or SKY else IVORY,
				Material = NEON,
				Transparency = 0.1,
			}),
			X = x,
			Y = y,
		})
	end
	Timeline.add(14 * FRAME, function(t)
		local apart = 0.6 + 0.12 * math.min(t * 5, 1) + 1.1 * math.max(0, t - 0.25)
		local size = 1.15 * (1 - math.max(0, t - 0.4) * 1.4)
		for _, plate in plates do
			plate.Part.Size = Vector3.new(size, size, 0.12)
			plate.Part.CFrame = at
				* CFrame.new(plate.X * apart, plate.Y * apart, 0.25 * t)
				* CFrame.Angles(0, 0, plate.X * plate.Y * t * 0.5)
			plate.Part.Transparency = 0.1 + 0.9 * math.max(0, t - 0.35) / 0.65
		end
	end, function()
		for _, plate in plates do
			Pool.give(plate.Part)
		end
	end)
	Strokes.squares(at, 4, 9, SKY)
end

return Strokes
