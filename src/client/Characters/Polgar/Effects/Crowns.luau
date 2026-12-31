--!strict
-- Off with the Crown, on the ground and out of the air. From behind, a paper crown really flies off.

local Animator = require("../../../Anim/Animator")
local ClientTypes = require("../../../ClientTypes")
local Crown = require("../Crown")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Overlay = require("../../../Control/Overlay")
local Punches = require("./Punches")
local Timeline = require("../../../Fx/Timeline")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Cue = ClientTypes.Cue

local LEAD = 2
local WHEEL_FRAMES = 10 -- once round on the way down: Poses/Skills
local CROWN, CROWN_SECONDS = 1.5, 0.9
local BEHIND = 100 -- degrees from where they look: Fight/Hits counts it the same way

-- Up off their head, over and over, and down beside them.
local function crownFlies(victim: ClientTypes.Body, way: Vector3)
	local maid = Trove.new() :: any
	local crown = Look.put(Crown.model(CROWN), maid)
	local from = Overlay.position(victim) + Vector3.new(0, 2.2, 0)
	Look.sound("CrownGone", from)
	Timeline.add(CROWN_SECONDS, function(t)
		local up = 26 * t * (1 - t) - 3.6 * t * t
		local size = if t > 0.85 then math.max(0.05, (1 - t) / 0.15) else 1
		crown:ScaleTo(size)
		crown:PivotTo(CFrame.new(from + way * 7 * t + Vector3.new(0, up, 0)) * CFrame.Angles(t * 11, t * 4, t * 7))
	end, function()
		maid:Clean()
	end)
end

-- One crescent all the way round for each hit of the move.
local function spin(cue: Cue)
	local move = cue.Move
	local startup = if move then move.Startup else 14
	local hits: any = move and move.Hits or { {} }
	cue:Wait(startup - 6)
	Look.edges(cue, 0.26)
	cue:Wait(6 - LEAD)
	local before = 0
	for i, hit in hits do
		local at = hit.At or 0
		cue:Wait(at - before)
		before = at
		local last = i == #hits
		local shape: any = hit.Shape or hits[1].Shape
		local radius = (shape and shape.Radius or 7.5) - 1
		local width = if last then 1.3 else 0.85 -- a ring round herself: it also passes in front of her
		Punches.cut(cue, {
			{ Up = 0.7, Roll = 9, From = 170, To = -170, Radius = radius, Width = width, Seconds = 0.26 },
			{
				Up = -0.3,
				Roll = -9,
				From = -10,
				To = -340,
				Radius = radius * 0.82,
				Width = width * 0.6,
				Seconds = 0.24,
			},
		})
		Fx.dust(Hands.feet(cue.Body), 3)
	end
end

local function spinHits(cue: Cue)
	local victim = cue.Victim
	if not victim then
		return
	end
	local from = cue.Body.Root.Position - victim.Root.Position
	local looks = Look.flat(victim.Root.CFrame.LookVector)
	local angle = math.deg(math.acos(math.clamp(Look.flat(from):Dot(looks), -1, 1)))
	-- The blow that throws is the one that takes it.
	local move: any = cue.Move
	local last = move and (move.Hit or move.Hits[#move.Hits])
	if angle > BEHIND and last and cue.Data.Stun == last.Down then
		crownFlies(victim, -Look.flat(from))
	end
end

-- A wheel of two blades, all the way down.
local function falls(cue: Cue)
	local startup = if cue.Move then cue.Move.Startup else 8
	cue:Wait(startup - 2)
	Look.edges(cue, 0.3)
	if cue.Mine then
		Fx.speedLines(0.6, 0.5)
	end
	while true do
		Punches.cut(cue, { { Up = 0, Roll = 90, From = -170, To = 150, Radius = 5, Width = 1.3, Seconds = 0.2 } })
		Fx.afterimage(cue.Body, Look.Red, 0.12)
		cue:Wait(WHEEL_FRAMES)
	end
end

local function lands(cue: Cue)
	local body, move = cue.Body, cue.Move
	local floor = Hands.feet(body)
	local radius = if move and move.Hit and move.Hit.Shape then (move.Hit.Shape :: any).Radius else 7
	Animator.play(body, "CrownFallLand", "Action", { FadeSeconds = 0.03 })
	Look.sound("CrownFallLand", floor)
	Fx.crack(floor, radius * 0.7)
	Fx.dust(floor, radius)
	Fx.debris(floor, 8, 26)
	Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), radius * 2, 0.26, Look.Paper)
	local at = body.Root.CFrame * CFrame.new(0, -2, 0)
	Look.crescent(at, radius - 0.8, 160, -170, 1.7, 0.28, Look.Red)
	Look.crescent(at * CFrame.new(0, 0.5, 0), radius * 0.7, -20, -330, 1, 0.26, Look.Brass, 0.03)
end

return {
	CrownOff = spin,
	CrownOffHit = spinHits,
	CrownsOff = spin,
	CrownsOffHit = spinHits,
	CrownFall = falls,
	CrownFallHit = spinHits,
	CrownsFall = falls,
	CrownsFallHit = spinHits,
	CrownFallLand = lands,
}
