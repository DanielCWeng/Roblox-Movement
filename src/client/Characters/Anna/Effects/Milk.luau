--!strict
-- The bucket, what is in it, and what is no longer in it. And the churn, which holds rather more.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Props = require("../Props")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local PATCHES = 6 -- of a puddle, round the one in the middle
local THIN = 0.07

-- In her hands until it stands. The one on the floor is the server's.
local function carries(cue: Cue)
	local body, move = cue.Body, cue.Move
	local bucket = Look.put(Props.bucket(), cue.Maid)
	Look.sound("BucketUp", body.Root)
	Hands.draw(body, if move then move.Startup + 1 else 21, function(frame)
		local at = Hands.between(body)
		if string.find(tostring(body.Model:GetAttribute("Style")), "Riding") then
			at = Hands.at(body, "Left")
		end
		bucket:PivotTo(
			CFrame.lookAlong(at - Vector3.new(0, 2.4, 0), Look.flat(body.Root.CFrame.LookVector))
				* CFrame.Angles(0, 0, 0.1 * math.sin(frame * 0.5))
		)
		bucket:ScaleTo(math.max(0.05, math.min(1, frame / 6)))
	end, function()
		bucket:PivotTo(Pool.Away)
	end)
end

-- A string of drops from the bucket to her mouth.
local function sip(cue: Cue, from: Vector3)
	local body = cue.Body
	local head = Hands.limb(body, "Head")
	if (head.Position - from).Magnitude > 30 then
		return
	end
	for i = 0, 4 do
		local drop = Pool.take("Ball", Vector3.one * 0.1, Pool.Away, { Color = Look.Milk })
		Timeline.add(0.4, function(t)
			local to = head.Position - Vector3.new(0, 0.2, 0)
			drop.Size = Vector3.one * (0.34 - 0.16 * t)
			drop.CFrame = CFrame.new(from:Lerp(to, Look.smooth(t)) + Vector3.new(0, 2.6 * math.sin(t * math.pi), 0))
		end, function()
			Pool.give(drop)
		end, i * 0.05)
	end
end

local function bucket(cue: Cue)
	local params: any = if cue.Move then cue.Move.Params else {}
	local model = Look.put(Props.bucket(), cue.Maid)
	local place = cue.At
	local age, tipped, sipped = 0, nil :: CFrame?, -1
	Look.sound("BucketDown", place.Position)
	Fx.dust(place.Position, 2)
	cue.Data.Each(function(at: CFrame, dt: number)
		if tipped then
			return
		end
		age += dt
		place = at
		local nudge = math.max(0, 1 - (age - sipped) * 5)
		Props.fill(model, math.clamp(1 - age / (params.Seconds or 8), 0, 1) * 0.86 + 0.1)
		model:PivotTo(
			at
				* CFrame.Angles(0, 0, 0.09 * nudge * math.sin(age * 40))
				* CFrame.new(0, 0.5 * math.max(0, 1 - age * 7), 0)
		)
	end)
	cue.Data.Said(function(name: string)
		if name == "Sip" then
			sipped = age
			Look.sound("Sip", place.Position, { Pitch = 0.9 + math.min(age * 0.05, 0.4) })
			sip(cue, place.Position + Vector3.new(0, 1.8, 0))
		elseif name == "Spill" and not tipped then
			tipped = place
			local way = CFrame.new(place.Position) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
			local rolls = Look.put(Props.bucket())
			Props.fill(rolls, 0)
			model:PivotTo(Pool.Away)
			Look.drops(place.Position + Vector3.new(0, 1.6, 0), 14, 14, 26)
			Fx.star(place.Position + Vector3.new(0, 1.5, 0), 3, Look.Milk)
			Timeline.add(1.4, function(t)
				local over = Look.pop(t * 3.4)
				rolls:PivotTo(
					way
						* CFrame.new(0, 1.0 * math.min(1, over), -4 * Look.out(t))
						* CFrame.Angles(math.rad(-90) * over, 0, 0)
						* CFrame.Angles(0, -6 * Look.out(t), 0)
						* CFrame.new(0, -0.8, 0)
				)
				if t > 0.8 then
					rolls:ScaleTo(math.max(0.02, (1 - t) / 0.2))
				end
			end, function()
				rolls:Destroy()
			end)
		end
	end)
end

-- White, thin and shining, with a rim that moves: nobody should be able to say they hadn't seen it.
local function spilt(cue: Cue)
	local radius: number, seconds: number = cue.Data.Radius, cue.Data.Seconds
	local floor = Look.floor(cue.Data.At)
	local seed = floor.X * 3.1 + floor.Z * 1.7
	local parts: { BasePart } = {}
	for i = 0, PATCHES do
		parts[i + 1] = Pool.take("Cylinder", Vector3.one * 0.05, Pool.Away, { Color = Look.Milk })
		parts[i + 1].Reflectance = 0.12
	end
	Look.sound("Splash", floor)
	Look.drops(floor + Vector3.new(0, 0.6, 0), 10, radius * 1.6, 16)
	Timeline.add(seconds, function(t)
		local age = t * seconds
		local out = Look.out(age * 3.2)
		local dry = math.clamp((1 - t) * seconds / 0.7, 0, 1)
		for i, part in parts do
			local angle = i * 1.047 + seed
			local far = if i == 1 then 0 else radius * (0.42 + 0.1 * math.sin(i * 5.3 + seed))
			local wide = if i == 1 then radius * 1.36 else radius * (0.92 + 0.16 * math.sin(i * 3.7 + seed))
			wide *= 1 + 0.02 * math.sin(age * 3 + i)
			part.Size = Vector3.new(THIN + i * 0.006, wide * out * dry + 0.05, wide * out * dry + 0.05)
			part.CFrame = CFrame.new(
				floor + Vector3.new(math.cos(angle) * far * out, THIN / 2, math.sin(angle) * far * out)
			) * CFrame.Angles(0, 0, math.pi / 2)
		end
	end, function()
		for _, part in parts do
			part.Reflectance = 0
			Pool.give(part)
		end
	end)
end

-- Awakened: a churn comes down in front of the cow. She gives it a push.
local FALLS = 12 -- frames
local function round(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 26
	local churn = Look.put(Props.churn(), cue.Maid)
	local landed, tipped = false, false
	local bucketful = Look.put(Props.bucket(), cue.Maid)
	Hands.draw(body, startup + 22, function(frame)
		local floor = Look.floor((body.Root.CFrame * CFrame.new(0, 0, -7.4)).Position)
		local base = CFrame.lookAlong(floor, Look.flat(body.Root.CFrame.LookVector))
		local down = math.clamp(frame / FALLS, 0, 1)
		local over = Look.smooth((frame - startup + 3) / 9)
		churn:PivotTo(
			base
				* CFrame.new(0, 26 * (1 - down) ^ 2, 0)
				* CFrame.new(0, 0, -1.5)
				* CFrame.Angles(math.rad(-96) * over, 0, 0)
				* CFrame.new(0, 0, 1.5)
		)
		if frame > startup + 14 then
			churn:ScaleTo(math.max(0.02, 1 - (frame - startup - 14) / 8))
		end
		-- She has had hers by then.
		local drinks = math.clamp(frame / 5, 0, 1) * math.clamp((17 - frame) / 3, 0, 1)
		bucketful:ScaleTo(math.max(0.02, 0.62 * drinks))
		bucketful:PivotTo(CFrame.new(Hands.at(body, "Left") - Vector3.new(0, 0.6, 0)) * body.Root.CFrame.Rotation)
		if frame >= FALLS and not landed then
			landed = true
			Fx.dust(floor, 5)
			Look.sound("ChurnLands", floor)
		elseif frame >= startup - 1 and not tipped then
			tipped = true
			Look.sound("ChurnFalls", floor)
			Look.drops(floor + Vector3.new(0, 3, 0), 16, 18, 20)
		end
	end)
end

local function swept(cue: Cue)
	local victim = cue.Victim
	if victim then
		Look.drops(victim.Root.Position - Vector3.new(0, 1.5, 0), 14, 13, 30)
		Fx.star(victim.Root.Position - Vector3.new(0, 1, 0), 4, Look.Milk)
	end
end

return {
	MilkBreak = carries,
	Bucket = bucket,
	Spilt = spilt,
	MilkBreakHit = swept,
	MilkRound = round,
	MilkRoundHit = swept,
}
