--!strict
-- Her punches: every one leaves the thin crescent of the blade that did it. Awakened there is a second one, in brass.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")

type Cue = ClientTypes.Cue
-- Up: studs over the middle of the body. Roll: degrees the plane is turned round the way she looks. The rest: Look.crescent
type Cut = { Up: number, Roll: number, From: number, To: number, Radius: number?, Width: number?, Seconds: number? }

local LEAD = 2 -- frames before the contact at which a blade can be seen
local RADIUS, WIDTH, SECONDS = 5, 1.15, 0.17

local Punches = {}

-- Also for the moves: cuts in front of the body, now.
function Punches.cut(cue: Cue, cuts: { Cut })
	local root = cue.Body.Root.CFrame
	local awake = cue.Body.Model:GetAttribute("Awake") == true
	for _, c in cuts do
		local at = root * CFrame.new(0, c.Up, 0.6) * CFrame.Angles(0, 0, math.rad(c.Roll))
		local radius, width, seconds = c.Radius or RADIUS, c.Width or WIDTH, c.Seconds or SECONDS
		Look.crescent(at, radius, c.From, c.To, width, seconds, Look.Red)
		if awake then
			local wide = at * CFrame.new(0, 0.35, 0)
			Look.crescent(wide, radius * 1.18, c.From, c.To, width * 0.6, seconds * 1.2, Look.Brass, 0.03)
		end
	end
end

local function strike(...: Cut): ClientTypes.Effect
	local cuts = { ... }
	return function(cue)
		local startup = if cue.Move then cue.Move.Startup else 10
		cue:Wait(math.max(0, startup - LEAD))
		Punches.cut(cue, cuts)
	end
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
