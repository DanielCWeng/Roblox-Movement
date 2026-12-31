--!strict
-- Magnus's emotes: props and sound by the emote's id. The poses are in Poses/Emoting. Win isn't sold and isn't in the wheel:
-- it is his win pose with the king it needs, for whoever plays win poses.

local Animator = require("../../Anim/Animator")
local BoardFlip = require("./BoardFlip")
local Bodies = require("../../Bodies")
local Camera = require("../../View/Camera")
local ClientTypes = require("../../ClientTypes")
local Hands = require("../../Moves/Hands")
local Marble = require("./Marble")
local Pool = require("../../Fx/Pool")
local Slam = require("./Slam")
local Sounds = require("../../Sound/Sounds")
local Speech = require("../../Moves/Speech")

type Body = ClientTypes.Body
type Cue = ClientTypes.Cue

local OWN = { Character = "Magnus" }

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

------------------------------------------------------------------------------------------------
-- The Slam
------------------------------------------------------------------------------------------------

local function slam(cue: Cue)
	local body = cue.Body
	local at = Marble.stand(body)
	local folder = Instance.new("Folder")
	folder.Name = "Slam"
	folder.Parent = Marble.effects()
	cue.Maid:Add(folder)
	local scene = Slam.new(cue.Maid, folder)
	local heard = 0
	cue.Maid:Add(Hands.draw(body, Slam.Frames, function(frame)
		local there = smooth(frame / 10) * smooth((Slam.Frames - frame) / 10)
		scene.Draw(if there > 0 then at * CFrame.new(0, -4.2 * (1 - there), 0) else Pool.Away, frame)
		while scene.Knocks[heard + 1] and frame >= scene.Knocks[heard + 1] do
			heard += 1
			Sounds.play("Piece", at.Position, { Character = "Magnus", Volume = 0.7, Pitch = 1.1 + heard % 4 * 0.12 })
		end
	end))
	cue:Wait(Slam.Blow)
	Slam.blow(at)
	Sounds.play("TableBreaks", at.Position, OWN)
	Camera.shake("Heavy", at.Position, cue.Mine)
	cue:Wait(Slam.Sorry - Slam.Blow)
	Speech.line(body, "TableSlam")
	cue:Wait(Slam.Frames - Slam.Sorry)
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
	local king = Marble.put(Marble.piece("King", 1.6, Marble.Ivory), cue)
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
	Slam = { Pose = "Slam", Effect = slam },
	Yawn = { Pose = "Yawn", Sound = "Yawn", Effect = yawn },
	BoardFlip = { Pose = "BoardFlip", Effect = BoardFlip },
	Shush = { Pose = "Shush", Effect = shush },
	KingShuffle = { Pose = "KingShuffle", Loop = true, Effect = kingShuffle },
	Win = { Pose = "Win", Effect = win },
}
