--!strict
-- Knights that are thrown, and ridden.

local Carried = require("../Carried")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Given = require("./Given")
local Glow = require("../Glow")
local Hands = require("../../../Moves/Hands")
local Marker = require("../Marker")
local Paint = require("../Paint")
local Sounds = require("../../../Sound/Sounds")
local Steed = require("../Steed")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local function sound(name: string, at: Vector3)
	Sounds.play(name, at, { Character = "Witty" })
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
	local steed = Steed.new(Given.Height)
	local bring = Carried.hide(body)
	task.delay(Given.EmptyArm, bring)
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
					Vector3.new(flat.X, base + arc - Given.Height * 0.4 * (1 - grown), flat.Z),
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
			Given.goesOff(to, 7)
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

local RIDDEN = 6.4 -- studs: the head has to show in front of him
local SADDLE = CFrame.new(0, -0.9, -1.1) -- where it runs, seen from the floor under him

local function rides(cue: Cue)
	local body = cue.Body
	local caught = flying[body]
	if caught then
		caught()
	end
	local to: Vector3 = cue.Data.At.Position
	local frames, fuse = cue.Data.Frames, cue.Data.Fuse
	local steed = Steed.new(RIDDEN)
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
		Given.goesOff(to, 7)
	end)
	if cue.Mine then
		Fx.speedLines(0.35, frames / 60)
	end
end

return {
	AlienGambit = alienGambit,
	AlienGambitJump = jumps,
	RideTheKnightGo = rides,
}
