--!strict
--[[
	LoyalKnight: a waist-high ghost that trots beside him for a while. Every further press sends it: a kick with the hooves, a
	butt with the head, and the third time it looks back at him, bows, jumps and doesn't return. It can be beaten before that.
	The long cooldown starts when it is gone.
]]

local Aiming = require("./Aiming")
local Blasts = require("./Blasts")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Minions = require("../../Fight/Minions")
local Moves = require("../../Fight/Moves")
local Summons = require("./Summons")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast
type Minion = Minions.Minion

local ID = "LoyalKnight"
local BESIDE = CFrame.new(3.4, 0, 1.2)
local ORDERS = 3

local LoyalKnight = {}

-- The one that is out there now.
function LoyalKnight.of(fighter: Fighter): Minion?
	local minion = fighter.Memory.Knight
	return if minion and table.find(Minions.of(fighter), minion) then minion else nil
end

-- Before the first frame: an order is quicker than the first whistle, and neither starts the long cooldown.
function LoyalKnight.starting(fighter: Fighter, cast: Cast)
	if cast.MoveId ~= ID then
		return
	end
	cast.Move.Cooldown = cast.Params.OrderGapFrames / 60
	if LoyalKnight.of(fighter) then
		cast.Move.Startup = cast.Params.OrderStartup
	end
end

-- Every tick: has it gone?
function LoyalKnight.step(fighter: Fighter)
	local memory = fighter.Memory
	if memory.Knight and not LoyalKnight.of(fighter) then
		memory.Knight = nil
		local move = fighter.Character.Moves[ID]
		local passed = Fighters.time(fighter) - memory.KnightSince
		Moves.cooldown(fighter, ID, math.max((move.Params :: any).LeastCooldown, move.Cooldown :: number - passed))
	end
end

------------------------------------------------------------------------------------------------
-- What it does
------------------------------------------------------------------------------------------------

local function step(minion: Minion, goal: Vector3, speed: number, dt: number): number
	local at, memory = minion.At.Position, minion.Memory
	local way = Vector3.new(goal.X - at.X, 0, goal.Z - at.Z)
	local studs = math.min(way.Magnitude, speed * dt)
	local look = if way.Magnitude > 0.3 then way.Unit else minion.At.LookVector
	local to = if studs > 0.001 then at + way.Unit * studs else at
	memory.LookIn = (memory.LookIn or 0) - dt
	if memory.LookIn <= 0 then
		memory.LookIn = 0.1
		memory.Floor = Aiming.floor(at, at.Y).Y
	end
	local y = at.Y + ((memory.Floor or at.Y) - at.Y) * math.min(1, dt * 12)
	to = Vector3.new(to.X, y, to.Z)
	minion.At = CFrame.lookAt(to, to + look)
	return way.Magnitude - studs
end

local function trot(minion: Minion, params: any, dt: number)
	local feet = Fighters.feet(minion.Owner)
	local goal = (feet * BESIDE).Position
	local away = (goal - minion.At.Position).Magnitude
	-- Unhurried when it is there, as fast as an order when it has been left behind.
	local speed = if away < 1 then 0 else math.clamp(away * 5, 6, params.Speed)
	if step(minion, goal, speed, dt) < 0.5 then
		local at = minion.At.Position
		minion.At = minion.At:Lerp(CFrame.lookAt(at, at + feet.LookVector), math.min(1, dt * 6))
	end
end

local function meets(minion: Minion, order: any): Fighter?
	return Aiming.nearest(minion.Owner, minion.At.Position + Vector3.new(0, 2.5, 0), order.Cast.Params.StrikeWithin)
end

local function strike(minion: Minion, order: any, victim: Fighter)
	local cast: Cast = order.Cast
	local hit = (cast.Move.Hits :: any)[order.Number]
	minion:Say(if order.Number == 1 then "KnightKick" else "KnightButt", { Victim = victim.Id })
	local outcome = Summons.deal(cast, victim, hit, minion.At.Position)
	if outcome == "Parried" then
		minion:Remove("Parried")
	end
	minion.Memory.Order = nil
end

local function goOff(minion: Minion, order: any)
	local owner, at = minion.Owner, minion.At.Position
	local cast: Cast = order.Cast
	Tell.near(owner, { Kind = "Say", Fighter = owner.Id, Line = "KnightGiven" })
	Blasts.now(cast, at, (cast.Move.Hits :: any)[ORDERS])
	Summons.sacrifice(owner)
	minion:Remove("Given")
end

local function charge(minion: Minion, order: any, params: any, dt: number)
	local target: Fighter? = order.Target
	if target and not Fighters.canHurt(minion.Owner, target) then
		target, order.Target = nil, nil
	end
	local goal = if target then Fighters.feet(target).Position else order.Goal
	order.Left -= dt
	if order.Bow then
		order.Bow -= dt
		if order.Bow <= 0 then
			-- The jump itself follows them: it is the last thing it does.
			order.Jump = (order.Jump or params.JumpFrames / 60) - dt
			if (goal - minion.At.Position).Magnitude < params.JumpStuds + 6 then
				step(minion, goal, params.JumpStuds / (params.JumpFrames / 60), dt)
			end
			if order.Jump <= 0 then
				goOff(minion, order)
			end
		end
		return
	end
	local left = step(minion, goal, params.Speed, dt)
	local victim = meets(minion, order)
	if order.Number < ORDERS then
		if victim then
			strike(minion, order, victim)
		elseif left < 0.5 or order.Left <= 0 then
			minion.Memory.Order = nil
		end
	elseif victim or left < params.StrikeWithin or order.Left <= 0 then
		order.Bow = params.BowFrames / 60
		minion:Say("KnightBow", { Owner = minion.Owner.Id, Frames = params.BowFrames, Jump = params.JumpFrames })
	end
end

local function summon(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	local minion = Minions.add(fighter, {
		Look = "LoyalKnight",
		At = Fighters.feet(fighter) * BESIDE,
		Health = params.Health,
		Radius = 1.6,
		Height = 4,
		Seconds = params.LiveSeconds,
		Think = function(self, dt)
			local memory = self.Memory
			if memory.Arena ~= fighter.Arena then
				memory.Arena = fighter.Arena
				self.At = Fighters.feet(fighter) * BESIDE
			elseif memory.Order then
				charge(self, memory.Order, params, dt)
			else
				trot(self, params, dt)
			end
		end,
	})
	if minion then
		minion.Memory.Arena, minion.Memory.Orders = fighter.Arena, 0
		fighter.Memory.Knight, fighter.Memory.KnightSince = minion, Fighters.time(fighter)
	end
end

function LoyalKnight.run(cast: Cast)
	local fighter = cast.Fighter
	local knight = LoyalKnight.of(fighter)
	cast:Show(if knight then "LoyalKnightOrder" else "LoyalKnightWhistle", {
		Number = if knight then knight.Memory.Orders + 1 else 0,
	})
	cast:Startup()
	knight = LoyalKnight.of(fighter)
	if not knight then
		summon(cast)
	elseif knight.Memory.Orders < ORDERS then
		local memory, params = knight.Memory, cast.Params
		memory.Orders += 1
		memory.Order = {
			Cast = cast,
			Number = memory.Orders,
			Target = cast.Target,
			Goal = Aiming.spot(cast, params.Range),
			Left = params.Range / params.Speed + 0.4,
		}
	end
	cast:Recover()
end

return LoyalKnight
