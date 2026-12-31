--!strict
-- The Poisoned Pawn: something small that stands there for free, one line all the way to it, and three pawns behind his back.

local Body = require("./Body")
local ClientTypes = require("../../../ClientTypes")
local Cut = require("../Cut")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")

type Cue = ClientTypes.Cue

local CHEST = Vector3.new(0, 0.7, 0)
local BAIT, BAIT_AT = 1.7, 25 -- how tall it is, and how many studs away: just inside his reach
local TAKEN_WITHIN = 4
local EBONY, EBONY_EDGE = Color3.fromRGB(52, 46, 50), Color3.fromRGB(121, 129, 138)

local function sound(name: string, at: Vector3 | BasePart, pitch: number?)
	Sounds.play(name, at, { Character = "Fischer", Pitch = pitch })
end

local function pawn(cue: Cue, height: number, color: Color3, trim: Color3): Model
	local model = Pieces.piece("Pawn", height, { Color = color, Trim = trim, Detail = cue.Detail })
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(model)
	return model
end

local function floorOf(cue: Cue): CFrame
	return CFrame.lookAlong(Hands.feet(cue.Body), Look.flat(cue.Body.Root.CFrame.LookVector))
end

-- Up out of the floor, a little too far, and back.
local function rise(share: number): number
	return Look.smooth(share) + math.sin(math.clamp(share, 0, 1) * math.pi) * 0.22
end

local function poisonedPawn(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 22
	local bait = pawn(cue, BAIT, Look.Ivory, Look.White)
	local floor = floorOf(cue)
	local taken: number?
	cue.Maid:Add(Hands.draw(body, startup + 40, function(frame)
		if frame < startup - 4 then
			floor = floorOf(cue) -- it turns with him until he goes
		end
		local spot = floor * CFrame.new(0, 0, -BAIT_AT)
		local height = Paper.floor(spot.Position + Vector3.new(0, 1, 0), 9)
		if not height then
			bait:PivotTo(Pool.Away) -- over the edge of the board nothing stands
			return
		end
		local foot = CFrame.new(0, height - spot.Position.Y, 0) * spot
		if frame > startup and not taken and (body.Root.Position - foot.Position).Magnitude < TAKEN_WITHIN then
			taken = frame
		end
		local up = rise(frame / 7) - Look.smooth(Look.share(frame, startup + 26, startup + 38))
		if taken then
			local since = (frame - taken) / 60
			bait:PivotTo(
				foot
					* CFrame.new(3 * since, 13 * since - 34 * since * since, -16 * since)
					* CFrame.Angles(-9 * since, 0, -4 * since)
			)
		else
			bait:PivotTo(foot * CFrame.new(0, -BAIT * 1.3 * (1 - up), 0))
		end
	end))
	sound("PawnStands", (floor * CFrame.new(0, 0, -BAIT_AT)).Position)
	cue:Wait(8)
	Fx.star((floor * CFrame.new(0, BAIT, -BAIT_AT)).Position, 2, Look.White)
	Cut.floor(floor * Vector3.new(0, 0, -2), floor * Vector3.new(0, 0, 1 - BAIT_AT), 0.12, 0.9, 0.16)
	cue:Wait(startup - 14)
	Fx.star(Hands.limb(body, "RightHand").CFrame * Vector3.new(0, 0, -2), 2.4, Look.White)
	cue:Wait(6)
	Body.ribbon(cue, "Right", 14)
	Fx.dust(Hands.feet(body), 5)
	if cue.Mine then
		Fx.speedLines(0.4, 0.2)
	end
	local line = Cut.hold(body.Root.Position + CHEST, 0.8)
	cue.Maid:Add(line.Close)
	cue.Maid:Add(Hands.draw(body, 14, function()
		line.Grow(body.Root.Position + CHEST + Look.flat(body.Root.CFrame.LookVector) * 2.6)
	end))
	cue:Wait(13)
	line.Close()
end

-- The one long line has gone through them, and a second one stands across it.
local function poisonedPawnHit(cue: Cue)
	local victim = cue.Victim
	if victim then
		local at = victim.Root.Position + CHEST
		local look = Look.flat(cue.At.LookVector)
		local across = cue.At.RightVector * 4.4 + Vector3.new(0, 2.6, 0)
		Cut.open(at - look * 7, at + look * 9, 1.1, 0.34)
		Cut.open(at - across, at + across, 0.8, 0.34, 0.05)
		Fx.streaks(CFrame.lookAlong(at, look), 8, 13, Look.White)
		Fx.debris(at - Vector3.new(0, 2, 0), 8, 20)
	end
end

------------------------------------------------------------------------------------------------
-- Locked in
------------------------------------------------------------------------------------------------

-- Where they come up, seen from his feet, and in which frame. The first two hold the blade between them.
local PAWNS = {
	{ At = Vector3.new(-0.78, 0, -5), Tall = 2.9, Up = 1 },
	{ At = Vector3.new(0.78, 0, -5), Tall = 2.9, Up = 5 },
	{ At = Vector3.new(0.2, 0, 3), Tall = 3.4, Up = 10 },
}
local RISES = 6
local TUGS = { 20, 30, 42 }
local LOOSE, SUNK = 49, 60

local function lockedIn(cue: Cue)
	local body = cue.Body
	local floor = floorOf(cue)
	local models = {}
	for i, one in PAWNS do
		models[i] = pawn(cue, one.Tall, EBONY, EBONY_EDGE)
	end
	cue.Maid:Add(Hands.draw(body, SUNK + 2, function(frame)
		local shake = 0
		for _, tug in TUGS do
			local since = frame - tug
			if since > 0 and since < 9 then
				shake = math.sin(since * 2.4) * (1 - since / 9) * 0.09
			end
		end
		for i, one in PAWNS do
			local up = rise((frame - one.Up) / RISES) - Look.smooth(Look.share(frame, LOOSE + i, SUNK - 3 + i))
			-- Once the blade is out, the two that held it lean apart.
			local apart = Look.smooth(Look.share(frame, LOOSE - 1, LOOSE + 4)) * math.sign(one.At.X) * 0.3
			models[i]:PivotTo(
				if frame < one.Up
					then Pool.Away
					else floor * CFrame.new(one.At + Vector3.new(0, -one.Tall * 1.15 * (1 - up), 0)) * CFrame.Angles(
						0,
						0,
						-(if i < 3 then shake + apart else 0)
					)
			)
		end
	end))
	local frame = 0
	local function waitFor(at: number)
		cue:Wait(at - frame)
		frame = at
	end
	for i, one in PAWNS do
		waitFor(one.Up)
		sound("PawnCloses", floor * one.At, 1 - 0.1 * i)
		Fx.dust(floor * one.At, 2.4)
	end
	local blade = floor * Vector3.new(0, 1.9, -5)
	for i, tug in TUGS do
		waitFor(tug)
		sound("BladeSticks", blade, 1 + 0.08 * i)
		Fx.debris(blade, 3, 9, EBONY_EDGE)
	end
	waitFor(LOOSE)
	sound("BladeLoose", blade)
	Fx.star(blade, 2.6, Look.White)
	Fx.debris(blade, 6, 16, EBONY)
end

return {
	PoisonedPawn = poisonedPawn,
	PoisonedPawnHit = poisonedPawnHit,
	LockedIn = lockedIn,
}
