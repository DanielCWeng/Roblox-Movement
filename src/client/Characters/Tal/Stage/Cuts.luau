--!strict
-- His signature cuts, a second or two each. When they play: server/Fight/Cuts. docs/v3/scenes/tal.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Models = require("../Props")
local Props = require("./Props")

type Stage = ClientTypes.Stage

------------------------------------------------------------------------------------------------
-- Strike: he holds his cape aside like a door, and she comes through it
------------------------------------------------------------------------------------------------

local THROUGH = 39 / 60 -- in the pose AfterYou
local COMES = 0.3 -- seconds before that she is seen
local LADY = 5.2

local function afterYou(stage: Stage)
	stage:Impact(THROUGH, Impacts.blow({ Of = 2, Part = "UpperTorso" }, 0))
	stage:Strike(1, "AfterYou", THROUGH, { Fade = 0 })
	stage:Pose(2, "Stagger", { Fade = 0 })
	stage:Pose(2, "Struck", { At = THROUGH, Fade = 0, Speed = 0.55 })
	stage:Face(2, "Shock", THROUGH - 0.25)
	stage:Sound("SceneCloth", 0.2)
	stage:Sound("QueenLeaves", THROUGH - COMES)
	stage:Sound("SceneBlow", THROUGH)
	stage:Shake(THROUGH, Vector3.new(0.5, 0.1, 0), 0.35, 4)
	stage:Rim(1, Look.Ember, { Side = 1 })
	stage:Grade(Props.Evening)
	Air.dust(stage, THROUGH, Vector3.new(0, 0, -5), 7, { Count = 18, Way = Vector3.new(0, 0.1, -1) })
	Props.cape(stage, function(t)
		return Props.out((t - 0.2) / 0.2)
	end)
	local queen = Props.piece(stage, "Queen", LADY, true)
	stage:Each(function(t)
		local u = (t - THROUGH + COMES) / COMES
		local z = if u < 1 then 9 - 13.4 * u ^ 1.6 else -4.4 - 7 * Props.out((t - THROUGH) / 0.6)
		local lean = if u < 1 then -0.26 else -0.26 * (1 - Props.out((t - THROUGH) / 0.3))
		-- Behind him one sees nothing of her: she comes out of the cape.
		local place = CFrame.new(-0.5, 0.05, z) * CFrame.Angles(lean, 0, 0)
		queen:PivotTo(stage.Origin * (if z < 1.6 then place else Props.AWAY))
		local after = Props.out((t - THROUGH) / 0.6)
		stage:Place(2, CFrame.new(0, 2 * after * (1.3 - after), -6 - 8 * after) * Props.FACING)
	end)
	stage:Once(THROUGH - 0.1, function()
		Look.puff((stage.Origin * CFrame.new(-0.5, 2.6, 0.6)).Position, 4, 0.4)
	end)
	stage:Once(THROUGH, function()
		Fx.streaks(stage.Origin * CFrame.new(-0.5, 3, -4), 9, 14, Look.Ember)
	end)
end

------------------------------------------------------------------------------------------------
-- Answer: they hit the cape. He isn't in it
------------------------------------------------------------------------------------------------

local SWINGS, PUSHES = 0.24, 31 / 60 -- their blow; his, in the pose NobodyInIt
local BEHIND = CFrame.new(0, 0, -4.4) * Props.FACING

local function nobodyInIt(stage: Stage)
	stage:Impact(PUSHES, Impacts.blow({ Of = 1, Part = "RightHand" }, 180))
	stage:Strike(1, "NobodyInIt", PUSHES, { Fade = 0 })
	stage:Strike(2, "M1_2", SWINGS, { Fade = 0, Speed = 0.9 })
	stage:Pose(2, "LookAround", { At = SWINGS + 0.12, Fade = 0.05 })
	stage:Pose(2, "Struck", { At = PUSHES, Fade = 0, Speed = 0.55 })
	stage:Face(2, "Shock", SWINGS + 0.08)
	stage:Sound("SceneCloth", SWINGS)
	stage:Sound("Gone", SWINGS + 0.04)
	stage:Sound("SceneBlow", PUSHES)
	stage:Shake(PUSHES, Vector3.new(-0.35, 0.1, 0), 0.3, -3)
	stage:Rim(1, Look.Ember, { Side = -1 })
	stage:Grade(Props.Evening)
	Air.dust(stage, PUSHES, Vector3.new(0, 0, 0), 6, { Count = 14, Way = Vector3.new(0, 0.1, 1) })
	Props.cape(stage, nil, function(t)
		return Vector3.new(0, 2, -24) * Props.smooth((t - PUSHES + 0.1) / 0.1) * math.exp(-math.max(0, t - PUSHES) * 4)
	end)
	local cape = Props.emptyCape(stage)
	stage:Each(function(t)
		local fall = Props.smooth((t - SWINGS) / 0.24)
		cape.Place(stage.Origin * CFrame.new(0, 0, 0.6 + 0.7 * fall), fall, 0.35 * (1 - fall), t)
		stage:Place(1, BEHIND)
		-- They come, they swing, somebody taps them on the shoulder, they turn round.
		local steps = Props.out(t / SWINGS)
		local turns = Props.smooth((t - PUSHES + 0.13) / 0.11)
		local after = Props.out((t - PUSHES) / 0.55)
		stage:Place(
			2,
			CFrame.new(0, 1.6 * after * (1.3 - after), -3.4 + 1.6 * steps + 6.5 * after)
				* CFrame.Angles(0, math.pi * (1 - turns), 0)
		)
	end)
end

------------------------------------------------------------------------------------------------
-- LastHit: he puts out a hand without looking, and what he once gave away lands in it
------------------------------------------------------------------------------------------------

local LANDS, HIT = 38 / 60, 0.1 -- in the pose TheLastOne; so long before that it has gone through them

local function theLastOne(stage: Stage)
	stage:Impact(LANDS, Impacts.blow({ Of = 1, Part = "RightHand" }, -20))
	stage:Slow(LANDS + 0.02, 0.12, 0.3)
	stage:Strike(1, "TheLastOne", LANDS, { Fade = 0 })
	stage:Pose(2, "Stagger", { Fade = 0 })
	stage:Pose(2, "GuardBreak", { At = LANDS - HIT, Fade = 0, Speed = 0.6 })
	stage:Sound("FliesHome", LANDS - 0.3)
	stage:Sound("SceneBlow", LANDS - HIT)
	stage:Sound("BackOnTheChain", LANDS)
	stage:Shake(LANDS, Vector3.new(0.25, 0.1, 0), 0.3, 3)
	stage:Rim(1, Look.Ember, { Side = -1 })
	stage:Grade(Props.Evening)
	Air.dust(stage, LANDS - HIT, Vector3.new(0, 0, -6), 6, { Count = 16 })
	Props.embers(stage, Vector3.new(0, 4, -3), Vector3.new(0, 1, 2), LANDS - HIT)
	Props.cape(stage)
	local knight = Props.piece(stage, "Knight", 1.1)
	local tail = Look.checks(7, 0.55)
	stage.Maid:Add(tail.Give)
	stage:After(function(t)
		local hand = Props.hand(stage.Cast[1], "Right")
		if not hand then
			return
		end
		local u = math.clamp((t - LANDS + 0.3) / 0.3, 0, 1)
		if u >= 1 then
			knight:PivotTo(stage.Origin.Rotation + hand + Vector3.new(0, 0.1, 0))
			return
		end
		local from = (stage.Origin * CFrame.new(0.6, 3.2, -17)).Position
		local at = from:Lerp(hand, u) + Vector3.new(0, 0.5 * math.sin(u * math.pi), 0)
		knight:PivotTo(if u > 0 then CFrame.new(at) * CFrame.Angles(t * 24, t * 15, 0) else stage.Origin * Props.AWAY)
		if u > 0 then
			tail.Step(at)
		end
	end)
	stage:Each(function(t)
		local after = Props.out((t - LANDS + HIT) / 0.8)
		stage:Place(2, CFrame.new(0, 0, -6 + 0.8 * after) * Props.FACING * CFrame.new(0, -0.6 * after, 0))
	end)
end

------------------------------------------------------------------------------------------------
-- Entrance: a cape lies there, gets up, and has somebody in it
------------------------------------------------------------------------------------------------

local GETS_UP, SOMEBODY = 6 / 60, 24 / 60 -- in the pose Entrance

local function goodEvening(stage: Stage)
	stage:Pose(1, "Entrance", { Fade = 0 })
	stage:Sound("SceneCloth", GETS_UP)
	stage:Sound("Voila", SOMEBODY)
	stage:Rim(1, Look.Ember, { Side = 1 })
	stage:Grade(Props.Evening)
	stage:Focus(6.5, 5, 0.4)
	Props.embers(stage, Vector3.new(0, 4, 0), Vector3.new(0, 0.6, 0))
	Props.cape(stage, function(t)
		return 1 - Props.smooth((t - SOMEBODY - 0.25) / 0.3)
	end)
	local cape = Props.emptyCape(stage)
	stage:Each(function(t)
		if t < SOMEBODY then
			stage:Place(1, Props.AWAY)
			local up = Props.smooth((t - GETS_UP) / (SOMEBODY - GETS_UP))
			cape.Place(stage.Origin, 1 - up, 0.5 * up, t)
		else
			stage:Place(1, CFrame.identity)
			cape.Place(stage.Origin * Props.AWAY, 0, 0, t)
		end
	end)
	stage:Once(SOMEBODY, function()
		Look.puff(stage.Origin.Position + Vector3.new(0, 2.6, 0), 5, 0.5)
		Fx.dust(stage.Origin.Position, 5)
	end)
end

------------------------------------------------------------------------------------------------
-- Victory: he throws a pawn up, and it doesn't come down
------------------------------------------------------------------------------------------------

local LEAVES = 17 / 60 -- in the pose Victory

local function doesntComeDown(stage: Stage)
	stage:Pose(1, "Victory", { Fade = 0 })
	stage:Sound("SceneSwing", LEAVES)
	stage:Sound("ScenePiece", 1.02)
	stage:Rim(1, Look.Ember, { Side = -1 })
	stage:Grade(Props.Evening)
	Props.embers(stage, Vector3.new(0, 4, 0), Vector3.new(0, 0.6, 0))
	Props.cape(stage, function(t)
		return 0.3 * Props.out((t - 1.1) / 0.2)
	end)
	local pawn = Props.piece(stage, "Pawn", 0.8)
	local left: Vector3? = nil
	stage:After(function(t)
		local hand = Props.hand(stage.Cast[1], "Right")
		if t < LEAVES then
			left = hand
		end
		local from = left or hand
		if from then
			local since = math.max(0, t - LEAVES)
			local up = Vector3.new(0, 0.2 + 24 * since - 6 * since * since, 0)
			pawn:PivotTo(CFrame.new(from + up) * CFrame.Angles(since * 7, 0, since * 5))
		end
	end)
	stage:Once(LEAVES, function()
		if left then
			Look.glint(left + Vector3.new(0, 1, 0), 1.2, 0.3)
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Defeat: he had it for a year. Both shots are one pose, and the second begins where the first one ends
------------------------------------------------------------------------------------------------

local HANDS_ON, GIVEN = 62 / 60, 76 / 60 -- in the pose Defeat
local FIRST = 1.7

local function oneYear(stage: Stage)
	stage:Pose(1, "Defeat", { Fade = 0 })
	stage:Sound("SceneTheme", 0.1)
	stage:Rim(1, Look.Brass, { Side = 1 })
	stage:Grade(Props.Evening)
	stage:Focus(5.4, 3, 0.4)
	Props.embers(stage, Vector3.new(0, 4, 0), Vector3.new(0, 0.4, 0), nil, 16)
	Props.cape(stage)
	local it = Props.put(stage, Models.crown())
	stage:Sound("ScenePiece", GIVEN)
	stage:After(function(t)
		local left, right = Props.hand(stage.Cast[1], "Left"), Props.hand(stage.Cast[1], "Right")
		if not (left and right) then
			return
		end
		local held = left:Lerp(right, 0.5) + Vector3.new(0, 0.32, 0)
		-- Whoever takes it isn't in the picture.
		local gone = Props.smooth((t - GIVEN) / 0.4)
		local way = stage.Origin.LookVector * 7 + Vector3.new(0, 0.6, 0) - stage.Origin.RightVector * 3
		local shines = 0.06 * math.sin(t * 3) * (1 - Props.smooth((t - HANDS_ON) / 0.2))
		it:PivotTo(stage.Origin.Rotation * CFrame.Angles(0.1, shines * 6, 0) + held + way * gone)
	end)
end

local function theYoungest(stage: Stage)
	stage:Pose(1, "Defeat", { Fade = 0, From = FIRST, Speed = 1 })
	stage:Sound("SceneLaugh", 0.95)
	stage:Rim(1, Look.Ember, { Side = -1 })
	stage:Grade(Props.Evening)
	stage:Focus(4.6, 3, 0.4)
	Props.cape(stage)
	Props.embers(stage, Vector3.new(0, 4, 0), Vector3.new(0, 0.6, 0), nil, 16)
end

return {
	Strike = { ["After you, madam"] = afterYou },
	Answer = { ["Nobody in it"] = nobodyInIt },
	LastHit = { ["The last one comes home"] = theLastOne },
	Entrance = { ["Good evening"] = goodEvening },
	Victory = { ["It doesn't come down"] = doesntComeDown },
	Defeat = { ["One year with it"] = oneYear, ["The youngest former one"] = theYoungest },
}
