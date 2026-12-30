--!strict
-- King Toss, shot by shot. The king flies through the world for everybody.

local Bystanders = require("../../../Scenes/Bystanders")
local Air = require("../../../Scenes/Air")
local Animator = require("../../../Anim/Animator")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Costumes = require("../../../Model/Costumes")
local Fx = require("../../../Fx/Fx")
local HeroHand = require("../../../Model/HeroHand")
local Impacts = require("./Impacts")
local Kings = require("./Kings")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Pieces = require("../../../Model/Pieces")
local Props = require("./Props")
local Quality = require("../../../Fx/Quality")

type Stage = ClientTypes.Stage

local MINT, AMBER, PAPER = Look.Mint, Look.Amber, Look.Paper
local SKIN, SLEEVE = Color3.fromRGB(236, 196, 160), Color3.fromRGB(24, 28, 38)
local LANDS = CFrame.new(0, 0, -24) -- where the king comes down
local CROWD, APART, ROW = 7, 3.4, -28 -- how many watch, and where they stand
local FULL, SHORT = 0.8, 0.4 -- seconds into "Into the crowd": the king lands and the damage with it

-- Wooden figures, made while the first shots run, so that nothing stutters when they are needed.
local function invite(stage: Stage)
	if stage.Memory.Crowd or not stage.Close then
		return
	end
	local crowd: { Model } = {}
	stage.Memory.Crowd = crowd
	local folder = Instance.new("Folder")
	folder.Parent = stage.Folder.Parent
	stage.SceneMaid:Add(folder)
	task.spawn(function()
		for i = 1, if Quality.limits().Detail < 0.6 then CROWD - 2 else CROWD do
			local figure = Costumes.mannequin("Dummy")
			if not folder.Parent then
				figure:Destroy()
				return
			end
			figure:PivotTo(CFrame.new(0, -400, 0))
			figure.Parent = folder
			crowd[i] = figure
		end
	end)
end

local KICKS_AT = 0.24

-- The last kick: into the steps of the wind-up, three pictures, and the body gives way.
local function mate(stage: Stage)
	Bystanders.clear(stage)
	invite(stage)
	stage:Impact(KICKS_AT, Impacts.kick(1, "LeftFoot", 14))
	stage:Strike(1, "Increment", KICKS_AT, { Fade = 0 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.3 })
	stage:Pose(2, "Struck", { At = KICKS_AT, Fade = 0, From = 0.08, Speed = 0.6 })
	stage:Twos(0, KICKS_AT - 0.05)
	stage:Smear(1, "LeftFoot", KICKS_AT - 0.07, 0.16, MINT)
	stage:Rim(1, MINT, { Side = -1 })
	stage:Rim(2, AMBER, { Side = 1 })
	stage:Shake(KICKS_AT, Vector3.new(0.45, 0.15, 0), 0.3, 5)
	stage:Grade(Props.Dusk)
	stage:Sound("SceneSlap", KICKS_AT)
	stage:Sound("SceneTick")
	Air.dust(stage, KICKS_AT, Vector3.new(0, 0, -4.6), 4, { Way = Vector3.new(0, 0.05, -1), Count = 16 })
	Air.motes(
		stage,
		Vector3.new(0, 4, -3),
		Vector3.new(12, 7, 10),
		{ Color = MINT, Glow = true, Count = 26, Size = 0.08 }
	)
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -5 - 1.6 * Props.smooth((t - KICKS_AT) / 0.25)) * CFrame.Angles(0, math.pi, 0))
	end)
end

local TABLE = 2.52 -- its top
local GRIPS = 0.36 -- seconds until the fingers are shut
local PULLS = 0.5 -- and until it leaves its square
local KING = 1.05
local SQUARE = 0.45
local LEFT = {
	{ Kind = "Queen", X = 1, Z = 1, High = 0.86 },
	{ Kind = "Rook", X = -2, Z = 1, High = 0.6 },
	{ Kind = "Knight", X = 2, Z = -1, High = 0.66 },
	{ Kind = "Pawn", X = -1, Z = 2, High = 0.5 },
	{ Kind = "Pawn", X = -3, Z = -1, High = 0.5 },
	{ Kind = "Rook", X = 2, Z = -4, High = 0.6 }, -- right before the lens
}
-- The wrist, seen from the foot of the king, when the fingers are at its neck.
local GRIP = CFrame.new(0.42, 1.38, 0.98) * Build.turn(-36, 0, 0)

local function heTakesIt(stage: Stage)
	invite(stage)
	stage:World("Table")
	stage:Pose(1, "TakesKing")
	stage:Sound("SceneTakesKing", GRIPS)
	if not stage.Close then
		return
	end
	stage:Shake(GRIPS, Vector3.new(0, 0.09, 0), 0.2, 2)
	stage:Draw(GRIPS, 0.1, Marks.lines(PAPER, { Inner = 1.1, Wide = 0.04, Count = 40 }))
	stage:Grade({ Contrast = 0.08 })
	stage:Focus(3.4, 0.9, 0.7, 0.7)
	Air.motes(
		stage,
		Vector3.new(0, 3.8, 0),
		Vector3.new(5, 3, 5),
		{ Count = 34, Size = 0.035, Color = PAPER, Glow = true }
	)
	local board = Pieces.prop("Board", 4, { Color = Color3.fromRGB(70, 88, 92), Trim = PAPER })
	board:PivotTo(stage.Origin * CFrame.new(0, TABLE, 0))
	board.Parent = stage.Folder
	stage.Maid:Add(board)
	-- What is left of the game: his pieces stand round a king that has nowhere to go.
	for _, one in LEFT do
		local piece = Pieces.piece(one.Kind, one.High, { Color = PAPER, Trim = MINT })
		piece:PivotTo(stage.Origin * CFrame.new(one.X * SQUARE + 0.22, TABLE + 0.25, one.Z * SQUARE + 0.22))
		piece.Parent = stage.Folder
		stage.Maid:Add(piece)
	end
	local king = Kings.of(stage, KING)
	stage.Maid:Add(king)
	local hand = HeroHand.new(SKIN, SLEEVE)
	hand.Model:ScaleTo(1.25)
	hand.Model.Parent = stage.Folder
	stage.Maid:Add(hand.Model)
	local foot = stage.Origin * CFrame.new(-0.25, TABLE + 0.25, -0.25)
	stage:Each(function(t)
		-- Hangs over it, spread, and then it is shut.
		local comes = 0.35 * Props.smooth(t / 0.22) + 0.65 * Props.falls((t - 0.24) / (GRIPS - 0.24))
		local lifts = Props.over((t - PULLS) / 0.24) * 1.1
		if t < PULLS then
			lifts = 0
		end
		local up = CFrame.new(0, 1.3 * lifts, 0.5 * lifts) * Build.turn(-16 * lifts, 0, 0)
		king:PivotTo(foot * up)
		hand:Pose("Pinch", comes)
		hand.Model:PivotTo(foot * up * CFrame.new(0.5 * (1 - comes), 1.5 * (1 - comes), 1.3 * (1 - comes)) * GRIP)
	end)
end

local THROWS = 13 / 60 -- in his pose

local function up(stage: Stage)
	invite(stage)
	stage:World("Stand")
	stage:Pose(1, "OverShoulder")
	stage:Sound("SceneTurns", THROWS)
	stage:Twos(0, THROWS - 0.06)
	stage:Smear(1, "RightHand", THROWS - 0.05, 0.14, MINT)
	stage:Rim(1, PAPER, { Side = 1 })
	stage:Whip(THROWS + 0.03, 0.16, 90)
	stage:Shake(THROWS, Vector3.new(0, 0.2, 0), 0.2, 3)
	stage:Grade({ Contrast = 0.25, Brightness = -0.08, TintColor = Color3.fromRGB(196, 226, 232) })
	stage:Draw(THROWS + 0.16, 0.45, Marks.lines(PAPER, { Inner = 0.95, Wide = 0.035, Count = 34 }))
	local king = Kings.of(stage, 2.3)
	stage.Maid:Add(king)
	stage:Each(function(t)
		local since = t - THROWS
		local held = stage.Origin * CFrame.new(0.85, 2.3, -1.7)
		if since < 0 then
			king:PivotTo(held * CFrame.new(0.2 * t, 3 * math.max(0, t - 0.12) * 9, 0))
		else
			king:PivotTo(
				stage.Origin
					* CFrame.new(1.1 - since, 6.4 + 17 * since - 8 * since * since, 0.4 + 7 * since)
					* CFrame.Angles(since * 17, 0, since * 5)
			)
		end
	end)
end

local function intoTheCrowd(stage: Stage)
	invite(stage)
	stage:World("Stand")
	stage:Pose(1, "StrollsIn")
	stage:Pose(2, "GetUp", { Speed = 0 })
	local hitsAt = if stage.Short then SHORT else FULL
	stage:Impact(hitsAt, Impacts.landing(LANDS.Position, 1.1))
	stage:Rim(1, MINT, { Side = -1, Width = 0.08 })
	stage:Shake(hitsAt, Vector3.new(0, 0.5, 0), 0.5, 3)
	stage:Grade({ Contrast = 0.22, Brightness = -0.07, TintColor = Color3.fromRGB(206, 232, 236) })
	stage:Focus(28, 26, 0.2)
	Air.shatter(stage, hitsAt, LANDS.Position, 5, { Hang = 0.4, Color = PAPER })
	Air.dust(stage, hitsAt, LANDS.Position, 12, { Count = 30, Size = 1.6, Seconds = 1, Up = 0.6 })
	Air.shock(stage, hitsAt, LANDS.Position + Vector3.new(0, 0.4, 0), 26, MINT)
	Air.motes(
		stage,
		Vector3.new(0, 4, 4),
		Vector3.new(14, 8, 14),
		{ Color = PAPER, Glow = true, Count = 30, Size = 0.06, Wind = Vector3.new(0, 0.6, 5) }
	)
	stage:Sound("SceneCatch", hitsAt)
	stage:Sound("SceneCheer", hitsAt + 0.12)
	local king = Kings.of(stage, if stage.Close then 3.4 else 1.6)
	stage.Maid:Add(king)
	local crowd = (stage.Memory.Crowd or {}) :: { Model }
	stage.Maid:Add(function()
		for _, figure in crowd do
			figure:PivotTo(CFrame.new(0, -400, 0))
		end
	end)
	local landed = false
	stage:Each(function(t)
		local since = t - hitsAt
		local spot = stage.Origin * LANDS
		if since < 0 then
			local left = -since / FULL
			king:PivotTo(
				spot
					* CFrame.new(3 * left, 46 * left + 1, 10 * left)
					* CFrame.Angles(left * 16, 0, left * 5)
					* CFrame.new(0, -1.2, 0)
			)
		else
			-- One bounce, and it stands. It would.
			local bounce = math.clamp(since / 0.34, 0, 1)
			king:PivotTo(spot * CFrame.new(0, 9 * bounce * (1 - bounce), 0) * CFrame.Angles(0, 0, (1 - bounce) * 0.5))
			if not landed then
				landed = true
				Fx.impact(
					CFrame.lookAlong(spot.Position + Vector3.new(0, 1, 0), Vector3.yAxis),
					if stage.Close then "Heavy" else "Medium",
					MINT
				)
				Fx.crack(spot.Position, 7)
				Fx.squares(CFrame.lookAlong(spot.Position, Vector3.yAxis), 26, 26, AMBER)
			end
		end
		for i, figure in crowd do
			local place = stage.Origin
				* CFrame.new((i - (#crowd + 1) / 2) * APART, 0, ROW)
				* CFrame.Angles(0, math.pi, 0)
			local own = since - 0.06 - math.abs(i - (#crowd + 1) / 2) * 0.03
			local jump = if own > 0 then math.abs(math.sin(own * 11 + i)) * 1.1 else 0
			figure:PivotTo(place * CFrame.new(0, 3 + jump, 0))
			if own > 0 then
				Animator.apply(figure, "Dummy", "ThrowsArms", math.min(own * 1.4, 0.4))
			else
				Animator.apply(figure, "Dummy", "LookUp", 0.3 + t * 0.4)
			end
		end
	end)
end

-- The stand was somewhere else. The way back to the player's own view begins here, in front of him.
local function handBack(stage: Stage)
	if stage.Close then
		local eye = stage.Origin * Vector3.new(2.2, 4.4, -7.5)
		workspace.CurrentCamera.CFrame = CFrame.lookAt(eye, stage.Origin * Vector3.new(0, 4.2, 0))
	end
end

return {
	Mate = mate,
	["He takes it"] = heTakesIt,
	Up = up,
	["Into the crowd"] = intoTheCrowd,
	["Hand back"] = handBack,
}
