--!strict
-- Flicked Pawn, Folding Boards, Mic Drop, Grand Entrance, No Comment. Speaks for Itself is in Tap, with Louder.

local Boards = require("../Boards")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glitter = require("../Glitter")
local Hands = require("../../../Moves/Hands")
local Own = require("../../../Control/Own")
local Paper = require("../../../Fx/Paper")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Sign = require("../Sign")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local GOLD, RASPBERRY, IVORY, NIGHT = Glitter.Gold, Glitter.Raspberry, Glitter.Ivory, Glitter.Night
local NEON = Enum.Material.Neon
local flat = Glitter.flat

local function play(name: string, at: BasePart | Vector3, volume: number?, pitch: number?)
	Sounds.play(name, at, { Character = "Niemann", Volume = volume, Pitch = pitch })
end

local function ribbon(cue: Cue, limb: string, wide: number, color: Color3)
	local part = Hands.limb(cue.Body, limb)
	Fx.trail(part, Vector3.new(0, -wide / 2, 0), Vector3.new(0, wide / 2, 0), color, 0.18, cue.Maid)
end

local function effects(): Instance?
	return workspace:FindFirstChild("Effects")
end

------------------------------------------------------------------------------------------------
-- Flicked Pawn (and Rapid Fire's five)
------------------------------------------------------------------------------------------------

local PAWN = 1.7

local function pawn(maid: ClientTypes.Maid?): Model
	local model = Pieces.piece("Pawn", PAWN, { Color = GOLD, Trim = RASPBERRY })
	model:PivotTo(Pool.Away)
	model.Parent = effects()
	if maid then
		maid:Add(model)
	end
	return model
end

-- It stands on his thumb. He turns it until it looks the right way.
local function flickedPawn(cue: Cue)
	local body = cue.Body
	local startup = if cue.Move then cue.Move.Startup else 14
	local model = pawn(cue.Maid)
	local stop = Hands.draw(body, startup, function(frame)
		local shown = math.clamp((frame - 2) / 3, 0, 1)
		local thumb = Hands.at(body, "Right") + Vector3.new(0, 0.5, 0)
		local turn = (1 - math.clamp(frame / startup, 0, 1)) ^ 2 * 9
		model:PivotTo(if shown > 0 then CFrame.new(thumb) * CFrame.Angles(0, turn, 0) else Pool.Away)
	end, function()
		model:PivotTo(Pool.Away)
	end)
	cue.Maid:Add(stop)
	-- The line he is looking along.
	cue:Wait(4)
	local from = Hands.at(body, "Right") + Vector3.new(0, 1, 0)
	Fx.streaks(CFrame.lookAlong(from, body.Root.CFrame.LookVector), 2, 9, IVORY)
	cue:Wait(startup - 4)
	local hand = Hands.at(body, "Right") + Vector3.new(0, 0.6, 0)
	Fx.star(hand, 2.6, GOLD)
	local way = CFrame.lookAlong(hand, body.Root.CFrame.LookVector)
	Fx.streaks(way, 5, 8, GOLD)
	Fx.ring(way, 6, 0.2, RASPBERRY)
end

-- It goes straight away from him, behind his own back: the frames it leaves on its first studs show him the way.
local FRAMES, FRAME_EVERY = 4, 7 -- how many, studs

-- Straight lines; a turn of its way is a wall, and every wall is a higher note.
local function pawnFlies(cue: Cue)
	local model = pawn(cue.Maid)
	local dot = Pool.take("Block", Vector3.new(0.5, 0.5, 0.5), Pool.Away, { Color = GOLD, Material = NEON })
	local tail = Build.part("Block", Vector3.new(0.2, 0.2, 0.2), cue.At, GOLD, { Transparency = 1, Anchored = true })
	tail.Parent = effects()
	Fx.trail(tail, Vector3.new(0, -0.45, 0), Vector3.new(0, 0.45, 0), GOLD, 0.28, cue.Maid)
	cue.Maid:Add(tail)
	cue.Maid:Add(function()
		Pool.give(dot)
	end)
	local spin, bounces = 0, 0
	local flown, framed = 0, 0
	local last: CFrame? = nil
	cue.Data.Each(function(at: CFrame, dt: number)
		spin += dt * 17
		flown += if last then (at.Position - last.Position).Magnitude else 0
		if framed < FRAMES and flown > (framed + 0.5) * FRAME_EVERY then
			framed += 1
			Fx.ring(at, 4.6 + 0.8 * framed, 0.26, if framed % 2 == 0 then IVORY else GOLD)
		end
		if last and dt > 0 and last.LookVector:Dot(at.LookVector) < 0.985 then
			bounces += 1
			local off = (at.LookVector - last.LookVector).Unit
			local wall = CFrame.lookAlong(at.Position, off)
			Fx.ring(wall, 3 + bounces, 0.2, if bounces % 2 == 0 then RASPBERRY else GOLD)
			Fx.star(at.Position, 2.4 + 0.5 * bounces, IVORY)
			Glitter.confetti(wall, 5, 12)
			play("PawnBounces", at.Position, 1, 2 ^ ((bounces - 1) * 4 / 12))
		end
		last = at
		tail.CFrame = at
		model:PivotTo(at * CFrame.Angles(-spin, 0, 0) * CFrame.new(0, -PAWN / 2, 0))
		dot.CFrame = at * CFrame.new(0, 0, 0.8) * CFrame.Angles(0, 0, spin)
	end)
end

-- Nobody hit: it stands on the floor and spins like a top until it has had enough.
local function pawnLands(cue: Cue)
	local at = cue.At
	if cue.Victim then
		Fx.squares(CFrame.lookAlong(at.Position, -at.LookVector), 8, 14, GOLD)
		Glitter.confetti(CFrame.lookAlong(at.Position, Vector3.yAxis), 6, 14)
		return
	end
	local floor = Paper.floor(at.Position, 24)
	if not floor or cue.Detail < 0.3 then
		return
	end
	local model = pawn()
	local from, down = at.Position, Vector3.new(at.X, floor, at.Z) - at.LookVector * Vector3.new(2, 0, 2)
	Hands.draw(cue.Body, 80, function(frame)
		local fall = math.clamp(frame / 10, 0, 1)
		local tired = math.clamp((frame - 34) / 34, 0, 1)
		local place = CFrame.new(from:Lerp(down, fall) + Vector3.new(0, math.sin(fall * math.pi) * 1.2, 0))
		local lean = math.rad(6 + 80 * tired ^ 3)
		local round = frame * 0.55 - frame * frame * 0.0022
		local radius = 0.25 + 0.5 * tired
		model:PivotTo(
			place
				* CFrame.Angles(0, round, 0)
				* CFrame.new(radius, 0, 0)
				* CFrame.Angles(0, 0, -lean)
				* CFrame.Angles(0, frame * 0.9, 0)
		)
	end, function()
		Fx.squares(CFrame.lookAlong(down + Vector3.new(0, 0.5, 0), Vector3.yAxis), 4, 7, GOLD)
		model:Destroy()
	end)
	play("PawnSpins", down, 0.6)
end

------------------------------------------------------------------------------------------------
-- Folding Boards
------------------------------------------------------------------------------------------------

local APART = 9 -- studs between the two boards before they shut

local rising: { [Body]: { Boards.Half } } = {}

local function foldingBoards(cue: Cue)
	cue:Wait(6)
	ribbon(cue, "LeftHand", 1, GOLD)
	ribbon(cue, "RightHand", 1, GOLD)
	cue:Wait(14)
	local between = Hands.between(cue.Body)
	Fx.star(between, 4, IVORY)
	Fx.ring(CFrame.lookAlong(between, cue.Body.Root.CFrame.LookVector), 5, 0.18, GOLD)
end

-- Data: At, on the floor, looking away from him; Frames until they are shut.
local function boardsRise(cue: Cue)
	local at, frames = cue.Data.At :: CFrame, cue.Data.Frames or 14
	local halves = Boards.pair()
	rising[cue.Body] = halves
	cue.Maid:Add(Fx.square(at, Boards.Width * 2, frames / 60, GOLD, { Danger = not cue.Mine, Hold = 0.05 }))
	Fx.dust(at.Position, 4)
	play("BoardsRise", at.Position)
	Hands.draw(cue.Body, frames, function(frame, t)
		if rising[cue.Body] == halves then
			local up = 1 - (1 - math.clamp(t / 0.5, 0, 1)) ^ 3
			local shut = math.clamp((frame - (frames - 4)) / 4, 0, 1) ^ 2
			-- They lean back a little before they go.
			local wait = math.sin(math.clamp((t - 0.4) / 0.35, 0, 1) * math.pi) * 1.2
			Boards.place(halves, Boards.jaws(at, APART + wait - (APART - 1.4) * shut, up))
		end
	end)
	cue.Maid:Add(function() -- somebody was quicker
		if rising[cue.Body] == halves then
			rising[cue.Body] = nil
			Boards.destroy(halves)
			Glitter.splinters(at * CFrame.new(0, 3, 0), 6, 8)
		end
	end)
end

local function boardsShut(cue: Cue)
	local at = cue.Data.At :: CFrame
	local halves = rising[cue.Body]
	rising[cue.Body] = nil
	local middle = at.Position + Vector3.new(0, Boards.Height / 2, 0)
	play("BoardsClap", middle)
	Fx.dust(at.Position, 6)
	-- Two halves of a square meet.
	for side = -1, 1, 2 do
		Fx.streaks(CFrame.lookAlong(middle, at.LookVector * side), 6, 9, GOLD)
	end
	Fx.ring(CFrame.lookAlong(middle, at.LookVector), 11, 0.24, GOLD)
	Fx.square(at, 9, 0.05, GOLD, { Hold = 0.25 })
	if not halves then
		return
	elseif cue.Data.Missed then
		Boards.destroy(halves) -- those that stay are drawn by StandingBoards
		return
	end
	-- They stay shut for as long as it hurts, then fall apart to the left and right.
	Hands.draw(cue.Body, 58, function(frame)
		local fall = math.clamp((frame - 14) / 14, 0, 1) ^ 2
		local sink = math.clamp((frame - 44) / 14, 0, 1)
		local shake = math.sin(frame * 2.4) * 0.12 * math.max(0, 1 - frame / 12)
		local place = at * CFrame.new(shake, -0.7 * sink, 0)
		Boards.place(halves, Boards.jaws(place, 1.4 + 1.2 * fall, 1 - fall))
	end, function()
		Boards.destroy(halves)
	end)
end

-- The next punch is the third of the string: the server says so too (server/Characters/Niemann/Boards).
local function foldingBoardsHit(cue: Cue)
	if cue.Body.IsLocal then
		Own.Chain.lastIndex = 2
		Own.Chain.chainDeadline = Own.time() + 1
	end
	local victim = cue.Victim
	if victim then
		Glitter.confetti(CFrame.lookAlong(victim.Root.Position + Vector3.new(0, 3, 0), Vector3.yAxis), 14, 20)
	end
end

-- The pair that stays, like an open book. Everything about them can be seen: how much they still take, who jumps at them.
local function standingBoards(cue: Cue)
	local halves = Boards.pair()
	local at = cue.At
	cue.Maid:Add(function()
		Boards.destroy(halves)
	end)
	local age, shake, health = 0, 0, 1
	cue.Data.Said(function(what: string, data: any)
		if what == "Bounce" then
			shake = 1
			local middle = at.Position + Vector3.new(0, 3.4, 0)
			Fx.ring(CFrame.lookAlong(middle, at.LookVector), 12, 0.25, GOLD)
			Glitter.confetti(CFrame.lookAlong(middle, -at.LookVector + Vector3.yAxis), 12, 20)
			play("BoardsBounce", middle)
		elseif what == "Hurt" then
			shake, health = 0.6, data.Share or health
			Glitter.splinters(at * CFrame.new(0, 3, 0), 3, 12)
			play("BoardsKnock", at.Position)
		end
	end)
	cue.Data.Each(function(_, dt: number)
		age += dt
		shake = math.max(0, shake - dt * 3)
		local opens = 1 - (1 - math.clamp(age / 0.22, 0, 1)) ^ 3
		local open = Boards.Open + math.sin(age * 34) * 9 * shake + (1 - health) * 8 * math.sin(age * 7)
		local shut = Boards.jaws(at, 1.4, 1)
		Boards.place(halves, shut, Boards.book(at, open), opens)
	end)
end

local function standingBoardsEnd(cue: Cue)
	local at, reason = cue.At, cue.Data.Reason
	if reason == "Burst" or reason == "Beaten" then
		Glitter.splinters(at * CFrame.new(0, 3.2, 0), if reason == "Burst" then 30 else 16, 26)
		Fx.squares(at * CFrame.new(0, 3.2, 0), 12, 22, GOLD)
		Fx.dust(at.Position, 5)
		play("BoardsBreak", at.Position)
		return
	end
	-- Shut, and gone: somebody has packed them up.
	local halves = Boards.pair()
	Timeline.add(0.4, function(t)
		local shut = Boards.book(at * CFrame.new(0, -Boards.Height * math.max(0, t - 0.5) * 2, 0), 88)
		Boards.place(halves, Boards.book(at, Boards.Open), shut, math.min(1, t * 2) ^ 2)
	end, function()
		Boards.destroy(halves)
	end)
	Fx.dust(at.Position, 3)
	play("BoardsKnock", at.Position, 0.7, 0.8)
end

------------------------------------------------------------------------------------------------
-- Mic Drop
------------------------------------------------------------------------------------------------

local function microphone(): Model
	local mic = Pieces.prop("Microphone", 1.7, { Color = NIGHT, Trim = GOLD })
	mic.Parent = effects()
	return mic
end

local held: { [Body]: Model } = {}

local function micDrop(cue: Cue)
	local body = cue.Body
	local mic = microphone()
	held[body] = mic
	ribbon(cue, "RightFoot", 1.2, GOLD)
	ribbon(cue, "LeftFoot", 1.2, GOLD)
	local stop = Hands.draw(body, 60, function()
		if held[body] == mic then
			mic:PivotTo(CFrame.new(Hands.at(body, "Right")) * CFrame.Angles(math.pi, 0, 0) * CFrame.new(0, -0.4, 0))
		end
	end)
	cue.Maid:Add(function()
		stop()
		if held[body] == mic then
			held[body] = nil
			mic:Destroy()
		end
	end)
	cue:Wait(4)
	Fx.streaks(CFrame.lookAlong(body.Root.Position, -Vector3.yAxis), 5, 8, GOLD)
end

local function micLands(cue: Cue)
	local body = cue.Body
	local feet = Hands.feet(body)
	local floor = Paper.floor(feet + Vector3.new(0, 2, 0), 10) or feet.Y
	local isHigh = cue.Data.High == true
	local size = if isHigh then 1.35 else 1
	feet = Vector3.new(feet.X, floor, feet.Z)
	Fx.crack(feet, 7 * size)
	Fx.dust(feet, 8 * size)
	Fx.ring(Fx.down(feet + Vector3.new(0, 0.3, 0)), 16 * size, 0.28, GOLD)
	Fx.square(CFrame.lookAlong(feet, flat(body.Root.CFrame.LookVector)), 14, 0.05, GOLD, { Hold = 0.22 })
	Fx.debris(feet, math.ceil(12 * size * cue.Detail), 20 * size)
	Glitter.spot(CFrame.new(feet), 8, 0.9)
	play("MicLands", feet, nil, if isHigh then 0.85 else 1)
	-- And the thing itself: two jumps, then it rolls.
	local mic = held[body] or microphone()
	held[body] = nil
	local from = Hands.at(body, "Right")
	local away = flat(from - body.Root.Position)
	Timeline.add(1.5, function(t)
		local s = t * 1.5
		local high = if s < 0.22
			then (from.Y - floor) * (1 - (s / 0.22) ^ 2)
			elseif s < 0.5 then math.sin((s - 0.22) / 0.28 * math.pi) * 1.1
			elseif s < 0.66 then math.sin((s - 0.5) / 0.16 * math.pi) * 0.35
			else 0
		local out = 0.6 * math.min(s, 0.66) + 2.4 * (1 - math.exp(-2.4 * math.max(0, s - 0.3)))
		local where = Vector3.new(from.X, floor + 0.22 + high, from.Z) + away * out
		local lying = math.clamp((s - 0.2) / 0.3, 0, 1)
		local along = away:Cross(Vector3.yAxis)
		mic:PivotTo(
			CFrame.lookAlong(where, along)
				* CFrame.Angles(0, 0, -out * 3)
				* CFrame.Angles(math.pi - lying * math.pi / 2, 0, 0)
				* CFrame.new(0, -0.8, 0)
		)
	end, function()
		mic:Destroy()
	end)
end

------------------------------------------------------------------------------------------------
-- Grand Entrance
------------------------------------------------------------------------------------------------

-- The light is there before he is.
local function grandEntrance(cue: Cue)
	local body, move = cue.Body, cue.Move
	local rush = move and move.Motion and move.Motion[1] :: any
	local distance, frames = if rush then rush.Distance else 30, if rush then rush.Frames else 14
	local startup = if move then move.Startup else 14
	local place, off = Glitter.spotlight(Pool.Away, 6, 18)
	local stop = Hands.draw(body, startup + frames + 24, function(frame)
		local look = flat(body.Root.CFrame.LookVector)
		if frame < startup + 1 then
			local there = body.Root.Position + look * distance
			local floor = Paper.floor(there + Vector3.new(0, 4, 0), 30) or Hands.feet(body).Y
			place(CFrame.lookAlong(Vector3.new(there.X, floor, there.Z), look), math.clamp((frame - 4) / 4, 0, 1) * 0.7)
		elseif frame > startup + frames - 2 then
			local feet = Hands.feet(body)
			local floor = Paper.floor(feet + Vector3.new(0, 2, 0), 20) or feet.Y
			local fade = math.clamp((startup + frames + 24 - frame) / 8, 0, 1)
			place(CFrame.lookAlong(Vector3.new(feet.X, floor, feet.Z), look), fade)
		end
	end)
	cue.Maid:Add(function()
		stop()
		off()
	end)
	Fx.dust(Hands.feet(body), 2)
	cue:Wait(startup)
	ribbon(cue, "RightFoot", 1.8, GOLD)
	ribbon(cue, "LeftHand", 0.8, RASPBERRY)
	Fx.dust(Hands.feet(body), 5)
	for _ = 1, 4 do
		Fx.streaks(CFrame.lookAlong(body.Root.Position, -body.Root.CFrame.LookVector), 3, 9, GOLD)
		cue:Wait(3)
	end
	cue:Wait(4)
	Glitter.confetti(CFrame.lookAlong(Hands.feet(body), Vector3.yAxis), math.ceil(16 * cue.Detail), 24)
	Glitter.flashbulb(body.Root.Position + Vector3.new(2.5, 3, 0), 2.4)
	play("TaDa", body.Root.Position)
end

local function throughBoards(cue: Cue)
	local at = cue.Body.Root.CFrame
	Fx.star(at.Position, 9, GOLD)
	Fx.ring(CFrame.lookAlong(at.Position, at.LookVector), 16, 0.3, GOLD)
	Fx.streaks(at, 10, 16, IVORY)
	if cue.Mine then
		Fx.speedLines(0.7, 0.3)
	end
	ribbon(cue, "RightLowerLeg", 2.6, IVORY)
end

------------------------------------------------------------------------------------------------
-- No Comment
------------------------------------------------------------------------------------------------

local function answer(cue: Cue, words: string): Model
	local model =
		Build.model("Answer", Sign.board(Vector3.new(2.1, 1.6, 0.16), CFrame.identity, words, IVORY, NIGHT, GOLD))
	-- In front of his palm, upright whatever his wrist does.
	model.Parent = effects()
	cue.Maid:Add(model)
	return model
end

local function carried(cue: Cue, model: Model, frames: number, tilt: number)
	local body = cue.Body
	cue.Maid:Add(Hands.draw(body, frames, function()
		local look = flat(body.Root.CFrame.LookVector)
		local hand = Hands.at(body, "Right")
		local out = flat(hand - body.Root.Position)
		local way = (look + out * tilt).Unit
		model:PivotTo(CFrame.lookAlong(hand + way * 0.6 + Vector3.new(0, 0.25, 0), way))
	end))
end

local PRESS_FROM, PRESS_WIDE = 38, 45 -- degrees to the side of where he looks

local function noComment(cue: Cue)
	local body = cue.Body
	local model = answer(cue, "?")
	carried(cue, model, 60, 0.9)
	local active = if cue.Move then cue.Move.Active else 36
	cue.Maid:Add(Fx.square(CFrame.lookAlong(Hands.feet(body), flat(cue.At.LookVector)), 5, 0.06, RASPBERRY, {
		Hold = (active + 4) / 60,
	}))
	-- The press is here.
	for i = 0, math.floor(active / 7) do
		-- On both sides of whoever stands in front of him, never over them.
		local angle = math.rad((if i % 2 == 0 then 1 else -1) * (PRESS_FROM + (i * 37) % PRESS_WIDE))
		local where = body.Root.CFrame * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0.5 + i % 3, -7)
		Glitter.flashbulb(where.Position, 2 + i % 2)
		play("Shutter", where.Position, 0.7)
		cue:Wait(7)
	end
end

local function caught(cue: Cue)
	local at = cue.Body.Root.CFrame * CFrame.new(0, 0.8, -2.2)
	Glitter.flashbulb(at.Position, 7)
	Fx.ring(at, 10, 0.22, GOLD)
	Fx.squares(at, 12, 18, IVORY)
	play("Shutter", at.Position, 1, 0.8)
	play("Refused", at.Position)
end

local function nextQuestion(cue: Cue)
	local model = answer(cue, "NEXT.")
	carried(cue, model, 24, 1.2)
	ribbon(cue, "RightHand", 2.4, GOLD)
	cue:Wait(7)
	local at = cue.Body.Root.CFrame * CFrame.new(0, 0.8, -3)
	Fx.streaks(at * CFrame.Angles(0, -0.9, 0), 9, 12, GOLD)
	Fx.ring(at, 9, 0.2, RASPBERRY)
	Glitter.confetti(at, 10, 20)
end

return {
	FlickedPawn = flickedPawn,
	FlickedPawnShot = pawnFlies,
	FlickedPawnShotEnd = pawnLands,
	FoldingBoards = foldingBoards,
	BoardsRise = boardsRise,
	BoardsShut = boardsShut,
	FoldingBoardsHit = foldingBoardsHit,
	StandingBoards = standingBoards,
	StandingBoardsEnd = standingBoardsEnd,
	MicDrop = micDrop,
	MicDropLands = micLands,
	GrandEntrance = grandEntrance,
	ThroughBoards = throughBoards,
	NoComment = noComment,
	NoCommentCaught = caught,
	NextQuestion = nextQuestion,
}
