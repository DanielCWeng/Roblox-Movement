--!strict
-- What his skills look like: Table Slam, Trade, King Walk, Squeeze, Matter of Principle.

local Animator = require("../../../Anim/Animator")
local Characters = require("../../../Characters")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Events = require("../../../Events")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Marble = require("../Marble")
local Marks = require("./Marks")
local Pool = require("../../../Fx/Pool")
local Shout = require("../../../Fx/Shout")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")
local Words = require("../../../Screens/Words")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local IVORY, GOLD, LACQUER = Marble.Ivory, Marble.Gold, Marble.Lacquer
local OWN = { Character = "Magnus" }

local random = Random.new()

-- A pose of his on whoever he holds.
local function lend(victim: Body, pose: string, seconds: number)
	Animator.play(victim, pose, "Reaction", { Of = "Magnus", Hold = true, Seconds = seconds, FadeSeconds = 0.08 })
	Animator.face(victim, "Shock")
end

-- The beats of Matter of Principle that go into this skill.
local function grown(body: Body): number
	local beats = body.Model:GetAttribute("Principle")
	return if type(beats) == "number" then 1 + 0.15 * beats else 1
end

------------------------------------------------------------------------------------------------
-- Table Slam
------------------------------------------------------------------------------------------------

local TABLE = { Ahead = 3.6, Height = 2.45, Appears = 7 } -- studs, studs, frame

-- Pieces that stood on the table and don't any more.
local function thrown(at: CFrame, count: number)
	for i = 1, count do
		local kind = ({ "Pawn", "Knight", "Bishop", "Rook", "Queen" })[i % 5 + 1]
		local piece = Marble.piece(kind, 1.1, if i % 2 == 0 then IVORY else LACQUER, 0.4)
		local angle = i / count * math.pi * 2
		local way = Vector3.new(math.cos(angle), 0, math.sin(angle)) * random:NextNumber(4, 8)
		local spin = random:NextNumber(4, 9)
		local up = random:NextNumber(17, 25)
		local start = at * Vector3.new(way.X * 0.2, 0.4, way.Z * 0.2)
		local floor = Marble.floor(start, way).Position.Y
		Timeline.add(1.3, function(t)
			local now = t * 1.3
			local y = start.Y + up * now - 45 * now * now
			local lies = y < floor + 0.25
			local rest = if lies
				then CFrame.Angles(math.pi / 2, angle, 0)
				else CFrame.Angles(spin * now, angle, spin * now * 0.6)
			piece:PivotTo(CFrame.new(start.X + way.X * now, math.max(y, floor + 0.25), start.Z + way.Z * now) * rest)
		end, function()
			piece:Destroy()
		end)
	end
end

local function tableSlam(cue: Cue)
	local body, move = cue.Body, cue.Move
	if not (move and move.Hit) then
		return
	end
	local shape, params = move.Hit.Shape :: any, move.Params :: any
	local radius = shape.Radius * grown(body)
	local slammed = move.Startup
	local board = Marble.table(TABLE.Height)
	local broken = false
	local at = Marble.stand(body)
	-- It isn't thrown and it doesn't fall. It is simply there, as if it had been all the time.
	local stop = Hands.draw(body, slammed, function(frame)
		if frame < TABLE.Appears then
			return
		end
		at = Marble.stand(body)
		board.Place(at * CFrame.new(0, 0, -TABLE.Ahead))
	end)
	cue.Maid:Add(function()
		stop()
		if not broken then
			for _, half in board.Halves do
				half:Destroy()
			end
		end
	end)
	cue:Wait(TABLE.Appears)
	Sounds.play("Piece", body.Root, OWN)
	Marble.dust((at * CFrame.new(0, 3, -TABLE.Ahead)).Position, 3, 1.5)
	cue:Wait(slammed - TABLE.Appears)
	broken = true
	stop()
	at = Marble.stand(body)
	local stands = at * CFrame.new(0, 0, -TABLE.Ahead)
	Timeline.add(1.5, function(t)
		local now = t * 1.5
		board.Split(stands * CFrame.new(0, -3.4 * math.clamp((now - 1.1) / 0.4, 0, 1), 0), math.clamp(now / 0.1, 0, 1))
	end, function()
		for _, half in board.Halves do
			half:Destroy()
		end
	end)
	thrown(stands * CFrame.new(0, TABLE.Height, 0), math.ceil(8 * cue.Detail))
	Fx.star((stands * CFrame.new(0, TABLE.Height + 0.3, 0)).Position, 5, IVORY)
	Fx.dust(stands.Position, 7)
	Marble.wave(at, radius, shape.Degrees or 360, params, cue.Detail)
	Sounds.play("TableBreaks", stands.Position, OWN)
	Events.TableShook:Fire(stands.Position)
end

-- Somebody was in the air when the front went under them.
local function jumped(cue: Cue)
	Marble.square(Marble.stand(cue.Victim or cue.Body), 4, 0.5, IVORY)
end

------------------------------------------------------------------------------------------------
-- Trade
------------------------------------------------------------------------------------------------

-- What he takes: the piece they are, in their colour. It comes out of the chest in his other hand, is looked at, and goes
-- into the breast pocket.
local function tradeHeld(cue: Cue)
	local body, victim = cue.Body, cue.Victim
	local move = cue.Move
	if not (victim and move) then
		return
	end
	local hold = (move.Params and move.Params.HoldFrames) or 12
	Animator.play(body, "TradeHeld", "Action", { Seconds = (hold + move.Recovery) / 60, FadeSeconds = 0.05 })
	cue:Wait(1)
	Marble.tile(Marble.stand(victim), 6, (hold + 12) / 60, IVORY) -- business is done on a square
	lend(victim, "HeldByShoulder", (hold + 12) / 60)
	local costume: any = Characters.part(victim.Character.Id, "Costume")
	local kind = (costume and costume.Piece) or "Pawn"
	local main = victim.Character.Colors.Main
	local piece = Marble.piece(kind, 2.2, Color3.fromRGB(main[1], main[2], main[3]))
	cue.Maid:Add(piece)
	local thread = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = GOLD })
	cue.Maid:Add(function()
		Pool.give(thread)
	end)
	local out = false
	cue.Maid:Add(Hands.draw(body, hold + 12, function(frame)
		if frame < 4 then
			return
		end
		if not out then
			out = true
			Sounds.play("PieceLifted", victim.Root, OWN)
			Marble.dust(victim.Root.Position, 4, 0.6)
		end
		local hand = Hands.at(body, "Left")
		local small = 1 - math.clamp((frame - hold - 6) / 5, 0, 1)
		piece:ScaleTo(math.max(0.05, small))
		piece:PivotTo(
			CFrame.lookAlong(hand, body.Root.CFrame.LookVector)
				* CFrame.new(0, 0.1, 0)
				* CFrame.Angles(0, frame * 0.12, 0)
		)
		-- The thread it hung by.
		local chest = victim.Root.Position + Vector3.new(0, 0.7, 0)
		local way = hand - chest
		local snaps = math.clamp((frame - 8) / 2, 0, 1)
		thread.Size = Vector3.new(0.07 * (1 - snaps) + 0.005, 0.07 * (1 - snaps) + 0.005, math.max(0.05, way.Magnitude))
		thread.CFrame = if snaps < 1 then CFrame.lookAt(chest + way / 2, hand + Vector3.new(0, 0.001, 0)) else Pool.Away
	end))
	cue:Wait(8)
	Sounds.play("Click", victim.Root, OWN)
end

local PIECES = { "Knight", "Bishop", "Rook", "Queen" } -- by the button that is gone

-- The badge over them: which one it was, crossed out.
local function traded(cue: Cue)
	local victim = cue.Victim
	if not victim or Doubles.isCovered(victim) then
		return -- in The Endgame the scene shows it
	end
	Fx.badge(victim, "Takes")
	local kind = PIECES[cue.Data.Slot] or "Pawn"
	local feet = Marble.stand(victim)
	local piece = Marble.piece(kind, 2.2, LACQUER)
	Marble.topple(piece, feet * CFrame.new(2.2, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0), 2.2, 0.1, 0.9)
	Marble.square(feet, 4, 1.2, GOLD)
	Sounds.play("PieceFalls", feet.Position, OWN)
end

local function divingTrade(cue: Cue)
	cue:Wait(8)
	Fx.trail(Hands.limb(cue.Body, "RightHand"), Vector3.new(0, -0.5, 0), Vector3.new(0, 0.5, 0), IVORY, 0.16, cue.Maid)
end

local function divingTradeHit(cue: Cue)
	local victim = cue.Victim
	if victim then
		Marble.thud(Marble.stand(victim), 7)
		Sounds.play("Thud", victim.Root, OWN)
	end
end

------------------------------------------------------------------------------------------------
-- King Walk
------------------------------------------------------------------------------------------------

type Crown = { Points: number, Shown: { number } }
local crowns: { [Body]: Crown } = {}

local POINTS = 2 -- as many as the armour takes

-- A row of squares, one after the other, as far as he goes. And a crown: a point goes out for every hit he doesn't feel.
local function kingWalk(cue: Cue)
	local body, move = cue.Body, cue.Move
	if not move then
		return
	end
	local spikes = {}
	for i = 1, POINTS do
		spikes[i] = Ink.spike({ Color = GOLD, Material = Enum.Material.Metal })
	end
	local band = {}
	for i = 1, POINTS do
		band[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = GOLD, Material = Enum.Material.Metal })
	end
	local crown: Crown = { Points = POINTS, Shown = table.create(POINTS, 0) }
	crowns[body] = crown
	cue.Maid:Add(function()
		if crowns[body] == crown then
			crowns[body] = nil
		end
		for i, spike in spikes do
			Ink.release(spike)
			Pool.give(band[i])
		end
	end)
	local last: Vector3? = nil
	local steps = 0
	cue.Maid:Add(Hands.draw(body, move.Startup + move.Active + move.Recovery, function(frame)
		local head = Hands.limb(body, "Head").Position + Vector3.new(0, 1.35, 0)
		local out = math.clamp((frame - 4) / 6, 0, 1)
		for i, spike in spikes do
			local wanted = if i <= crown.Points then out else 0
			crown.Shown[i] += (wanted - crown.Shown[i]) * 0.35
			local side = CFrame.new(head)
				* body.Root.CFrame.Rotation
				* CFrame.Angles(0, math.rad(360 / POINTS * i + 90), 0)
			local tall = 0.75 * crown.Shown[i]
			spike.Place(
				side * CFrame.new(0, 0.1, -0.62) * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.Angles(0, 0, math.pi / 2),
				math.max(0.02, tall),
				0.5 * crown.Shown[i]
			)
			band[i].Size = Vector3.new(1.1 * out, 0.12, 0.08)
			band[i].CFrame = side * CFrame.new(0, 0, -0.55)
		end
		local feet = Hands.feet(body)
		if
			frame > move.Startup
			and frame < move.Startup + move.Active
			and (not last or (feet - last).Magnitude >= 3.6)
		then
			last = feet
			steps += 1
			local stand = Marble.stand(body)
			Marble.tile(stand, 3.6, 0.95, if steps % 2 == 0 then LACQUER else IVORY)
			Sounds.play(if steps % 3 == 1 then "WaltzOne" else "WaltzTwo", body.Root, OWN)
		end
	end))
end

local shrugged = 0

-- Anything he shrugs off, in any move: a tap of a finger on glass, and the armour's own sign loses a point.
local function unmoved(cue: Cue)
	local body = cue.Body
	local crown = crowns[body]
	if crown then
		crown.Points = math.min(crown.Points, cue.Data.Left or 0)
	end
	local from = body.Root.Position
	local eye = workspace.CurrentCamera.CFrame.Position
	local at = CFrame.lookAt(from + Vector3.new(0, 0.6, 0) + Marble.flat(eye - from) * 1.6, eye)
	local ring = Ink.frame({ Color = GOLD })
	Timeline.add(0.4, function(t)
		ring.Place(at * CFrame.Angles(0, 0, math.pi / 4), 1 + 3 * (1 - (1 - t) ^ 3), 0.14 * (1 - t) + 0.01)
	end, function()
		Ink.release(ring)
	end)
	Sounds.play("Glass", body.Root, OWN)
	-- What he thinks of it.
	shrugged = shrugged % #Words.Shouts.Unmoved + 1
	Shout.word(Shout.beside(from, 3, 2.4), Words.Shouts.Unmoved[shrugged], { Color = GOLD, Height = 1.2 })
end

local BUMP = { Up = 23, Falls = 34, Lands = 47, King = 9 } -- frames of the move; studs: the king is twice as tall as they are

-- The shoulder, the knee; and what comes down on them is a king, out of the light above.
local function kingBump(cue: Cue)
	local body, victim = cue.Body, cue.Victim
	Fx.streaks(body.Root.CFrame * CFrame.new(0, 0.2, -2), 7, 12, IVORY)
	Fx.dust(Hands.feet(body), 4)
	cue:Wait(BUMP.Up)
	Fx.streaks(CFrame.lookAlong(Hands.feet(body) + body.Root.CFrame.LookVector * 3, Vector3.yAxis), 8, 14, GOLD)
	cue:Wait(BUMP.Falls - BUMP.Up)
	local function below(): Vector3
		return if victim then Marble.stand(victim).Position else (Marble.stand(body) * CFrame.new(0, 0, -5)).Position
	end
	local king = Marble.piece("King", BUMP.King, IVORY)
	cue.Maid:Add(king)
	Marble.square(CFrame.new(below()), 8, 0.4, GOLD)
	Sounds.play("KingFalls", below(), OWN)
	local frames = BUMP.Lands - BUMP.Falls
	cue.Maid:Add(Hands.draw(body, frames, function(_, t)
		king:PivotTo(CFrame.new(below() + Vector3.new(0, 34 * (1 - t * t), 0)))
	end))
	cue:Wait(frames)
	local at = CFrame.new(below())
	king:PivotTo(at)
	Marble.thud(at, 11)
	Marble.dust(at.Position, 8, 4)
	Sounds.play("Thud", at.Position, OWN)
	Events.TableShook:Fire(at.Position)
	Timeline.add(0.55, function(t) -- stands on them for a moment, and sinks into the board
		king:PivotTo(at * CFrame.new(0, -BUMP.King * math.clamp((t - 0.45) / 0.55, 0, 1) ^ 2, 0))
	end, function()
		king:PivotTo(Pool.Away)
	end)
	cue:Wait(40)
end

------------------------------------------------------------------------------------------------
-- Squeeze
------------------------------------------------------------------------------------------------

local SQUARE, APART = 7, 3.4 -- studs: wide enough to be seen on both sides of him, and how much further each push goes
local PUSH_LIES = 0.7 -- seconds a square of his stays up

-- One straight line from his finger; then four small pushes. Each takes one more square of the board, and is a little
-- longer and wider than the one before.
local function squeeze(cue: Cue)
	local body, move = cue.Body, cue.Move
	if not move then
		return
	end
	cue:Wait(6)
	local stand = Marble.stand(body)
	Marble.line(stand.Position + stand.RightVector * 2.4, stand.Position + stand.LookVector * 12, 0.14, 1.1, GOLD)
	Sounds.play("Chalk", body.Root, OWN)
	cue:Wait(move.Startup - 6)
	local every = move.Every or 10
	stand = Marble.stand(body) -- he has stepped up to them by now
	for i = 1, math.floor(move.Active / every) do
		local at = body.Root.CFrame * CFrame.new(0, 0.5, -2.6)
		local long = 2.4 + 0.9 * i
		for side = -1, 1, 2 do
			local from = (at * CFrame.new(side * 2.3, -0.5 + 0.35 * i, 0)).Position
			Fx.arrow(from, from + at.LookVector * long, 0.34 + 0.05 * i, 0.22, if i == 4 then GOLD else IVORY)
		end
		Fx.ring(at, 4 + 1.6 * i, 0.22, if i == 4 then GOLD else IVORY)
		if cue.Detail > 0.3 then
			local square = stand * CFrame.new(0, 0.01 * i, -APART * i)
			Marble.tile(square, SQUARE, PUSH_LIES, if i % 2 == 0 then LACQUER else IVORY)
		end
		cue:Wait(every)
	end
end

------------------------------------------------------------------------------------------------
-- Matter of Principle
------------------------------------------------------------------------------------------------

-- A square he won't leave; every beat draws another one around it. What he keeps of it is in Marks.
local function matterOfPrinciple(cue: Cue)
	local body = cue.Body
	-- At once: whoever only taps the button lets go before the first beat, and must have seen and heard something too.
	Sounds.play("Piece", body.Root, OWN)
	Marble.square(Marble.stand(body), 4, 0.8, GOLD, 0.2)
	Marble.dust(body.Root.Position + Vector3.new(0, 3, 0), 3, 1)
end

local function principleBeat(cue: Cue)
	local stand = Marble.stand(cue.Body)
	local beat = cue.Data.Beat or 1
	Marks.keep(cue.Body)
	Marble.square(stand, 4 + 2.4 * beat, 0.9, GOLD, 0.16 + 0.06 * beat)
	Fx.star(cue.Body.Root.Position + Vector3.new(0, 3.4, 0), 1 + beat, IVORY)
	Sounds.play("Beat", cue.Body.Root, { Character = "Magnus", Pitch = 0.84 + 0.16 * beat })
end

return {
	lend = lend,
	grown = grown,
	thrown = thrown,

	TableSlam = tableSlam,
	Jumped = jumped,
	TradeHold = tradeHeld,
	Traded = traded,
	DivingTrade = divingTrade,
	DivingTradeHit = divingTradeHit,
	KingWalk = kingWalk,
	Unmoved = unmoved,
	KingBump = kingBump,
	Squeeze = squeeze,
	MatterOfPrinciple = matterOfPrinciple,
	PrincipleBeat = principleBeat,
}
