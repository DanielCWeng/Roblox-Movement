--!strict
-- The Hall of Kings, shot by shot: one pull, and the street is somewhere else. docs/v3/scenes/polgar.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Crown = require("../Crown")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Props = require("./Props")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local RED, BRASS, PAPER = Look.Red, Look.Brass, Look.Paper
local NEON = Enum.Material.Neon

------------------------------------------------------------------------------------------------
-- One pull. Frames of the pose Domain: thread round the hand until 0.5, thrown at 0.62, off the ground at 0.8
------------------------------------------------------------------------------------------------

local THROWN, OFF = 0.6, 0.8
local HIGH = 70 -- studs up to where the thread is caught

local function onePull(stage: Stage)
	stage:Pose(1, "Domain", { Fade = 0.06 })
	stage:Sound("ReelWinds", 0.08)
	stage:Sound("ScarfFlies", THROWN)
	stage:Sound("PulledUp", OFF)
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "LookUp", { At = 0.5 })
	end)
	Props.wind(stage, 1, function(t)
		return if t < OFF then Vector3.new(1, 0, 7) else Vector3.new(0, -70, 6)
	end)
	stage:Shake(OFF, Vector3.new(0, 0.35, 0), 0.3, 3)
	stage:Rim(1, BRASS, { Side = 1 })
	stage:Grade(Props.Dusk)
	Air.dust(stage, OFF, Vector3.zero, 6, { Count = 18 })
	Air.shock(stage, OFF, Vector3.new(0, 0.3, 0), 14, PAPER, 0.3)
	Props.sparks(stage, Vector3.new(0, 4, 0), Vector3.new(0, 5, 0), BRASS)
	local up, between = Props.cord(stage, 0.12), Props.cord(stage, 0.07)
	local own = stage.Cast[1]
	stage:Each(function(t)
		if t > OFF and stage.Close then
			stage:Place(1, CFrame.new(0, 150 * (t - OFF) ^ 2, 0))
		end
	end)
	stage:After(function(t)
		local left, right = Props.hand(own, "Left"), Props.hand(own, "Right")
		if not (left and right) then
			return
		end
		if t < 0.52 then
			-- Round and round her hand, off the reel.
			between.Place(left, right, 0.35 + 0.15 * math.sin(t * 30), t * 24)
			up.Hide()
		elseif t >= THROWN then
			between.Hide()
			local out = Props.out((t - THROWN) / 0.16)
			up.Place(right, right + Vector3.new(0, HIGH * out, 0), 0.9 * (1 - out), t * 20)
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Up, through a crown as wide as the street
------------------------------------------------------------------------------------------------

local WIDE, CROWN_AT = 17, Vector3.new(0, 34, -1.6)
local LINES = 14

local function straightUp(stage: Stage)
	if not stage.Close then
		return
	end
	stage:World("Loom")
	stage:Pose(1, "Rises")
	stage:Sound("Gather")
	Props.wind(stage, 1, Vector3.new(0, -60, 0))
	stage:Rim(1, BRASS, { Side = 1, Width = 0.12 })
	stage:Draw(0, stage.Seconds, Marks.lines(Color3.fromRGB(74, 30, 40), { Inner = 1.05, Wide = 0.03, Count = 34 }))
	Props.sparks(stage, Vector3.new(0, 14, -1), Vector3.new(0, -26, 0), PAPER)
	Props.eachVictim(stage, function(index)
		stage:Place(index, Props.AWAY)
	end)
	local crown = Crown.model(WIDE, nil, true)
	for _, part in crown:GetChildren() do
		if part:IsA("BasePart") then
			part.Anchored, part.Material = true, NEON
		end
	end
	crown.Parent = stage.Folder
	stage.Maid:Add(crown)
	local cords = {}
	for i = 1, LINES do
		cords[i] = Props.cord(stage, 0.2, if i % 4 == 0 then BRASS else RED)
	end
	local up = Props.cord(stage, 0.16, PAPER)
	stage:Each(function(t)
		local share = t / stage.Seconds
		crown:PivotTo(
			stage.Origin * CFrame.new(CROWN_AT) * CFrame.Angles(0, t * 1.4, 0) * CFrame.Angles(math.rad(8), 0, 0)
		)
		stage:Place(1, CFrame.new(0, 7 + 34 * share ^ 1.6, -1.2))
		for i, cord in cords do
			-- From the edge of the dark to the points of the crown, one after the other.
			local turn = i / LINES * math.pi * 2 + 0.2
			local way = Vector3.new(math.cos(turn), 0, math.sin(turn))
			local from = CROWN_AT + way * 90 + Vector3.new(0, 26 - (i % 3) * 22, 0)
			local out = Props.out((t - i * 0.018) / 0.2)
			cord.Place(stage.Origin * from, stage.Origin * from:Lerp(CROWN_AT + way * WIDE / 2, out), 0)
		end
	end)
	stage:After(function()
		local right = Props.hand(stage.Cast[1], "Right")
		if right then
			up.Place(right, right + Vector3.new(0, 90, 0), 0)
		end
	end)
end

------------------------------------------------------------------------------------------------
-- The hall itself is the one they are in from now on. Its middle is eight studs ahead of the scene's (half of MarkDistance)
------------------------------------------------------------------------------------------------

-- From where to where she swings across it: a pendulum over the middle.
local HANGS, ROPE = 47, 34
local FROM, TO = math.rad(-58), math.rad(54)

-- depth: how far away from us, along z.
local function swings(stage: Stage, from: number, to: number, depth: number)
	local pivot = Vector3.new(0, HANGS, depth)
	local cord = Props.cord(stage, 0.24)
	stage:Pose(1, "HookSwing", { At = from, Speed = 1 / (to - from) })
	local hangs = true
	local function angleAt(t: number): number
		local u = math.clamp((t - from) / (to - from), 0, 1)
		return FROM + (TO - FROM) * (0.5 - 0.5 * math.cos(u * math.pi))
	end
	stage:Each(function(t)
		local a = angleAt(t)
		hangs = t < to
		local at = pivot + Vector3.new(math.sin(a), -math.cos(a), 0) * ROPE
		if not hangs then
			local since = t - to
			at += Vector3.new(30 * since, 14 * since - 30 * since * since, 0)
		end
		-- Her feet are three studs under the middle of her.
		stage:Place(1, CFrame.new(at - Vector3.new(0, 3, 0)) * CFrame.Angles(0, -math.pi / 2, 0))
	end)
	stage:After(function()
		local right = Props.hand(stage.Cast[1], "Right")
		if right and hangs then
			cord.Place(right, stage.Origin * pivot, 0)
		else
			cord.Hide()
		end
	end)
	Props.wind(stage, 1, function(t)
		local a = angleAt(t)
		return Vector3.new(-math.cos(a), -math.sin(a), 0) * 46
	end)
end

local function theHall(stage: Stage)
	stage:Sound("HallOpens")
	stage:Sound("ScarfFlies", 0.9)
	stage:Rim(1, BRASS, { Side = 1, Width = 0.16 })
	swings(stage, 0.1, 2.1, 0)
	stage:Grade({ Contrast = 0.12 })
	Air.motes(
		stage,
		Vector3.new(0, 14, 0),
		Vector3.new(60, 26, 60),
		{ Count = 60, Size = 0.16, Color = PAPER, Glow = true, Wind = Vector3.new(1, -0.6, 0) }
	)
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "LookAround")
	end)
end

local function onTheCrown(stage: Stage)
	stage:Pose(1, "OnCrown", { Fade = 0 })
	stage:Sound("BootsLand", 0.04)
	stage:Shake(0.04, Vector3.new(0, 0.12, 0), 0.2)
	stage:Rim(1, BRASS, { Side = -1, Width = 0.1 })
	stage:Focus(9, 7, 0.5)
	Props.wind(stage, 1, function(t)
		return Vector3.new(8 * math.exp(-t * 1.2) + 5, -3 * math.exp(-t), 5)
	end)
	Props.sparks(stage, Vector3.new(12, 29, -33), Vector3.new(2, 1.4, 0), BRASS)
end

local ALONE = CFrame.new(0, 0, -16) * Props.FACING

-- Whoever is watching stands in the middle. Over them the net, and she is only a red line in it.
local function yourFloor(stage: Stage)
	local shown = 2
	for index, body in stage.Cast :: { [number]: Body } do
		if index > 2 and body.IsLocal then
			shown = index
		end
	end
	stage:Pose(shown, "LookUp", { Fade = 0 })
	stage:Face(shown, "Shock", 0.5)
	stage:Sound("ScarfFlies", 0.45)
	stage:Rim(shown, RED, { Side = 1 })
	Props.sparks(stage, Vector3.new(0, 8, -16), Vector3.new(1, -1, 1), PAPER)
	swings(stage, 0.15, 1.3, -15)
	stage:Each(function()
		Props.eachVictim(stage, function(index)
			if index ~= shown then
				stage:Place(index, Props.AWAY)
			end
		end)
		stage:Place(shown, ALONE)
	end)
end

local function handBack(stage: Stage)
	stage:Once(0.05, function()
		Fx.dust((stage.Origin * CFrame.new(0, 0, 0)).Position, 6)
	end)
end

return {
	["One pull"] = onePull,
	Up = straightUp,
	["The hall"] = theHall,
	["On the crown"] = onTheCrown,
	["Your floor"] = yourFloor,
	["Hand back"] = handBack,
}
