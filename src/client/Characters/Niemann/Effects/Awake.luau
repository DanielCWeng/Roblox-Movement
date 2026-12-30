--!strict
-- Still Leading: Rapid Fire, Curtain Call, the Rollercoaster and Swagger. Louder is in Tap.

local Boards = require("../Boards")
local ClientTypes = require("../../../ClientTypes")
local Coaster = require("../Coaster")
local Fx = require("../../../Fx/Fx")
local Glitter = require("../Glitter")
local Hands = require("../../../Moves/Hands")
local Marquee = require("../Marquee")
local Paper = require("../../../Fx/Paper")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local GOLD, RASPBERRY, IVORY = Glitter.Gold, Glitter.Raspberry, Glitter.Ivory
local flat = Glitter.flat

local function play(name: string, at: BasePart | Vector3, volume: number?, pitch: number?)
	Sounds.play(name, at, { Character = "Niemann", Volume = volume, Pitch = pitch })
end

------------------------------------------------------------------------------------------------
-- Rapid Fire
------------------------------------------------------------------------------------------------

local function rapidPawns(cue: Cue)
	local body, move = cue.Body, cue.Move
	cue:Wait(if move then move.Startup else 12)
	local count = if move and move.Params then move.Params.Pawns or 5 else 5
	for i = 1, count do
		local hand = Hands.at(body, if i % 2 == 1 then "Right" else "Left") + Vector3.new(0, 0.4, 0)
		Fx.star(hand, 3, if i % 2 == 1 then GOLD else RASPBERRY)
		Fx.streaks(CFrame.lookAlong(hand, body.Root.CFrame.LookVector), 4, 7, GOLD)
		play("PawnFlies", hand, 1, 0.9 + i * 0.08)
		cue:Wait(if move then move.Every or 5 else 5)
	end
end

------------------------------------------------------------------------------------------------
-- Curtain Call
------------------------------------------------------------------------------------------------

local BOX, WALL = 7.6, 7.6 -- studs: as wide as a wall of the box, and as high
local LIES = 70 -- frames the open box stays on the floor

local boxes: { [Body]: { Boards.Half } } = {}

-- Four walls round `at`. open: 0 upright, 1 flat on the floor like petals. tip: degrees the whole box leans away from him.
local function placeBox(walls: { Boards.Half }, at: CFrame, open: number, tip: number, stretch: number)
	local leaning = at * CFrame.new(0, 0, -BOX / 2) * CFrame.Angles(math.rad(-tip), 0, 0) * CFrame.new(0, 0, BOX / 2)
	for i, wall in walls do
		local side = leaning * CFrame.Angles(0, math.rad(90 * i), 0) * CFrame.new(0, 0, -BOX / 2 * stretch)
		wall.Model:PivotTo(side * CFrame.Angles(math.rad(-90 * open), 0, 0))
	end
end

-- The rope that isn't there: gold, from his hands up into the dark.
local function curtainCall(cue: Cue)
	local body = cue.Body
	local rope = Pool.take("Block", Vector3.one, Pool.Away, { Color = GOLD })
	local stop = Hands.draw(body, 34, function(frame)
		local hands = Hands.between(body)
		local shown = math.clamp((frame - 4) / 6, 0, 1)
		local gone = math.clamp((frame - 24) / 10, 0, 1) ^ 2
		if shown > 0 then
			rope.Size = Vector3.new(0.26, 18 * shown, 0.26)
			rope.CFrame = CFrame.new(hands + Vector3.new(0, 9 * shown - 1 + gone * 22, 0))
		end
	end)
	cue.Maid:Add(function()
		stop()
		Pool.give(rope)
	end)
	cue:Wait(20)
	Fx.streaks(CFrame.lookAlong(Hands.between(body), -Vector3.yAxis), 5, 7, GOLD)
end

local function curtainRise(cue: Cue)
	local at, frames = cue.Data.At :: CFrame, cue.Data.Frames or 14
	local walls: { Boards.Half } = {}
	for _ = 1, 4 do
		table.insert(walls, Boards.half(nil, BOX, WALL))
	end
	boxes[cue.Body] = walls
	cue.Maid:Add(Fx.square(at, 14, frames / 60, RASPBERRY, { Danger = not cue.Mine, Hold = 0.05 }))
	play("BoardsRise", at.Position, 1, 0.8)
	Hands.draw(cue.Body, frames, function(_, t)
		if boxes[cue.Body] == walls then
			local up = if t < 0.6 then 0.55 * (1 - (1 - t / 0.6) ^ 2) else 0.55 + 0.45 * ((t - 0.6) / 0.4) ^ 3
			placeBox(walls, at, 1 - up, 0, 1.5 - 0.5 * up)
		end
	end)
	cue.Maid:Add(function()
		if boxes[cue.Body] == walls then
			boxes[cue.Body] = nil
			Boards.destroy(walls)
			Glitter.splinters(at * CFrame.new(0, 3, 0), 8, 8)
		end
	end)
end

-- Shut: it wobbles as if somebody in there had an opinion, and takes a bow.
local function curtainShut(cue: Cue)
	local at, frames = cue.Data.At :: CFrame, cue.Data.Frames or 26
	local walls = boxes[cue.Body]
	Fx.dust(at.Position, 7)
	Fx.ring(CFrame.lookAlong(at.Position + Vector3.new(0, 3, 0), at.LookVector), 14, 0.24, GOLD)
	play("BoardsClap", at.Position, 1, 0.85)
	if not walls then
		return
	end
	Hands.draw(cue.Body, frames, function(frame, t)
		if boxes[cue.Body] == walls then
			local wobble = math.sin(frame * 1.5) * 2.4 * (1 - t)
			local bow = math.sin(math.clamp((t - 0.3) / 0.7, 0, 1) * math.pi) * 20
			placeBox(walls, at * CFrame.Angles(0, 0, math.rad(wobble)), 0, bow, 1)
		end
	end)
end

-- Up with everything that was in it. The boards lie there like petals until somebody clears them away.
local function curtainBow(cue: Cue)
	local at = cue.Data.At :: CFrame
	local walls = boxes[cue.Body]
	boxes[cue.Body] = nil
	local middle = at.Position + Vector3.new(0, 3, 0)
	local up = CFrame.lookAlong(at.Position + Vector3.new(0, 1, 0), Vector3.yAxis)
	Fx.star(middle, 10, GOLD)
	Fx.ring(Fx.down(at.Position + Vector3.new(0, 0.4, 0)), 20, 0.3, GOLD)
	Fx.streaks(up, 12, 18, IVORY)
	Fx.crack(at.Position, 8)
	Glitter.confetti(up, math.ceil(34 * cue.Detail), 42, 0.4)
	Glitter.spot(CFrame.new(at.Position), 9, 1.1)
	play("CurtainBow", middle)
	if walls then
		Hands.draw(cue.Body, LIES, function(frame)
			local open = math.clamp(frame / 11, 0, 1) ^ 2
			local bounce = math.sin(math.clamp((frame - 11) / 8, 0, 1) * math.pi) * 0.06
			local sink = math.clamp((frame - (LIES - 14)) / 14, 0, 1)
			placeBox(walls, at * CFrame.new(0, 0.2 - 0.9 * sink, 0), open - bounce, 0, 1)
		end, function()
			Boards.destroy(walls)
		end)
	end
end

------------------------------------------------------------------------------------------------
-- Rollercoaster
------------------------------------------------------------------------------------------------

local SLEEPERS = 2.4 -- studs between two pieces of track
local TRACK_STAYS = 44 -- frames
local SEAT = 2.55 -- studs from the wheels to the middle of his body

type Laid = { Model: Model, At: CFrame, Born: number }

local function rollercoaster(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 24
	local active = if move then move.Active else 32
	local car = Coaster.car()
	cue.Maid:Add(car)
	local laid: { Laid } = {}
	local last = body.Root.Position
	local look = flat(body.Root.CFrame.LookVector)
	local pitch, climbed = 0, 0
	local isOver = false
	local place = Pool.Away
	play("BarShuts", body.Root)
	-- It draws longer than the move takes: the track falls after he has gone.
	Hands.draw(body, startup + active + TRACK_STAYS + 6, function(frame)
		local now = body.Root.Position
		local way = now - last
		if way.Magnitude > 0.05 then
			local ahead = flat(way)
			if Vector3.new(way.X, 0, way.Z).Magnitude > 0.02 then
				look = ahead
			end
			local steep = math.atan2(way.Y, math.max(0.12, Vector3.new(way.X, 0, way.Z).Magnitude))
			pitch += (math.clamp(steep, -1.1, 0.95) - pitch) * 0.3
		else
			pitch *= 0.9
		end
		if not isOver and frame < startup + active then
			local shown = math.clamp(frame / 6, 0, 1)
			place = CFrame.lookAlong(now, look) * CFrame.Angles(pitch, 0, 0) * CFrame.new(0, -SEAT, 0)
			car:PivotTo(place * CFrame.new(0, (1 - shown) ^ 2 * 8, 0))
			local previous = laid[#laid]
			if frame > 5 and (not previous or (previous.At.Position - place.Position).Magnitude > SLEEPERS) then
				table.insert(laid, { Model = Coaster.track(SLEEPERS + 0.4), At = place, Born = frame })
				climbed += 1
				if frame < startup + 4 then
					play("ChainClicks", now, 0.8, 1.1 - climbed * 0.03)
				end
			end
		elseif not isOver then
			isOver = true
			car:PivotTo(Pool.Away)
			Glitter.splinters(place * CFrame.new(0, 2, 0), 18, 24)
			Glitter.confetti(CFrame.lookAlong(now, Vector3.yAxis), math.ceil(20 * cue.Detail), 28)
			Fx.dust(place.Position, 6)
			play("CarBreaks", now)
		end
		last = now
		-- Every piece waits its turn, drops and is gone.
		for i = #laid, 1, -1 do
			local piece = laid[i]
			local age = frame - piece.Born
			if age > TRACK_STAYS then
				piece.Model:Destroy()
				table.remove(laid, i)
			else
				local fall = math.max(0, age - (TRACK_STAYS - 18)) / 18
				local grow = math.clamp(age / 4, 0, 1)
				piece.Model:PivotTo(
					piece.At
						* CFrame.new(0, -0.6 * (1 - grow) - 9 * fall * fall, 0)
						* CFrame.Angles(0, 0, fall * (if piece.Born % 2 == 0 then 1.2 else -1.2))
				)
			end
		end
	end, function()
		for _, piece in laid do
			piece.Model:Destroy()
		end
	end)
	cue.Maid:Add(function()
		isOver = true
	end)
	cue:Wait(startup + 5)
	play("CarRuns", body.Root)
	Fx.star(body.Root.Position + Vector3.new(0, 1, 0), 5, IVORY)
	for _ = 1, math.floor((active - 5) / 3) do
		local back = CFrame.lookAlong(body.Root.Position, -look)
		Fx.streaks(back, 4, 14, if cue.Detail > 0.5 then GOLD else IVORY)
		cue:Wait(3)
	end
end

local function rollercoasterHit(cue: Cue)
	local victim = cue.Victim
	if victim then
		local at = CFrame.lookAlong(victim.Root.Position, cue.At.LookVector + Vector3.new(0, 0.5, 0))
		Fx.star(at.Position, 9, GOLD)
		Fx.streaks(at, 12, 18, GOLD)
		Fx.debris(Hands.feet(victim), 10, 26)
		Glitter.confetti(at, 14, 30)
	end
end

------------------------------------------------------------------------------------------------
-- Swagger
------------------------------------------------------------------------------------------------

local STEPS = { 8, 22, 36 } -- frames of the pose at which a heel comes down

local function swagger(cue: Cue)
	local body = cue.Body
	cue.Maid:Add(Hands.draw(body, 48, function()
		local ring = body.Costume.Marquee
		if ring then -- all of them, brighter than they are
			for i = 1, body.Model:GetAttribute("Bulbs") :: number? or 0 do
				local bulb = ring:FindFirstChild("Bulb" .. i)
				if bulb then
					Marquee.light(bulb :: BasePart, true, 1)
				end
			end
		end
	end))
	local before = 0
	for i, frame in STEPS do
		cue:Wait(frame - before)
		before = frame
		local feet = Hands.feet(body)
		local floor = Paper.floor(feet + Vector3.new(0, 2, 0), 8) or feet.Y
		local at = CFrame.lookAlong(Vector3.new(feet.X, floor, feet.Z), flat(body.Root.CFrame.LookVector))
		Fx.square(at, 3 + i, 0.05, if i == 2 then RASPBERRY else GOLD, { Hold = 0.3 })
		Glitter.confetti(CFrame.lookAlong(feet, Vector3.yAxis), 4, 12)
		play("Heel", feet, 1, 1 + i * 0.12)
	end
end

return {
	RapidPawns = rapidPawns,
	CurtainCall = curtainCall,
	CurtainRise = curtainRise,
	CurtainShut = curtainShut,
	CurtainBow = curtainBow,
	Rollercoaster = rollercoaster,
	RollercoasterHit = rollercoasterHit,
	Swagger = swagger,
}
