--!strict
-- Now that he is paying attention: Every Table, Simplify, Queen Trade, Zugzwang.

local Animator = require("../../../Anim/Animator")
local Chair = require("../Chair")
local ClientTypes = require("../../../ClientTypes")
local Events = require("../../../Events")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Marble = require("../Marble")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Skills = require("./Skills")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local IVORY, GOLD, LACQUER = Marble.Ivory, Marble.Gold, Marble.Lacquer
local OWN = { Character = "Magnus" }

------------------------------------------------------------------------------------------------
-- Every Table
------------------------------------------------------------------------------------------------

-- One at each corner of him, all of them at the same moment. Straight ahead stands his opponent, straight behind him his camera.
local function tableQuake(cue: Cue)
	local body, move = cue.Body, cue.Move
	if not (move and move.Hit) then
		return
	end
	local radius = (move.Hit.Shape :: any).Radius * Skills.grown(body)
	local at = Marble.stand(body)
	local tables = {}
	for i = 1, 4 do
		tables[i] = Marble.table(2.2)
	end
	local broken = false
	local function gone()
		for _, one in tables do
			for _, half in one.Halves do
				half:Destroy()
			end
		end
	end
	local function place(i: number): CFrame
		return at * CFrame.Angles(0, math.rad(90 * i + 45), 0) * CFrame.new(0, 0, -5.2)
	end
	cue.Maid:Add(function()
		if not broken then
			gone()
		end
	end)
	for i = 1, 4 do -- one after the other, like a waiter who has done this for years
		cue:Wait(4)
		at = Marble.stand(body)
		for j = 1, i do
			tables[j].Place(place(j))
		end
		Sounds.play("Piece", place(i).Position, { Character = "Magnus", Pitch = 0.9 + i * 0.06 })
	end
	cue:Wait(move.Startup - 16)
	broken = true
	at = Marble.stand(body)
	Timeline.add(1.5, function(t)
		local now = t * 1.5
		local sunk = CFrame.new(0, -3.4 * math.clamp((now - 1.1) / 0.4, 0, 1), 0)
		for i, one in tables do
			one.Split(place(i) * sunk, math.clamp(now / 0.1, 0, 1))
		end
	end, gone)
	for i = 1, 4 do
		Skills.thrown(place(i) * CFrame.new(0, 2.2, 0), math.ceil(4 * cue.Detail))
	end
	Fx.dust(at.Position, 10)
	Events.TableShook:Fire(at.Position)
	Marble.wave(at, radius, 360, move.Params :: any, cue.Detail * 0.7)
	Sounds.play("TablesBreak", at.Position, OWN)
end

------------------------------------------------------------------------------------------------
-- Simplify
------------------------------------------------------------------------------------------------

local ROW = { "Pawn", "Knight", "Bishop", "Rook", "Queen" }

type Flick = { Pieces: { Model } }
local flicks: { [Body]: Flick } = {}

-- Five of them on his open hand, waiting.
local function simplify(cue: Cue)
	local body, move = cue.Body, cue.Move
	if not move then
		return
	end
	local flick: Flick = { Pieces = {} }
	flicks[body] = flick
	for i, kind in ROW do
		flick.Pieces[i] = Marble.piece(kind, 0.9, if i % 2 == 1 then IVORY else GOLD, 0.4)
	end
	cue.Maid:Add(function()
		for _, piece in flick.Pieces do
			piece:Destroy()
		end
		if flicks[body] == flick then
			flicks[body] = nil
		end
	end)
	cue.Maid:Add(Hands.draw(body, move.Startup + move.Active, function(frame)
		local shown = math.clamp((frame - 5) / 5, 0, 1)
		local palm = CFrame.lookAlong(Hands.at(body, "Left"), body.Root.CFrame.LookVector)
		for i, piece in flick.Pieces do
			if piece.Parent then
				piece:PivotTo(
					if shown > 0 then palm * CFrame.new((i - 3) * 0.62, 0.55 + 0.25 * shown, -0.3) else Pool.Away
				)
			end
		end
	end))
end

-- One is flicked, lands on its square at its real size with a click, falls, and only the ring of its foot stays behind.
local function simplifyStep(cue: Cue)
	local body = cue.Body
	local step, long = cue.Data.Step or 1, cue.Data.Length or 8
	local at = cue.Data.At :: CFrame
	local foot = Marble.floor((at * CFrame.new(0, 1, -long / 2)).Position, at.LookVector)
	local flick = flicks[body]
	local held = flick and flick.Pieces[step]
	if held then
		held:Destroy()
	end
	local kind = ROW[step] or "Pawn"
	local color = if step % 2 == 1 then IVORY else GOLD
	local tall = 4 + 0.7 * step
	local from = Hands.at(body, "Right")
	local piece = Marble.piece(kind, tall, color)
	local base = Pool.take("Cylinder", Vector3.new(0.12, tall * 0.5, tall * 0.5), Pool.Away, { Color = LACQUER })
	Timeline.add(0.05, function(t)
		local point = from:Lerp(foot.Position, t) + Vector3.new(0, math.sin(t * math.pi) * 3, 0)
		piece:PivotTo(CFrame.lookAlong(point, at.LookVector) * CFrame.Angles(-6 * (1 - t), 0, 0))
	end, function()
		Marble.topple(piece, foot, tall, 0.1, 0.45)
		Marble.tile(foot, long - 0.7, 1.2, if step % 2 == 1 then LACQUER else IVORY)
		Fx.dust(foot.Position, 4)
		Sounds.play("SimplifyClick", foot.Position, { Character = "Magnus", Pitch = 0.8 + step * 0.1 })
		Timeline.add(1.6, function(t)
			base.CFrame = foot * CFrame.new(0, 0.09, 0) * CFrame.Angles(0, 0, math.pi / 2)
			base.Transparency = math.clamp((t - 0.7) / 0.3, 0, 1)
		end, function()
			Pool.give(base)
		end)
	end)
end

------------------------------------------------------------------------------------------------
-- Queen Trade
------------------------------------------------------------------------------------------------

-- He puts his queen where he stands, and goes to take theirs.
local function queenTrade(cue: Cue)
	local body, move = cue.Body, cue.Move
	if not move then
		return
	end
	local foot = Marble.stand(body)
	local tall = 5
	local queen = Marble.piece("Queen", tall, IVORY)
	local left = false
	cue.Maid:Add(function()
		if not left then
			queen:Destroy()
		end
	end)
	cue:Wait(8)
	foot = Marble.stand(body)
	queen:PivotTo(foot * CFrame.new(2.6, 0, 0))
	Marble.square(foot * CFrame.new(2.6, 0, 0), 3.6, 1.6, GOLD)
	Sounds.play("Piece", foot.Position, OWN)
	cue:Wait(move.Startup - 8)
	left = true
	Marble.topple(queen, foot * CFrame.new(2.6, 0, 0) * CFrame.Angles(0, -0.6, 0), tall, 0.5, 1.2)
	Marble.line(foot.Position, foot.Position + foot.LookVector * 40, 0.2, 1, GOLD)
	Fx.dust(foot.Position, 5)
	Fx.streaks(foot * CFrame.new(0, 3, 0), 6, 12, IVORY)
end

local function queenTradeHold(cue: Cue)
	local body, victim, move = cue.Body, cue.Victim, cue.Move
	if not (victim and move) then
		return
	end
	local hold = (move.Params and move.Params.HoldFrames) or 40
	Animator.play(body, "QueenHeld", "Action", { Seconds = (hold + move.Recovery) / 60, FadeSeconds = 0.06 })
	cue:Wait(1)
	Skills.lend(victim, "HeldByCollar", hold / 60)
	Sounds.play("Collar", victim.Root, OWN)
	cue:Wait(16)
	-- That one. Exactly that one.
	local square = Marble.stand(victim)
	cue.Maid:Add(Fx.square(square, 4, (hold - 18) / 60, GOLD, { Hold = 0.2 }))
end

local function queenTradeHit(cue: Cue)
	local victim = cue.Victim
	if not victim or (cue.Data.Damage or 0) <= 0 then
		return
	end
	local square = Marble.stand(victim)
	Marble.thud(square, 8)
	Fx.debris(square.Position, 10, 16)
	local main = victim.Character.Colors.Main
	local queen = Marble.piece("Queen", 5, Color3.fromRGB(main[1], main[2], main[3]))
	Marble.topple(queen, square * CFrame.new(-2.6, 0, 0) * CFrame.Angles(0, 0.6, 0), 5, 0.15, 1.2)
	Fx.badge(cue.Body, "Takes")
	Sounds.play("QueenFalls", square.Position, OWN)
end

------------------------------------------------------------------------------------------------
-- Zugzwang
------------------------------------------------------------------------------------------------

-- A chair is there, he sits in it. A clock ticks. Then a very quiet square, as wide as it reaches, and nobody may move.
local function zugzwang(cue: Cue)
	local body, move = cue.Body, cue.Move
	if not (move and move.Hit) then
		return
	end
	local chair = Chair.new()
	local clock = Pieces.prop("Clock", 1.5, { Color = IVORY, Trim = GOLD })
	for _, prop in { chair, clock } do
		prop:PivotTo(Pool.Away)
		prop.Parent = Marble.effects()
		cue.Maid:Add(prop)
	end
	cue:Wait(5)
	Sounds.play("Piece", body.Root, OWN)
	cue.Maid:Add(Hands.draw(body, move.Startup + move.Active + move.Recovery, function()
		local at = Marble.stand(body)
		chair:PivotTo(Chair.at(at))
		clock:PivotTo(at * CFrame.new(-2.5, 0, -0.6) * CFrame.Angles(0, 0.5, 0))
	end))
	for _ = 1, 3 do
		Sounds.play("Tick", body.Root, OWN)
		cue:Wait(7)
	end
	local radius = (move.Hit.Shape :: any).Radius * Skills.grown(body)
	local at = Marble.stand(body)
	Marble.square(at, radius * 2, 1.4, IVORY, 0.3)
	Marble.square(at, radius * 2 - 1.4, 1.4, LACQUER, 0.18)
	for i = 0, 3 do
		local way = (at.Rotation * CFrame.Angles(0, math.rad(90 * i), 0)).LookVector
		Marble.line(at.Position + way * 3, at.Position + way * radius, 0.14, 1.2, IVORY)
	end
	Sounds.play("ZugzwangBell", at.Position, OWN)
	if cue.Mine then
		Fx.tint("Zugzwang", { Saturation = -0.4 }, 0.03)
		task.delay(0.35, Fx.tint, "Zugzwang", nil, 0.4)
	end
end

-- Eight ways to go, and every one is a mistake.
local function zugzwangHit(cue: Cue)
	local victim = cue.Victim
	if not victim then
		return
	end
	local at = Marble.stand(victim)
	for i = 0, 7 do
		local way = (at.Rotation * CFrame.Angles(0, math.rad(45 * i), 0)).LookVector
		local long = if i % 2 == 0 then 4.4 else 5.4
		local from = at.Position + way * 2.3 + Vector3.new(0, 0.15, 0)
		Fx.arrow(from, at.Position + way * long + Vector3.new(0, 0.15, 0), 0.28, 0.8, IVORY)
		Marble.line(
			at.Position + way * (long + 0.7) + way:Cross(Vector3.yAxis) * 0.7,
			at.Position + way * (long + 0.7) - way:Cross(Vector3.yAxis) * 0.7,
			0.26,
			1.1,
			LACQUER,
			0.18
		)
	end
end

return {
	TableQuake = tableQuake,
	Simplify = simplify,
	SimplifyStep = simplifyStep,
	QueenTrade = queenTrade,
	QueenTradeHold = queenTradeHold,
	QueenTradeHit = queenTradeHit,
	Zugzwang = zugzwang,
	ZugzwangHit = zugzwangHit,
}
