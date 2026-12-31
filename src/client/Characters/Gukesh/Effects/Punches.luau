--!strict
-- His punches: an open palm, and for a moment the square it was put down on. The second jump is such a square too, under his foot.

local Animator = require("../../../Anim/Animator")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")

type Cue = ClientTypes.Cue
type Palm = { Side: string, Size: number, Up: number?, Seconds: number? }

local LEAD = 1 -- frames before the contact at which one sees it

-- Up: degrees the square is tilted upward.
local function palm(cue: Cue, one: Palm)
	local root = cue.Body.Root.CFrame
	local hand = if one.Side == "Both" then Hands.between(cue.Body) else Hands.at(cue.Body, one.Side)
	local at = CFrame.lookAlong(hand, root.LookVector) * CFrame.Angles(math.rad(one.Up or 0), 0, 0)
	local seconds = one.Seconds or 0.2
	Look.stamp(at, one.Size, seconds)
	if cue.Body.Model:GetAttribute("Awake") == true then
		Look.stamp(at * CFrame.new(0, 0, -1), one.Size * 1.5, seconds * 1.3, Look.Ghost)
	end
end

local function strike(one: Palm): ClientTypes.Effect
	return function(cue)
		cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 11) - LEAD))
		palm(cue, one)
		if one.Size >= 2.6 then
			Fx.streaks(cue.Body.Root.CFrame, 4, 6, Look.Paper)
			Fx.dust(Hands.feet(cue.Body), 2.5)
		end
	end
end

local function downslamLands(cue: Cue)
	if cue.Victim then
		local floor = Hands.feet(cue.Victim)
		Look.box(floor, 7, 4, 0.34)
		Fx.crack(floor, 5)
		Fx.dust(floor, 5)
	end
end

-- He steps on something that is only there for the step.
local STEPS, LEAVES = 5, 12 -- frames of the pose DoubleJump
local function stair(cue: Cue)
	local feet = Hands.feet(cue.Body)
	local flat = CFrame.lookAlong(feet - Vector3.new(0, 0.1, 0), -Vector3.yAxis, Vector3.zAxis)
	Look.stamp(flat, 3, 0.36)
	Look.sound("Step", cue.Body.Root)
	cue:Wait(STEPS)
	Fx.squares(CFrame.lookAlong(feet, -Vector3.yAxis), 5, 7, Look.Gold)
	cue:Wait(LEAVES - STEPS)
	Look.stamp(flat, 1.6, 0.16, Look.Ghost)
end

-- He can't believe it. Whatever he does next ends the pose: it is only a gesture.
local function disbelief(cue: Cue)
	Animator.play(cue.Body, "Disbelief", "Action")
end

return {
	M1_1 = strike({ Side = "Left", Size = 2 }),
	M1_2 = strike({ Side = "Right", Size = 2 }),
	M1_3 = strike({ Side = "Both", Size = 2.6 }),
	M1_4 = strike({ Side = "Right", Size = 3.4, Seconds = 0.26 }),
	M1_Uppercut = strike({ Side = "Right", Size = 2.8, Up = 70, Seconds = 0.24 }),
	M1_Downslam = strike({ Side = "Right", Size = 2.8, Up = -60, Seconds = 0.24 }),
	M1_DownslamHit = downslamLands,
	DashStrike = strike({ Side = "Right", Size = 2.6 }),
	DoubleJump = stair,
	Disbelief = disbelief,
}
