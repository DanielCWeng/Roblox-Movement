--!strict
-- Her punches: every one leaves the thin crescent of the blade that did it. Awakened there is a second one, in brass.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Swings = require("../../../Moves/Swings")

type Cue = ClientTypes.Cue

local BLADE: Swings.Style = {
	Color = Look.Red,
	Core = Look.Paper,
	Awake = Look.Brass,
	Radius = 5,
	Width = 1.15,
	Seconds = 0.17,
	Keep = Look.Kept,
}

local Punches = {}

-- Also for the moves: cuts in front of the body, now.
function Punches.cut(cue: Cue, cuts: { Swings.Cut })
	Swings.cut(cue, BLADE, cuts)
end

local function strike(...: Swings.Cut): ClientTypes.Effect
	return Swings.strike(BLADE, ...)
end

local function downslamLands(cue: Cue)
	if not cue.Victim then
		return
	end
	local floor = Hands.feet(cue.Victim)
	Fx.crack(floor, 5)
	Fx.dust(floor, 5)
	Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), 11, 0.22, Look.Red)
end

Punches.Effects = {
	M1_1 = strike({ Up = 0.5, Roll = -24, From = -70, To = 85 }),
	M1_2 = strike({ Up = 0.5, Roll = 20, From = 70, To = -85 }),
	M1_3 = strike(
		{ Up = 0.2, Roll = 84, From = -105, To = 62, Radius = 5.2 },
		{ Up = 0.2, Roll = 96, From = -105, To = 62, Radius = 5.2, Width = 0.8 }
	),
	M1_4 = strike({ Up = 0.3, Roll = -8, From = 150, To = -170, Radius = 5.6, Width = 1.5, Seconds = 0.24 }),
	M1_Uppercut = strike({ Up = 0.4, Roll = 90, From = 80, To = -115, Radius = 5.6, Width = 1.4, Seconds = 0.22 }),
	M1_Downslam = strike({ Up = 0.2, Roll = 90, From = -150, To = 80, Radius = 5.6, Width = 1.5, Seconds = 0.22 }),
	M1_DownslamHit = downslamLands,
	DashStrike = strike({ Up = 0.3, Roll = 6, From = 60, To = -80, Radius = 5.4, Width = 1.3 }),
}

return Punches
