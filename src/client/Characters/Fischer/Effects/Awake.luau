--!strict
-- Six-Nil: lines that form a shape and close, a straight row of rubble, and both pieces turning round him.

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
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue
type FighterBody = ClientTypes.Body

local CHEST = Vector3.new(0, 0.9, 0)

------------------------------------------------------------------------------------------------
-- Best, Best, Best
------------------------------------------------------------------------------------------------

local CLOSE_EVERY = 0.13 -- seconds between two of his lines closing

local drawn: { [FighterBody]: { Cut.Held } } = {}

local function closeAll(body: FighterBody)
	local lines = drawn[body]
	drawn[body] = nil
	for i, line in (lines or {}) :: { Cut.Held } do
		line.Close(CLOSE_EVERY * i)
		task.delay(
			CLOSE_EVERY * i,
			Sounds.play,
			"LineCloses",
			body.Root,
			{ Character = "Fischer", Pitch = 1 + 0.12 * i }
		)
	end
end

local function best(cue: Cue)
	local body, move = cue.Body, cue.Move
	cue:Wait(math.max(0, (if move then move.Startup else 10) - 2))
	Body.ribbon(cue, "Right", 12)
	Body.ribbon(cue, "Left", 12)
	cue:Wait(1)
	local lines: { Cut.Held } = drawn[body] or {}
	drawn[body] = lines
	-- Each begins where the one before ended, so that together they are a shape.
	local line = Cut.hold(body.Root.Position + CHEST, 0.42)
	table.insert(lines, line)
	Fx.dust(Hands.feet(body), 2.6)
	cue.Maid:Add(Hands.draw(body, 10, function()
		line.Grow(body.Root.Position + CHEST)
	end))
end

local function firstBest(cue: Cue)
	closeAll(cue.Body)
	best(cue)
end

local function bestOver(cue: Cue)
	closeAll(cue.Body)
end

------------------------------------------------------------------------------------------------
-- Fortress Breaker
------------------------------------------------------------------------------------------------

local ROW, ROW_EVERY = 16, 2.1 -- studs of rubble, and between two lumps
local ROW_STAYS = 2.6

local random = Random.new()

-- One after the other in a straight line: whatever stood there stood in the way.
local function rubble(from: Vector3, look: Vector3)
	local lumps = {}
	for i = 1, math.floor(ROW / ROW_EVERY) do
		local at = from + look * i * ROW_EVERY
		local height, ground = Paper.floor(at + Vector3.new(0, 1, 0), 8)
		if height and ground then
			local size = 2.4 - 0.13 * i + random:NextNumber(-0.2, 0.3)
			table.insert(lumps, {
				Part = Pool.take("Block", Vector3.new(size, size * 1.1, size * 0.8), Pool.Away, {
					Color = ground.Color:Lerp(Look.Ink, random:NextNumber(0.1, 0.35)),
					Material = ground.Material,
				}),
				At = CFrame.lookAlong(Vector3.new(at.X, height, at.Z), look)
					* CFrame.new(0, size * 0.22, 0)
					* CFrame.Angles(math.rad(random:NextNumber(-50, -30)), 0, math.rad(random:NextNumber(-16, 16))),
				Born = i * 0.022,
				Tall = size * 1.4,
			})
		end
	end
	Timeline.add(ROW_STAYS, function(t)
		local now = t * ROW_STAYS
		local sunk = Look.smooth((now - ROW_STAYS + 0.5) / 0.5)
		for _, lump in lumps do
			local own = math.clamp((now - lump.Born) / 0.09, 0, 1)
			local over = math.sin(own * math.pi) * 0.5
			lump.Part.CFrame = if own <= 0
				then Pool.Away
				else CFrame.new(0, (own - 1 - sunk) * lump.Tall + over, 0) * lump.At
		end
	end, function()
		for _, lump in lumps do
			Pool.give(lump.Part)
		end
	end)
end

local BOARD = 1.8 -- studs, along the way
local BOARD_JUMP = 0.34 -- seconds

-- A board beside his way jumps and falls back: laid across the way he runs.
local function rattle(at: Vector3, look: Vector3)
	local height = Paper.floor(at, 8)
	if not height then
		return
	end
	local boards = {}
	for side = -1, 1, 2 do
		table.insert(boards, {
			Part = Pool.take("Block", Vector3.new(3, 0.22, BOARD), Pool.Away, {
				Color = Look.Wood:Lerp(Look.Ink, random:NextNumber(0, 0.3)),
				Material = Enum.Material.WoodPlanks,
			}),
			At = CFrame.lookAlong(Vector3.new(at.X, height + 0.06, at.Z), look) * CFrame.new(1.6 * side, 0, 0),
			High = random:NextNumber(0.7, 1.3),
			Tip = -side * random:NextNumber(0.25, 0.5),
		})
	end
	Timeline.add(BOARD_JUMP * 1.7, function(t)
		local now = t * 1.7
		local up = if now < 1 then 4 * now * (1 - now) else 0
		for _, board in boards do
			board.Part.CFrame = board.At * CFrame.new(0, board.High * up, 0) * CFrame.Angles(0, 0, board.Tip * up)
			board.Part.Transparency = math.clamp((now - 1.2) / 0.5, 0, 1)
		end
	end, function()
		for _, board in boards do
			Pool.give(board.Part)
		end
	end)
end

local DRAGS_FROM, DRAGS_TO = 9, 22

local function fortressBreaker(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 24
	cue:Wait(DRAGS_FROM)
	-- The Rook lies on the floor and comes along: a scratch, and chips off the boards.
	local last = Hands.feet(body)
	Sounds.play("Drags", body.Root, { Character = "Fischer" })
	cue.Maid:Add(Hands.draw(body, DRAGS_TO - DRAGS_FROM, function()
		local at = body.Root.CFrame
		local behind = Hands.feet(body) + at.RightVector * 1.1 - at.LookVector * 2
		if (behind - last).Magnitude > 1.3 then
			Cut.floor(last, behind, 0.02, 1.6, 0.5)
			last = behind
			Fx.debris(behind + Vector3.new(0, 0.3, 0), 2, 9)
		end
	end))
	cue:Wait(startup - DRAGS_FROM - 4)
	Body.ribbon(cue, "Right", 12)
	cue:Wait(4)
	local look = Look.flat(body.Root.CFrame.LookVector)
	local feet = Hands.feet(body) + look * 2
	rubble(feet, look)
	Fx.crack(feet + look * 3, 7)
	Fx.debris(feet + look * 4, 18, 26)
	Fx.dust(feet + look * 3, 8)
	Fx.streaks(CFrame.lookAlong(feet + Vector3.new(0, 3, 0), look), 9, 14, Look.Ivory)
	for i = 1, 3 do
		rattle(feet + look * (4 * i), look)
	end
end

------------------------------------------------------------------------------------------------
-- Windmill
------------------------------------------------------------------------------------------------

local QUEEN = 2.6
local THROWN, CAUGHT = 12, 82 -- frames of the pose
local REACH = 11

local function windmill(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 20
	-- She goes away over his shoulder, high, and comes back when he is done.
	local queen = Pieces.piece("Queen", QUEEN, { Color = Look.Ivory, Trim = Look.Leather })
	queen.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(queen)
	local gone: Vector3?
	cue.Maid:Add(Hands.draw(body, 90, function(frame)
		local hand = Hands.at(body, "Right") + Vector3.new(0, 0.6, 0)
		if frame < THROWN then
			queen:PivotTo(CFrame.new(hand) * body.Root.CFrame.Rotation * CFrame.new(0, -QUEEN * 0.3, 0))
			return
		end
		gone = gone or hand
		local u = Look.share(frame, THROWN, CAUGHT)
		local at = (gone :: Vector3):Lerp(hand, u) + Vector3.new(0, 4 * 19 * u * (1 - u), 0)
		queen:PivotTo(CFrame.new(at) * CFrame.Angles(-u * math.pi * 8, u * 5, 0) * CFrame.new(0, -QUEEN / 2, 0))
	end))
	cue:Wait(startup - 2)
	Body.ribbon(cue, "Right", 58)
	Body.ribbon(cue, "Left", 58)
	for turn = 1, 7 do
		local floor = body.Root.CFrame * CFrame.new(0, -2, 0)
		Fx.ring(Fx.down(floor.Position), REACH * 2 * (0.7 + 0.3 * turn / 7), 0.2, Look.White)
		local quarter = CFrame.Angles(0, turn * math.pi / 4, 0)
		for side = -1, 1, 2 do
			local out = floor * quarter * CFrame.new(0, 2.6, -side * 4) * CFrame.Angles(0, -side * math.pi / 2, 0)
			Fx.streaks(out, 2, 7, Look.White)
		end
		-- As if both sides slapped the same clock.
		Sounds.play("ClockSlap", body.Root, { Character = "Fischer", Pitch = if turn % 2 == 0 then 1.15 else 0.95 })
		cue:Wait(8)
	end
	cue:Wait(CAUGHT - startup - 54)
	Fx.star(Hands.at(body, "Right") + Vector3.new(0, 1, 0), 3, Look.White)
	Sounds.play("QueenCaught", body.Root, { Character = "Fischer" })
end

local function windmillHit(cue: Cue)
	Fx.badge(cue.Victim or cue.Body, "Check")
end

local function windmillLast(cue: Cue)
	local body = cue.Body
	Fx.ring(Fx.down(Hands.feet(body) + Vector3.new(0, 0.4, 0)), REACH * 2.4, 0.3, Look.White)
	Fx.dust(Hands.feet(body), 7)
	for side = 0, 3 do
		local out = CFrame.new(Hands.feet(body)) * CFrame.Angles(0, math.pi / 4 + side * math.pi / 2, 0)
		Cut.floor(out * Vector3.new(0, 0, -2), out * Vector3.new(0, 0, -REACH), 0.06, 1.6, 0.34)
	end
end

return {
	BestAndBest = firstBest,
	BestAgain = best,
	BestLast = best,
	BestAndBestEnd = bestOver,
	BestAgainEnd = bestOver,
	BestLastEnd = bestOver,
	FortressBreaker = fortressBreaker,
	Windmill = windmill,
	WindmillHit = windmillHit,
	WindmillLast = windmillLast,
}
