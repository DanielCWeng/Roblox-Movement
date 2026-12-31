--!strict
-- Light from above that fetches somebody, and what happens when a knight runs into it.

local Bodies = require("../../../Bodies")
local Carried = require("../Carried")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Given = require("./Given")
local Glow = require("../Glow")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Paint = require("../Paint")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")
local Steed = require("../Steed")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local random = Random.new()

local function sound(name: string, at: Vector3)
	Sounds.play(name, at, { Character = "Witty" })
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
	local circle, inner =
		Glow.circle(16, Paint.Green, true, cue.Detail), Glow.circle(8, Paint.Window, false, cue.Detail)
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
	local beam, circle = Glow.beam(cue.Detail), Glow.circle(18, Paint.Window, false, cue.Detail)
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
	local steed, beam = Steed.new(Given.Height), Glow.beam(cue.Detail)
	local look = Paint.flat(to - from)
	local bring = Carried.hide(body)
	task.delay(Given.EmptyArm, bring)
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
		Given.goesOff(to, 9)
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
	TractorBeam = tractorBeam,
	BeamMark = mark,
	BeamLock = lock,
	BeamPull = pull,
	MartianGambit = martianGambit,
	MartianGambitCross = crosses,
}
