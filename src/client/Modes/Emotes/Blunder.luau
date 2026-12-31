--!strict
--[[
	Blunder: the props of the Queen Blunder: nine squares, a queen, and a pawn that has been standing there the whole time.
	Frames follow the poses in Anim/Shared/Blundering.
]]

local Animator = require("../../Anim/Animator")
local Badges = require("../../Fx/Badges")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")
local Sounds = require("../../Sound/Sounds")
local Speech = require("../../Moves/Speech")
local Words = require("../../Screens/Words")

type Cue = ClientTypes.Cue

local COLORS = Config.Art.Colors
local IVORY, EBONY = Build.rgb(COLORS.Ivory), Build.rgb(COLORS.Ebony)
local MAPLE, WALNUT, BRASS = Build.rgb(COLORS.Maple), Build.rgb(COLORS.Walnut), Build.rgb(COLORS.Brass)

local FRAMES = 224
local LANDS, SEES, SAYS, TAKES, TAKEN = 30, 76, 134, 176, 190 -- frames
local LIFTED_FROM = 8
local SIDES = 8 -- as many turns as Blundering has
local SQUARE, THICK = 1.5, 0.14
local QUEEN, PAWN = 2.3, 1.5 -- studs
-- To the right of him: whoever plays him sees him from behind and wants to see the disaster, too.
local QUEEN_AT, PAWN_AT = Vector3.new(1.1, THICK, -2.7), Vector3.new(1.1 + SQUARE, THICK, -2.7 - SQUARE)

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Which of the turns looks at this camera.
local function turnTo(at: CFrame, eye: Vector3): number
	local own = at:PointToObjectSpace(eye)
	return math.round(math.atan2(-own.X, -own.Z) / (math.pi * 2) * SIDES) % SIDES
end

local function piece(cue: Cue, kind: string, tall: number, color: Color3): Model
	local model = Pieces.piece(kind, tall, { Color = color, Trim = BRASS, Detail = 0.6 })
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(model)
	return model
end

local function squares(cue: Cue): { BasePart }
	local list: { BasePart } = {}
	for i = 0, 8 do
		list[i + 1] = Pool.take("Block", Vector3.new(SQUARE - 0.04, THICK, SQUARE - 0.04), Pool.Away, {
			Color = if i % 2 == 0 then WALNUT else MAPLE,
			Material = Enum.Material.Wood,
		})
	end
	cue.Maid:Add(function()
		for _, square in list do
			Pool.give(square)
		end
	end)
	return list
end

-- A pawn doesn't walk, it hops: one square, diagonally, because it may.
local function pawnAt(frame: number): CFrame
	if frame < TAKES then
		-- It has noticed before anybody else has.
		local peeks = smooth((frame - 48) / 5) * smooth((62 - frame) / 5)
		return CFrame.new(PAWN_AT) * CFrame.new(0, 0.16 * peeks, 0) * CFrame.Angles(0, 0, 0.16 * peeks)
	end
	local u = smooth((frame - TAKES) / (TAKEN - TAKES))
	return CFrame.new(PAWN_AT:Lerp(QUEEN_AT, u) + Vector3.new(0, 1.2 * math.sin(u * math.pi), 0))
end

local function queenAt(cue: Cue, ground: CFrame, frame: number): CFrame
	local square = ground * CFrame.new(QUEEN_AT)
	if frame < LANDS then
		local hand = Hands.at(cue.Body, "Right")
		return CFrame.new(hand - Vector3.new(0, QUEEN * 0.8, 0)) * ground.Rotation
	elseif frame < TAKEN - 4 then
		return square
	end
	-- Off the board, the way a pawn sees off a queen.
	local t = (frame - TAKEN + 4) / 60
	local falls = math.clamp(t / 0.34, 0, 1)
	return square
		* CFrame.new(1.3 * falls, 0.2 * QUEEN * falls ^ 2 + 1.1 * falls * (1 - falls), 0.5 * falls)
		* CFrame.Angles(0, 0, -math.pi / 2 * falls ^ 1.4)
end

return function(cue: Cue)
	local body = cue.Body
	local look = cue.At.LookVector
	local ground = CFrame.lookAlong(Hands.feet(body), Vector3.new(look.X, 0, look.Z).Unit)
	local tiles = squares(cue)
	local queen, pawn = piece(cue, "Queen", QUEEN, IVORY), piece(cue, "Pawn", PAWN, EBONY)
	cue.Maid:Add(Hands.draw(body, FRAMES, function(frame)
		local there = smooth(frame / 10) * smooth((FRAMES - 2 - frame) / 10)
		local sinks = CFrame.new(0, -3 * (1 - there), 0)
		for i, tile in tiles do
			local x, z = (i - 1) % 3 - 1, (i - 1) // 3 - 1
			tile.CFrame = ground
				* CFrame.new(QUEEN_AT.X + x * SQUARE, THICK / 2 - 0.3 * (1 - there), QUEEN_AT.Z + z * SQUARE)
		end
		pawn:PivotTo(ground * sinks * pawnAt(frame))
		queen:PivotTo(
			if frame < LIFTED_FROM
				then Pool.Away
				elseif frame < LANDS then queenAt(cue, ground, frame)
				else ground * sinks * ground:ToObjectSpace(queenAt(cue, ground, frame))
		)
	end))
	cue:Wait(LANDS)
	Sounds.play("BoardClack", ground * QUEEN_AT, { Volume = 1.1, Pitch = 0.8 })
	Fx.dust(ground * QUEEN_AT, 1.6)
	cue:Wait(SEES - LANDS)
	Badges.show(body, "Blunder")
	Sounds.play("SoftThump", ground * QUEEN_AT, { Pitch = 0.6 })
	-- From here on everybody sees another turn: the one to themselves.
	local side = turnTo(ground, workspace.CurrentCamera.CFrame.Position)
	Animator.play(body, `EmoteBlunderTurn{side}`, "Action", { FadeSeconds = 0.1, From = SEES / 60 })
	cue:Wait(SAYS - SEES)
	Speech.say(body, Words.QueenGone)
	cue:Wait(TAKEN - SAYS)
	Sounds.play("BoardClack", ground * QUEEN_AT)
	cue:Wait(14)
	Sounds.play("WoodFall", ground * QUEEN_AT, { Volume = 0.6, Pitch = 1.4 })
	cue:Wait(FRAMES - TAKEN - 14)
end
