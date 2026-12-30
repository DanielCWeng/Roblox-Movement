--!strict
--[[
	The last round, shot by shot: the sheet is full but for one half, every thread in the dark ends in the same place, and one
	straight slow line goes through it.
]]

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Paper = require("../../../Fx/Paper")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local RED, BRASS, PAPER = Look.Red, Look.Brass, Look.Paper
local INK, RULED = Color3.fromRGB(52, 30, 38), Color3.fromRGB(196, 176, 158)
local THEM = Vector3.new(0, 0, -14)

------------------------------------------------------------------------------------------------
-- The sheet
------------------------------------------------------------------------------------------------

local SHEET = CFrame.new(0, 4.4, -1) -- its middle; it looks at +z
local WIDE, HIGH = 6.2, 4.6
local COLUMNS, CELL = 7, 0.8
local WRITES_FROM, WRITES_TO = 0.06, 0.8 -- twelve ones
local HALF = 0.92

local function theSheet(stage: Stage)
	stage:Sound("Pencil", WRITES_FROM)
	stage:Sound("HalfCut", HALF)
	if not stage.Close then
		return
	end
	stage:World("Loom")
	stage:Shake(HALF, Vector3.new(0.02, 0.06, 0), 0.2, 2)
	stage:Focus(5.6, 1.2, 0.5)
	Air.motes(
		stage,
		Vector3.new(0, 4.4, 1),
		Vector3.new(7, 5, 5),
		{ Count = 30, Size = 0.035, Color = PAPER, Glow = true }
	)
	local function put(size: Vector3, at: CFrame, color: Color3): BasePart
		local part = Build.part("Block", size, stage.Origin * SHEET * at, color, { Anchored = true, Shadow = false })
		part.Parent = stage.Folder
		stage.Maid:Add(part)
		return part
	end
	put(Vector3.new(WIDE, HIGH, 0.06), CFrame.new(0, 0, 0), PAPER)
	put(Vector3.new(WIDE - 0.5, 0.05, 0.02), CFrame.new(0, 1.46, 0.04), INK)
	-- A heading nobody can read: name, team, board.
	for i, long in { 2.1, 1.3, 0.8 } do
		put(Vector3.new(long, 0.12, 0.02), CFrame.new(-2.7 + long / 2 + (i - 1) * 2.05, 1.74, 0.04), RULED)
	end
	local strokes: { { Part: BasePart, At: CFrame, Long: number, From: number, Takes: number } } = {}
	local function stroke(at: CFrame, long: number, wide: number, color: Color3, from: number, takes: number)
		local part = put(Vector3.new(wide, 0.02, 0.03), CFrame.new(0, 0, -9), color)
		table.insert(strokes, { Part = part, At = at, Long = long, From = from, Takes = takes })
	end
	for i = 1, 13 do
		local column, line = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
		local x = (column - (COLUMNS - 1) / 2) * CELL + (if line == 1 then CELL / 2 else 0)
		local y = 0.62 - line * 1.35
		put(Vector3.new(CELL * 0.9, 1.12, 0.015), CFrame.new(x, y, 0.036), PAPER:Lerp(RULED, 0.42))
		put(Vector3.new(CELL * 0.9, 0.04, 0.02), CFrame.new(x, y - 0.56, 0.045), INK)
		local at = WRITES_FROM + (i - 1) / 12 * (WRITES_TO - WRITES_FROM)
		if i <= 12 then
			local lean = Build.turn(0, 0, -5 + (i * 7 % 5) * 2)
			stroke(CFrame.new(x, y, 0.06) * lean, 0.8, 0.13, INK, at, 0.04)
		else
			-- One over two, in red.
			stroke(CFrame.new(x - 0.2, y + 0.27, 0.06), 0.4, 0.08, RED, HALF, 0.03)
			stroke(CFrame.new(x, y, 0.06) * Build.turn(0, 0, -32), 0.98, 0.05, RED, HALF + 0.03, 0.04)
			-- The two: across, down, back along the slope, and its foot.
			stroke(CFrame.new(x + 0.2, y - 0.07, 0.06) * Build.turn(0, 0, 90), 0.24, 0.07, RED, HALF + 0.07, 0.02)
			stroke(CFrame.new(x + 0.3, y - 0.15, 0.06), 0.2, 0.07, RED, HALF + 0.08, 0.02)
			stroke(CFrame.new(x + 0.2, y - 0.34, 0.06) * Build.turn(0, 0, -36), 0.36, 0.07, RED, HALF + 0.09, 0.02)
			stroke(CFrame.new(x + 0.2, y - 0.48, 0.06) * Build.turn(0, 0, 90), 0.3, 0.07, RED, HALF + 0.1, 0.02)
		end
	end
	stage:Each(function(t)
		stage:Place(1, Props.AWAY)
		Props.eachVictim(stage, function(index)
			stage:Place(index, Props.AWAY)
		end)
		for _, one in strokes do
			local u = math.clamp((t - one.From) / one.Takes, 0, 1)
			local long = math.max(0.01, one.Long * u)
			one.Part.Size = Vector3.new(one.Part.Size.X, long, 0.03)
			-- From the top down, as one writes.
			one.Part.CFrame = stage.Origin
				* SHEET
				* (if u > 0 then one.At * CFrame.new(0, (one.Long - long) / 2, 0) else CFrame.new(0, 0, -9))
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Every thread
------------------------------------------------------------------------------------------------

local THREADS = 22
local HANGS = CFrame.new(0, 7.4, -22) * Props.FACING

local function net(stage: Stage, pulls: boolean): (t: number) -> ()
	local random = Random.new(1988)
	local cords, ends = {}, {}
	for i = 1, THREADS do
		cords[i] = Props.cord(stage, 0.11, if i % 5 == 0 then BRASS else RED)
		local turn = i / THREADS * math.pi * 2
		local way = Vector3.new(math.cos(turn), random:NextNumber(-0.1, 1), math.sin(turn)).Unit
		local near = THEM
			+ Vector3.new(random:NextNumber(-0.7, 0.7), random:NextNumber(1, 5), random:NextNumber(-0.7, 0.7))
		ends[i] = { From = near + way * 60, Near = near, Past = near - way * 24 }
	end
	return function(t)
		for i, cord in cords do
			local one = ends[i]
			if pulls then
				local out = Props.out((t - 0.04 - i * 0.016) / 0.16)
				cord.Place(stage.Origin * one.From, stage.Origin * one.From:Lerp(one.Past, out), 0)
			else
				cord.Place(stage.Origin * one.From, stage.Origin * one.Past, 0)
			end
		end
	end
end

local function everyThread(stage: Stage)
	stage:Pose(1, "Rises", { Fade = 0 })
	stage:Pose(2, "LookAround", { Fade = 0, From = 0.3 })
	stage:Pose(2, "Frozen", { At = 0.42, Fade = 0.08 })
	stage:Face(2, "Shock", 0.42)
	stage:Sound("ReelWinds")
	stage:Sound("CordHolds", 0.42)
	stage:World("Loom")
	stage:Rim(1, BRASS, { Side = -1, Width = 0.1 })
	stage:Rim(2, RED, { Side = 1 })
	stage:Shake(0.42, Vector3.new(0.1, 0.1, 0), 0.22, 2)
	Props.wind(stage, 1, Vector3.new(9, 2, 4))
	Props.sparks(stage, Vector3.new(0, 6, -14), Vector3.new(0, 1.4, 0), BRASS)
	local draw = net(stage, true)
	stage:Each(function(t)
		stage:Place(1, HANGS)
		stage:Place(2, CFrame.new(THEM) * Props.FACING)
		draw(t)
	end)
end

------------------------------------------------------------------------------------------------
-- Half a point: the mark Hit is 1.15 seconds in, whichever version plays
------------------------------------------------------------------------------------------------

local HITS = 1.15
local GOES = 0.3
local FROM, THROUGH, PAST = -5.4, -12.6, -18.6

local function halfAPoint(stage: Stage)
	stage:World("Loom")
	stage:Impact(HITS, Impacts.half({ Of = 2, Part = "UpperTorso" }, -3))
	stage:Pose(1, "Waits", { Fade = 0 })
	stage:Pose(1, "HalfPoint", { At = GOES - 0.12, Fade = 0.14, Speed = 0.5 })
	stage:Pose(2, "Frozen", { Fade = 0 })
	stage:Pose(2, "Struck", { At = HITS, Fade = 0, Speed = 0.35 })
	stage:Sound("Gather")
	stage:Sound("LineCut", HITS)
	stage:Smear(1, "RightHand", GOES + 0.1, stage.Seconds - GOES - 0.1, RED)
	stage:Rim(1, BRASS, { Side = 1, Width = 0.08 })
	stage:Rim(2, RED, { Side = -1 })
	stage:Shake(HITS, Vector3.new(0.3, 0.05, 0), 0.35, 3)
	stage:Draw(HITS + 0.02, 0.3, Marks.slash(PAPER, -2, 0.03), { Of = 2, Part = "UpperTorso" })
	Props.wind(stage, 1, function(t)
		return Vector3.new(0, 0, if t < GOES then 3 else 34)
	end)
	Props.sparks(stage, Vector3.new(0, 4, -12), Vector3.new(0, 0.3, 1), PAPER)
	Air.dust(stage, HITS, THEM, 5, { Count = 14, Way = Vector3.new(0, 0.1, -1) })
	local draw = net(stage, false)
	local line = Props.cord(stage, 0.13, PAPER)
	stage:Each(function(t)
		local z = FROM
		if t > GOES then
			local u = (t - GOES) / (HITS - GOES)
			z = if u < 1
				then FROM + (THROUGH - FROM) * u ^ 0.9
				else THROUGH + (PAST - THROUGH) * Props.out((t - HITS) / 0.4)
		end
		stage:Place(1, CFrame.new(1, 0, z))
		stage:Place(2, CFrame.new(-0.3, 0, -14) * Props.FACING)
		draw(t)
		if t > GOES then
			local at = Vector3.new(0.6, 3.7, 0)
			line.Place(stage.Origin * (at + Vector3.new(0, 0, FROM)), stage.Origin * (at + Vector3.new(0, 0, z - 2)), 0)
		else
			line.Hide()
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Gold
------------------------------------------------------------------------------------------------

local function byHalfAPoint(stage: Stage)
	stage:World("Loom")
	stage:Pose(1, "AfterHalf", { Fade = 0, From = 0.12, Speed = 1.1 })
	stage:Pose(2, "GuardBreak", { Fade = 0, From = 0.2, Speed = 0.5 })
	stage:Sound("Gold")
	stage:Rim(1, BRASS, { Side = 1, Width = 0.1 })
	stage:Focus(7, 4, 0.55)
	Props.wind(stage, 1, function(t)
		return Vector3.new(9, 3 * math.exp(-t * 2), 22 * math.exp(-t * 3) + 3)
	end)
	stage:Each(function()
		stage:Place(1, CFrame.new(-0.5, 0, -18.6))
		stage:Place(2, CFrame.new(-2.6, 0, -13) * Props.FACING)
	end)
	stage:Once(0.04, function()
		local random = Random.new()
		for i = 1, 34 do
			local at = stage.Origin
				* Vector3.new(random:NextNumber(-7, 6), random:NextNumber(8, 13), random:NextNumber(-22, -14))
			Paper.throw({
				At = at,
				Velocity = Vector3.new(random:NextNumber(-3, 3), random:NextNumber(-6, 0), random:NextNumber(-3, 3)),
				Size = Vector3.new(0.34, 0.02, 0.34),
				Color = if i % 3 == 0 then PAPER else BRASS,
				Flutter = 0.9,
				Rest = 0.4,
			})
		end
	end)
end

return {
	["The sheet"] = theSheet,
	["Every thread"] = everyThread,
	["Half a point"] = halfAPoint,
	["By half a point"] = byHalfAPoint,
}
