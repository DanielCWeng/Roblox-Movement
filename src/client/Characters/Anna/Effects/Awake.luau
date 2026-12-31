--!strict
-- The herd: the start of the stampede, and four cows who sing.

local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Moves = require("../Cow/Moves")
local Stable = require("../Cow/Stable")

type Cue = ClientTypes.Cue

local SINGERS = 4
local AWAY = 6.4 -- studs from her
local RISES = 12 -- frames
local TURNS = { { 1 }, { 2, 3 }, { 1, 2, 3, 4 } } -- who sings in which ring
local LINE_HALF, LINE_LONG = 9, 34

-- They are heard before they are seen, and the ground shows where they will be.
local function stampede(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 32
	local params: any = if move then move.Params else {}
	Look.sound("HerdComes", body.Root)
	local line = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector))
	local half = params.Half or LINE_HALF
	for i = -1, 1 do
		local from = Look.floor((line * CFrame.new(i * half * 0.72, 0, -2)).Position) + Vector3.new(0, 0.12, 0)
		cue.Maid:Add(
			Fx.arrow(
				from,
				from + line.LookVector * LINE_LONG,
				half * 0.5,
				(startup + 6) / 60,
				if i == 0 then Look.Sky else Look.Milk
			)
		)
	end
	for _ = 1, 4 do
		cue:Wait(startup // 4)
		-- The earth is shaking a little, behind her.
		for i = -1, 1 do
			Fx.dust(Look.floor((line * CFrame.new(i * 6, 0, 8)).Position), 2.6)
		end
	end
	if cue.Mine then
		Fx.speedLines(0.6, 0.6)
	end
end

local function herdMoo(cue: Cue)
	local body, move = cue.Body, cue.Move
	local frames = if move then move.Startup + move.Active + 8 else 76
	local startup = if move then move.Startup else 20
	local rings: any = if move then (move.Params :: any).At else { 0, 18, 40 }
	local singers: { Company.Trotter } = {}
	local feet = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector))
	for i = 1, if cue.Detail < 0.5 then 2 else SINGERS do
		local at = feet * CFrame.Angles(0, math.rad(45 + 90 * i), 0) * CFrame.new(0, 0, -AWAY)
		singers[i] = Company.trotter(Stable.take(), CFrame.new(0, Look.floor(at.Position).Y - at.Y, 0) * at)
	end
	local over = false
	local function home()
		if not over then
			over = true
			for _, singer in singers do
				Fx.dust(singer.At.Position, 3)
				Stable.give(singer.Cow)
			end
		end
	end
	cue.Maid:Add(home)
	Look.sound("BreathIn", body.Root)
	Hands.draw(body, frames, function(frame)
		if over then
			return
		end
		for i, singer in singers do
			local up = Look.pop(frame / RISES) * math.clamp((frames - frame) / 6, 0, 1)
			local pose: any = Moves.gait(0, 0, frame / 60 + i, true)
			for ring, at in rings do
				local since = frame - startup - at
				if table.find(TURNS[ring], i) and since > -10 and since < 14 then
					local loud = if since < 0 then 0 else 1 - since / 14
					pose = Moves.blend(
						pose,
						if since < 0 then Moves.Poses.Low else Moves.Poses.Moos,
						if since < 0 then 0.6 else loud
					)
				end
			end
			singer.Cow.Place(singer.At * CFrame.new(0, -5.4 * (1 - up), 0), pose)
		end
	end, home)
	cue:Wait(4)
	for _, singer in singers do
		Fx.dust(singer.At.Position, 4)
	end
end

local function carriedOff(cue: Cue)
	local victim = cue.Victim
	if victim then
		Fx.squares(CFrame.new(victim.Root.Position) * CFrame.Angles(math.pi / 2, 0, 0), 8, 18, Look.Milk)
	end
end

return { Stampede = stampede, HerdMoo = herdMoo, HerdMooHit = carriedOff }
