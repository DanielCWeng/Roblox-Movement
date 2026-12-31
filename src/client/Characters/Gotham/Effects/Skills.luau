--!strict
-- Knight Fork, THE ROOOOK!, En Passant, Counter-Gambit, Takeback, and what follows from them.

local Animator = require("../../../Anim/Animator")
local Build = require("../../../Model/Build")
local Chat = require("../Chat")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../../../Events")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Paper = require("../../../Fx/Paper")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Rook = require("../Rook")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")
local Words = require("../../../Screens/Words")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local COLORS = Config.Art.Colors
local BRASS, IVORY, SKY = Build.rgb(COLORS.Brass), Build.rgb(COLORS.Ivory), Build.rgb(COLORS.Sky)
local VIOLET = Chat.Violet
local ROOK = 4.8 -- studs: as tall as he is

local function flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 0.01 then f.Unit else -Vector3.zAxis
end

local function ribbon(cue: Cue, limbs: { string }, wide: number, color: Color3)
	for _, name in limbs do
		Fx.trail(
			Hands.limb(cue.Body, name),
			Vector3.new(0, -wide / 2, 0),
			Vector3.new(0, wide / 2, 0),
			color,
			0.16,
			cue.Maid
		)
	end
end

------------------------------------------------------------------------------------------------
-- Knight Fork
------------------------------------------------------------------------------------------------

local FISTS = { 15, 20, 24, 28, 32, 36 } -- frames of the pose, left and right in turn; the fork itself is at 44

-- The L on the floor: two squares ahead, the way he comes, and one across under whoever is being hit.
local function knightFork(cue: Cue)
	local body = cue.Body
	local from = Hands.feet(body) + Vector3.new(0, 0.3, 0)
	local look = flat(body.Root.CFrame.LookVector)
	local right = look:Cross(Vector3.yAxis)
	local rush = (cue.Move and cue.Move.Motion and cue.Move.Motion[1]) :: any
	local ahead = cue.Victim and (cue.Victim.Root.Position - body.Root.Position):Dot(look)
	local step = math.clamp(ahead or rush.Distance, 8, rush.Distance) / 2
	local function light(at: Vector3, hold: number)
		Fx.square(CFrame.lookAlong(at, look), step - 0.4, 0.1, BRASS, { Hold = hold })
	end
	light(from + look * step * 0.5, 0.3)
	Fx.dust(from, 4)
	ribbon(cue, { "LeftHand", "RightHand" }, 0.9, BRASS)
	cue:Wait(4)
	light(from + look * step * 1.5, 0.4)
	cue:Wait(4)
	local corner = from + look * step * 1.5
	light(corner + right * step, 0.7)
	Fx.arrow(corner, corner + right * step, 0.9, 0.6, IVORY)
	local at = 8
	for i, frame in FISTS do
		cue:Wait(frame - at)
		at = frame
		local side = if i % 2 == 1 then -1 else 1
		Fx.streaks(body.Root.CFrame * CFrame.new(0.5 * side, 0.9 + 0.35 * (i % 3), -1.6), 2, 5, BRASS)
	end
	cue:Wait(44 - at)
	-- Both fists apart: two prongs.
	local front = body.Root.CFrame
	for prong = -1, 1, 2 do
		Fx.streaks(front * CFrame.new(0.8 * prong, 1, -2) * CFrame.Angles(0, math.rad(-14 * prong), 0), 4, 9, BRASS)
	end
	Fx.ring(front * CFrame.new(0, 0.8, -3), 9, 0.2, BRASS)
	Fx.dust(Hands.feet(body), 3)
end

local function forkStomp(cue: Cue)
	local body = cue.Body
	local move = cue.Move
	ribbon(cue, { "LeftFoot", "RightFoot" }, 0.9, BRASS)
	cue:Wait(if move then move.Startup + 1 else 13)
	for _ = 1, 14 do -- he comes down where he comes down
		local floor = Paper.floor(body.Root.Position, 12)
		if floor and body.Root.Position.Y - floor < 3.6 then
			break
		end
		cue:Wait(1)
	end
	local feet = Hands.feet(body)
	Fx.crack(feet, 6)
	Fx.dust(feet, 6)
	Fx.ring(Fx.down(feet + Vector3.new(0, 0.3, 0)), 17, 0.26, BRASS)
	Fx.debris(feet, 8, 16)
	local at = CFrame.lookAlong(feet, flat(body.Root.CFrame.LookVector))
	for side = -1, 1, 2 do
		Fx.square(at * CFrame.new(side * 3, 0, 0), 5, 0.05, BRASS, { Hold = 0.35 })
	end
	Sounds.play("Stomp", feet, { Character = "Gotham" })
end

------------------------------------------------------------------------------------------------
-- THE ROOOOK!
------------------------------------------------------------------------------------------------

local carried: { [Body]: Model } = {}

local UNFOLDS, LIFTED, DOWN, WAITS, SWUNG = 4, 13, 19, 27, 32 -- frames of the pose "TheRook"

-- Upright on both hands, tipping back with them; then straight down in front of him.
local function overhead(body: Body): CFrame
	local look = flat(body.Root.CFrame.LookVector)
	local hands = Hands.between(body)
	local back = math.clamp((hands - body.Root.Position):Dot(-look), 0, 2)
	return CFrame.lookAlong(hands, look) * CFrame.Angles(math.rad(8 + back * 10), 0, 0) * CFrame.new(0, 0.35, 0)
end

local function planted(body: Body): CFrame
	local look = flat(body.Root.CFrame.LookVector)
	local at = Hands.feet(body) + look * 3.5
	local floor = Paper.floor(at + Vector3.new(0, 2, 0), 10)
	return CFrame.lookAlong(Vector3.new(at.X, floor or at.Y, at.Z), look)
end

-- Like a hammer: held at the foot, the head away from him.
local function hammer(body: Body): CFrame
	local hands = Hands.between(body)
	local chest = body.Root.Position + Vector3.new(0, 1, 0)
	local out = hands - chest
	out = if out.Magnitude > 0.1 then out.Unit else body.Root.CFrame.RightVector
	return CFrame.lookAlong(hands, out) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.new(0, -0.6, 0)
end

local function theRook(cue: Cue)
	local body = cue.Body
	local rook = Rook.make(ROOK, cue.Maid)
	carried[body] = rook
	local gather, release = Rook.squares(math.ceil(16 * cue.Detail), 6)
	local formed, slammed = false, false
	local stop = Hands.draw(body, SWUNG + 1, function(frame)
		if carried[body] ~= rook then
			return -- it has hit somebody and stays there
		end
		local grown = math.clamp((frame - UNFOLDS) / (LIFTED - UNFOLDS), 0, 1)
		local at: CFrame
		if frame <= 15 then
			at = overhead(body)
			gather(grown, at, ROOK)
			if grown < 0.75 then
				at = Pool.Away
			elseif not formed then
				formed = true
				Fx.star((at * CFrame.new(0, ROOK / 2, 0)).Position, 4, IVORY)
			end
		elseif frame <= DOWN then
			gather(1, planted(body), ROOK)
			local u = ((frame - 15) / (DOWN - 15)) ^ 2
			at = overhead(body):Lerp(planted(body), u)
		elseif frame <= WAITS then
			at = planted(body)
			if not slammed then
				slammed = true
				Fx.ring(Fx.down(at.Position + Vector3.new(0, 0.3, 0)), 9, 0.2, BRASS)
				Rook.squareDust(at.Position, 5)
				Sounds.play("RookLands", at.Position, { Character = "Gotham" })
			end
		else
			local u = math.clamp((frame - WAITS) / (SWUNG - WAITS), 0, 1)
			at = planted(body):Lerp(hammer(body), u * u * (3 - 2 * u))
		end
		rook:PivotTo(at)
	end)
	cue.Maid:Add(function()
		stop()
		release()
		if carried[body] == rook then
			carried[body] = nil
			if not slammed then
				Rook.shatter(rook:GetPivot(), ROOK, 10)
			end
		end
	end)
end

local function theRookHit(cue: Cue)
	local victim = cue.Victim
	local rook = carried[cue.Body]
	if not victim then
		return
	end
	local at = planted(cue.Body)
	local floor = at.Position
	Fx.crack(floor, 7)
	Rook.squareDust(floor, 8)
	Fx.square(at, 8, 0.05, BRASS, { Hold = 0.25 })
	Fx.debris(floor, 12, 20)
	Events.TableShook:Fire(floor)
	Chat.fountain(floor + Vector3.new(0, 2, 0), Words.RookViewers, math.ceil(6 * cue.Detail))
	Sounds.play("RookBell", floor, { Character = "Gotham" })
	if rook then
		carried[cue.Body] = nil
		rook:Destroy() -- it belongs to the cast; the one that stays is a new one
	end
	Rook.topple(Rook.make(ROOK), at * CFrame.Angles(0, math.rad(70), 0), ROOK, 0.35, 1.3)
end

local function rookThrow(cue: Cue)
	ribbon(cue, { "RightHand", "LeftHand" }, 1.4, BRASS)
	Fx.streaks(cue.Body.Root.CFrame * CFrame.new(0, 1, -2), 6, 8, BRASS)
	Fx.dust(Hands.feet(cue.Body), 3)
end

-- End over end; a whoosh for every turn.
local function flying(height: number, spinPerSecond: number): ClientTypes.Effect
	return function(cue)
		local rook = Rook.make(height, cue.Maid)
		local spin, heard = 0, 0
		local last = cue.At
		cue.Data.Each(function(at: CFrame, dt: number)
			spin += dt * spinPerSecond
			local turns = math.floor(spin / (math.pi * 2))
			if turns > heard then
				heard = turns
				Sounds.play("RookTurns", at.Position, { Character = "Gotham" })
			end
			if (at.Position - last.Position).Magnitude > 3.5 then
				last = at
				Fx.streaks(CFrame.lookAlong(at.Position, -at.LookVector), 1, 5, BRASS)
			end
			rook:PivotTo(at * CFrame.Angles(-spin, 0, 0) * CFrame.new(0, -height / 2, 0))
		end)
	end
end

local function rookThrowEnd(cue: Cue)
	local at = cue.At
	local floor = Paper.floor(at.Position, 30)
	if cue.Victim or not floor or at.Y - floor > 8 then
		Rook.shatter(at * CFrame.new(0, -ROOK / 2, 0), ROOK, 26)
		Fx.dust(at.Position, 4)
		return
	end
	-- Rolls on for six studs, on its side, and falls apart.
	local rook = Rook.make(ROOK)
	local look = flat(at.LookVector)
	local start = Vector3.new(at.X, floor + ROOK * 0.2, at.Z) - look * 2
	Fx.dust(start, 5)
	local last = at
	cue.Maid:Add(rook)
	Hands.draw(cue.Body, 32, function(_, t)
		local way = 6 * (1 - (1 - t) ^ 2)
		last = CFrame.lookAlong(start + look * way, look)
			* CFrame.Angles(-way / (ROOK * 0.2), 0, 0)
			* CFrame.Angles(0, 0, math.pi / 2)
			* CFrame.new(0, -ROOK / 2, 0)
		rook:PivotTo(last)
	end, function()
		rook:Destroy()
		Rook.shatter(last, ROOK, 26)
		Sounds.play("RookBreaks", last.Position, { Character = "Gotham" })
	end)
end

------------------------------------------------------------------------------------------------
-- En Passant
------------------------------------------------------------------------------------------------

-- The moment for the second press: a thin square of light closes in on his fist and is there exactly while it counts.
local function glint(cue: Cue)
	local move = cue.Move
	local again = move and move.Again
	if not again then
		return
	end
	local body = cue.Body
	local lead = 7
	cue:Wait(again.From - 1 - lead)
	local ring = Ink.frame({ Color = BRASS, Material = Enum.Material.Neon })
	local frames = again.To - again.From + 1
	local lit = false
	local stop = Hands.draw(body, lead + frames, function(frame)
		local hand = Hands.at(body, "Right")
		local eye = workspace.CurrentCamera.CFrame.Position
		local open = frame >= lead
		if open and not lit then
			lit = true
			Fx.star(hand, 2.6, IVORY)
			Sounds.play("Glint", hand, { Character = "Gotham", Volume = if cue.Mine then 1 else 0.4 })
		end
		local side = if open then 1.7 else 1.7 + 2.6 * (1 - frame / lead)
		ring.Place(CFrame.lookAt(hand, eye) * CFrame.Angles(0, 0, math.pi / 4), side, if open then 0.24 else 0.1)
	end, function()
		Ink.release(ring)
	end)
	cue.Maid:Add(stop)
end

local PAWN = 6.4 -- studs: taller than everybody it goes through

local function enPassant(cue: Cue)
	local body = cue.Body
	task.spawn(glint, cue)
	cue:Wait(21)
	ribbon(cue, { "RightHand" }, 1.4, BRASS)
	Fx.dust(Hands.feet(body), 3)
	cue:Wait(4)
	Fx.streaks(body.Root.CFrame * CFrame.new(0, 0.8, -2), 5, 9, BRASS)
end

-- The second blow is a pawn of light. It comes from behind him, takes whoever he hit in passing, and is gone.
local function enPassantPawn(cue: Cue)
	local body = cue.Body
	local seconds = (cue.Data.Frames or 9) / 60
	local look = flat(body.Root.CFrame.LookVector)
	local feet = Hands.feet(body)
	local reach = if cue.Victim then (Hands.feet(cue.Victim) - feet):Dot(look) else 5
	local pawn =
		Pieces.piece("Pawn", PAWN, { Color = VIOLET, Trim = IVORY, Material = Enum.Material.Neon, Detail = 0.5 })
	pawn.Parent = workspace:FindFirstChild("Effects")
	local from = CFrame.lookAlong(feet - look * 4, look)
	local way = reach + 4
	local met = false
	local before = from
	cue.Maid:Add(Timeline.add(seconds * 1.7, function(t)
		local gone = t * 1.7 -- 1 when it reaches them
		local at = from * CFrame.new(0, 0, -way * gone * gone) * CFrame.Angles(math.rad(-16 * gone), 0, 0)
		pawn:PivotTo(at)
		if (at.Position - before.Position).Magnitude > 2 then
			Fx.streaks(CFrame.lookAlong(at.Position + Vector3.new(0, PAWN * 0.6, 0), -look), 2, 6, VIOLET)
			before = at
		end
		if gone >= 1 and not met then
			met = true
			local chest = at.Position + Vector3.new(0, 3, 0)
			Fx.ring(CFrame.lookAlong(chest, look), 13, 0.24, VIOLET)
			Fx.streaks(CFrame.lookAlong(chest, look), 10, 14, IVORY)
			Fx.square(CFrame.lookAlong(at.Position + Vector3.new(0, 0.1, 0), look), 6, 0.05, VIOLET, { Hold = 0.4 })
		end
	end, function()
		Fx.squares(pawn:GetPivot() * CFrame.new(0, PAWN / 2, 0), 14, 14, VIOLET)
		pawn:Destroy()
	end))
	Sounds.play("PawnPasses", feet, { Character = "Gotham" })
	cue:Wait(math.ceil(seconds * 1.7 * 60) + 2)
end

local function stunner(cue: Cue)
	Fx.afterimage(cue.Body, VIOLET, 0.4) -- where he was
	ribbon(cue, { "RightHand" }, 1.3, IVORY)
	glint(cue)
end

local function stunnerCount(cue: Cue)
	local count = cue.Data.Count or 1
	local at = cue.Body.Root.CFrame
	Fx.streaks(at * CFrame.new(0, 0, -2) * CFrame.Angles(math.rad(40), 0, 0), 4 + 2 * count, 7 + 2 * count, BRASS)
	Fx.ring(Fx.down(Hands.feet(cue.Body) + Vector3.new(0, 0.3, 0)), 8 + 3 * count, 0.22, VIOLET)
	Sounds.play("StunnerChord", at.Position, { Character = "Gotham", Pitch = 2 ^ ((count - 1) * 4 / 12) })
	if cue.Mine then
		Fx.speedLines(0.3 + 0.2 * count, 0.22)
	end
end

------------------------------------------------------------------------------------------------
-- Counter-Gambit
------------------------------------------------------------------------------------------------

local function counterGambit(cue: Cue)
	local body = cue.Body
	local move = cue.Move
	local open = if move then move.Active else 36
	-- The lesson: dropped, and it takes its time to come down.
	Paper.throw({
		At = body.Root.Position + body.Root.CFrame.LookVector * 1.5 + Vector3.new(0, 0.5, 0),
		Velocity = Vector3.new(0, 5, 0) + body.Root.CFrame.RightVector * 2,
		Size = Vector3.new(1.3, 0.05, 1.7),
		Color = IVORY,
		Flutter = 1,
		Rest = 1.2,
	})
	cue:Wait(4)
	cue.Maid:Add(Fx.square(CFrame.lookAlong(Hands.feet(body), flat(cue.At.LookVector)), 6.5, 0.06, BRASS, {
		Hold = open / 60,
	}))
end

local function caught(cue: Cue)
	local at = cue.Body.Root.CFrame * CFrame.new(0, 0.6, -2)
	Fx.star(at.Position, 5, BRASS)
	Fx.ring(at, 10, 0.2, BRASS)
	Fx.squares(at, 12, 16, IVORY)
	Sounds.play("Parry", at.Position, { Pitch = 0.8 })
	if cue.Mine then
		-- For six frames there is nothing but the two of them.
		Fx.tint("CounterGambit", { Saturation = -0.95, Contrast = 0.25 }, 0.01)
		task.delay(0.12, Fx.tint, "CounterGambit", nil, 0.18)
	end
end

local function slipped(cue: Cue)
	Fx.streaks(cue.Body.Root.CFrame, 6, 9, SKY)
	for _ = 1, 4 do
		Fx.afterimage(cue.Body, SKY, 0.3)
		cue:Wait(3)
	end
end

local function gambitAccepted(cue: Cue)
	ribbon(cue, { "RightFoot" }, 1.6, BRASS)
	cue:Wait(6)
	local feet = Hands.feet(cue.Body)
	Fx.streaks(CFrame.lookAlong(feet + cue.Body.Root.CFrame.LookVector * 2, Vector3.yAxis), 9, 13, BRASS)
	Fx.dust(feet, 4)
	Fx.ring(Fx.down(feet + Vector3.new(0, 0.3, 0)), 10, 0.2, BRASS)
end

------------------------------------------------------------------------------------------------
-- Takeback
------------------------------------------------------------------------------------------------

-- What he was doing runs backwards through him, and then both palms: wait, wait, wait.
local function takeback(cue: Cue)
	local body = cue.Body
	Animator.play(body, "Takeback", "Reaction", { Upper = true, FadeSeconds = 0.05 })
	for i = 1, 4 do
		Fx.afterimage(body, if i % 2 == 0 then VIOLET else IVORY, 0.12 + 0.06 * i)
		cue:Wait(2)
	end
	local at = body.Root.CFrame * CFrame.new(0, 1.2, -2.6)
	Fx.ring(at, 6, 0.18, VIOLET)
	Fx.squares(CFrame.lookAlong(at.Position, -at.LookVector), 6, 9, VIOLET)
end

return {
	KnightFork = knightFork,
	ForkStomp = forkStomp,
	TheRook = theRook,
	TheRookHit = theRookHit,
	RookThrow = rookThrow,
	RookThrowShot = flying(ROOK, 13),
	RookThrowShotEnd = rookThrowEnd,
	EnPassant = enPassant,
	EnPassantPawn = enPassantPawn,
	Stunner = stunner,
	StunnerCount = stunnerCount,
	CounterGambit = counterGambit,
	CounterGambitCaught = caught,
	CounterGambitDodge = slipped,
	GambitAccepted = gambitAccepted,
	TakebackUndo = takeback,
	Flying = flying,
}
