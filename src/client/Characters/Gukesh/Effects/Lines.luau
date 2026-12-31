--!strict
-- The Long Line and Every Line: the border runs out along the floor, and squares on it come true.

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local MOVES: any = Characters.get("Gukesh").Moves
local WIDE = 1.1
local HIGH = 8 -- studs: how far a square stands up
local HIGHER = 2.5 -- each one on the line than the one before: he stands in front of them and wants to see them too

-- While his hand draws, the line turns with him: this is what one steps aside from.
local DRAWS = 5 -- frame at which it begins
local function longLine(cue: Cue)
	local body, move = cue.Body, cue.Move
	local params = MOVES.LongLine.Params
	local startup = if move then move.Startup else MOVES.LongLine.Startup
	cue:Wait(DRAWS)
	Look.sound("LineRuns", body.Root)
	local ribbon = Look.ribbon(nil, Look.isSimple(body.Root.Position))
	local far = params.Squares[#params.Squares]
	cue.Maid:Add(Hands.draw(body, startup - DRAWS, function(_, t)
		local from = Look.onFloor(Hands.feet(body))
		local way = Look.flat(body.Root.CFrame.LookVector)
		ribbon.Place(from + way * 1.5, from + way * (1.5 + far * (1 - (1 - t) ^ 2)), WIDE * 0.55)
	end, ribbon.Give))
	cue:Wait(startup - DRAWS)
	if cue.Mine then
		Fx.speedLines(0.25, 0.2)
	end
end

-- The server has said where. The frame it says is one before the first.
local function laid(cue: Cue)
	local spots: { Vector3 }, every = cue.Data.Spots, cue.Data.Every
	local side = MOVES.LongLine.Hit.Shape.Radius * 1.7
	local from = Look.onFloor(Hands.feet(cue.Body))
	Look.line(from, Look.onFloor(spots[#spots]), WIDE, (every * #spots + 14) / 60)
	for i, spot in spots do
		Look.warns(spot, side / 1.8, (1 + (i - 1) * every) / 60, false)
	end
	cue:Wait(1)
	for i, spot in spots do
		Look.box(spot, side, HIGH + (i - 1) * HIGHER, 0.44)
		Look.sound("Closes", spot, { Pitch = 0.9 + i * 0.12 })
		Fx.dust(spot, 3)
		if i < #spots then
			cue:Wait(every)
		end
	end
end

-- Awakened: out of both hands go lines to where they will be.
local THREAD = 0.22
local function everyLine(cue: Cue)
	local body = cue.Body
	Look.sound("Counts", body.Root)
	cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 15) - 6))
	for _, side in { "Left", "Right" } do
		Look.stamp(CFrame.lookAlong(Hands.at(body, side), body.Root.CFrame.LookVector), 2, 0.3)
	end
	if cue.Mine then
		Fx.speedLines(0.3, 0.3)
	end
end

local function lineSquare(cue: Cue)
	local body, data = cue.Body, cue.Data
	local spot, seconds = data.At :: Vector3, data.Frames / 60
	local side = MOVES.EveryLine.Hit.Shape.Radius * 1.7 * (if data.Last then 1.25 else 1)
	local hand = Hands.at(body, if data.Index % 2 == 1 then "Left" else "Right")
	Look.warns(spot, side / 1.8, seconds, not cue.Mine)
	Look.line(hand, Look.onFloor(spot), THREAD, seconds, if data.Last then Look.Paper else Look.Gold)
	Look.sound("LineRuns", spot, { Pitch = 1 + data.Index * 0.08, Volume = 0.6 })
	-- Not the cue's own time: the square closes even if he has been hit in the meantime.
	Timeline.add(seconds, function() end, function()
		Look.box(spot, side, if data.Last then HIGH * 1.6 else HIGH, if data.Last then 0.6 else 0.36)
		Look.sound("Closes", spot, { Pitch = if data.Last then 0.7 else 1 })
		Fx.dust(spot, if data.Last then 7 else 3)
		if data.Last then
			Fx.crack(spot, 6)
			Fx.ring(Fx.down(spot + Vector3.new(0, 0.4, 0)), 18, 0.3, Look.Paper)
		end
	end)
end

return { LongLine = longLine, LongLineLaid = laid, EveryLine = everyLine, LineSquare = lineSquare }
