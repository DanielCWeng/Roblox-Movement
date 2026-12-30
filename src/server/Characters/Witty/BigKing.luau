--!strict
--[[
	BigKing: the giant of the awakening. A body in the world with health of its own: it follows the fight at a heavy walk, does
	what KingOrders tells it, and shrugs off whatever it has just been hit with. When it falls, the awakening is over.
]]

local Aiming = require("./Aiming")
local Awakenings = require("../../Fight/Awakenings")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local Minions = require("../../Fight/Minions")
local Punches = require("@game/ReplicatedStorage/Shared/Core/Punches")
local Scenes = require("../../Fight/Scenes")
local Tell = require("../../Fight/Tell")
local ThickHide = require("./ThickHide")

type Fighter = FightTypes.Fighter
type Minion = Minions.Minion

export type Hop = { From: Vector3, To: Vector3, Start: number, Seconds: number, Done: (() -> ())? }

local NUMBERS: any = Characters.get("Witty").Awakening.Params
local ORDERS = Characters.get("Witty").Awakening.Slots
local LIVES = 120 -- seconds at most; it leaves with the awakening
local ARRIVES = CFrame.new(9, 0, 6) -- beside him
local FOLLOW = 13 -- studs from him when there is nobody to walk to
local WALK_SHARE = 0.6 -- of a step it moves, the rest it stands
local TURN = 3.2 -- share of the turn per second

local BigKing = {}

function BigKing.of(fighter: Fighter): Minion?
	local king = fighter.Memory.King
	return if king and table.find(Minions.of(fighter), king) then king else nil
end

local function face(king: Minion, at: Vector3, look: Vector3)
	king.At = CFrame.lookAt(at, at + look)
end

local function arrive(king: Minion, owner: Fighter)
	local feet = Fighters.feet(owner)
	local at = Aiming.floor((feet * ARRIVES).Position, feet.Position.Y)
	face(king, at, feet.LookVector)
	king.Memory.Arena, king.Memory.Hop = owner.Arena, nil
	king:Say("KingArrives")
end

------------------------------------------------------------------------------------------------
-- Walking
------------------------------------------------------------------------------------------------

-- Whom it is interested in: the one he sent it after last, otherwise whoever is nearest to him.
local function prey(king: Minion, owner: Fighter): Fighter?
	local sent: Fighter? = king.Memory.Prey
	if
		sent
		and Fighters.canHurt(owner, sent)
		and (sent.Root.Position - owner.Root.Position).Magnitude < NUMBERS.SeesStuds
	then
		return sent
	end
	return Aiming.nearest(owner, owner.Root.Position, NUMBERS.SeesStuds)
end

local function goal(king: Minion, owner: Fighter): (Vector3?, Vector3)
	local at = king.At.Position
	local victim = prey(king, owner)
	local to = Fighters.feet(victim or owner).Position
	local way = Vector3.new(to.X - at.X, 0, to.Z - at.Z)
	local near = if victim then NUMBERS.StandsOffStuds else FOLLOW
	local look = Aiming.flat(way, king.At.LookVector)
	if way.Magnitude <= near + 1 then
		return nil, look
	end
	return to - look * near, look
end

local function walk(king: Minion, owner: Fighter, dt: number)
	local memory = king.Memory
	local to, look = goal(king, owner)
	local turned = king.At.LookVector:Lerp(look, math.min(1, dt * TURN))
	face(king, king.At.Position, Aiming.flat(turned, look))
	if not to and memory.Step == 0 then
		return
	end
	memory.Step += dt / NUMBERS.StepEvery
	if to and memory.Step < WALK_SHARE then
		local at = king.At.Position
		local way = Vector3.new(to.X - at.X, 0, to.Z - at.Z)
		local studs = math.min(way.Magnitude, NUMBERS.WalkSpeed / WALK_SHARE * dt)
		if studs > 0.01 then
			face(king, at + way.Unit * studs, king.At.LookVector)
		end
	elseif not memory.Landed and memory.Step >= WALK_SHARE then
		memory.Landed = true
		local at = king.At.Position
		face(king, Aiming.floor(at, at.Y), king.At.LookVector)
		king:Say("KingStep")
	end
	if memory.Step >= 1 then
		memory.Step, memory.Landed = 0, false
	end
end

-- All the way in one go, base first. done: when it comes down.
function BigKing.hop(king: Minion, to: Vector3, frames: number, height: number, done: (() -> ())?)
	local owner, from = king.Owner, king.At.Position
	king.Memory.Hop = { From = from, To = to, Start = Fighters.time(owner), Seconds = frames / 60, Done = done } :: Hop
	king.Memory.Step, king.Memory.Landed = 0, false
	face(king, from, Aiming.flat(to - from, king.At.LookVector))
	king:Say("KingHop", { To = CFrame.new(to), Frames = frames, Height = height })
end

local function fly(king: Minion, hop: Hop)
	local u = math.clamp((Fighters.time(king.Owner) - hop.Start) / hop.Seconds, 0, 1)
	-- It rocks back first and is late off the floor.
	local along = math.clamp((u - 0.35) / 0.65, 0, 1)
	face(king, hop.From:Lerp(hop.To, along), king.At.LookVector)
	if u >= 1 then
		king.Memory.Hop = nil
		if hop.Done then
			hop.Done()
		end
	end
end

local function think(king: Minion, dt: number)
	local owner = king.Owner
	local memory = king.Memory
	if owner.Arena ~= memory.Arena then
		arrive(king, owner)
	elseif memory.Hop then
		fly(king, memory.Hop)
	elseif memory.Busy and Fighters.time(owner) < memory.Busy then
		return
	elseif not Scenes.isLocked(owner) then
		walk(king, owner, dt)
	end
end

------------------------------------------------------------------------------------------------
-- Being hit
------------------------------------------------------------------------------------------------

local function hurt(king: Minion, by: Fighter, amount: number)
	if amount <= 0 then
		return
	end
	local moveId = if by.Cast then Punches.plain(by.Cast.MoveId) else "?"
	local share = ThickHide.hit(king.Memory.Known, moveId, NUMBERS)
	king.Health -= amount * share
	king:Say("KingHurt", { Share = math.max(0, king.Health / NUMBERS.Health), Dull = share < 1 })
	if king.Health <= 0 then
		local owner = king.Owner
		king:Remove("Beaten")
		Events.Deed:Fire(by, "GiantSlayer", 1)
		Tell.near(owner, { Kind = "Say", Fighter = owner.Id, Line = "KingFell" })
		Awakenings.stop(owner)
	end
end

------------------------------------------------------------------------------------------------
-- Coming and going
------------------------------------------------------------------------------------------------

function BigKing.awakened(fighter: Fighter)
	fighter.Memory.KingDue = true
	Events.Deed:Fire(fighter, "OneScream", 1)
end

-- It waits a moment for an order that is still on its way.
function BigKing.calmed(fighter: Fighter)
	fighter.Memory.KingDue = nil
	local king = BigKing.of(fighter)
	if king and fighter.State.dead then
		king:Remove("Calmed")
	elseif king then
		king.Memory.GoesAt = Fighters.time(fighter) + Config.Feel.Network.OldKitSeconds
	end
end

-- Does it still carry out one of his orders?
local function serves(king: Minion, fighter: Fighter): boolean
	local cast = fighter.Cast
	return king.Memory.Hop ~= nil or (cast ~= nil and table.find(ORDERS, cast.MoveId) ~= nil)
end

-- It steps onto the board when the scene is over, and off it after the awakening.
function BigKing.step(fighter: Fighter)
	local old = BigKing.of(fighter)
	if old and old.Memory.GoesAt and Fighters.time(fighter) >= old.Memory.GoesAt and not serves(old, fighter) then
		old:Remove("Calmed")
	end
	if not fighter.Memory.KingDue or Scenes.isLocked(fighter) then
		return
	end
	local feet = Fighters.feet(fighter)
	local king = Minions.add(fighter, {
		Look = "BigKing",
		At = CFrame.lookAlong(Aiming.floor((feet * ARRIVES).Position, feet.Position.Y), feet.LookVector),
		Health = NUMBERS.Health,
		Radius = NUMBERS.BodyRadius,
		Height = NUMBERS.Height,
		Seconds = LIVES,
		Think = think,
		Hurt = hurt,
	})
	if king then
		fighter.Memory.KingDue = nil
		fighter.Memory.King = king
		local memory = king.Memory
		memory.Arena, memory.Step, memory.Landed, memory.Known = fighter.Arena, 0, false, {}
	end
end

-- It comes down on whoever is under it, him too.
function BigKing.treadOnOwner(king: Minion)
	local owner = king.Owner
	local off = owner.Root.Position - king.At.Position
	if Vector3.new(off.X, 0, off.Z).Magnitude <= NUMBERS.HurtsSummonerWithin and off.Y < 6 then
		Hits.hurt(owner, NUMBERS.SummonerDamage, "BigStomp")
		Tell.near(owner, { Kind = "Say", Fighter = owner.Id, Line = "KingSteppedOnMe" })
	end
end

return BigKing
