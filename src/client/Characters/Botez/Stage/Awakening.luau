--!strict
-- Both of us, shot by shot: one of them is already explaining that she goes first. docs/v3/scenes/botez.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local PAPER = Look.Paper
local HERS = Props.HERS

-- A thumb on her chest: me. Then somebody stands there who sees that differently.
local COMES, SHOVES = 0.5, 0.95

local function meFirst(stage: Stage)
	Props.join(stage)
	Props.awake(stage, false)
	stage:Pose(1, "MeFirst", { Fade = 0.1 })
	stage:Pose(HERS, "PushesPast", { At = COMES - 0.4, Fade = 0, Mirror = true, Speed = 1.3 })
	stage:Sound("SmallClap", COMES)
	stage:Sound("Shove", SHOVES)
	stage:Rim(1, Props.colorOf(stage, HERS), { Side = 1, At = COMES })
	stage:Rim(HERS, Props.colorOf(stage, 1), { Side = -1 })
	stage:Grade(Props.Evening)
	stage:Shake(SHOVES, Vector3.new(0.12, 0.05, 0), 0.18, 2)
	Props.wind(stage, Vector3.new(3, 0, 5))
	Props.column(stage, COMES, Vector3.new(2.7, 0, 0.4), Props.colorOf(stage, HERS))
	stage:Each(function(t)
		if not stage.Close then
			return
		end
		local u = Look.smooth((t - SHOVES + 0.1) / 0.3)
		stage:Place(HERS, if t < COMES then Props.AWAY else CFrame.new(2.7 - 0.6 * u, 0, 0.4 - 1.5 * u))
		stage:Place(1, CFrame.new(-0.7 * u, 0, 0.5 * u))
	end)
	Props.sparks(stage, Vector3.new(0, 4, 0), Vector3.new(0.6, 1, 0), PAPER)
end

-- Nose to nose, one half of the picture each; turned to the lens as far as a quarrel allows.
local OPEN = math.rad(60)

local function noMe(stage: Stage)
	Props.join(stage)
	stage:World("Halves")
	stage:Sound("Bicker")
	stage:Sound("Bicker", 0.55)
	stage:Pose(1, "Argues", { Fade = 0, Speed = 1.2 })
	stage:Pose(HERS, "Argues", { Fade = 0, From = 0.6, Speed = 1.2, Mirror = true })
	Props.rims(stage, 0.12)
	Props.wind(stage, Vector3.new(0, 0, 6))
	stage:Each(function()
		if stage.Close then
			stage:Place(1, CFrame.new(-0.15, 0, 0) * CFrame.Angles(0, -OPEN, 0))
			stage:Place(HERS, CFrame.new(2.75, 0, 0) * CFrame.Angles(0, OPEN, 0))
		end
	end)
	stage:Draw(0, stage.Seconds, Marks.lines(Color3.fromRGB(26, 17, 40), { Inner = 1.2, Wide = 0.03, Count = 30 }))
end

-- Frames of the pose Shoulders: a look at each other until 26, both guards up at 38.
local TOGETHER = 38 / 60

local function bothOfUs(stage: Stage)
	Props.join(stage)
	Props.awake(stage, false)
	stage:Pose(1, "Shoulders", { Fade = 0 })
	stage:Pose(HERS, "Shoulders", { Fade = 0, Mirror = true })
	stage:Sound("Rises", 0.05)
	stage:Sound("BigClap", TOGETHER - 0.03)
	stage:Sound("Cheer", TOGETHER + 0.1)
	stage:Shake(TOGETHER, Vector3.new(0, 0.3, 0), 0.3, 4)
	stage:Grade(Props.Evening)
	Props.rims(stage, 0.1)
	Props.sideBySide(stage, CFrame.new(0.4, 0, 0), 1.9)
	Air.shock(stage, TOGETHER, Vector3.new(1.3, 0.3, 0), 22, PAPER, 0.4)
	Air.dust(stage, TOGETHER, Vector3.new(1.3, 0, 0), 7, { Count = 18 })
	Props.ring(stage, TOGETHER, Vector3.new(1.3, 0, 0), 2.4, 15, 1.6, 0.55)
	Props.ring(stage, TOGETHER + 0.08, Vector3.new(1.3, 0, 0), 2, 6, 2.8, 0.6, Props.colorOf(stage, HERS))
	Props.wind(stage, function(t)
		return if t < TOGETHER then Vector3.new(0, 0, 4) else Vector3.new(4, 30 * math.exp(-(t - TOGETHER) * 3), 10)
	end)
	Props.sparks(stage, Vector3.new(1.3, 4, 0), Vector3.new(0, 7, 0), PAPER, TOGETHER)
	stage:Once(TOGETHER, function()
		Fx.squares(CFrame.lookAlong(stage.Origin.Position + Vector3.new(0, 2, 0), Vector3.yAxis), 18, 20, Look.Pink)
	end)
	local lit = false
	stage:Each(function(t)
		if t >= TOGETHER and not lit then
			lit = true
			Props.awake(stage, true)
		end
	end)
end

return { ["Me first"] = meFirst, ["No, me"] = noMe, ["Both of us"] = bothOfUs }
