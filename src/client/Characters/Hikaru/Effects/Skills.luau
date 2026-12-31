--!strict
-- Takes, King Toss, Bullet Brawl, Increment, and what follows from them.

local Animator = require("../../../Anim/Animator")
local Casts = require("../../../Moves/Casts")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Look = require("../Look")
local Overlay = require("../../../Control/Overlay")
local Paper = require("../../../Fx/Paper")
local Pieces = require("../../../Model/Pieces")
local Poses = require("../Poses")
local Shout = require("../../../Fx/Shout")
local Swings = require("../../../Moves/Swings")
local Timeline = require("../../../Fx/Timeline")
local Words = require("../../../Screens/Words")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local MINT, AMBER, PAPER, NIGHT = Look.Mint, Look.Amber, Look.Paper, Look.Night
local FLAG = Color3.fromRGB(table.unpack(Config.Art.Colors.Flag))
local BRASS = Color3.fromRGB(table.unpack(Config.Art.Colors.Brass))

local random = Random.new()

------------------------------------------------------------------------------------------------
-- Takes
------------------------------------------------------------------------------------------------

local SQUARE = 5 -- studs: as wide as one of the board
local WAKE, WAKE_STUDS = { 1.3, 0, -1.6 }, 2 -- heights over the middle of the body; how long a piece of line is
local CLICKS = { 1, 7, 13 } -- frames: with each of them another ring of the square lights up

-- The square under them closes in, and a line runs from his fingers to it, like a mouse that picks up a piece.
local function takes(cue: Cue)
	local body, victim = cue.Body, Look.target(cue)
	local startup = if cue.Move then cue.Move.Startup else 16
	if victim then
		local rings = {}
		for i = 1, #CLICKS do
			rings[i] = Ink.frame({ Color = if i == 2 then PAPER else MINT, Material = Enum.Material.Neon })
		end
		local warning = if victim.IsLocal then Ink.frame({ Color = FLAG, Material = Enum.Material.Neon }) else nil
		local line, over = Look.arrow(MINT), Look.arrow(MINT)
		cue.Maid:Add(Hands.draw(body, startup, function(frame)
			local floor = Hands.feet(victim) + Vector3.new(0, 0.12, 0)
			for i, ring in rings do
				local since = frame - CLICKS[i]
				local side = SQUARE - (i - 1) * 1.5
				side *= 1 + 0.9 * (1 - math.clamp(since / 5, 0, 1)) ^ 2
				ring.Place(Fx.down(floor), if since < 0 then 0.02 else side, if since < 0 then 0.02 else 0.24)
			end
			if warning then
				warning.Place(Fx.down(floor), SQUARE + 1, 0.24)
			end
			local from = Hands.at(body, "Right")
			local reached = math.clamp(frame / 7, 0, 1)
			line.Place(from, from:Lerp(floor, 1 - (1 - reached) ^ 3), 0.16)
			-- From behind him the square is hidden by his own back: an arrow over their head as well.
			local head = victim.Root.Position + Vector3.new(0, 3.4 + 1.6 * (1 - reached) ^ 2, 0)
			over.Place(head + Vector3.new(0, 2.4, 0), head, 0.3)
		end, function()
			for _, ring in rings do
				Ink.release(ring)
			end
			if warning then
				Ink.release(warning)
			end
			line.Give()
			over.Give()
		end))
	end
	-- The kick, 18 frames after the catch; it only comes if there was one.
	cue:Wait(startup + 12)
	Look.ribbon(cue, { "RightFoot" }, 1.3, MINT)
end

-- What somebody leaves behind who is pulled or thrown: thin lines at the height of the shoulders, the hips and the knees.
local function wake(victim: Body, seconds: number, weight: number)
	local was = Overlay.position(victim)
	Timeline.add(seconds, function()
		local now = Overlay.position(victim)
		if (now - was).Magnitude < WAKE_STUDS then
			return
		end
		for i, up in WAKE do
			local lift = Vector3.new(0, up, 0)
			local width = weight * (if i == 2 then 0.18 else 0.09)
			Look.line(was + lift, now + lift, width, 0.3, if i == 2 then PAPER else MINT)
		end
		was = now
	end)
end

-- He counts along. Every one of them is louder than the one before and stands higher.
local function counted(at: Vector3, count: number)
	Shout.word(
		Shout.beside(at, 3.4 + 0.5 * count, 1.7 * count - 1),
		Words.Shouts.Takes[count],
		{ Color = if count == 3 then PAPER else MINT, Height = 1.1 + 0.45 * count }
	)
end

-- Dragged over the floor. The way they came stays as an arrow, the square they were on goes dark.
local function takesPull(cue: Cue)
	local victim, from: Vector3 = cue.Victim, cue.Data.From
	if not victim then
		return
	end
	local lift = Vector3.new(0, 0.16, 0)
	local feet = Hands.feet(cue.Body)
	local way = Look.flat(from - feet)
	Fx.square(CFrame.lookAlong(from, way), SQUARE, 0.04, NIGHT, { Hold = 0.7 })
	Fx.square(CFrame.lookAlong(feet + way * 5, way), SQUARE, 0.2, MINT, { Hold = 0.25 })
	Fx.arrow(from + lift, feet + way * 4 + lift, 0.9, 0.85, MINT)
	Look.sound("TakesPull", from)
	Fx.afterimage(victim, MINT, 0.14) -- one, where they were: several in a row would be a cloud
	wake(victim, 0.25, 1)
	counted(from, 1)
	for _ = 1, 4 do
		Fx.dust(Hands.feet(victim), 2)
		cue:Wait(3)
	end
end

local function takesHit(cue: Cue)
	local playing = Casts.get(cue.CastId)
	-- The first of the two hits only holds them; the kick throws them up.
	local kicked = playing and Casts.frame(playing) > playing.Move.Startup + 9
	counted(cue.At.Position, if kicked then 3 else 2)
	if kicked then
		Look.line(cue.At.Position - Vector3.new(0, 3, 0), cue.At.Position + Vector3.new(0, 7, 0), 0.4, 0.16, MINT)
	end
end

-- He goes instead. The arrow is the way he has gone, and it points at them.
local function takesBehind(cue: Cue)
	local body = cue.Body
	local from = body.Root.Position
	local floor = Vector3.new(0, 0.16 - body.Humanoid.HipHeight - body.Root.Size.Y / 2, 0)
	Look.ribbon(cue, { "RightLowerArm" }, 1.2, MINT)
	cue:Wait(6)
	local to = body.Root.Position
	if (to - from).Magnitude > 3 then
		Fx.arrow(from + floor, to + floor, 0.9, 0.6, MINT)
		for i = -1, 1 do
			Look.line(from + Vector3.new(0, i, 0), to + Vector3.new(0, i, 0), 0.2, 0.16, if i == 0 then PAPER else MINT)
		end
	end
	cue:Wait(4)
	local at = body.Root.CFrame
	Fx.streaks(at * CFrame.new(0, 1, -2), 6, 8, MINT)
end

------------------------------------------------------------------------------------------------
-- King Toss
------------------------------------------------------------------------------------------------

local function kingToss(cue: Cue)
	cue:Wait((if cue.Move then cue.Move.Startup else 16) - 5)
	Look.ribbon(cue, { "LeftHand", "RightHand" }, 1, MINT)
end

local function kingTossHold(cue: Cue)
	local body, victim = cue.Body, cue.Victim
	Animator.play(body, "KingTossHold", "Action", { FadeSeconds = 0.04 })
	if not victim then
		return
	end
	-- Their own character doesn't know this pose. In it they fly round him, while their root hangs still in front of him.
	Animator.playAnim(victim, Poses.KingTossHeld, "Reaction", { Hold = true, FadeSeconds = 0.05 })
	local feet = Hands.feet(body)
	Fx.dust(feet, 3)
	cue:Wait(6)
	for i = 0, 3 do
		if i % 2 == 0 then
			Fx.afterimage(victim, MINT, 0.12)
		end
		Fx.ring(Fx.down(feet + Vector3.new(0, 0.4 + i * 0.9, 0)), 9, 0.2, MINT)
		cue:Wait(4)
	end
end

local function kingTossThrow(cue: Cue)
	local body, victim = cue.Body, cue.Victim
	local from = body.Root.CFrame * CFrame.new(0, 0.6, -2)
	Fx.streaks(from, 9, 12, MINT)
	Fx.ring(from, 10, 0.2, PAPER)
	Fx.dust(Hands.feet(body), 4)
	if cue.Mine then
		Fx.speedLines(0.5, 0.2)
	end
	if victim then
		wake(victim, 0.6, 2.4)
	end
end

local KING = 1.7 -- studs

-- Brass, spinning like a coin.
local function spareKing(cue: Cue)
	Fx.streaks(cue.Body.Root.CFrame * CFrame.new(0.8, 1, -1.5), 3, 5, BRASS)
end

local function spareKingShot(cue: Cue)
	local king = Look.put(Pieces.piece("King", KING, { Color = BRASS, Trim = PAPER }), cue.Maid)
	local spin, last = 0, cue.At.Position
	cue.Data.Each(function(at: CFrame, dt: number)
		spin += dt * 26
		if (at.Position - last).Magnitude > 4 then
			Look.line(last, at.Position, 0.16, 0.14, BRASS)
			last = at.Position
		end
		king:PivotTo(at * CFrame.Angles(0, 0, 0.5) * CFrame.Angles(-spin, 0, 0) * CFrame.new(0, -KING / 2, 0))
	end)
end

-- It rolls half a circle on its rim, falls over, and that was that.
local function spareKingLands(cue: Cue)
	local at = cue.At
	Fx.squares(at, 5, 12, BRASS)
	local floor = Paper.floor(at.Position, 24)
	if not floor then
		return
	end
	local maid = cue.Maid
	local king = Look.put(Pieces.piece("King", KING, { Color = BRASS, Trim = PAPER }), maid)
	local look = Look.flat(at.LookVector)
	local start = Vector3.new(at.X, floor, at.Z) - look * 1.5
	Look.sound("CoinRolls", start)
	maid:Add(Timeline.add(1.3, function(t)
		local roll = math.min(1, t / 0.6)
		local eased = 1 - (1 - roll) ^ 2
		local turn = eased * math.pi * 1.4
		local out = Vector3.new(math.sin(turn), 0, 1 - math.cos(turn)) * 1.6
		local heading = CFrame.lookAlong(start, look) * CFrame.new(out.X, 0, -out.Z) * CFrame.Angles(0, -turn, 0)
		local down = math.clamp((t - 0.6) / 0.14, 0, 1) ^ 2
		king:PivotTo(
			heading
				* CFrame.new(0, KING * 0.2, 0)
				* CFrame.Angles(-eased * 9, 0, 0)
				* CFrame.Angles(0, 0, math.rad(64 + 26 * down))
				* CFrame.new(0, -KING * 0.35, 0)
		)
		if t > 0.93 then
			king:PivotTo(CFrame.new(0, 9999, 0))
		end
	end))
end

------------------------------------------------------------------------------------------------
-- Bullet Brawl
------------------------------------------------------------------------------------------------

type Count = { Number: Look.Number, Hits: { [Body]: number }, Best: number }
local counts: { [Body]: Count } = {}

local FAN_EVERY = 1.5 -- frames, as often as he hits
local ARC_EVERY = 4 -- frames: left and right in turn, past his own back
local ARC: Swings.Style = { Color = MINT, Awake = AMBER, Radius = 4.8, Width = 0.75, Seconds = 0.11 }

local function countText(count: Count, of: number)
	count.Number.Text.Text = `{count.Best}/{of}`
end

local function bulletBrawl(cue: Cue)
	local body, move = cue.Body, cue.Move
	if not move then
		return
	end
	local of = (move.Params :: any).Hits
	local head = Hands.limb(body, "Head")
	local count: Count = { Number = Look.number(head, 2.1, 1, PAPER, cue.Maid), Hits = {}, Best = 0 }
	counts[body] = count
	cue.Maid:Add(function()
		if counts[body] == count then
			counts[body] = nil
		end
	end)
	countText(count, of)
	cue:Wait(move.Startup)
	-- Between the fists one sees the air is full of them.
	local step = FAN_EVERY / math.clamp(cue.Detail * 1.3, 0.35, 1)
	local gone, arcs = 0, 0
	while gone < move.Active do
		local root = body.Root.CFrame
		if gone >= arcs * ARC_EVERY then
			arcs += 1
			local side = if arcs % 2 == 0 then 1 else -1
			local cut = { Up = 0.8, Roll = random:NextNumber(-45, 45), From = 115 * side, To = 5 * side }
			Swings.cut(cue, ARC, { cut :: Swings.Cut })
		end
		local aim = root
			* CFrame.new(random:NextNumber(-1.1, 1.1), random:NextNumber(-0.6, 1.5), -1.2)
			* CFrame.Angles(random:NextNumber(-0.16, 0.2), random:NextNumber(-0.34, 0.34), 0)
		local long = random:NextNumber(4.5, 7)
		Look.line(
			aim.Position,
			(aim * CFrame.new(0, 0, -long)).Position,
			0.2,
			0.07,
			if gone % 3 < 1.5 then MINT else PAPER
		)
		gone += step
		cue:Wait(step)
	end
end

local function bulletBrawlHit(cue: Cue)
	local count, victim, move = counts[cue.Body], cue.Victim, cue.Move
	if not (count and victim) then
		return
	end
	local hits = (count.Hits[victim] or 0) + 1
	count.Hits[victim] = hits
	local of = if move then (move.Params :: any).Hits else 52
	if hits <= count.Best or hits > of then
		return -- somebody else is ahead, or it is the kick at the end
	end
	count.Best = hits
	countText(count, of)
	local share = hits / of
	count.Number.Text.TextColor3 = PAPER:Lerp(AMBER, share)
	count.Number.Board.Size = UDim2.fromScale(4 + 2.4 * share, 1 + 0.6 * share)
	if hits % 2 == 1 then
		Look.sound("BrawlTick", cue.At.Position, { Pitch = 1 + 1.1 * share, Volume = if cue.Mine then 0.8 else 0.4 })
	end
end

local function bulletBrawlLast(cue: Cue)
	local root = cue.Body.Root.CFrame
	Look.ribbon(cue, { "LeftFoot" }, 1.5, MINT)
	Fx.streaks(root * CFrame.new(0, 0.6, -2.5), 9, 13, MINT)
	Fx.ring(root * CFrame.new(0, 0.6, -4), 12, 0.2, PAPER)
	Look.sound("BrawlLast", root.Position)
end

------------------------------------------------------------------------------------------------
-- Increment
------------------------------------------------------------------------------------------------

local function increment(cue: Cue)
	Fx.dust(Hands.feet(cue.Body), 2)
	cue:Wait(8)
	Look.ribbon(cue, { "LeftFoot" }, 1.2, MINT)
	cue:Wait(18)
	Look.ribbon(cue, { "RightFoot" }, 1.5, AMBER)
	cue:Wait(6)
	local at = cue.Body.Root.CFrame
	Look.line((at * CFrame.new(-3, 1.6, -3.4)).Position, (at * CFrame.new(3, 1.6, -3.4)).Position, 0.3, 0.12, AMBER)
end

-- +2, in clock type: jumps out of the kick and into the clock over his shoulder.
local function incrementGain(cue: Cue)
	local head = Hands.limb(cue.Body, "Head")
	local number = Look.number(head, 1.6, 1.5, AMBER, cue.Maid)
	number.Text.Text = `+{cue.Data.Seconds}`
	Look.sound("Increment", cue.Body.Root)
	Hands.draw(cue.Body, 44, function(_, t)
		local pop = math.min(1, t / 0.16)
		local size = if t < 0.75 then 1.5 * (1.5 - 0.5 * pop) else 1.5 * (1 - (t - 0.75) * 4)
		number.Board.Size = UDim2.fromScale(math.max(0.01, size * 4), math.max(0.01, size))
		number.Board.StudsOffsetWorldSpace = Vector3.new(0, 1.6 + 1.3 * (1 - (1 - t) ^ 3), 0)
	end, function()
		number.Board.Enabled = false
	end)
end

return {
	Takes = takes,
	TakesPull = takesPull,
	TakesHit = takesHit,
	TakesBehind = takesBehind,
	KingToss = kingToss,
	KingTossHold = kingTossHold,
	KingTossThrow = kingTossThrow,
	SpareKing = spareKing,
	SpareKingShot = spareKingShot,
	SpareKingShotEnd = spareKingLands,
	BulletBrawl = bulletBrawl,
	BulletBrawlHit = bulletBrawlHit,
	BulletBrawlLast = bulletBrawlLast,
	Increment = increment,
	IncrementGain = incrementGain,
}
