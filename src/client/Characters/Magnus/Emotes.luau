--!strict
-- Magnus's emotes: props and sound by the emote's id. The poses are in Poses/Emoting. Win isn't sold and isn't in the wheel:
-- it is his win pose with the king it needs, for whoever plays win poses.

local Animator = require("../../Anim/Animator")
local Bodies = require("../../Bodies")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Marble = require("./Marble")
local Pool = require("../../Fx/Pool")
local Sounds = require("../../Sound/Sounds")

type Body = ClientTypes.Body
type Cue = ClientTypes.Cue

local OWN = { Character = "Magnus" }

local function put(model: Model, cue: Cue): Model
	model:PivotTo(Pool.Away)
	model.Parent = Marble.effects()
	cue.Maid:Add(model)
	return model
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

------------------------------------------------------------------------------------------------
-- Yawn
------------------------------------------------------------------------------------------------

local CATCHES_WITHIN = 14 -- studs
local CATCHES_AFTER, NEXT_ONE = 95, 14 -- frames: when he is done, one after the other

-- It is contagious: whoever stands near him has to, too. Only their faces; nobody loses a fight over it.
local function yawn(cue: Cue)
	cue:Wait(CATCHES_AFTER)
	for _, other in Bodies.all() do
		if other ~= cue.Body and (other.Root.Position - cue.Body.Root.Position).Magnitude < CATCHES_WITHIN then
			Animator.face(other, "Shout", 0.55)
			task.delay(0.5, Animator.face, other, "Shut", 0.6)
			Sounds.play("Yawn", other.Root, { Character = "Magnus", Volume = 0.5, Pitch = 1.3 })
			cue:Wait(NEXT_ONE)
		end
	end
end

------------------------------------------------------------------------------------------------
-- Board Game Night
------------------------------------------------------------------------------------------------

local BRIGHT = {
	Color3.fromRGB(236, 116, 92),
	Color3.fromRGB(250, 204, 92),
	Color3.fromRGB(112, 184, 128),
	Color3.fromRGB(104, 160, 214),
}
local GAME, TABLE_TALL = 2.6, 1.05 -- studs
-- The way of his little figure: where it stands on the board after each hop, from the frame on which it lands.
local HOPS: { { number } } = { { 0, 0.9, 0.9 }, { 26, 0.45, 0.45 }, { 42, 0, 0.9 }, { 58, -0.45, 0.45 } }
local SLIDES, BOTTOM = 62, { -0.95, 1 } -- a slide starts exactly there. Of course it does.
local FLIPS, LANDS = 106, 158 -- frames

local function game(): Model
	local parts = {
		Build.part("Block", Vector3.new(GAME, 0.12, GAME), CFrame.identity, Color3.fromRGB(250, 240, 220)),
		Build.part("Block", Vector3.new(GAME + 0.12, 0.08, GAME + 0.12), CFrame.new(0, -0.06, 0), BRIGHT[4]),
	}
	local cell = (GAME - 0.2) / 5
	for x = 0, 4 do
		for z = 0, 4 do
			table.insert(
				parts,
				Build.part(
					"Block",
					Vector3.new(cell * 0.86, 0.04, cell * 0.86),
					CFrame.new((x - 2) * cell, 0.07, (z - 2) * cell),
					BRIGHT[(x * 2 + z) % 4 + 1]
				)
			)
		end
	end
	-- The slide, and a ladder he has never got to.
	table.insert(
		parts,
		Build.part("Block", Vector3.new(0.2, 0.06, 1), CFrame.new(-0.72, 0.12, 0.7) * Build.turn(0, 40, 0), BRIGHT[1])
	)
	for side = -1, 1, 2 do
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.new(0.06, 0.06, 1.5),
				CFrame.new(0.62, 0.12, -0.5) * Build.turn(0, -24, 0) * CFrame.new(side * 0.13, 0, 0),
				Color3.fromRGB(128, 84, 58)
			)
		)
	end
	for i = -2, 2 do
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.new(0.26, 0.05, 0.06),
				CFrame.new(0.62, 0.13, -0.5) * Build.turn(0, -24, 0) * CFrame.new(0, 0, i * 0.28),
				Color3.fromRGB(128, 84, 58)
			)
		)
	end
	return Build.model("Game", parts)
end

local function figure(color: Color3): Model
	return Build.model("Figure", {
		Build.part("Cylinder", Vector3.new(0.1, 0.34, 0.34), CFrame.new(0, 0.05, 0) * Build.turn(0, 0, 90), color),
		Build.part("Cylinder", Vector3.new(0.34, 0.2, 0.2), CFrame.new(0, 0.25, 0) * Build.turn(0, 0, 90), color),
		Build.part("Ball", Vector3.one * 0.28, CFrame.new(0, 0.5, 0), color),
	})
end

local function boardFlip(cue: Cue)
	local body = cue.Body
	local board = put(game(), cue)
	local box = put(
		Build.model("Crate", {
			Build.part(
				"Block",
				Vector3.new(1.9, TABLE_TALL - 0.12, 1.9),
				CFrame.new(0, (TABLE_TALL - 0.12) / 2, 0),
				Color3.fromRGB(150, 108, 72),
				{ Material = Enum.Material.Wood }
			),
		}),
		cue
	)
	local his, theirs = put(figure(BRIGHT[1]), cue), put(figure(BRIGHT[3]), cue)
	local dice = put(
		Build.model("Dice", {
			Build.part("Block", Vector3.one * 0.3, CFrame.identity, Color3.fromRGB(250, 246, 236)),
			Build.part("Block", Vector3.new(0.09, 0.02, 0.09), CFrame.new(0, 0.15, 0), Marble.Lacquer),
		}),
		cue
	)
	local at = Marble.stand(body) * CFrame.new(0, 0, -2.5)
	local hop, slid, landed = 1, false, false
	cue.Maid:Add(Hands.draw(body, 190, function(frame)
		local there = smooth((frame - 4) / 8) * smooth((188 - frame) / 10)
		if there <= 0 then
			for _, prop in { board, box, his, theirs, dice } do
				prop:PivotTo(Pool.Away)
			end
			return
		end
		local floor = at * CFrame.new(0, -1.6 * (1 - there), 0)
		box:PivotTo(floor)
		local top = floor * CFrame.new(0, TABLE_TALL, 0)
		if frame < FLIPS then
			board:PivotTo(top)
			while HOPS[hop + 1] and frame >= HOPS[hop + 1][1] do
				hop += 1
				Sounds.play("Piece", top.Position, { Character = "Magnus", Pitch = 1.7, Volume = 0.6 })
			end
			local here, next = HOPS[hop], HOPS[hop + 1]
			local x, z, up = here[2], here[3], 0
			if next and frame > next[1] - 8 then
				local u = (frame - next[1] + 8) / 8
				x, z, up = x + (next[2] - x) * u, z + (next[3] - z) * u, 0.5 * math.sin(u * math.pi)
			end
			if frame > SLIDES then
				local u = smooth((frame - SLIDES) / 10)
				x, z = x + (BOTTOM[1] - x) * u, z + (BOTTOM[2] - z) * u
				if not slid then
					slid = true
					Sounds.play("Shush", top.Position, OWN)
				end
			end
			his:PivotTo(top * CFrame.new(x, 0.1 + up, z))
			theirs:PivotTo(top * CFrame.new(0.9, 0.1, -1))
			dice:PivotTo(top * CFrame.new(-0.2, 0.25, -0.7) * CFrame.Angles(0, 0.4, 0))
			return
		end
		-- Everything goes up, the board turning over twice, and comes down on its face.
		local now = (frame - FLIPS) / 60
		local whole = (LANDS - FLIPS) / 60
		local u = math.clamp(now / whole, 0, 1)
		local lies = math.clamp((now - whole) / 0.12, 0, 1)
		board:PivotTo(
			at
				* CFrame.new(0.5 * u, TABLE_TALL * (1 - u) + 0.1 + 26 * whole * whole * u * (1 - u), -3.6 * u)
				* CFrame.Angles(math.pi * 5 * u, 0.5 * u, 0.22 * math.sin(lies * math.pi))
		)
		for i, small in { his, theirs, dice } do
			local side = (i - 2) * 1.6
			local own = math.clamp(now / (whole * (0.8 + 0.1 * i)), 0, 1)
			small:PivotTo(
				at
					* CFrame.new(
						side * own,
						TABLE_TALL * (1 - own) + 0.15 + 20 * whole * whole * own * (1 - own),
						-2.4 * own
					)
					* CFrame.Angles(own * 11 + if own >= 1 then 0.4 else 0, i, 0)
			)
		end
		if frame >= LANDS and not landed then
			landed = true
			Fx.dust((at * CFrame.new(0.5, 0, -3.6)).Position, 5)
		end
	end))
	cue:Wait(FLIPS - 2)
	Sounds.play("BoardFlips", at.Position, OWN)
	cue:Wait(190 - FLIPS + 2)
end

------------------------------------------------------------------------------------------------
-- Quiet, Please
------------------------------------------------------------------------------------------------

local NOISE_BARS, NOISE_OUT, NOISE_GAP = 7, 3.4, 0.42 -- a side; studs
local QUIET = { 32, 60 } -- frames on which he looks at the left and at the right

-- The noise on both sides of him, as one sees it on a screen. He looks at it, and it stops.
local function shush(cue: Cue)
	local body = cue.Body
	local bars: { { Part: BasePart, Side: number, Along: number } } = {}
	for side = -1, 1, 2 do
		for i = 1, NOISE_BARS do
			local part = Pool.take("Block", Vector3.one * 0.1, Pool.Away, {
				Color = if i % 2 == 0 then Marble.Ivory else Marble.Gold,
			})
			table.insert(bars, { Part = part, Side = side, Along = i - (NOISE_BARS + 1) / 2 })
		end
	end
	cue.Maid:Add(function()
		for _, bar in bars do
			Pool.give(bar.Part)
		end
	end)
	local at = Marble.stand(body)
	local hushed = 0
	cue.Maid:Add(Hands.draw(body, 110, function(frame)
		local comes, goes = smooth((frame - 2) / 8), smooth((frame - 92) / 14)
		for _, bar in bars do
			local quiet = smooth((frame - (if bar.Side < 0 then QUIET[1] else QUIET[2])) / 5)
			local loud = 0.5
				+ 0.5 * math.sin(frame * 0.7 + bar.Along * 2.3 + bar.Side) * math.sin(frame * 0.31 + bar.Along)
			local tall = (0.3 + 2.3 * loud * (1 - 0.14 * math.abs(bar.Along))) * (1 - quiet) + 0.08
			bar.Part.Size = Vector3.new(0.12, tall * comes * (1 - goes) + 0.01, 0.26)
			bar.Part.CFrame = at * CFrame.new(bar.Side * NOISE_OUT, 3.4, bar.Along * NOISE_GAP)
		end
		if QUIET[hushed + 1] and frame >= QUIET[hushed + 1] then
			hushed += 1
			Sounds.play("Shush", body.Root, OWN)
		end
	end))
	cue:Wait(110)
end

------------------------------------------------------------------------------------------------
-- King Shuffle
------------------------------------------------------------------------------------------------

local LOOP, SQUARE = 96, 2.2 -- frames of the pose, studs
local PARTNER_WITHIN, PARTNER_AT, KING_TALL = 9, 5.5, 4.2
local STEP = 1.1 -- as in the pose

-- Is there somebody to do this with?
local function partner(body: Body): boolean
	for _, other in Bodies.all() do
		local to = body.Root.CFrame:PointToObjectSpace(other.Root.Position)
		if other ~= body and to.Magnitude < PARTNER_WITHIN and to.Z < -1 and math.abs(to.X) < 4 then
			return true
		end
	end
	return false
end

-- Two kings, one step there, one step back, until somebody agrees to a draw. If nobody comes, a king of ivory does.
local function kingShuffle(cue: Cue)
	local body = cue.Body
	local at = Marble.stand(body)
	local tiles: { { Part: BasePart, Dark: boolean } } = {}
	for i = 0, 7 do
		tiles[i + 1] = {
			Part = Pool.take("Block", Vector3.new(SQUARE - 0.06, 0.12, SQUARE - 0.06), Pool.Away, {
				Color = if (i % 4 + i // 4) % 2 == 0 then Marble.Ivory else Marble.Lacquer,
				Material = Enum.Material.Marble,
			}),
			Dark = false,
		}
	end
	local king = Marble.piece("King", KING_TALL, Marble.Ivory)
	cue.Maid:Add(king)
	cue.Maid:Add(function()
		for _, tile in tiles do
			Pool.give(tile.Part)
		end
	end)
	local began = Bodies.time(body)
	local stepped = 0
	while true do
		local frame = (Bodies.time(body) - began) * 60
		local inLoop = frame % LOOP
		local comes = 1 - (1 - math.clamp(frame / 12, 0, 1)) ^ 3
		for i, tile in tiles do
			local column, row = (i - 1) // 4, (i - 1) % 4
			tile.Part.CFrame = at * CFrame.new((column - 0.5) * SQUARE, 0.1 * comes - 0.08, -(row - 0.5) * SQUARE + 0.3)
		end
		-- There with the first beat, back with the third.
		local there = smooth(inLoop / 16) - smooth((inLoop - 48) / 16)
		local hop = 0.3
			* (
				math.sin(math.clamp(inLoop / 16, 0, 1) * math.pi)
				+ math.sin(math.clamp((inLoop - 48) / 16, 0, 1) * math.pi)
			)
		local alone = not partner(body)
		king:PivotTo(
			if alone
				then at
					* CFrame.new(0, hop + 0.03 - KING_TALL * (1 - comes), -PARTNER_AT + STEP * (1 - there) - STEP)
					* CFrame.Angles(math.rad(-5) * hop, math.pi, math.rad(8) * hop)
				else Pool.Away
		)
		if math.floor((frame + 80) / 48) > stepped then
			stepped = math.floor((frame + 80) / 48)
			Sounds.play(
				"Piece",
				body.Root,
				{ Character = "Magnus", Volume = 0.6, Pitch = if there > 0.5 then 1 else 0.85 }
			)
		end
		cue:Wait(1)
	end
end

------------------------------------------------------------------------------------------------
-- The win pose
------------------------------------------------------------------------------------------------

local LIFTS, STANDS, STRAIGHT = 88, 108, 134 -- frames

local function win(cue: Cue)
	local body = cue.Body
	local king = put(Marble.piece("King", 1.6, Marble.Ivory), cue)
	local at = Marble.stand(body) * CFrame.new(0.25, 0, -2.3)
	cue.Maid:Add(Hands.draw(body, 210, function(frame)
		local up = smooth((frame - LIFTS) / (STANDS - LIFTS))
		local turn = smooth((frame - 120) / (STRAIGHT - 120))
		king:PivotTo(
			at
				* CFrame.Angles(0, 0.9 - 0.9 * turn, 0)
				* CFrame.new(0, 0.3 * (1 - up), 0)
				* CFrame.Angles(math.pi / 2 * (1 - up), 0, 0)
		)
	end))
	cue:Wait(STANDS)
	Sounds.play("Piece", at.Position, OWN)
	cue:Wait(210 - STANDS)
end

return {
	Yawn = { Pose = "Yawn", Sound = "Yawn", Effect = yawn },
	BoardFlip = { Pose = "BoardFlip", Effect = boardFlip },
	Shush = { Pose = "Shush", Effect = shush },
	KingShuffle = { Pose = "KingShuffle", Loop = true, Effect = kingShuffle },
	Win = { Pose = "Win", Effect = win },
}
