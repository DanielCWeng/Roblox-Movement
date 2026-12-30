--!strict
-- Resign, shot by shot. The table, the slam and what flies are in the world for everybody. docs/v3/scenes/magnus.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Marble = require("../Marble")
local Pieces = require("../../../Model/Pieces")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local TABLE_TALL, AHEAD = 2.45, 3.6
local PALE = Color3.fromRGB(238, 230, 212)
local KINDS = { "Pawn", "Knight", "Pawn", "Bishop", "Rook", "Pawn", "Queen" }
local LANDS = 0.3 -- seconds into "The slam"; the damage comes with it

-- One piece: where it stood on the table, and how it leaves.
type Flier = { Piece: Model, At: Vector3, Way: Vector3, Spin: Vector3, Turn: number }

local function setTable(stage: Stage, count: number): (Marble.Table, { Flier })
	local board = Marble.table(TABLE_TALL, stage.Maid)
	local random = Random.new(1843)
	local fliers: { Flier } = {}
	for i = 1, count do
		local side = if i % 2 == 0 then 1 else -1
		local x, z = random:NextNumber(-1.9, 1.9), side * random:NextNumber(0.5, 1.9)
		local piece = Pieces.piece(KINDS[i % #KINDS + 1] :: any, random:NextNumber(0.8, 1.15), {
			Color = if side > 0 then Marble.Ivory else Marble.Lacquer,
			Trim = Marble.Gold,
			Detail = 0.5,
		})
		fliers[i] = {
			Piece = Props.put(stage, piece),
			At = Vector3.new(x, TABLE_TALL, z),
			Way = Vector3.new(
				x * 3 + random:NextNumber(-3, 3),
				random:NextNumber(9, 20),
				z * 3 + random:NextNumber(-4, 4)
			),
			Spin = Vector3.new(random:NextNumber(-7, 7), random:NextNumber(-4, 4), random:NextNumber(-7, 7)),
			Turn = random:NextNumber(0, 6),
		}
	end
	return board, fliers
end

-- `now` seconds after the fist. The pull of the ground is left out: that is what "They hang" is about.
local function fly(fliers: { Flier }, at: CFrame, now: number)
	for _, one in fliers do
		-- Off like a shot, and then slower and slower.
		local far = 0.42 * (1 - math.exp(-now * 6))
		one.Piece:PivotTo(
			at
				* CFrame.new(one.At + one.Way * far)
				* CFrame.Angles(one.Spin.X * far, one.Turn + one.Spin.Y * far, one.Spin.Z * far)
		)
	end
end

local function theMove(stage: Stage)
	stage:World("Grey")
	stage:Pose(1, "LastMove", { Fade = 0 })
	stage:Pose(2, "Stare", { From = 0.1, Speed = 0.3 })
	stage:Face(2, "Shock")
	stage:Rim(1, PALE, { Side = -1 })
	stage:Rim(2, PALE, { Side = 1 })
	stage:Grade({ Saturation = -0.6, Contrast = 0.2, Brightness = -0.05 })
	stage:Focus(4.6, 2.5, 0.6)
	stage:Whip(0.36, 0.16, 180)
	stage:Sound("SceneTok", 0.13)
	Air.motes(
		stage,
		Vector3.new(0, 4, -3.5),
		Vector3.new(9, 6, 10),
		{ Wind = Vector3.new(0.2, 0.15, 0.1), Color = PALE, Size = 0.08 }
	)
	local at = Props.feet(stage) * CFrame.new(0, 0, -AHEAD)
	local board, fliers = setTable(stage, 14)
	board.Place(at)
	fly(fliers, at, 0)
end

local SLAM_FEET = CFrame.new(0, 0, 1.2) -- as in Scenes

local function theSlam(stage: Stage)
	stage:World("Dark")
	stage:Hold(LANDS - 0.03, 0.12) -- the fist is up there, and nobody breathes
	stage:Impact(LANDS, Impacts.slam({ Of = 1, Part = "RightHand" }))
	stage:Strike(1, "Slams", LANDS, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "Struck", { At = LANDS })
	stage:Twos(0, LANDS - 0.06)
	stage:Rim(1, PALE, { Side = 1 })
	stage:Shake(LANDS, Vector3.new(0, 0.6, 0), 0.4, 3)
	stage:Sound("SceneSlam", LANDS)
	Air.motes(
		stage,
		Vector3.new(0, 4, -2),
		Vector3.new(9, 7, 9),
		{ Wind = Vector3.new(0, 2.5, 0), Color = PALE, Size = 0.1 }
	)
	Air.shatter(stage, LANDS, Vector3.new(0, 0, -2.4), 4.6, { Color = PALE, Lift = 4 })
	local at = Props.feet(stage, SLAM_FEET) * CFrame.new(0, 0, -AHEAD)
	local board, fliers = setTable(stage, 18)
	local hit = false
	stage:Each(function(t)
		local now = t - LANDS
		if now < 0 then
			board.Place(at)
			fly(fliers, at, 0)
			return
		end
		board.Split(at, Props.out(now / 0.16))
		fly(fliers, at, now)
		if not hit then
			hit = true
			Marble.thud(at, 11)
			Fx.crack(at.Position, 12)
			Fx.debris(at.Position + Vector3.new(0, 2, 0), 18, 30)
			Marble.dust(at.Position + Vector3.new(0, 2.6, 0), 12, 4)
			for i = 0, 7 do
				local way = (at.Rotation * CFrame.Angles(0, math.rad(45 * i + 12), 0)).LookVector
				Marble.line(at.Position + way * 2.4, at.Position + way * 15, 0.22, 1, Marble.Ivory)
			end
		end
	end)
end

local SLOW = 0.1
local CLEAR = 6 -- studs up

local function theyHang(stage: Stage)
	if not stage.Short then
		stage:World("Dark") -- in the short one the camera goes home from here, and that has to be a place on the map
	end
	stage:Pose(1, "Slams", { From = 0.45, Speed = SLOW, Fade = 0 })
	stage:Pose(2, "Struck", { From = 0.12, Speed = SLOW, Fade = 0 })
	if stage.Close and stage.Short then
		Fx.tint("Scene", { Saturation = -0.75, Brightness = -0.05 }, 0.05)
	end
	stage:Sound("SceneGlass")
	stage:Rim(1, PALE, { Side = -1 })
	stage:Rim(2, Marble.Gold, { Side = -1 })
	stage:Focus(12, 7, 0.45, 0.35)
	Air.motes(
		stage,
		Vector3.new(0, 5, -3),
		Vector3.new(18, 10, 18),
		{ Wind = Vector3.new(0.1, 0.3, 0), Color = PALE, Count = 60, Size = 0.11 }
	)
	local at = Props.feet(stage, SLAM_FEET) * CFrame.new(0, 0, -AHEAD)
	local board, fliers = setTable(stage, if stage.Close then 34 else 18)
	local random = Random.new(27)
	local hangs: { CFrame } = {}
	for i, one in fliers do
		-- From close to the lens to far behind them, all round.
		local x, y, z = random:NextNumber(-9, 7), random:NextNumber(0.6, 9.4), random:NextNumber(-10, 9)
		if x > -3 and y < CLEAR and (math.abs(z + 6.6) < 2.6 or math.abs(z - 2.6) < 2.6) then
			y += CLEAR -- nothing in front of either of them
		end
		hangs[i] = at * CFrame.new(x, y, z) * CFrame.Angles(one.Spin.X, one.Turn, one.Spin.Z)
		if stage.Close then
			one.Piece:ScaleTo(random:NextNumber(1, 1.7))
		end
	end
	stage:Each(function(t)
		board.Split(at, 1)
		if not stage.Close then
			fly(fliers, at, 0.3 + t * SLOW * 2)
			return
		end
		for i, one in fliers do
			-- Still turning, each at its own pace, like something under glass.
			one.Piece:PivotTo(hangs[i] * CFrame.new(0, 0.25 * t, 0) * CFrame.Angles(0.5 * t, (i % 3 - 1) * 0.7 * t, 0))
		end
	end)
end

------------------------------------------------------------------------------------------------
-- The king tips
------------------------------------------------------------------------------------------------

local KING_TALL = 2.6
local RAINS, TIPS, DOWN = 0.3, 0.34, 0.62 -- seconds
local VICTIM_DOWN = 0.5

local function theKingTips(stage: Stage)
	stage:World("Dark")
	stage:Pose(2, "Struck", { From = 0.15, Fade = 0 })
	stage:Pose(2, "GetUp", { At = VICTIM_DOWN, Speed = 0.05 })
	stage:Pose(1, "Regrets")
	stage:Impact(DOWN, { Impacts.resigns(Vector3.new(0, 0.2, -AHEAD)) })
	stage:Shake(DOWN, Vector3.new(0, 0.16, 0), 0.2, 1)
	stage:Focus(6.5, 2.5, 0.7)
	stage:Sound("SceneRain")
	stage:Sound("SceneTok", DOWN)
	local victim = stage.Cast[2]
	local color = if victim then victim.Character.Colors.Main else nil
	local foot = Props.feet(stage) * CFrame.new(0, 0.12, -AHEAD)
	local king = Props.put(
		stage,
		Pieces.piece("King", KING_TALL, {
			Color = if color then Color3.fromRGB(color[1], color[2], color[3]) else Marble.Ivory,
			Trim = Marble.Gold,
		})
	)
	local _, fliers = setTable(stage, 26)
	local random = Random.new(12)
	local lands: { Vector3 } = {}
	for i in fliers do
		local turn = random:NextNumber(0, math.pi * 2)
		local far = random:NextNumber(1.9, 6.5)
		lands[i] = Vector3.new(math.cos(turn) * far, 0.25, math.sin(turn) * far)
	end
	stage:Each(function(t)
		for i, one in fliers do
			local late = (i % 9) * 0.022
			local u = math.clamp((t - late) / (RAINS - 0.1), 0, 1) ^ 2
			local bounce = math.max(0, math.sin(math.clamp((t - late - RAINS + 0.1) / 0.16, 0, 1) * math.pi)) * 0.35
			local lies = CFrame.Angles(math.pi / 2, one.Turn, 0)
			one.Piece:PivotTo(
				foot
					* CFrame.new(lands[i] + Vector3.new(0, 11 * (1 - u) + bounce, 0))
					* (if u >= 1 then lies else CFrame.Angles(t * one.Spin.X, one.Turn, t * one.Spin.Z))
			)
		end
		-- It stands. It wobbles, once this way and once that way. It has made up its mind.
		local wobble = math.sin(t * 24) * 5 * Props.smooth(t / 0.12) * (1 - Props.smooth((t - TIPS + 0.08) / 0.1))
		local falls = math.clamp((t - TIPS) / (DOWN - TIPS), 0, 1)
		local angle = 90 * falls * falls * falls
		if t > DOWN then
			angle -= 7 * math.abs(math.sin((t - DOWN) * 24)) * math.exp(-(t - DOWN) * 12)
		end
		local edge = KING_TALL * 0.2
		king:PivotTo(
			foot
				* CFrame.Angles(0, math.rad(-62), 0)
				* CFrame.Angles(0, 0, math.rad(wobble))
				* CFrame.new(0, 0, -edge)
				* CFrame.Angles(-math.rad(angle), 0, 0)
				* CFrame.new(0, 0, edge)
		)
	end)
end

local function sorry(stage: Stage)
	stage:Pose(1, "Sorry")
	stage:Rim(1, PALE, { Side = 1 })
	stage:Grade({ Saturation = -0.3, Contrast = 0.1 })
	Air.motes(stage, Vector3.new(0, 4, -2), Vector3.new(12, 8, 12), { Wind = Vector3.new(0.3, -0.5, 0), Count = 44 })
	stage:Sound("SceneCough", 0.08)
	local board = Marble.table(TABLE_TALL, stage.SceneMaid)
	board.Split(Props.feet(stage) * CFrame.new(0, 0, -AHEAD) * CFrame.Angles(0, 0.3, 0), 1)
	stage.Memory.Broken = board
end

local function handBack(stage: Stage)
	Fx.tint("Scene", nil, stage.Seconds * 0.6)
	local board = stage.Memory.Broken :: Marble.Table?
	if board then
		-- Nobody has to climb over it.
		local at = Props.feet(stage) * CFrame.new(0, 0, -AHEAD) * CFrame.Angles(0, 0.3, 0)
		stage:Each(function(t)
			board.Split(at * CFrame.new(0, -3 * Props.smooth(t / stage.Seconds), 0), 1)
		end)
	end
end

return {
	["The move"] = theMove,
	["The slam"] = theSlam,
	["They hang"] = theyHang,
	["The king tips"] = theKingTips,
	Sorry = sorry,
	["Hand back"] = handBack,
}
