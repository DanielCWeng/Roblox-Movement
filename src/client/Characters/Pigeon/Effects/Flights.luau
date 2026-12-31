--!strict
--[[
	Take Off and The Sky Is Ours, up and down. Up: every beat leaves a ring, awake its friends carry it by the shoulders. Down: from
	the moment it turns, the square where it will land is on the floor, as big as the blow.
]]

local Animator = require("../../../Anim/Animator")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Flock = require("../Flock")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local MOVES: any = Characters.get("Pigeon").Moves
local BEAT = 11 -- frames between two beats of its wings on the way up
local CARRIERS, CARRIER = 10, 1.1
local FOLLOWERS, FOLLOWER = 22, 1
local DEEP = 80 -- studs under it that are looked at for a floor

local function leaves(cue: Cue)
	local body = cue.Body
	local floor = Hands.feet(body)
	Fx.dust(floor, 6)
	Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), 10, 0.26, Look.Pale)
	Look.feathers(CFrame.lookAlong(floor + Vector3.new(0, 1, 0), Vector3.yAxis), 9, 14)
end

local function beats(cue: Cue, frames: number)
	local body = cue.Body
	for i = 1, math.floor(frames / BEAT) do
		cue:Wait(BEAT)
		Look.sound("Flap", body.Root, { Pitch = 0.92 + i * 0.05 })
		Fx.ring(CFrame.lookAlong(Hands.feet(body), Vector3.yAxis), 6, 0.22, Look.Pale)
		Look.feathers(CFrame.lookAlong(body.Root.Position, -Vector3.yAxis), 1, 9)
	end
end

local function takeOff(cue: Cue)
	local move = cue.Move
	cue:Wait(if move then move.Startup else 9)
	leaves(cue)
	beats(cue, if move then move.Active else 45)
end

-- Five at each shoulder. They do all of the work, it takes all of the credit.
local function carried(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup, active = if move then move.Startup else 10, if move then move.Active else 47
	local flock = Flock.new(CARRIERS, CARRIER, if cue.Detail < 0.6 then "Plain" else "Fine")
	cue.Maid:Add(Hands.draw(body, startup + active + 4, function(frame, t)
		local hidden = Doubles.isCovered(body)
		local comes = math.max(0, 1 - frame / startup)
		for i = 1, CARRIERS do
			local side = if i % 2 == 0 then 1 else -1
			local along = math.floor((i - 1) / 2)
			local bob = math.sin(frame * 0.35 + i) * 0.16
			local at = body.Root.CFrame
				* CFrame.new(
					side * (0.9 + along * 0.72 + comes * 9),
					1.9 + (along % 2) * 0.5 + bob + comes * 5,
					0.5 + (along % 2) * 0.7 + comes * 6
				)
				* CFrame.Angles(0.3, side * -0.2, 0)
			if hidden or t >= 1 then
				flock.Hide(i)
			else
				flock.Put(i, at, Flock.flap(frame / 60, i, 30))
			end
		end
		flock.Show()
	end, flock.Give))
	cue:Wait(startup)
	leaves(cue)
	beats(cue, active)
end

-- Where its feet will be, if nothing is in the way.
local function landing(body: Body, moveId: string): Vector3?
	local dive = MOVES[moveId].Motion[1]
	local from = body.Root.Position
	local way = Look.flat(body.Root.CFrame.LookVector)
	local at = from
	for _ = 1, 3 do -- the floor there may be higher or lower than the floor here
		local floor = Paper.floor(Vector3.new(at.X, from.Y, at.Z), DEEP)
		if not floor then
			return nil
		end
		local down = math.max(0, from.Y - 3 - floor)
		at = from + way * dive.Forward * down / dive.Speed
		at = Vector3.new(at.X, floor, at.Z)
	end
	return at
end

local function dive(moveId: string, awake: boolean): ClientTypes.Effect
	return function(cue)
		local body = cue.Body
		local startup = if cue.Move then cue.Move.Startup else 7
		local radius = MOVES[moveId].Hit.Shape.Radius
		local at = landing(body, moveId)
		if at then
			cue.Maid:Add(Fx.square(Fx.down(at + Vector3.new(0, 0.1, 0)), radius * 1.8, startup / 60, Look.Orange, {
				Hold = 0.5,
				Danger = not cue.Mine,
			}))
		end
		Fx.star(Hands.limb(body, "Head").Position, 2.6, Look.Orange)
		if awake then
			local flock = Flock.new(FOLLOWERS, FOLLOWER, if cue.Detail < 0.8 then "Plain" else "Fine")
			cue.Maid:Add(Hands.draw(body, 60, function(frame)
				local hidden = Doubles.isCovered(body)
				local root = body.Root.Position
				local way = Look.flat(body.Root.CFrame.LookVector) * 0.7 - Vector3.yAxis
				local line = CFrame.lookAlong(root, way.Unit)
				for i = 1, FOLLOWERS do
					local back = 1.5 + i * 0.75
					local wide = (0.8 + i * 0.16) * math.min(1, frame / 6)
					local place = line * CFrame.Angles(0, 0, i * 2.4 + frame * 0.16) * CFrame.new(wide, 0, back)
					if hidden then
						flock.Hide(i)
					else
						flock.Put(i, place * CFrame.Angles(0, 0, -i * 2.4), 0.9 + 0.2 * math.sin(frame + i))
					end
				end
				flock.Show()
			end, flock.Give))
		end
		cue:Wait(startup)
		if cue.Mine then
			Fx.speedLines(0.6, 0.3)
		end
		for _ = 1, 5 do
			Fx.streaks(CFrame.lookAlong(body.Root.Position + Vector3.new(0, 4, 0), Vector3.yAxis), 3, 7, Look.Pale)
			cue:Wait(4)
		end
	end
end

-- After a landing the whole flock goes up again, in every direction, all at once.
local function scatter(cue: Cue, at: Vector3, count: number)
	local flock = Flock.new(count, FOLLOWER, if cue.Detail < 0.8 then "Plain" else "Fine")
	cue.Maid:Add(Hands.draw(cue.Body, 52, function(frame, t)
		for i = 1, count do
			local turn = CFrame.new(at) * CFrame.Angles(0, i * 2.4, 0)
			local far, high = 1 + 15 * t ^ 0.7, 1 + (6 + i % 5) * t + 12 * t * t
			local place = turn * CFrame.new(0, high, -far) * CFrame.Angles(0.5, 0, 0)
			if t > 0.94 then
				flock.Hide(i)
			else
				flock.Put(i, place, Flock.flap(frame / 60, i, 34))
			end
		end
		flock.Show()
	end, flock.Give))
end

local function lands(awake: boolean): ClientTypes.Effect
	return function(cue)
		local body = cue.Body
		local floor = Hands.feet(body)
		Animator.play(body, "SwoopLands", "Action", { FadeSeconds = 0.03 })
		Look.sound(if awake then "FlockLands" else "Lands", body.Root)
		local wide = if awake then 24 else 14
		Fx.crack(floor, wide * 0.36)
		Fx.dust(floor, wide * 0.5)
		Fx.debris(floor, if awake then 12 else 6, 30)
		Fx.ring(Fx.down(floor + Vector3.new(0, 0.4, 0)), wide, 0.3, Look.Pale)
		Look.feathers(CFrame.lookAlong(floor + Vector3.new(0, 1, 0), Vector3.yAxis), wide, 18)
		if awake then
			scatter(cue, floor, 20)
			cue:Wait(52)
		end
	end
end

return {
	TakeOff = takeOff,
	Swoop = dive("Swoop", false),
	SwoopLands = lands(false),
	TheSky = carried,
	TheSkyFalls = dive("TheSkyFalls", true),
	TheSkyFallsLands = lands(true),
}
