--!strict
-- Swap Piece, Best by Test, Long Diagonal: latches, one line, and two that cross.

local Body = require("./Body")
local Case = require("../Case")
local ClientTypes = require("../../../ClientTypes")
local Cut = require("../Cut")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Own = require("../../../Control/Own")
local Sounds = require("../../../Sound/Sounds")
local Swings = require("../../../Moves/Swings")

type Cue = ClientTypes.Cue

local CHEST = Vector3.new(0, 0.9, 0)

-- The buttons of the other piece count on his own screen from the moment it is in his hand, not a round trip later: otherwise a
-- quick press after the swap starts the wrong skill here, and he runs off with it before the server's word arrives.
local function foresee(other: string)
	local cast = Own.Cast
	if not cast or cast.MoveId ~= "SwapPiece" then
		return
	end
	task.spawn(function()
		while Own.Cast == cast and Own.castFrame() <= cast.Move.Startup do
			task.wait()
		end
		local body = Own.Body
		if Own.Cast ~= cast or not body then
			return
		end
		Own.Style = other
		if body.Model:GetAttribute("Awake") ~= true then
			local slots = table.clone(Own.Slots)
			slots[1], slots[2] = table.unpack((body.Character.Styles :: any)[other].Slots, 1, 2)
			Own.Slots = slots
		end
	end)
end

-- The other piece lies in the open case until he takes it.
local function swapPiece(cue: Cue)
	local body = cue.Body
	local startup = if cue.Move then cue.Move.Startup else 14
	local other = if body.Model:GetAttribute("Style") == "Rook" then "Bishop" else "Rook"
	if cue.Mine then
		foresee(other)
	end
	if startup > 6 then
		cue.Maid:Add(Case.open(body, 3, startup + 3, other))
	end
end

local function swapped(cue: Cue)
	local body = cue.Body
	local hand = Hands.at(body, "Right")
	Sounds.play("Latch", hand, { Character = "Fischer", Pitch = if cue.Data.Piece == "Rook" then 0.8 else 1.1 })
	Fx.star(hand, 2.2, Look.White)
	if cue.Data.AfterHit then
		-- Right after a hit: one click, and for a moment there is an edge round him.
		Fx.afterimage(body, Look.White, 0.22)
		if cue.Mine then
			Fx.speedLines(0.25, 0.14)
		end
	else
		Case.sheets(Hands.at(body, "Left"), 2, 6)
	end
end

-- Just before he goes, the edge catches the light once: the moment to react to.
local function glint(cue: Cue, before: number)
	cue:Wait(math.max(0, before))
	local tip = Hands.limb(cue.Body, "RightHand").CFrame * Vector3.new(0, 0, -2)
	Fx.star(tip, 1.8, Look.White)
end

local function bestByTest(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 13
	glint(cue, startup - 7)
	cue:Wait(6)
	Body.ribbon(cue, "Right", 14)
	local from = body.Root.Position + CHEST
	Fx.dust(Hands.feet(body), 3)
	local line = Cut.hold(from, 0.5)
	local back = Look.flat(body.Root.CFrame.LookVector) * 1.5
	cue.Maid:Add(line.Close)
	cue.Maid:Add(Hands.draw(body, 12, function(frame)
		line.Grow(body.Root.Position + CHEST + back * math.min(1, frame / 4))
	end))
	cue:Wait(10)
	line.Close()
end

local function bestByTestHit(cue: Cue)
	local victim = cue.Victim
	if victim then
		local at = victim.Root.Position + CHEST
		local right = cue.At.RightVector * 2.6 + Vector3.new(0, 1.5, 0)
		Cut.open(at - right, at + right, 0.55, 0.26)
	end
end

------------------------------------------------------------------------------------------------
-- Long Diagonal
------------------------------------------------------------------------------------------------

local FAR, NEAR, WIDE = 19, 2.5, 8.6 -- studs, seen from him: a cross in the cone that the cuts reach

local function longDiagonal(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 20
	-- He draws the line in the air first.
	cue:Wait(4)
	Body.ribbon(cue, "Right", startup + 14)
	cue:Wait(startup - 5)
	for side = -1, 1, 2 do
		local floor = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector))
		local from = floor * Vector3.new(-WIDE * 0.55 * side, 0, -NEAR)
		local to = floor * Vector3.new(WIDE * side, 0, -FAR)
		Cut.floor(from, to, 0.1, 2.6, 0.36)
		-- The swing itself, high on one side and low on the other: two of them make the cross he sees.
		Swings.cut(cue, Body.Blade, {
			{
				Up = 0.8,
				Roll = -38 * side,
				From = 115 * side,
				To = -100 * side,
				Radius = 7,
				Width = 1.3,
				Seconds = 0.22,
			},
		})
		local up = Vector3.new(0, 2.6, 0)
		Cut.open(from + up * 0.5, to + up * 1.2, 0.42, 0.24)
		Fx.streaks(CFrame.lookAt(from + up, to + up), 3, 9, Look.White)
		Sounds.play("DiagonalCuts", (from + to) / 2, { Character = "Fischer", Pitch = if side < 0 then 1 else 1.2 })
		if side < 0 then
			cue:Wait(10)
		end
	end
end

return {
	SwapPiece = swapPiece,
	Swapped = swapped,
	BestByTest = bestByTest,
	BestByTestHit = bestByTestHit,
	LongDiagonal = longDiagonal,
}
