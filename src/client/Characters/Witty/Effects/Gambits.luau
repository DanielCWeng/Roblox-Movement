--!strict
-- Knights that are given away: thrown, ridden, or run into a beam. And the beam.

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Carried = require("../Carried")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Marker = require("../Marker")
local Paint = require("../Paint")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")
local Steed = require("../Steed")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local STEED = 4.2 -- studs
local EMPTY_ARM = 0.9 -- seconds until the next one sits there

local random = Random.new()

local function sound(name: string, at: Vector3)
	Sounds.play(name, at, { Character = "Witty" })
end

------------------------------------------------------------------------------------------------
-- What stays behind
------------------------------------------------------------------------------------------------

-- One horseshoe, spinning on the floor like a coin.
local function horseshoe(at: Vector3)
	local parts = {}
	for i = 0, 6 do
		local angle = math.rad(-125 + i * 250 / 6)
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.new(0.5, 0.2, 0.34),
				CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -0.75),
				Paint.Indigo:Lerp(Paint.Bone, 0.35),
				{ Material = Enum.Material.Metal }
			)
		)
	end
	local shoe = Build.model("Horseshoe", parts)
	shoe.Parent = workspace:FindFirstChild("Effects")
	local floor = Glow.floor(at)
	Timeline.add(1.5, function(t)
		local up = math.max(0, math.sin(math.min(1, t * 3.4) * math.pi)) * 3.4
		local falls = math.clamp((t - 0.3) / 0.45, 0, 1)
		local tilt = 80 * (1 - falls ^ 0.6)
		shoe:PivotTo(
			CFrame.new(floor + Vector3.new(0, 0.12 + up + 0.7 * math.sin(math.rad(tilt)), 0))
				* CFrame.Angles(0, (1 - (1 - t) ^ 2) * 34, 0)
				* CFrame.Angles(math.rad(tilt), 0, 0)
		)
		if t > 0.9 then
			shoe:ScaleTo(math.max(0.02, (1 - t) * 10))
		end
	end, function()
		shoe:Destroy()
	end)
end

local function goesOff(at: Vector3, radius: number)
	Glow.explode(at, radius)
	sound("Whump", at)
	horseshoe(at)
end

------------------------------------------------------------------------------------------------
-- Alien Gambit
------------------------------------------------------------------------------------------------

-- The ghosts in the air, so that he can take hold of one.
local flying: { [Body]: () -> () } = {}

-- Two squares on and one across: the corner of the L.
local function corner(from: Vector3, to: Vector3): Vector3
	local way = (to - from) * Vector3.new(1, 0, 1)
	if way.Magnitude < 0.1 then
		return to
	end
	local across = way.Unit:Cross(Vector3.yAxis) * way.Magnitude * 0.3
	return from + way * 0.72 + across
end

local function alienGambit(cue: Cue)
	Marker.follow(cue, 7, if cue.Move then cue.Move.Startup - 1 else 19)
	cue:Wait(6)
	Fx.star(Hands.at(cue.Body, "Left") + Vector3.new(0, 1.4, 0), 1.4, Paint.Window)
	sound("Kiss", cue.Body.Root.Position)
end

local TICKS = { 0, 0.42, 0.72 } -- of the fuse; they speed up

local function ticking(steed: Steed.Steed, feet: CFrame, u: number, heard: { number })
	local count = 0
	for i, at in TICKS do
		if u >= at then
			count = i
		end
	end
	if heard[1] < count then
		heard[1] = count
		sound("Tick", feet.Position)
		Fx.ring(Fx.down(feet.Position + Vector3.new(0, 0.3, 0)), 4 + 2 * count, 0.14, Paint.Window)
	end
	local since = u - TICKS[math.max(1, count)]
	local swell = math.max(0, 1 - since * 6) * 0.22
	steed:Pose(
		feet * CFrame.new(0, 0, 0),
		{ Squash = 1 - swell, Pitch = 10 * swell, Roll = 20 * math.sin(u * 40) * u * u }
	)
end

local function jumps(cue: Cue)
	local body = cue.Body
	local from: Vector3 = cue.Data.From.Position
	local to: Vector3 = cue.Data.At.Position
	local frames, fuse = cue.Data.Frames, cue.Data.Fuse
	local turn = corner(from, to)
	local steed = Steed.new(STEED)
	local bring = Carried.hide(body)
	task.delay(EMPTY_ARM, bring)
	local hurry = CFrame.lookAt(turn, to + Vector3.new(0, 0.01, 0))
	local heard = { 0 }
	local landed, taken = false, false
	local stop = Hands.draw(body, frames + fuse, function(frame)
		if frame <= frames then
			local u = frame / frames
			local first = u < 0.62
			local v = if first then u / 0.62 else (u - 0.62) / 0.38
			local a, b = if first then from else turn, if first then turn else to
			local flat = a:Lerp(b, v)
			local base = if first then from.Y + (to.Y + 1.2 - from.Y) * v else to.Y + 1.2 * (1 - v)
			local arc = math.sin(v * math.pi) * (if first then 5 else 3.4)
			local look = (b - a) * Vector3.new(1, 0, 1)
			local grown = math.min(1, frame / 5)
			steed:Pose(
				CFrame.lookAlong(
					Vector3.new(flat.X, base + arc - STEED * 0.4 * (1 - grown), flat.Z),
					if look.Magnitude > 0.1 then look.Unit else hurry.LookVector
				),
				{ Pitch = 34 * math.cos(v * math.pi), Tuck = math.sin(v * math.pi), Gallop = frame * 0.5, Reach = 20 }
			)
		else
			if not landed then
				landed = true
				Fx.dust(to, 4)
				sound("Hoof", to)
			end
			ticking(steed, CFrame.new(to) * hurry.Rotation, (frame - frames) / fuse, heard)
		end
	end, function()
		steed.Model:Destroy()
		flying[body] = nil
		if not taken then
			goesOff(to, 7)
		end
	end)
	flying[body] = function()
		taken = true
		stop()
	end
	-- The L it is about to draw, on the floor: two squares and one.
	Fx.arrow(Glow.floor(from), Glow.floor(turn), 1.1, frames / 60 + 0.1, Paint.Green)
	task.delay(frames / 60 * 0.5, Fx.arrow, Glow.floor(turn), Glow.floor(to), 1.1, 0.4, Paint.Green)
end

------------------------------------------------------------------------------------------------
-- Ride the Knight
------------------------------------------------------------------------------------------------

local SADDLE = CFrame.new(0, -0.35, 0.9) -- where it runs, seen from the floor under him

local function rides(cue: Cue)
	local body = cue.Body
	local caught = flying[body]
	if caught then
		caught()
	end
	local to: Vector3 = cue.Data.At.Position
	local frames, fuse = cue.Data.Frames, cue.Data.Fuse
	local steed = Steed.new(STEED + 0.4)
	local heard = { 0 }
	local at = body.Root.CFrame
	local last = Hands.feet(body)
	Hands.draw(body, frames + fuse, function(frame)
		if frame <= frames then
			local feet = Hands.feet(body)
			local u = frame / frames
			at = CFrame.lookAlong(feet, Paint.flat(body.Root.CFrame.LookVector)) * SADDLE
			steed:Pose(at, {
				Pitch = 26 * math.cos(u * math.pi),
				Tuck = math.sin(u * math.pi),
				Gallop = frame * 0.7,
				Reach = 34,
			})
			if (feet - last).Magnitude > 4 then
				last = feet
				Fx.squares(CFrame.lookAlong(at.Position, -at.LookVector), 1, 5, Paint.Leaf)
			end
		else
			local u = (frame - frames) / fuse
			local floor = CFrame.new(to) * at.Rotation
			ticking(steed, at:Lerp(floor, math.min(1, u * 4)), u, heard)
		end
	end, function()
		steed.Model:Destroy()
		goesOff(to, 7)
	end)
	if cue.Mine then
		Fx.speedLines(0.35, frames / 60)
	end
end

------------------------------------------------------------------------------------------------
-- Tractor Beam
------------------------------------------------------------------------------------------------

-- The mark: a small circle that grows tight around their feet. They see it too, that is the point.
local function mark(cue: Cue)
	local target = if cue.Data.Target then Bodies.get(cue.Data.Target) else nil
	if not target then
		return
	end
	local circle, inner = Glow.circle(16, Paint.Green, true), Glow.circle(8, Paint.Window)
	cue.Maid:Add(Hands.draw(cue.Body, cue.Data.Frames, function(frame, t)
		local at = CFrame.new(Glow.floor(target.Root.Position))
		circle.Place(at * CFrame.Angles(0, frame * 0.09, 0), 5.5 - 2.4 * t, 0.3, 0.1)
		inner.Place(at * CFrame.Angles(0, -frame * 0.09, 0), 1 + 0.4 * t, 0.18, 0.2)
	end, function()
		circle.Release()
		inner.Release()
	end))
	sound("BeamMark", target.Root.Position)
end

-- Where it comes down, whether they are still there or not.
local function lock(cue: Cue)
	local at: Vector3 = cue.Data.At.Position
	local frames, radius = cue.Data.Frames, cue.Data.Radius
	local beam, circle = Glow.beam(cue.Detail), Glow.circle(18, Paint.Window)
	sound("BeamOn", at)
	Hands.draw(cue.Body, frames + 12, function(frame)
		-- First a hair, then all of it, then it shuts from the sides.
		local open = math.clamp((frame - frames + 2) / 3, 0, 1)
		local shut = math.clamp((frame - frames - 4) / 8, 0, 1)
		beam.Place(at, math.max(0.12, radius * (0.05 + 0.95 * open) * (1 - shut)), 0.1 + 0.9 * shut * shut)
		circle.Place(CFrame.new(at), radius * (1.4 - 0.4 * math.min(1, frame / frames)), 0.35, 0.05 + 0.95 * shut)
	end, function()
		beam.Release()
		circle.Release()
		Glow.cropCircle(at, radius * 0.55, 1.1)
	end)
end

-- Dragged along on tiptoe: grass and dust go up with them.
local function pull(cue: Cue)
	local victim = cue.Victim
	if not victim then
		return
	end
	local beam = Glow.beam(cue.Detail)
	local last = victim.Root.Position
	local function draw(_: number, t: number)
		local floor = Glow.floor(victim.Root.Position)
		beam.Place(floor, 3.3 * (1 - 0.75 * math.clamp((t - 0.8) / 0.2, 0, 1)), 0.05)
		if (victim.Root.Position - last).Magnitude > 2.4 then
			last = victim.Root.Position
			Fx.squares(CFrame.lookAlong(floor, Vector3.yAxis), 3, 14, Paint.Green)
			Glow.cropCircle(floor, 1.3, 0.6)
		end
	end
	Hands.draw(victim, cue.Data.Frames, draw, beam.Release)
end

local function tractorBeam(cue: Cue)
	cue:Wait(7)
	-- The finger, and what it promises.
	Fx.star(Hands.at(cue.Body, "Right") + Vector3.new(0, 0.6, 0), 2.2, Paint.Window)
end

------------------------------------------------------------------------------------------------
-- Martian Gambit
------------------------------------------------------------------------------------------------

-- Two flat green blades through one point.
local function bigX(at: Vector3)
	local blades = {}
	for i = 1, 4 do
		blades[i] = Ink.spike({
			Color = if i <= 2 then Paint.Green else Paint.Window,
			Material = Enum.Material.Neon,
		})
	end
	Timeline.add(0.3, function(t)
		local eye = workspace.CurrentCamera.CFrame
		local out = 1 - (1 - t) ^ 4
		for i, blade in blades do
			local side = if i % 2 == 1 then 1 else -1
			local along = (eye.RightVector * side + eye.UpVector * (if i <= 2 then 1 else -1)).Unit
			blade.Place(Ink.facing(at, along, eye.Position), 13 * out, 2.6 * (1 - t))
		end
	end, function()
		for _, blade in blades do
			Ink.release(blade)
		end
	end)
end

-- A smoking L: three squares on, one across.
local function smokingL(at: Vector3, look: Vector3)
	local place = CFrame.lookAlong(at, look)
	Fx.square(place * CFrame.new(0, 0, 2.6), 2.6, 0.05, Paint.Green, { Depth = 7.8, Hold = 1.6 })
	Fx.square(place * CFrame.new(2.6, 0, -2.6), 2.6, 0.05, Paint.Green, { Hold = 1.6 })
	for i = 1, 5 do
		task.delay(0.2 + i * 0.22, function()
			Fx.dust((place * CFrame.new(random:NextNumber(0, 2.5), 0, random:NextNumber(-3, 5))).Position, 1.6)
		end)
	end
end

local function crosses(cue: Cue)
	local body = cue.Body
	local from, spot = cue.Data.From.Position, cue.Data.Spot.Position
	local to: Vector3, frames: number = cue.Data.At.Position, cue.Data.Frames
	local steed, beam = Steed.new(STEED), Glow.beam(cue.Detail)
	local look = Paint.flat(to - from)
	local bring = Carried.hide(body)
	task.delay(EMPTY_ARM, bring)
	local hoofs = 0
	Hands.draw(body, frames, function(frame, t)
		local feet = from:Lerp(to, t) * Vector3.new(1, 0, 1)
			+ Vector3.new(
				0,
				from.Y + (to.Y - from.Y) * math.min(1, t * 3) + math.sin(math.max(0, t - 0.55) / 0.45 * math.pi) * 3,
				0
			)
		steed:Pose(CFrame.lookAlong(feet, look), {
			Gallop = frame * 1.1,
			Reach = 46,
			Pitch = if t > 0.55 then 24 - 50 * (t - 0.55) / 0.45 else 5 * math.sin(frame * 1.1),
		})
		beam.Place(Glow.floor(spot:Lerp(to, t) + Vector3.new(0, 3, 0)), 3.6, 0.05)
		if frame - hoofs > 5 then
			hoofs = frame
			Fx.square(CFrame.lookAlong(feet, look), 1.4, 0.03, Paint.Green, { Hold = 0.35 })
		end
	end, function()
		steed.Model:Destroy()
		beam.Release()
		goesOff(to, 9)
		bigX(to + Vector3.new(0, 3.4, 0))
		smokingL(to, look)
		Fx.crack(to, 6)
		sound("SecondIdea", to)
	end)
end

-- The beam in his right hand and the knight in the left, while he explains.
local function martianGambit(cue: Cue)
	local body = cue.Body
	local ball = Pool.take("Ball", Vector3.one, Pool.Away, { Color = Paint.Green, Material = Enum.Material.Neon })
	cue.Maid:Add(Hands.draw(body, 26, function(frame)
		local size = 1.1 * Paint.over((frame - 4) / 8) + 0.12 * math.sin(frame * 0.9)
		ball.Size = Vector3.one * math.max(0.05, size)
		ball.CFrame = CFrame.new(Hands.at(body, "Right") + Vector3.new(0, 0.7, 0))
	end, function()
		Pool.give(ball)
	end))
end

return {
	AlienGambit = alienGambit,
	AlienGambitJump = jumps,
	RideTheKnightGo = rides,
	TractorBeam = tractorBeam,
	BeamMark = mark,
	BeamLock = lock,
	BeamPull = pull,
	MartianGambit = martianGambit,
	MartianGambitCross = crosses,
}
