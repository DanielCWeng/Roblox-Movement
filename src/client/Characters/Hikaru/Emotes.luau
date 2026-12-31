--!strict
-- Hikaru's emotes: pose, props and sound by the emote's id. The poses are in Poses/Acting; frames here follow their keys.

local ClientTypes = require("../../ClientTypes")
local Build = require("../../Model/Build")
local Ceiling = require("./Ceiling")
local Costume = require("./Costume")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")

type Cue = ClientTypes.Cue

local MINT, AMBER, PAPER, NIGHT = Look.Mint, Look.Amber, Look.Paper, Look.Night
local ENDLESS = 60 * 60 * 10 -- frames of an emote that goes on until somebody ends it

-- His hand, with the directions of the body: things stand upright in it however the wrist is turned.
local function inHand(cue: Cue, side: string): CFrame
	return CFrame.lookAlong(Hands.at(cue.Body, side), Look.flat(cue.Body.Root.CFrame.LookVector))
end

------------------------------------------------------------------------------------------------
-- Just One Arrow
------------------------------------------------------------------------------------------------

local ARROWS, FIRST, FIRST_ENDS = 15, 14, 28
local MORE_FROM, MORE_EVERY = 68, 4 -- the other fourteen
local ALL_DONE, GONE = 136, 156

local function arrowDoodle(cue: Cue)
	local random = Random.new(15)
	local arrows = {}
	for i = 1, ARROWS do
		local arrow = Look.arrow(if i % 5 == 0 then AMBER elseif i % 2 == 0 then PAPER else MINT)
		cue.Maid:Add(arrow.Give)
		-- All round him, each one leaning another way.
		local turn = i * 2.4
		local from = Vector3.new(
			math.cos(turn) * random:NextNumber(1.7, 3.1),
			1.5 + math.sin(turn) * random:NextNumber(1.3, 2),
			random:NextNumber(-2.9, -2.4)
		)
		local lean = turn * 1.7
		local way = Vector3.new(math.cos(lean), math.sin(lean) * 0.8, 0) * random:NextNumber(1, 1.9)
		arrows[i] = {
			Arrow = arrow,
			From = if i == 1 then Vector3.new(0.7, 0.1, -2.6) else from,
			To = if i == 1 then Vector3.new(0.5, 1.8, -2.7) else from + way,
			Born = if i == 1 then FIRST else MORE_FROM + (i - 2) * MORE_EVERY,
			Takes = if i == 1 then FIRST_ENDS - FIRST else 5,
			Drawn = false,
		}
	end
	local burst = false
	cue.Maid:Add(Hands.draw(cue.Body, GONE, function(frame)
		local root = cue.Body.Root.CFrame
		for i, one in arrows do
			local own = (frame - one.Born) / one.Takes
			if own <= 0 then
				one.Arrow.Hide()
				continue
			elseif not one.Drawn then
				one.Drawn = true
				Look.sound("Scribble", root * one.From, { Pitch = 0.95 + i * 0.05, Volume = 0.6 })
			end
			-- When he is done they all jump once, and leave by getting thin.
			local jump = if frame > ALL_DONE then 0.12 * math.max(0, 1 - (frame - ALL_DONE) / 5) else 0
			local wide = (0.13 + jump) * math.clamp((GONE - frame) / 12, 0, 1)
			one.Arrow.Place(root * one.From, root * one.From:Lerp(one.To, math.min(1, own)), wide)
		end
		if frame >= ALL_DONE and not burst then
			burst = true
			Fx.squares(root * CFrame.new(0, 1, -2.4), 12, 9, MINT)
		end
	end))
	cue:Wait(GONE)
end

------------------------------------------------------------------------------------------------
-- Sip
------------------------------------------------------------------------------------------------

local OUT, OPENS, DRINKS, DRUNK, IN = 16, 26, 38, 72, 116

local function sipTempo(cue: Cue)
	local worn = cue.Body.Costume.Can
	local can = Look.put(Pieces.prop("Can", 0.8, { Color = AMBER, Trim = PAPER }), cue.Maid)
	cue.Maid:Add(function()
		Costume.show(worn, true)
	end)
	local out, opened, drinks = false, false, false
	cue.Maid:Add(Hands.draw(cue.Body, 130, function(frame)
		local isOut = frame >= OUT and frame < IN
		if isOut ~= out then
			out = isOut
			Costume.show(worn, not isOut)
		end
		if not isOut then
			can:PivotTo(Pool.Away)
			return
		end
		if frame >= OPENS and not opened then
			opened = true
			Look.sound("Can", cue.Body.Root)
		elseif frame >= DRINKS and not drinks then
			drinks = true
			Look.sound("Sip", cue.Body.Root)
		end
		-- Tipped towards his mouth, further and further.
		local tip = math.clamp((frame - DRINKS + 8) / 10, 0, 1) * math.clamp((DRUNK + 8 - frame) / 10, 0, 1)
		local empties = math.clamp((frame - DRINKS) / (DRUNK - DRINKS), 0, 1)
		can:PivotTo(inHand(cue, "Right") * CFrame.new(-0.2, 0.02, -0.4) * Build.turn(tip * (50 + 34 * empties), 0, 0))
	end))
	cue:Wait(130)
end

------------------------------------------------------------------------------------------------
-- Two Screens
------------------------------------------------------------------------------------------------

local BOARD, SQUARE = 2.1, 2.1 * 0.86 / 8
local BEAT = 12 -- frames between two moves, as in the pose
local LEFT_FIRST = 6 -- of sixteen moves: six here, six there, then by turns
-- Where the pieces of each board stand (file, rank from its middle), and where they go and come back from.
local MEN = {
	{ Kind = "King", From = { 2.5, 3.5 }, To = { 1.5, 3.5 }, Dark = false },
	{ Kind = "Queen", From = { -0.5, 1.5 }, To = { 2.5, -1.5 }, Dark = false },
	{ Kind = "Knight", From = { 1.5, 1.5 }, To = { 0.5, -0.5 }, Dark = false },
	{ Kind = "King", From = { 2.5, -3.5 }, To = { 3.5, -3.5 }, Dark = true },
	{ Kind = "Rook", From = { -3.5, -3.5 }, To = { -3.5, 2.5 }, Dark = true },
	{ Kind = "Bishop", From = { -1.5, -2.5 }, To = { 0.5, 0.5 }, Dark = true },
}

-- Which board he plays on in this beat: 1 is on his left, 2 on his right.
local function boardAt(beat: number): number
	local own = beat % 16
	if own < LEFT_FIRST then
		return 1
	elseif own < LEFT_FIRST * 2 then
		return 2
	end
	return own % 2 + 1
end

local function twoScreens(cue: Cue)
	type Man = { Model: Model, From: { number }, To: { number }, Moved: boolean, At: number }
	local boards: { { Model: Model, Men: { Man }, Next: number } } = {}
	for side = 1, 2 do
		local look = { Color = Color3.fromRGB(40, 60, 70), Trim = MINT }
		local board = { Model = Look.put(Pieces.prop("Board", BOARD, look), cue.Maid), Men = {} :: { Man }, Next = 1 }
		-- A rim of light, so that they are seen from below as well.
		local root = board.Model.PrimaryPart :: BasePart
		for i = 0, 3 do
			local rim = Build.part(
				"Block",
				Vector3.new(BOARD + 0.12, 0.05, 0.06),
				root.CFrame * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, 0.03, BOARD / 2 + 0.03),
				MINT,
				{ Material = Enum.Material.Neon, Shadow = false }
			)
			rim.Parent = board.Model
			Build.weld(root, rim)
		end
		for i, man in MEN do
			local color = if man.Dark then NIGHT:Lerp(MINT, 0.2) else PAPER
			local piece = Pieces.piece(man.Kind, 0.42, { Color = color, Trim = if man.Dark then MINT else AMBER })
			board.Men[i] = { Model = Look.put(piece, cue.Maid), From = man.From, To = man.To, Moved = false, At = -100 }
		end
		boards[side] = board
	end
	local played = -1
	cue.Maid:Add(Hands.draw(cue.Body, ENDLESS, function(frame)
		local beat = math.floor(frame / BEAT)
		if beat ~= played and frame > BEAT then
			played = beat
			local board = boards[boardAt(beat)]
			local man = board.Men[board.Next]
			man.Moved, man.At = not man.Moved, frame
			board.Next = board.Next % #MEN + 1
			Look.sound("Click", board.Model:GetPivot().Position, { Pitch = 0.9 + board.Next * 0.05, Volume = 0.6 })
		end
		local up = math.clamp(frame / 14, 0, 1)
		up = 1 - (1 - up) ^ 3
		for side, board in boards do
			local way = side * 2 - 3
			local float = math.sin(frame / 34 + side * 2) * 0.06
			local at = cue.Body.Root.CFrame
				* CFrame.new(way * 1.55, -1.6 + 1.75 * up + float, -2.15)
				* Build.turn(0, way * -30, 0)
				* Build.turn(24, 0, 0)
			board.Model:PivotTo(at)
			for _, man in board.Men do
				local u = math.clamp((frame - man.At) / 7, 0, 1)
				local a, b = if man.Moved then man.From else man.To, if man.Moved then man.To else man.From
				local x, z = a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u
				man.Model:PivotTo(at * CFrame.new(x * SQUARE, 0.13 + math.sin(u * math.pi) * 0.3, z * SQUARE))
			end
		end
	end))
	cue:Wait(ENDLESS)
end

------------------------------------------------------------------------------------------------
-- King Flip
------------------------------------------------------------------------------------------------

local SHOWN, TOSSED, CAUGHT, SLIPS = 14, 29, 67, 90
local HIGH, FLIPS = 3.6, 3.5 -- the half turn is why it lands on its head
local KING = 1.15

local function kingFlip(cue: Cue)
	local king = Look.put(Pieces.piece("King", KING, { Color = AMBER, Trim = PAPER }), cue.Maid)
	local middle = CFrame.new(0, -KING / 2, 0)
	local caught, dropped, tossed = false, false, false
	cue.Maid:Add(Hands.draw(cue.Body, 118, function(frame)
		local palm = inHand(cue, "Right") * CFrame.new(0, 0.3 + KING / 2, -0.1)
		if frame < SHOWN then
			king:PivotTo(Pool.Away)
		elseif frame < TOSSED then
			king:PivotTo(palm * middle)
		elseif frame < CAUGHT then
			if not tossed then
				tossed = true
				Look.sound("Catch", palm.Position, { Pitch = 1.3 })
			end
			local u = (frame - TOSSED) / (CAUGHT - TOSSED)
			local turn = CFrame.Angles(-u * FLIPS * math.pi * 2, 0, 0)
			king:PivotTo(palm * CFrame.new(0, HIGH * 4 * u * (1 - u), 0) * turn * middle)
		else
			if not caught then
				caught = true
				Look.sound("Catch", palm.Position)
			end
			-- On its head. It holds for as long as he looks proud of it.
			local since = frame - CAUGHT
			local lean = math.sin(since * 0.5) * 0.12 * math.exp(-since / 20) + math.max(0, frame - SLIPS + 8) * 0.03
			local falls = math.max(0, frame - SLIPS) / 60
			local drop = 60 * falls * falls
			local depth = palm.Position.Y - Hands.feet(cue.Body).Y - 0.25
			if drop >= depth and not dropped then
				dropped = true
				Look.sound("Drops", Hands.feet(cue.Body))
			end
			local lying = math.min(1, drop / depth) * 1.2
			king:PivotTo(
				palm
					* CFrame.new(falls * 2.2, -math.min(drop, depth), -falls * 1.5)
					* CFrame.Angles(0, 0, math.min(math.pi / 2, lean + lying) + math.pi)
					* middle
			)
		end
	end))
	cue:Wait(118)
end

local function ceiling(cue: Cue)
	Ceiling.look(cue, true)
end

return {
	Ceiling = { Pose = "Ceiling", Effect = ceiling },
	ArrowDoodle = { Pose = "ArrowDoodle", Effect = arrowDoodle },
	SipTempo = { Pose = "SipTempo", Effect = sipTempo },
	TwoScreens = { Pose = "TwoScreens", Loop = true, Effect = twoScreens },
	KingFlip = { Pose = "KingFlip", Effect = kingFlip },
}
