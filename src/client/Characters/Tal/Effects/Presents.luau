--!strict
--[[
	What he gives away: a box with a bow, or a whole queen without one. On the floor it is a piece with an ember ring round it: whoever wants
	it only has to stand there, whoever knows him doesn't stand between it and him.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Props = require("../Props")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local PASSIVE: any = Characters.get("Tal").Passive.Params
local CHEST = 3 -- studs: a shot flies so high
local TAKES = 4 -- frame at which the hand is at the chain
local TALL: { [string]: number } = { Pawn = 1.6, Knight = 1.9, Bishop = 2.1, Rook = 1.8, Queen = 4.6 }
local LYING = CFrame.Angles(math.rad(8), 0, math.rad(-9)) -- nobody has put it down properly
local LAST_SECONDS = 3 -- it blinks before it is gone

------------------------------------------------------------------------------------------------
-- A Small Present
------------------------------------------------------------------------------------------------

local function takesOne(cue: Cue)
	local startup = if cue.Move then cue.Move.Startup else 13
	cue:Wait(TAKES)
	Look.sound("OffTheChain", cue.Body.Root)
	local box = Look.put(Props.present(1), cue.Maid)
	cue.Maid:Add(Hands.draw(cue.Body, startup - TAKES, function(_, t)
		local hand = Hands.limb(cue.Body, "RightHand")
		box:ScaleTo(math.clamp(t * 1.6, 0.1, 1))
		box:PivotTo(CFrame.lookAlong(hand.Position + Vector3.new(0, 0.7, 0), cue.Body.Root.CFrame.LookVector))
	end, function()
		box:PivotTo(Pool.Away)
	end))
	cue:Wait(startup - TAKES)
	Look.sound("Please", cue.Body.Root)
	Fx.squares(CFrame.lookAlong(Hands.at(cue.Body, "Right"), cue.Body.Root.CFrame.LookVector), 5, 12, Look.Ember)
end

local function flies(cue: Cue)
	local box = Look.put(Props.present(1.5), cue.Maid)
	local trail = Look.checks(6, 0.8)
	cue.Maid:Add(trail.Give)
	local age = 0
	cue.Data.Each(function(at: CFrame, dt: number)
		age += dt
		box:PivotTo(
			CFrame.lookAlong(at.Position, Look.flat(at.LookVector))
				* CFrame.Angles(-age * 9, 0, math.sin(age * 14) * 0.2)
		)
		trail.Step(at.Position - at.LookVector * 1.2)
	end)
end

-- The lid goes one way, the paper the other, and out falls the piece.
local function opens(cue: Cue)
	local at = cue.At.Position
	Look.puff(at, 4.2, 0.4)
	Fx.squares(CFrame.lookAlong(at, Vector3.yAxis), 8, 16, Look.Paper)
	Look.sound("Unwrapped", at)
end

------------------------------------------------------------------------------------------------
-- There Goes the Queen
------------------------------------------------------------------------------------------------

local QUEEN = 6.4
local LIFTS = 5 -- frame at which he has got hold of her
local function liftsQueen(cue: Cue)
	local startup = if cue.Move then cue.Move.Startup else 18
	Look.sound("OffTheChain", cue.Body.Root, { Pitch = 0.6 })
	cue:Wait(LIFTS)
	local queen = Look.put(Look.piece("Queen", QUEEN, true), cue.Maid)
	Look.puff(Hands.between(cue.Body), 3)
	cue.Maid:Add(Hands.draw(cue.Body, startup - LIFTS, function(_, t)
		local hands = Hands.between(cue.Body)
		queen:ScaleTo(math.clamp(0.25 + t * 1.2, 0.1, 1))
		queen:PivotTo(
			CFrame.lookAlong(hands + Vector3.new(0, 0.3, 0), cue.Body.Root.CFrame.LookVector)
				* CFrame.Angles(0, t * 3, 0)
		)
	end, function()
		queen:PivotTo(Pool.Away)
	end))
	cue:Wait(startup - LIFTS)
	Look.sound("QueenLeaves", cue.Body.Root)
	Fx.streaks(cue.Body.Root.CFrame, 7, 10, Look.Ember)
	if cue.Mine then
		Fx.speedLines(0.35, 0.25)
	end
end

local STRIDE = 5 -- studs from one lit square of her way to the next
local function queenFlies(cue: Cue)
	local queen = Look.put(Look.piece("Queen", QUEEN, true), cue.Maid)
	local trail = Look.checks(9, 1.8)
	cue.Maid:Add(trail.Give)
	local age, way, last = 0, STRIDE, cue.At.Position
	cue.Data.Each(function(at: CFrame, dt: number)
		age += dt
		way += (at.Position - last).Magnitude
		last = at.Position
		local flat = CFrame.lookAlong(at.Position, Look.flat(at.LookVector))
		queen:PivotTo(flat * CFrame.new(0, -CHEST + 0.4, 0) * CFrame.Angles(-0.3, 0, 0) * CFrame.Angles(0, age * 12, 0))
		trail.Step(at.Position - at.LookVector * 2.4)
		if way >= STRIDE then
			way = 0
			Fx.square(
				CFrame.lookAlong(Look.onFloor(at.Position), at.LookVector),
				STRIDE * 0.8,
				0.05,
				Look.Ember,
				{ Hold = 0.35 }
			)
		end
	end)
end

local function queenLands(cue: Cue)
	local at = cue.At.Position
	Look.puff(at, 7, 0.5)
	Look.lands(Look.onFloor(at), 6)
	Look.sound("QueenLands", at)
end

------------------------------------------------------------------------------------------------
-- What lies on the floor
------------------------------------------------------------------------------------------------

-- How it is lying there and what becomes of it is the server's to say; how long it has been there is counted here.
local function lies(kind: string): ClientTypes.Effect
	return function(cue)
		local tall = TALL[kind]
		local piece = Look.put(Look.piece(kind, tall, kind == "Queen"), cue.Maid)
		local ring = Ink.frame({ Color = Look.Ember, Material = Enum.Material.Neon })
		local inner = if cue.Detail < 0.5 then nil else Ink.frame({ Color = Look.Paper, Material = Enum.Material.Neon })
		cue.Maid:Add(function()
			Ink.release(ring)
			if inner then
				Ink.release(inner)
			end
		end)
		local side = PASSIVE.TakeRadius * 1.7
		local age = 0
		cue.Data.Each(function(at: CFrame, dt: number)
			age += dt
			local left = PASSIVE.LiesSeconds - age
			local isOff = left < LAST_SECONDS and math.floor(age * 6) % 2 == 0
			local drop = 1.5 * math.max(0, 1 - age * 5) ^ 2 -- the first moment: it hops into place
			local beat = 0.5 + 0.5 * math.sin(age * 4)
			local floor = at.Position
			piece:PivotTo(
				if isOff
					then Pool.Away
					else CFrame.new(floor + Vector3.new(0, 0.12 + drop, 0)) * LYING * CFrame.Angles(
						0,
						age * 0.6,
						0
					)
			)
			local flat = Fx.down(floor + Vector3.new(0, 0.14, 0))
			ring.Place(flat * CFrame.Angles(0, 0, age * 0.5), side * math.min(1, age * 5), 0.14 + 0.1 * beat)
			if inner then
				inner.Place(
					flat * CFrame.new(0, 0, -0.02) * CFrame.Angles(0, 0, math.pi / 4 - age * 0.5),
					side * 0.5,
					0.08
				)
			end
		end)
	end
end

local function goes(kind: string): ClientTypes.Effect
	return function(cue)
		local reason = cue.Data.Reason
		if reason == "Left" then
			return
		end
		local at = cue.At.Position + Vector3.new(0, 1, 0)
		-- Called home it goes on as Homing, and whoever has taken it shows that themselves.
		if reason ~= "Flies" and reason ~= "Taken" then
			Look.puff(at, if kind == "Queen" then 4 else 2.4, 0.3)
		end
		if reason == "Owner" then
			Look.sound("BackOnTheChain", at)
		end
	end
end

-- Somebody has accepted the present: it goes to them, and it does them good.
local TAKEN_SECONDS = 0.45
local function taken(cue: Cue)
	local victim = cue.Victim
	if not victim then
		return
	end
	local piece = Look.piece(cue.Data.Piece, TALL[cue.Data.Piece] or 1.8)
	piece.Parent = workspace:FindFirstChild("Effects")
	local from = cue.At.Position
	Timeline.add(TAKEN_SECONDS, function(t)
		local to = victim.Root.Position + Vector3.new(0, 0.6, 0)
		piece:PivotTo(
			CFrame.new(from:Lerp(to, t ^ 1.5) + Vector3.new(0, 3 * math.sin(t * math.pi), 0))
				* CFrame.Angles(0, t * 9, 0)
		)
		piece:ScaleTo(math.max(0.1, 1 - 0.7 * t))
	end, function()
		piece:Destroy()
		Fx.ring(CFrame.lookAlong(victim.Root.Position, Vector3.yAxis), 6, 0.3, Look.Paper)
		Fx.squares(CFrame.lookAlong(victim.Root.Position, Vector3.yAxis), 7, 10, Look.Moon)
	end)
	Look.sound("Accepted", victim.Root)
end

local effects: { [string]: any } = {
	SmallPresent = takesOne,
	Present = flies,
	PresentEnd = opens,
	QueenGoes = liftsQueen,
	BigQueen = queenFlies,
	BigQueenEnd = queenLands,
	GiftTaken = taken,
}
for kind in TALL do
	effects["Gift" .. kind] = lies(kind)
	effects[`Gift{kind}End`] = goes(kind)
end
return effects
