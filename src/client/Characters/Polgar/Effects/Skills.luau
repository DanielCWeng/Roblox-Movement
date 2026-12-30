--!strict
-- No Quiet Moves, Wall Breaker and Mind Game.

local Animator = require("../../../Anim/Animator")
local Bodies = require("../../../Bodies")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Cord = require("../Cord")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Punches = require("./Punches")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local CORD = 0.17
local MOVES: any = Characters.get("Polgar").Moves

------------------------------------------------------------------------------------------------
-- No Quiet Moves
------------------------------------------------------------------------------------------------

local CORD_OUT = 4 -- frame at which the cord goes to them
local GAP = 11 -- frames between the two cuts

local function noQuietMoves(cue: Cue)
	local body, victim = cue.Body, Look.target(cue)
	local startup = if cue.Move then cue.Move.Startup else 13
	cue:Wait(CORD_OUT)
	Look.sound("CordOut", body.Root, { Volume = 0.7 })
	local cord = Cord.new(CORD)
	local fallback = body.Root.CFrame * CFrame.new(0, 1, -26)
	cue.Maid:Add(Hands.draw(body, startup - CORD_OUT, function(frame, t)
		local hand = Hands.at(body, "Left")
		local goal = if victim then victim.Root.Position else fallback.Position
		cord.Place(hand, hand:Lerp(goal, math.min(1, frame / 3)), 0.9 * (1 - t), frame)
	end, cord.Give))
	cue:Wait(startup - CORD_OUT - 4)
	Look.edges(cue, 0.24)
	if cue.Mine then
		Fx.speedLines(0.4, 0.25)
	end
	Fx.afterimage(body, Look.Red, 0.16)
	cue:Wait(3)
	Punches.cut(cue, { { Up = 0.4, Roll = -20, From = -80, To = 95, Radius = 5.4, Width = 1.4, Seconds = 0.2 } })
	Fx.dust(Hands.feet(body), 3)
	cue:Wait(GAP)
	Punches.cut(cue, {
		{ Up = 0.3, Roll = 24, From = 130, To = -95, Radius = 5.8, Width = 1.6, Seconds = 0.24 },
		{ Up = 0.6, Roll = 24, From = 130, To = -95, Radius = 4.4, Width = 0.6, Seconds = 0.2 },
	})
end

------------------------------------------------------------------------------------------------
-- Wall Breaker: two lines to the left and right of the way, tighter and tighter, and then she is the third
------------------------------------------------------------------------------------------------

local CORDS_FROM = 8
local LANE = 3.2 -- studs to each side

local function breaker(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 26
	local far = if move and move.Motion then (move.Motion :: any)[1].Distance else 46
	cue:Wait(CORDS_FROM)
	Look.sound("CordOut", body.Root)
	local cords = { Cord.new(CORD), Cord.new(CORD) }
	local at = body.Root.CFrame
	cue.Maid:Add(Hands.draw(body, startup + 6 - CORDS_FROM, function(frame, t)
		if frame < startup - CORDS_FROM then
			at = body.Root.CFrame -- she aims until she goes
		end
		local out = math.min(1, frame / 6)
		for i, side in { "Left", "Right" } do
			local lane = if i == 1 then -LANE else LANE
			local goal = (at * CFrame.new(lane, 1.2, -far * 0.8)).Position
			local hand = Hands.at(body, side)
			cords[i].Place(hand, hand:Lerp(goal, out), 1.2 * (1 - out) + 0.05 * math.sin(frame * 2) * t, frame)
		end
	end, function()
		for _, cord in cords do
			cord.Give()
		end
	end))
	-- The lane lies on the floor for everybody who stands in it.
	local floor = Hands.feet(body) + Vector3.new(0, 0.12, 0)
	local way = Look.flat(body.Root.CFrame.LookVector)
	Fx.arrow(floor + way * 3, floor + way * far * 0.8, 1.1, (startup - CORDS_FROM) / 60 + 0.1, Look.Red)
	cue:Wait(startup - CORDS_FROM)
	Look.sound("Rush", body.Root)
	local root = body.Root.CFrame
	Fx.ring(root * CFrame.new(0, 0, 1), 9, 0.22, Look.Paper)
	Fx.dust(Hands.feet(body), 7)
	Look.edges(cue, 0.3)
	if cue.Mine then
		Fx.speedLines(0.9, 0.5)
	end
	local was = root.Position
	while true do
		cue:Wait(4)
		local now = body.Root.Position
		if (now - was).Magnitude > 2 then
			for side = -1, 1, 2 do
				local off = body.Root.CFrame.RightVector * side * 1.4
				Look.thread(was + off, now + off, 0.3, 0.26, if side < 0 then Look.Red else Look.Brass)
			end
			Fx.streaks(body.Root.CFrame, 3, 7, Look.Paper)
			Fx.dust(Hands.feet(body), 3)
		end
		was = now
	end
end

local function breakerHits(cue: Cue)
	local at = cue.At
	Fx.ring(at, 14, 0.24, Look.Paper)
	Fx.debris(at.Position, 10, 34)
	Punches.cut(cue, {
		{ Up = 0.4, Roll = 40, From = -100, To = 100, Radius = 6, Width = 1.8, Seconds = 0.26 },
		{ Up = 0.4, Roll = -40, From = 100, To = -100, Radius = 6, Width = 1.8, Seconds = 0.26 },
	})
end

local function burst(cue: Cue)
	local floor = Hands.feet(cue.Body)
	local wide = MOVES.EveryWall.Params.Burst.Radius
	Look.sound("EveryWallBurst", floor)
	Fx.crack(floor, wide * 0.7)
	Fx.dust(floor, 9)
	Fx.ring(Fx.down(floor + Vector3.new(0, 0.4, 0)), wide * 2, 0.3, Look.Paper)
	local at = cue.Body.Root.CFrame
	for i = 0, 2 do
		local level = at * CFrame.new(0, -1.4 + i * 1.5, 0) * CFrame.Angles(0, i * 2.1, 0)
		local color = if i == 1 then Look.Brass else Look.Red
		Look.crescent(level, wide - 1 - i, 170, -190, 1.8, 0.34, color, i * 0.03)
	end
end

------------------------------------------------------------------------------------------------
-- Mind Game
------------------------------------------------------------------------------------------------

local GLINT = 12 -- frame from which she watches: both blades flash once
local GONE_SECONDS = 0.3

--[[
	The tell. A real dive has a cord going to them; this one has a cord that goes past them, to where she would be if they
	did something. It lies there from the moment she starts watching.
]]
local function mindGame(cue: Cue)
	local body, victim = cue.Body, Look.target(cue)
	local startup = if cue.Move then cue.Move.Startup else 24
	local behind = MOVES.MindGame.Params.Behind
	cue:Wait(GLINT)
	for _, side in { "Left", "Right" } do
		Fx.star(Hands.at(body, side) + Vector3.new(0, 1.6, 0), 1.6, Look.Paper)
	end
	if victim then
		local cord = Cord.new(CORD * 0.8)
		cue.Maid:Add(Hands.draw(body, startup + 6 - GLINT, function(frame)
			local hand, them = Hands.at(body, "Left"), victim.Root.Position
			local way = Look.flat(them - body.Root.Position)
			local side = Vector3.new(-way.Z, 0, way.X)
			-- Past the shoulder and round, down to the floor behind them.
			local goal = them + way * behind + side * 1.5 - Vector3.new(0, 2.6, 0)
			cord.Place(hand, hand:Lerp(goal, math.min(1, frame / 4)), 0.35, frame * 0.7)
		end, cord.Give))
	end
	cue:Wait(startup - GLINT)
	Look.edges(cue, 0.2)
end

-- Where she was, there are only threads now; they run round to the other side of them.
local function gone(cue: Cue)
	local body = cue.Body
	local victim = Bodies.get(cue.Data.Victim)
	Look.sound("MindGameGone", body.Root)
	Fx.afterimage(body, Look.Red, 0.3)
	Fx.squares(body.Root.CFrame, 8, 9, Look.Red)
	if not victim then
		return
	end
	local from, them = body.Root.Position, victim.Root.Position
	local way = Look.flat(them - from)
	local side = Vector3.new(-way.Z, 0, way.X)
	local reach = (them - from).Magnitude
	for i = -1, 1 do
		local up = Vector3.new(0, i * 1.1, 0)
		local middle = them + side * (3.4 + i * 0.4) + up
		Look.thread(from + up, middle, 0.22, GONE_SECONDS, if i == 0 then Look.Paper else Look.Red, reach / 400)
		Look.thread(
			middle,
			them + way * 4 + up,
			0.22,
			GONE_SECONDS,
			if i == 0 then Look.Paper else Look.Red,
			reach / 260
		)
	end
end

local function behind(cue: Cue)
	local params = MOVES.MindGame.Params
	Animator.play(cue.Body, "MindGameBehind", "Action", { FadeSeconds = 0 })
	Fx.afterimage(cue.Body, Look.Red, 0.2)
	Look.edges(cue, 0.24)
	cue:Wait(params.CutFrames - 2)
	Look.sound("RoundCut", cue.Body.Root)
	Punches.cut(cue, {
		{ Up = 0.5, Roll = 12, From = 150, To = -110, Radius = 5.6, Width = 1.8, Seconds = 0.26 },
		{ Up = 0.1, Roll = 12, From = 150, To = -110, Radius = 4.2, Width = 0.7, Seconds = 0.22 },
	})
end

-- Nothing happened. Somebody has read her: a few squares fall, and it's quiet.
local function still(cue: Cue)
	Look.sound("MindGameStill", cue.Body.Root)
	local from = Hands.at(cue.Body, "Right")
	Timeline.add(0.1, function() end, function()
		Fx.squares(CFrame.new(from), 5, 4, Look.Paper)
	end)
end

return {
	NoQuietMoves = noQuietMoves,
	WallBreaker = breaker,
	WallBreakerHit = breakerHits,
	EveryWall = breaker,
	EveryWallHit = breakerHits,
	EveryWallBurst = burst,
	MindGame = mindGame,
	MindGameGone = gone,
	MindGameBehind = behind,
	MindGameStill = still,
}
