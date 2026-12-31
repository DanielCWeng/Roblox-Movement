--!strict
--[[
	Card Trick: three cards in the air, then on somebody's chest or in the floor, blinking faster and faster until the beat they
	are waiting for. The blinking is the fair part: it says when to block.
]]

local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Pool = require("../../../Fx/Pool")
local Props = require("../Props")
local Timeline = require("../../../Fx/Timeline")

type Body = ClientTypes.Body
type Cue = ClientTypes.Cue

local MARKS: { Props.Mark } = { "Tower", "Horse", "Crown" }
local SPIN = 26 -- radians a second
local STUCK = 1.35 -- studs high, on somebody
local LYING = 1.7
-- Where they sit on a chest: across, up, and how crooked.
local SEATS = {
	{ 0, 0.7, 6 },
	{ -0.62, 0.35, -18 },
	{ 0.6, 0.25, 16 },
	{ -0.3, -0.35, 24 },
	{ 0.42, -0.45, -12 },
	{ 0.05, 1.15, -28 },
}

type Card = { Model: Model, Turn: CFrame } -- Turn: on their chest, or on their back

local thrown = 0
-- Whoever has cards on them: the cards, and when they go off (server time).
local stuck: { [Body]: { Cards: { Card }, Due: number, Stop: () -> () } } = {}

-- 1 for the moments it is lit; quicker the nearer it is.
local function blink(left: number): number
	return if (left * (if left < 0.35 then 9 elseif left < 0.7 then 5 else 2.5)) % 1 < 0.35 then 1 else 0
end

local function pop(at: Vector3, count: number)
	Fx.star(at, 3 + count * 0.8, Look.Paper)
	Fx.ring(CFrame.new(at) * CFrame.Angles(math.rad(90), 0, 0), 5 + count * 1.5, 0.22, Look.Teal)
	Look.ring(at - Vector3.new(0, 1, 0), 0.6, 2.4 + count * 0.5, 0.24, { High = 1.6, Count = 14, Color = Look.Teal })
	for i = 1, 3 + count do
		local angle = i * 2.4
		Paper.throw({
			Size = Vector3.new(0.34, 0.05, 0.5),
			At = at,
			Velocity = Vector3.new(math.cos(angle) * 11, 13 + i % 3 * 3, math.sin(angle) * 11),
			Color = if i % 2 == 0 then Look.Paper else Look.Teal,
		})
	end
	Look.sound("CardsGoOff", at)
end

local function throws(cue: Cue)
	local startup = if cue.Move then cue.Move.Startup else 13
	local hand = Hands.limb(cue.Body, "RightHand")
	-- The fan in her hand, until it is gone.
	local fan: { Model } = {}
	for i = 1, 3 do
		fan[i] = Look.put(Props.card(MARKS[i], 1.1, Look.Teal), cue.Maid)
	end
	Look.sound("CardsFan", cue.Body.Root)
	cue.Maid:Add(Hands.draw(cue.Body, startup, function(frame)
		local open = Look.out(frame / 7)
		for i, card in fan do
			card:PivotTo(
				hand.CFrame
					* CFrame.new(0, -0.3, -0.1)
					* CFrame.Angles(0, 0, math.rad((i - 2) * 26 * open))
					* CFrame.new(0, 0.7, 0)
			)
		end
	end, function()
		for _, card in fan do
			card:Destroy()
		end
	end))
	cue:Wait(startup)
	Look.sound("CardsThrown", cue.Body.Root)
	Fx.streaks(cue.Body.Root.CFrame * CFrame.new(0.6, 0.8, -2), 5, 3, Look.Teal)
end

local function flies(cue: Cue)
	thrown += 1
	local card = Look.put(Props.card(MARKS[thrown % 3 + 1], 1.7, Look.Teal), cue.Maid)
	local tail = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Teal, Material = Enum.Material.Neon })
	cue.Maid:Add(function()
		Pool.give(tail)
	end)
	local age = thrown
	local far = 0
	local before = cue.At.Position
	cue.Data.Each(function(at: CFrame, dt: number)
		age += dt
		far = math.min(5, far + (at.Position - before).Magnitude)
		before = at.Position
		card:PivotTo(at * CFrame.Angles(math.rad(90), 0, 0) * CFrame.Angles(0, 0, age * SPIN))
		tail.Size = Vector3.new(0.9, 0.05, math.max(0.05, far))
		tail.CFrame = at * CFrame.new(0, 0, far / 2)
	end)
end

local function sticks(cue: Cue)
	local victim = cue.Victim
	if not victim then
		return
	end
	local on = stuck[victim]
	local count = math.min(cue.Data.Count or 1, #SEATS)
	Look.sound("CardSticks", victim.Root)
	-- They sit where they hit, so that whoever threw them sees them, too.
	local behind = victim.Root.CFrame:PointToObjectSpace(cue.Body.Root.Position).Z > 0
	local turn = CFrame.Angles(0, if behind then math.pi else 0, 0)
	local function add(cards: { Card })
		while #cards < count do
			local model = Look.put(Props.card(MARKS[#cards % 3 + 1], STUCK, Look.Teal))
			table.insert(cards, { Model = model, Turn = turn })
		end
	end
	if on then
		on.Due = cue.Data.Due
		add(on.Cards)
		return
	end
	local mine = { Cards = {} :: { Card }, Due = cue.Data.Due :: number, Stop = function() end }
	add(mine.Cards)
	stuck[victim] = mine
	local beeps = 0
	local function left(): number
		return mine.Due - workspace:GetServerTimeNow()
	end
	-- As long as it takes, and a little of the time that word of it needs to get here.
	mine.Stop = Timeline.add(6, function()
		local remains = left()
		if remains <= 0 or not victim.Model.Parent then
			mine.Stop()
			return
		end
		local torso = Hands.limb(victim, "UpperTorso")
		local lit = blink(remains)
		if lit == 1 and beeps == 0 then
			Look.sound("CardTicks", victim.Root, { Pitch = 1 + math.clamp(1 - remains, 0, 1) * 0.6 })
		end
		beeps = lit
		local covered = Doubles.isCovered(victim)
		for i, card in mine.Cards do
			local seat = SEATS[i]
			card.Model:PivotTo(
				if covered
					then Pool.Away
					else torso.CFrame * card.Turn * CFrame.new(
						seat[1],
						seat[2] - 0.2,
						-torso.Size.Z / 2 - 0.22 - i * 0.03
					) * CFrame.Angles(math.rad(-6), 0, math.rad(seat[3])) * CFrame.new(0, 0, -0.16 * lit)
			)
		end
	end, function()
		stuck[victim] = nil
		for _, card in mine.Cards do
			card.Model:Destroy()
		end
		if left() <= 0.1 and victim.Model.Parent and not Doubles.isCovered(victim) then
			pop(victim.Root.Position + victim.Root.CFrame.LookVector * 0.8, #mine.Cards)
		end
	end)
end

-- In the floor or a wall: the card, and as far as it reaches.
local function lies(cue: Cue)
	local data = cue.Data
	local at: CFrame = data.At
	local params: any = if cue.Move then cue.Move.Params else nil
	local radius = if params then params.FloorRadius else 5.5
	local card = Look.put(Props.card("Crown", LYING, Look.Teal))
	local y = Paper.floor(at.Position, 6) or at.Position.Y
	local floor = Vector3.new(at.X, y, at.Z)
	local seconds = math.max(0.05, data.Due - workspace:GetServerTimeNow())
	Look.sound("CardSticks", at.Position)
	Fx.square(Fx.down(floor + Vector3.new(0, 0.1, 0)), radius * 2, seconds, Look.Teal, { Danger = true })
	Timeline.add(seconds, function(t)
		local lit = blink(seconds * (1 - t))
		card:PivotTo(
			CFrame.new(at.Position + Vector3.new(0, 0.3 + lit * 0.2, 0))
				* at.Rotation
				* CFrame.Angles(math.rad(-30), 0, math.rad(12))
		)
	end, function()
		card:Destroy()
		pop(floor + Vector3.new(0, 1, 0), 1)
		Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), radius * 2, 0.22, Look.Teal)
	end)
end

local function flightEnds(cue: Cue)
	Fx.star(cue.At.Position, 1.6, Look.Teal)
end

return { CardTrick = throws, Card = flies, CardEnd = flightEnds, CardSticks = sticks, CardLies = lies }
