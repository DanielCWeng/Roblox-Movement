--!strict
-- Polgar's emotes: props and sound by the emote's id. The poses are in Poses/Emotes; frames here follow their keys.

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Costume = require("./Costume")
local Crown = require("./Crown")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Pieces = require("../../Model/Pieces")

type Cue = ClientTypes.Cue

local ENDLESS = 60 * 60 * 10 -- frames of an emote that goes on until somebody ends it
local WOOD, SEAT = Color3.fromRGB(158, 108, 70), Color3.fromRGB(112, 72, 48)

local function handsFree(cue: Cue)
	Costume.blades(cue.Body, false)
	cue.Maid:Add(function()
		Costume.blades(cue.Body, true)
	end)
end

local function add(cue: Cue, parts: { BasePart }, name: string): Model
	return Look.put(Build.model(name, parts), cue.Maid)
end

-- The end of it comes to the front over her shoulder, and goes back with a swing.
local THROWN = 40
local function scarfThrow(cue: Cue)
	handsFree(cue)
	local ends = {}
	for i = 1, 3 do
		ends[i] = Build.part(
			"Block",
			Vector3.new(0.5, 0.56, 0.08),
			CFrame.new(0, 0, 0),
			Look.Red,
			{ Anchored = true, Shadow = false }
		)
	end
	add(cue, ends, "ScarfEnd")
	local flown = false
	cue.Maid:Add(Hands.draw(cue.Body, THROWN + 14, function(frame)
		local torso = Hands.limb(cue.Body, "UpperTorso").CFrame
		local hand = Hands.at(cue.Body, "Right")
		local from = (torso * CFrame.new(0.2, 0.7, -0.7)).Position
		local to = if frame < 12 then (torso * CFrame.new(0.1, -0.9, -0.75)).Position else hand
		local flies = math.clamp((frame - THROWN) / 14, 0, 1)
		to = to:Lerp((torso * CFrame.new(0.9, 0.9, 1.6)).Position, flies)
		for i, part in ends do
			local a, b = from:Lerp(to, (i - 1) / #ends), from:Lerp(to, i / #ends)
			local way = b - a
			part.Size = Vector3.new(0.5 * (1 - flies * 0.6), math.max(0.1, way.Magnitude * 1.05), 0.08)
			if way.Magnitude > 0.02 then
				local up = -way.Unit
				local across = up:Cross(torso.LookVector).Unit
				part.CFrame = CFrame.fromMatrix((a + b) / 2, across, up, across:Cross(up))
			end
		end
		if frame >= THROWN and not flown then
			flown = true
			Look.sound("CordLets", cue.Body.Root)
			Fx.squares(torso, 6, 6, Look.Red)
		end
	end, function()
		for _, part in ends do
			part.Transparency = 1
		end
	end))
	cue:Wait(110)
end

-- A strip of red over her eyes, and a little piece set down in the air for every move.
local TIED, OPENED = 32, 178
local MOVES = { "Pawn", "Knight", "Bishop", "Rook", "Queen" }
local FIRST, EACH, SETS = 48, 18, 6
local function blindFold(cue: Cue)
	handsFree(cue)
	local band = Build.disc(1.34, 0.26, CFrame.identity, Look.Red, { Anchored = true, Shadow = false })
	add(cue, { band }, "BlindFold")
	local pieces = {}
	for i, kind in MOVES do
		pieces[i] = Look.put(
			Pieces.piece(
				kind,
				0.8,
				{ Color = if i % 2 == 0 then Look.Night else Look.Paper, Trim = Look.Brass, Detail = 0.4 }
			),
			cue.Maid
		)
	end
	local places: { CFrame } = {}
	cue.Maid:Add(Hands.draw(cue.Body, 196, function(frame)
		local head = Hands.limb(cue.Body, "Head").CFrame
		local on = frame >= TIED and frame < OPENED
		band.CFrame = if on
			then head * CFrame.new(0, 0.1, -0.02) * Build.turn(0, 0, 90)
			elseif frame >= 14 and frame < TIED then CFrame.new(Hands.between(cue.Body)) * Build.turn(0, 0, 90)
			else CFrame.new(0, -900, 0)
		for i, piece in pieces do
			local at = FIRST + (i - 1) * EACH + SETS
			if frame >= at and not places[i] then
				local hand = Hands.at(cue.Body, "Right")
				places[i] = CFrame.lookAlong(hand - Vector3.new(0, 0.7, 0), Look.flat(cue.Body.Root.CFrame.LookVector))
				Look.sound("ScoreOne", hand)
				Fx.squares(CFrame.lookAlong(hand, Vector3.yAxis), 3, 4, Look.Brass)
			end
			if places[i] then
				-- They stand in the air until she looks, and then they fall.
				local falls = math.max(0, frame - OPENED - i * 2) / 60
				piece:PivotTo(
					places[i] * CFrame.new(0, -30 * falls * falls, 0) * CFrame.Angles(falls * 4, 0, falls * 3)
				)
			end
		end
	end))
	cue:Wait(196)
end

-- Up, round and round on one finger, on her head, and off again.
local SPINS, JUMPS, WORN, OFF, GONE = 26, 86, 104, 142, 166
local function crownSpin(cue: Cue)
	handsFree(cue)
	local crown = Look.put(Crown.model(1.25), cue.Maid)
	Look.sound("CrownGone", cue.Body.Root)
	cue.Maid:Add(Hands.draw(cue.Body, 170, function(frame)
		local hand = Hands.at(cue.Body, "Right") + Vector3.new(0, 0.55, 0)
		local head = Hands.limb(cue.Body, "Head").CFrame * CFrame.new(0, 0.86, 0)
		if frame < SPINS then
			crown:PivotTo(CFrame.new(hand) * CFrame.Angles(0, frame * 0.1, 0))
		elseif frame < JUMPS then
			local tilt = 0.16 * math.sin(frame * 0.4)
			crown:PivotTo(CFrame.new(hand) * CFrame.Angles(tilt, frame * 0.42, 0.12))
		elseif frame < WORN then
			local u = (frame - JUMPS) / (WORN - JUMPS)
			local at = hand:Lerp(head.Position, u) + Vector3.new(0, 8 * u * (1 - u), 0)
			crown:PivotTo(CFrame.new(at) * CFrame.Angles(u * math.pi * 2, frame * 0.42, 0))
		elseif frame < OFF then
			crown:PivotTo(head * CFrame.Angles(0, 0, 0.1))
		else
			crown:PivotTo(CFrame.new(hand - Vector3.new(0, 0.4, 0)) * CFrame.Angles(0.5, 0, 0))
			crown:ScaleTo(math.clamp((GONE - frame) / 8, 0.05, 1))
		end
	end))
	cue:Wait(JUMPS)
	Look.sound("ScoreHalf", cue.Body.Root)
	cue:Wait(WORN - JUMPS)
	Fx.squares(Hands.limb(cue.Body, "Head").CFrame, 8, 7, Look.Brass)
	Look.sound("ScoreFull", cue.Body.Root)
	cue:Wait(170 - WORN)
end

-- A small table, a board with a game on it, her chair, and one for whoever comes.
local TOP, CELL = 2.5, 0.24
local function kitchenBoard(cue: Cue)
	handsFree(cue)
	local parts = {
		Build.part("Block", Vector3.new(3.4, 0.2, 2.6), CFrame.new(0, TOP, -2.5), WOOD, {}),
	}
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			table.insert(
				parts,
				Build.part(
					"Block",
					Vector3.new(0.2, TOP, 0.2),
					CFrame.new(x * 1.45, TOP / 2, -2.5 + z * 1.05),
					SEAT,
					{}
				)
			)
		end
	end
	for _, z in { 0.35, -5.4 } do
		table.insert(parts, Build.part("Block", Vector3.new(1.5, 0.2, 1.4), CFrame.new(0, 1.62, z), SEAT, {}))
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.new(1.5, 1.7, 0.18),
				CFrame.new(0, 2.5, z + (if z > 0 then 0.7 else -0.7)),
				WOOD,
				{}
			)
		)
		for x = -1, 1, 2 do
			for deep = -1, 1, 2 do
				table.insert(
					parts,
					Build.part(
						"Block",
						Vector3.new(0.16, 1.6, 0.16),
						CFrame.new(x * 0.62, 0.8, z + deep * 0.56),
						SEAT,
						{}
					)
				)
			end
		end
	end
	local floor = CFrame.lookAlong(Hands.feet(cue.Body), Look.flat(cue.Body.Root.CFrame.LookVector))
	local table_ = add(cue, parts, "KitchenTable")
	table_.WorldPivot = CFrame.identity
	table_:PivotTo(floor)
	local board = Look.put(Pieces.prop("Board", 2, { Color = SEAT, Trim = Look.Brass }), cue.Maid)
	board:PivotTo(floor * CFrame.new(0, TOP + 0.1, -2.5))
	-- An open game: few pieces, all of them pointing at one king.
	local men: { { Kind: string, High: number, X: number, Z: number, Own: boolean? } } = {
		{ Kind = "King", High = 0.62, X = 3, Z = -3 },
		{ Kind = "Pawn", High = 0.34, X = 2, Z = -2 },
		{ Kind = "Pawn", High = 0.34, X = 3, Z = -2 },
		{ Kind = "Rook", High = 0.42, X = 1, Z = -3 },
		{ Kind = "King", High = 0.62, X = 2, Z = 3, Own = true },
		{ Kind = "Queen", High = 0.56, X = -1, Z = 0, Own = true },
		{ Kind = "Bishop", High = 0.48, X = -2, Z = 1, Own = true },
		{ Kind = "Knight", High = 0.44, X = 1, Z = -1, Own = true },
	}
	for _, one in men do
		local look = { Color = if one.Own then Look.Paper else Look.Night, Trim = Look.Brass, Detail = 0.4 }
		local man = Look.put(Pieces.piece(one.Kind, one.High, look), cue.Maid)
		man:PivotTo(floor * CFrame.new(one.X * CELL, TOP + 0.24, -2.5 + one.Z * CELL))
	end
	local pawn = Look.put(Pieces.piece("Pawn", 0.34, { Color = Look.Paper, Trim = Look.Brass, Detail = 0.4 }), cue.Maid)
	cue.Maid:Add(Hands.draw(cue.Body, ENDLESS, function(frame)
		if frame < 32 then
			pawn:PivotTo(CFrame.new(Hands.at(cue.Body, "Right") - Vector3.new(0, 0.4, 0)) * floor.Rotation)
		else
			pawn:PivotTo(floor * CFrame.new(CELL, TOP + 0.24, -2.5 - 2 * CELL))
		end
	end))
	cue:Wait(32)
	Look.sound("ScoreOne", cue.Body.Root)
	cue:Wait(ENDLESS)
end

-- The hand that throws the scarf has nothing else in it.
local function win(cue: Cue)
	for name, piece in cue.Body.Costume do
		if string.sub(name, 1, 9) == "BladeLeft" then
			Costume.show(piece, false)
			cue.Maid:Add(function()
				Costume.show(piece, true)
			end)
		end
	end
	cue:Wait(60)
	Look.sound("CordLets", cue.Body.Root)
	cue:Wait(90)
end

return {
	ScarfThrow = { Pose = "ScarfThrow", Effect = scarfThrow },
	BlindFold = { Pose = "BlindFold", Effect = blindFold },
	CrownSpin = { Pose = "CrownSpin", Effect = crownSpin },
	KitchenBoard = { Pose = "KitchenBoard", Loop = true, Effect = kitchenBoard },
	Win = { Pose = "Win", Effect = win },
	Lose = { Pose = "KitchenBoard", Loop = true, Effect = kitchenBoard }, -- she plays it through again, and saves you a chair
}
