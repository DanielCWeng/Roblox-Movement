--!strict
-- Its signature cuts, a second or two each. When they play: server/Fight/Cuts. docs/v3/scenes/pigeon.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Flock = require("../Flock")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")
local Props = require("./Props")
local TablePieces = require("../../../Model/TablePieces")

type Stage = ClientTypes.Stage

local WHITE, BLACK = Color3.fromRGB(240, 232, 214), Color3.fromRGB(58, 50, 60)
local BEHIND = CFrame.new(0, 0, -400)

------------------------------------------------------------------------------------------------
-- Strike: every last piece
------------------------------------------------------------------------------------------------

local CLAPS = 0.5
local BACK_RANK = { "Rook", "Knight", "Bishop", "Queen", "King", "Bishop", "Knight", "Rook" }

local function allThirtyTwo(stage: Stage)
	stage:Strike(1, "EveryLastPiece", CLAPS, { Fade = 0 })
	stage:Pose(2, "LookUp", { Fade = 0 })
	stage:Pose(2, "Struck", { At = CLAPS, Fade = 0, Speed = 0.6 })
	stage:Face(2, "Shock")
	stage:Impact(CLAPS, Impacts.blow({ Of = 2, Part = "UpperTorso" }, 8))
	stage:Twos(0, CLAPS - 0.08)
	stage:Rim(1, Look.Orange, { Side = 1 })
	stage:Grade(Props.Morning)
	stage:Smear(1, "LeftHand", CLAPS - 0.06, 0.2, Look.Pale)
	stage:Smear(1, "RightHand", CLAPS - 0.06, 0.2, Look.Pale)
	stage:Shake(CLAPS, Vector3.new(0.45, 0.2, 0), 0.4, 5)
	stage:Sound("Gather", 0.02)
	stage:Sound("AllFall", CLAPS)
	Air.dust(stage, CLAPS, Vector3.new(0, 0, -7), 8, { Count = 20, Way = Vector3.new(0, 0.1, -1) })
	Air.shock(stage, CLAPS, Vector3.new(0, 4, -2.4), 8, Look.Paper, 0.22, CFrame.Angles(math.pi / 2, 0, 0))
	Props.feathers(stage, Vector3.new(0, 4, -6), Vector3.new(0, 1, -8), CLAPS)
	Props.tail(stage, function(t)
		return 1, if t < CLAPS then 30 else 4
	end)
	stage:Each(function(t)
		local after = Props.out((t - CLAPS) / 0.6)
		stage:Place(1, CFrame.new(0, 0, -0.8 * Props.smooth(t / CLAPS)))
		stage:Place(2, CFrame.new(0, 1.6 * after * (1.25 - after), -6.4 - 7.4 * after) * Props.FACING)
	end)
	if not stage.Close then
		return
	end
	-- They stand up round it, white on one side and black on the other, and then they are all in one place.
	local random = Random.new(32)
	for i = 0, 31 do
		local light, pawn = i < 16, i % 16 >= 8
		local kind = if pawn then "Pawn" else BACK_RANK[i % 8 + 1]
		local model = Props.put(
			stage,
			TablePieces.new(
				kind,
				if pawn then 1.1 else 1.6,
				if light then WHITE else BLACK,
				if light then Look.Crust else Look.Grey
			)
		)
		local side = if light then -1 else 1
		local a = (i % 8 + 0.5) / 8 * math.pi
		local far = if pawn then 3.6 else 5
		local up = Vector3.new(side * math.sin(a) * far, 4.2 + math.cos(a) * far * 0.9, 1.4)
		local from = Vector3.new(up.X * 1.3, -2, 2.5)
		local spread = Vector3.new(random:NextNumber(-2.4, 2.4), random:NextNumber(1, 6.4), -7)
		local way = Vector3.new(spread.X * 1.6, random:NextNumber(1, 7), -random:NextNumber(12, 26))
		local spin = random:NextUnitVector() * random:NextNumber(5, 14)
		local late = i % 8 * 0.015
		stage:Each(function(t)
			local at, turned
			if t < CLAPS - 0.05 then
				at = from:Lerp(up, Props.out((t - late) / 0.3)) + Vector3.new(0, math.sin(t * 9 + i) * 0.12, 0)
				turned = 0.1
			elseif t < CLAPS + 0.05 then
				at, turned = up:Lerp(spread, (t - CLAPS + 0.05) / 0.1), 0.2
			else
				turned = t - CLAPS
				at = spread + way * turned
				at = Vector3.new(at.X, math.max(0.3, at.Y - 26 * turned * turned), at.Z)
			end
			model:PivotTo(
				stage.Origin * CFrame.new(at) * CFrame.Angles(spin.X * turned, spin.Y * turned, spin.Z * turned)
			)
		end)
	end
end

------------------------------------------------------------------------------------------------
-- Answer: they hit it as hard as they could. It breathes in
------------------------------------------------------------------------------------------------

local MEETS, BOUNCES = 0.4, 0.52

local function chestOut(stage: Stage)
	stage:Pose(1, "ChestOut", { Fade = 0 })
	stage:Strike(2, "M1_2", MEETS, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "SlidesBack", { At = BOUNCES, Fade = 0.04 })
	stage:Face(2, "Fierce")
	stage:Face(2, "Shock", BOUNCES)
	stage:Impact(MEETS, Impacts.blow({ Of = 2, Part = "RightHand" }, 0))
	stage:Twos(0, MEETS - 0.06)
	stage:Rim(1, Look.Orange, { Side = 1 })
	stage:Grade(Props.Morning)
	stage:Focus(7, 5, 0.4)
	stage:Shake(MEETS, Vector3.new(0.1, 0.05, 0), 0.14, 2)
	stage:Shake(BOUNCES, Vector3.new(-0.25, 0.1, 0), 0.24, -3)
	stage:Sound("Boing", BOUNCES - 0.02)
	Air.shock(stage, BOUNCES, Vector3.new(0, 3.6, -1.6), 4, Look.Paper, 0.2, CFrame.Angles(math.pi / 2, 0, 0))
	Props.feathers(stage, Vector3.new(0, 4, -1), Vector3.new(0, 0.6, -2), BOUNCES)
	Props.tail(stage, function(t)
		return if t > BOUNCES then 0.9 else 0.3, if t > BOUNCES then 20 else -26
	end)
	stage:Each(function(t)
		local gone = Props.out((t - BOUNCES) / 0.5)
		-- The whole bird gives by a hand's width, and takes it back.
		local gives = if t < BOUNCES
			then 0.35 * Props.smooth((t - MEETS) / 0.12)
			else 0.35 * math.exp(-(t - BOUNCES) * 7) * math.cos((t - BOUNCES) * 30)
		stage:Place(1, CFrame.new(0, 0, if t < MEETS then 0 else gives))
		stage:Place(2, CFrame.new(0, 1.2 * gone * (1 - gone), -4.8 - 5.4 * gone) * Props.FACING)
	end)
end

------------------------------------------------------------------------------------------------
-- LastHit: it sits down
------------------------------------------------------------------------------------------------

local LEAVES, SITS = 0.46, 0.68
local UNDER = -4

local function everything(stage: Stage)
	stage:Pose(1, "Entrance", { Fade = 0, Speed = 24 / 60 / SITS })
	stage:Pose(1, "Brood", { At = SITS + 0.06, Fade = 0.1 })
	stage:Face(1, "Smug", SITS + 0.06)
	stage:Pose(2, "LookUp", { Fade = 0 })
	stage:Pose(2, "Frozen", { At = SITS, Fade = 0 })
	stage:Face(2, "Shock")
	stage:Impact(SITS, Impacts.blow({ Of = 2, Part = "UpperTorso" }, -90))
	stage:Rim(1, Look.Orange, { Side = -1 })
	stage:Grade(Props.Morning)
	stage:Shake(SITS, Vector3.new(0.15, 0.6, 0), 0.4, 4)
	stage:Sound("Flap", 0.05)
	stage:Sound("Flap", 0.24)
	stage:Sound("Squash", SITS)
	stage:Sound("CooShort", SITS + 0.3)
	Air.dust(stage, SITS, Vector3.new(0, 0, UNDER), 8, { Count = 12, Way = Vector3.new(-1, 0.1, 0.4) })
	Air.shock(stage, SITS, Vector3.new(0, 0.3, UNDER), 15, Look.Paper, 0.3)
	Air.shatter(stage, SITS, Vector3.new(-0.6, 0, UNDER), 3.4, { Hang = 0.12, Count = 9 })
	Props.feathers(stage, Vector3.new(0, 3, UNDER), Vector3.new(0, 3, 0), SITS)
	Props.tail(stage, function(t)
		return if t < SITS then 1 else 0.4, if t < SITS then 26 else -10
	end)
	stage:Each(function(t)
		local up = 5 + 1 * math.sin(math.min(1, t / LEAVES) * math.pi * 0.7)
		if t > LEAVES then
			local u = math.min(1, (t - LEAVES) / (SITS - LEAVES))
			up += (0.9 - up) * u * u
		end
		local settles = if t > SITS then 0.35 * math.exp(-(t - SITS) * 8) * math.cos((t - SITS) * 26) else 0
		stage:Place(1, CFrame.new(0, math.max(0.6, up - settles), UNDER))
		-- Flat on their back under it, the feet looking out.
		stage:Place(
			2,
			if t < SITS
				then CFrame.new(0, 0, UNDER) * Props.FACING
				else CFrame.new(-2.2, 0.55, UNDER) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(
					math.pi / 2,
					0,
					0
				)
		)
	end)
end

------------------------------------------------------------------------------------------------
-- Entrance, Victory and Defeat
------------------------------------------------------------------------------------------------

local LANDS = 0.4

local function wasStanding(stage: Stage)
	stage:Pose(1, "Entrance", { Fade = 0 })
	stage:Sound("Flap", 0.02)
	stage:Sound("Flap", 0.2)
	stage:Sound("Lands", LANDS)
	stage:Sound("KingTips", LANDS + 0.1)
	stage:Shake(LANDS, Vector3.new(0, 0.3, 0), 0.24, 3)
	stage:Rim(1, Look.Orange, { Side = 1 })
	stage:Grade(Props.Morning)
	Air.dust(stage, LANDS, Vector3.zero, 6, { Count = 14, Way = Vector3.new(0, 0.1, 1) })
	Props.feathers(stage, Vector3.new(0, 4, 0), Vector3.new(0.6, -1, 0), LANDS)
	Props.tail(stage, function(t)
		return if t < LANDS then 1 else 0.3, if t < LANDS then 24 else -26
	end)
	local king = Props.put(stage, Pieces.piece("King", 4.4, { Color = WHITE }))
	stage:Each(function(t)
		if stage.Close then
			stage:Place(1, CFrame.new(0, 13 * (1 - math.min(1, t / LANDS)) ^ 1.2, 0))
		end
		-- It was the one who was standing there: off it goes to the side, and rolls.
		local since = math.max(0, t - LANDS + 0.03)
		local tips = math.min(1, since / 0.34) ^ 1.6 * math.pi / 2
		local rolls = 3.2 * Props.out((since - 0.3) / 0.7)
		king:PivotTo(
			stage.Origin
				* CFrame.new(
					2 * math.min(1, since / 0.16) + 0.5 * math.sin(tips),
					0.75 * math.sin(tips),
					0.4 + rolls * 0.4
				)
				* CFrame.Angles(0, -0.5, 0)
				* CFrame.Angles(0, 0, -tips)
				* CFrame.Angles(0, rolls, 0)
		)
	end)
end

local function theRecord(stage: Stage)
	stage:Pose(1, "Win", { Fade = 0 })
	stage:Sound("CooLong", 0.35)
	stage:Rim(1, Look.Orange, { Side = -1 })
	stage:Grade(Props.Morning)
	Props.feathers(stage, Vector3.new(0, 5, 0), Vector3.new(0.4, -1.4, 0))
	Props.tail(stage, function(t)
		return 1, 24 + math.sin(t * 9) * 8
	end)
	-- The only ones who came.
	Props.friends(stage, 7, 2.1, "Fine", function(i, t)
		local x = (i - 4) * 2.5
		local at = Vector3.new(x, Flock.Stands * 2.1, 2.8 + math.abs(i - 4) * -0.35)
		local claps = if t > 0.35 + i * 0.03 then Flock.flap(t, i) else nil
		return CFrame.new(at) * CFrame.Angles(0, x * 0.12, 0), claps, Flock.nod(t * 2, i)
	end)
end

local TURNS, TURNED = 1.18, 1.42 -- in the pose Defeat the wing is behind the board

local function historic(stage: Stage)
	stage:Pose(1, "Defeat", { Fade = 0 })
	stage:Sound("HeadTurns", 0.36)
	stage:Sound("Blink", 0.8)
	stage:Sound("SignTurns", TURNS)
	stage:Sound("Applause", 1.75)
	stage:Sound("CooLong", 1.75)
	stage:Rim(1, Look.Orange, { Side = 1 })
	stage:Grade(Props.Morning)
	Props.tail(stage, function(t)
		return if t > 1.7 then 1 else 0.2, if t > 1.7 then 24 + math.sin(t * 9) * 8 else -30
	end)
	local board = Props.sign(stage, Vector3.new(3, 2.3, 0.16), "PIGEON LOST", "PIGEON WON")
	local post = Props.part(stage, "Block", Vector3.new(0.24, 2.6, 0.24), Look.Crust)
	local foot = Props.part(stage, "Block", Vector3.new(1.4, 0.2, 1), Look.Crust)
	local at = Vector3.new(3.4, 0, -0.4)
	post.CFrame = stage.Origin * CFrame.new(at + Vector3.new(0, 1.3, 0.12))
	foot.CFrame = stage.Origin * CFrame.new(at + Vector3.new(0, 0.1, 0.12))
	stage:Each(function(t)
		local since = t - TURNED
		-- Round it goes, a bit too far, and back.
		local turn = Props.smooth((t - TURNS) / (TURNED - TURNS)) * math.pi
			+ (if since > 0 then 0.35 * math.exp(-since * 6) * math.sin(since * 24) else 0)
		board.CFrame = stage.Origin * CFrame.new(at + Vector3.new(0, 3.4, 0)) * CFrame.Angles(0, 0.14 + turn, -0.05)
	end)
	stage:Once(1.72, function()
		for i = -1, 1, 2 do
			Look.crumbs(stage.Origin * Vector3.new(i * 2.4, 5, 0.6), 7, 12, Vector3.yAxis)
		end
		Look.feathers(stage.Origin * CFrame.new(0, 4, 0.5) * CFrame.Angles(math.pi / 2, 0, 0), 9, 12)
	end)
	Props.eachVictim(stage, function(index)
		stage:Place(index, BEHIND)
	end)
end

return {
	Strike = { ["All thirty-two"] = allThirtyTwo },
	Answer = { ["Chest out"] = chestOut },
	LastHit = { ["Everything it weighs"] = everything },
	Entrance = { ["Somebody was standing there"] = wasStanding },
	Victory = { ["Let the record show"] = theRecord },
	Defeat = { ["A historic victory"] = historic },
}
