--!strict
-- His signature cuts, a second or two each. When they play: server/Fight/Cuts. docs/v3/scenes/gukesh.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Props = require("./Props")
local Seat = require("../Seat")

type Stage = ClientTypes.Stage

local GOLD, PAPER, GHOST = Look.Gold, Look.Paper, Look.Ghost

------------------------------------------------------------------------------------------------
-- Strike: six were only to get here
------------------------------------------------------------------------------------------------

local SEVENTH = 39 / 60 -- in the pose SeventhMove
local SIX, APART = 0.06, 0.075

local function theSeventhMove(stage: Stage)
	stage:Strike(1, "SeventhMove", SEVENTH, { Fade = 0 })
	stage:Pose(2, "HitLeft", { Fade = 0 })
	stage:Pose(2, "HitRight", { At = SIX + APART * 2, Fade = 0.03 })
	stage:Pose(2, "Stagger", { At = SIX + APART * 5, Fade = 0.05 })
	stage:Pose(2, "Struck", { At = SEVENTH, Fade = 0, Speed = 0.55 })
	stage:Impact(SEVENTH, Impacts.seventh({ Of = 2, Part = "UpperTorso" }))
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Rim(2, GHOST, { Side = -1 })
	stage:Smear(1, "RightHand", SEVENTH - 0.08, 0.24, GOLD)
	stage:Shake(SEVENTH, Vector3.new(0.4, 0.2, 0), 0.35, 4)
	stage:Grade(Props.Dusk)
	stage:Sound("Seventh", SEVENTH)
	Air.dust(stage, SEVENTH, Vector3.new(0, 0, -5), 7, { Count = 18, Way = Vector3.new(0, 0.1, -1) })
	Props.sparks(stage, Vector3.new(0, 4, -4), Vector3.new(0, 1, -4), GOLD, SEVENTH)
	-- The six before it still stand in the air, one behind the other.
	for i = 1, 6 do
		local at = SIX + (i - 1) * APART
		stage:Sound("PieceBack", at)
		stage:Once(at, function()
			local spot = CFrame.new((i % 3 - 1) * 0.9, 3.2 + (i % 2) * 1.1, -3 - i * 0.12)
			Look.stamp(stage.Origin * spot, 1.3 + 0.12 * i, 0.55 - i * 0.03, if i % 2 == 0 then GHOST else GOLD)
		end)
	end
	stage:Once(SEVENTH, function()
		for i = 1, 4 do
			Look.stamp(stage.Origin * CFrame.new(0, 4, -4 - i * 1.1), 2.4 + i * 1.1, 0.34 + i * 0.04)
		end
	end)
	stage:Each(function(t)
		local after = Props.out((t - SEVENTH) / 0.6)
		stage:Place(1, CFrame.new(0, 0, -0.5 * Props.smooth((t - SEVENTH + 0.1) / 0.1)))
		stage:Place(2, CFrame.new(0, 1.6 * after * (1.3 - after), -5 - 6.5 * after) * Props.FACING)
	end)
end

------------------------------------------------------------------------------------------------
-- Answer: the ghost is there before the fist, and he is gone before both
------------------------------------------------------------------------------------------------

local COMES, ANSWERS = 0.32, 29 / 60 -- their blow would land; his does

local function alreadyThere(stage: Stage)
	stage:Strike(1, "AlreadyThere", ANSWERS, { Fade = 0 })
	stage:Strike(2, "M1_2", COMES, { Fade = 0, Speed = 0.9 })
	stage:Pose(2, "HitGut", { At = ANSWERS, Fade = 0, Speed = 0.6 })
	stage:Face(2, "Shock", ANSWERS)
	stage:Impact(ANSWERS, Impacts.blow({ Of = 1, Part = "RightHand" }, -4))
	stage:Rim(1, GOLD, { Side = -1 })
	stage:Rim(2, GHOST, { Side = 1 })
	stage:Shake(ANSWERS, Vector3.new(0.3, 0.1, 0), 0.28, -3)
	stage:Grade(Props.Dusk)
	stage:Focus(6, 4, 0.5)
	stage:Sound("Quiet")
	stage:Sound("Seen", COMES - 0.08)
	stage:Sound("Seventh", ANSWERS)
	Air.dust(stage, ANSWERS, Vector3.new(0, 0, -4), 5, { Count = 14, Way = Vector3.new(0, 0.1, -1) })
	Props.sparks(stage, Vector3.new(0, 4, -2), Vector3.new(0, 0.4, -2), GOLD)
	Props.ghost(stage, 2, GHOST, function(t)
		if t > COMES then
			return nil
		end
		return CFrame.new(0.3, 0, -4.8 + 2.2 * Props.out(t / 0.18)) * Props.FACING, 0.45
	end)
	stage:Each(function(t)
		local after = Props.out((t - ANSWERS) / 0.5)
		local steps = math.clamp(t / COMES, 0, 1)
		stage:Place(2, CFrame.new(0.3, 0, -4.8 + 0.7 * steps - 3 * after) * Props.FACING)
	end)
end

------------------------------------------------------------------------------------------------
-- LastHit: it is over, and he gives the king a hand down
------------------------------------------------------------------------------------------------

local LAST, TAKES, LIES = 32 / 60, 46 / 60, 62 / 60 -- in the pose LaysKing
local PLATE = Vector3.new(0.3, 2.05, -2.1)

local function theKingLiesDown(stage: Stage)
	stage:Strike(1, "LaysKing", LAST, { Fade = 0 })
	stage:Pose(2, "Stagger", { Fade = 0 })
	stage:Pose(2, "Struck", { At = LAST, Fade = 0, Speed = 0.5 })
	stage:Impact(LAST, Impacts.blow({ Of = 2, Part = "UpperTorso" }, 5))
	stage:Smear(1, "RightHand", LAST - 0.1, 0.24, GOLD)
	stage:Rim(1, GOLD, { Side = -1 })
	stage:Rim(2, GHOST, { Side = 1 })
	stage:Shake(LAST, Vector3.new(0.4, 0.12, 0), 0.3, 4)
	stage:Sound("Seventh", LAST)
	stage:Sound("KingLaid", LIES)
	stage:Draw(LAST - 0.12, 0.1, Marks.slash(PAPER, 4, 0.04), { Of = 2, Part = "UpperTorso" })
	stage:Grade(Props.Dusk)
	Air.dust(stage, LAST, Vector3.new(0, 0, -5), 6, { Count = 16, Way = Vector3.new(0, 0.1, -1) })
	Props.sparks(stage, Vector3.new(0, 4, -4), Vector3.new(0, 1, -3), GOLD)
	stage:Each(function(t)
		local after = Props.out((t - LAST) / 0.7)
		stage:Place(2, CFrame.new(0, 1.8 * after * (1.3 - after), -5 - 7 * after) * Props.FACING)
	end)
	local king = Props.piece(stage, "King", 0.95, Look.Ghost)
	stage:After(function(t)
		local hand = Props.hand(stage.Cast[1], "Right")
		if t < TAKES or not hand then
			king:PivotTo(stage.Origin * Props.AWAY)
			return
		end
		local u = Props.smooth((t - TAKES) / (LIES - TAKES))
		local held = stage.Origin.Rotation + (hand - Vector3.new(0, 0.95, 0))
		local laid = stage.Origin * CFrame.new(PLATE + Vector3.new(0.35, 0.16, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		king:PivotTo(held:Lerp(laid, u))
	end)
	-- He lies on a square of light, not on nothing.
	for i = 0, 3 do
		local turned = CFrame.new(PLATE) * CFrame.Angles(0, math.rad(90 * i), 0)
		local from, to = turned * Vector3.new(-0.6, 0, -0.6), turned * Vector3.new(0.6, 0, -0.6)
		Props.line(stage, from, to, 0.08, TAKES, 0.12, nil, GOLD)
	end
end

------------------------------------------------------------------------------------------------
-- Entrance and Victory
------------------------------------------------------------------------------------------------

local OPENS, RISES = 38 / 60, 54 / 60 -- in the pose Entrance

local function hereAlready(stage: Stage)
	stage:Pose(1, "Entrance", { Fade = 0 })
	stage:Sound("Hush")
	stage:Sound("Quiet", OPENS)
	stage:Sound("SitsDown", RISES)
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Grade(Props.Dusk)
	stage:Focus(6.5, 5, 0.4)
	Props.sparks(stage, Vector3.new(0, 4, 0), Vector3.new(0, 0.5, 0), GOLD)
	local chair, board = Props.chair(stage, true), Props.table(stage, true)
	stage:Each(function(t)
		-- It was only light: when he gets up it goes down into the floor.
		local down = Props.smooth((t - RISES) / 0.22)
		chair:PivotTo(stage.Origin * CFrame.new(0, -3.8 * down, 0))
		board:PivotTo(stage.Origin * CFrame.new(0, -3.2 * down, 0))
	end)
	stage:Once(RISES + 0.2, function()
		Look.box(stage.Origin.Position, 6, 3, 0.4)
		Fx.dust(stage.Origin.Position, 4)
	end)
end

local SET, TURNS, STRAIGHT = 46 / 60, 54 / 60, 64 / 60 -- in the pose Victory
local KNIGHT = 3 -- in Seat.row

local function theLastKnight(stage: Stage)
	stage:Pose(1, "Victory", { Fade = 0 })
	stage:Sound("OnePiece", SET)
	stage:Sound("PieceBack", STRAIGHT)
	stage:Rim(1, GOLD, { Side = -1 })
	stage:Grade(Props.Dusk)
	Props.sparks(stage, Vector3.new(0, 4, 0), Vector3.new(0, 0.5, 0), GOLD)
	Props.table(stage, false)
	local row, places = Seat.row(stage.Maid, stage.Folder)
	stage:After(function(t)
		local home = stage.Origin * CFrame.new(places[KNIGHT][2], Seat.Top, Seat.Deep)
		local hand = Props.hand(stage.Cast[1], "Right")
		if t < SET - 0.3 or not hand then
			row.Lift(KNIGHT, stage.Origin * Props.AWAY)
		elseif t < SET then
			local at = (hand - Vector3.new(0, 0.62, 0)):Lerp(home.Position, math.clamp(1 - (SET - t) / 0.08, 0, 1))
			row.Lift(KNIGHT, stage.Origin.Rotation + at)
		else
			row.Lift(KNIGHT, home * CFrame.Angles(0, 0.9 * (1 - Props.smooth((t - TURNS) / (STRAIGHT - TURNS))), 0))
		end
		row.Place(stage.Origin)
	end)
end

return {
	Strike = { ["The seventh move"] = theSeventhMove },
	Answer = { ["Already there"] = alreadyThere },
	LastHit = { ["The king lies down"] = theKingLiesDown },
	Entrance = { ["He was here already"] = hereAlready },
	Victory = { ["The last knight"] = theLastKnight },
}
