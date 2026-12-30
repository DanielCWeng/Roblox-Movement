--!strict
--[[
	Throwables: the pawns that stand about to be thrown. Owner: MAP. docs/v3/MAP.md, section 5.
	Take one, carry it slowly, throw it with a punch or the same button again. It flies as an ordinary shot, so it can be
	blocked, dodged and sent back. Who presses what is ThrowSystem's business.
]]

local CollectionService = game:GetService("CollectionService")

local Breaks = require("./Breaks")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Projectiles = require("../Fight/Projectiles")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter

export type Throwable = {
	Id: string,
	Model: Model,
	Home: Instance,
	Foot: Vector3,
	BackAt: number?, -- os.clock(); nil while it stands there
}

local RULE = Config.Place.Throwables
local MOVE_ID = "ThrownPawn"
local HIT = {
	Damage = RULE.Damage,
	Stun = RULE.Stun,
	Guard = 12,
	Stop = 5,
	Shake = "Medium",
	Push = { Distance = 9, Frames = 16 },
}
local MOVE = { Name = "Pawn", Kind = "Shot", Family = "Projectile", Startup = 0, Active = 1, Recovery = 0, Hit = HIT }
local HAND = Vector3.new(0, 2.2, 0)
local SAME_FLOOR = 8 -- studs

local Throwables = {
	Changed = nil :: ((Fighter, Throwable?) -> ())?, -- set by ThrowSystem: somebody has picked one up, or no longer has it
}

local all: { [string]: Throwable } = {}
local carried: { [Fighter]: Throwable } = {}
local casts = 0

function Throwables.gather()
	for _, item in CollectionService:GetTagged("Throwable") do
		local model = item :: Model
		all[model.Name] = {
			Id = model.Name,
			Model = model,
			Home = model.Parent :: Instance,
			Foot = model:GetPivot().Position,
		}
	end
end

function Throwables.all(): { [string]: Throwable }
	return all
end

function Throwables.carriedBy(fighter: Fighter): Throwable?
	return carried[fighter]
end

local function mayTake(fighter: Fighter): boolean
	if carried[fighter] or fighter.Cast or fighter.Arena ~= "Town" then
		return false
	elseif not FighterState.canAct(fighter.State, Fighters.time(fighter)) then
		return false
	end
	for _, other in Fighters.near(fighter.Arena, fighter.Root.Position, RULE.NoEnemyWithin) do
		if other ~= fighter and Fighters.canHurt(other, fighter) then
			return false
		end
	end
	return true
end

-- The one this fighter could pick up now.
function Throwables.near(fighter: Fighter): Throwable?
	if not mayTake(fighter) then
		return nil
	end
	local here = fighter.Root.Position
	local best: Throwable?, distance = nil, RULE.PickUpRange
	for _, one in all do
		local way = one.Foot - here
		local away = Vector3.new(way.X, 0, way.Z).Magnitude
		if not one.BackAt and away <= distance and math.abs(way.Y) < SAME_FLOOR then
			best, distance = one, away
		end
	end
	return best
end

local function changed(fighter: Fighter, one: Throwable?)
	Tell.body(fighter, { Kind = "Slow", Reason = "Carry", Share = if one then RULE.CarrySpeed else 1 })
	if Throwables.Changed then
		Throwables.Changed(fighter, one)
	end
end

function Throwables.take(fighter: Fighter, one: Throwable): boolean
	if one.BackAt or not mayTake(fighter) then
		return false
	end
	one.BackAt = math.huge
	carried[fighter] = one
	Net.tell("World", nil, { Kind = "Throwable", Id = one.Id, Fighter = fighter.Id })
	one.Model.Parent = nil
	changed(fighter, one)
	return true
end

-- Out of the hands, for whatever reason. It stands in its old place again after a while.
function Throwables.drop(fighter: Fighter): Throwable?
	local one = carried[fighter]
	if one then
		carried[fighter] = nil
		one.BackAt = os.clock() + Config.Place.Breakables.ReturnSeconds
		Net.tell("World", nil, { Kind = "Throwable", Id = one.Id })
		changed(fighter, nil)
	end
	return one
end

local function landed(_victim: Fighter?, at: CFrame)
	local found = Breaks.near(at.Position, 2, 1)
	if #found > 0 then
		Breaks.smash(found, at.Position - at.LookVector * 3, 1)
	end
end

function Throwables.throw(fighter: Fighter): boolean
	if not Throwables.drop(fighter) then
		return false
	end
	local look = fighter.Aim.Look
	local from = fighter.Root.Position + HAND + Vector3.new(look.X, 0, look.Z) * 1.5
	-- Towards what is in the middle of the screen, unless that is so near that the pawn would fly sideways.
	local toward = fighter.Aim.Point - from
	local direction = if toward.Magnitude > 8 and toward.Unit:Dot(look) > 0.8 then toward.Unit else look
	casts += 1
	-- A shot belongs to a cast. This one is nobody's move, so it gets one that only knows what a shot asks for.
	local cast: any = {
		Id = -1e6 - casts,
		Fighter = fighter,
		MoveId = MOVE_ID,
		Move = MOVE,
		Params = {},
		Landed = {},
		Aim = fighter.Aim,
	}
	Projectiles.shoot(cast, {
		From = CFrame.lookAlong(from, direction),
		Speed = RULE.Speed,
		Range = RULE.Range,
		Radius = 1.4,
		Hit = HIT :: any,
		Gravity = 12,
		Look = MOVE_ID,
		Touched = landed,
	})
	return true
end

function Throwables.step()
	local now = os.clock()
	for fighter in carried do
		if fighter.State.dead or not fighter.Model.Parent or fighter.Arena ~= "Town" then
			Throwables.drop(fighter)
		end
	end
	for _, one in all do
		if one.BackAt and now >= one.BackAt then
			one.BackAt = nil
			one.Model.Parent = one.Home
			Net.tell("World", nil, { Kind = "Throwable", Id = one.Id, At = CFrame.new(one.Foot) })
		end
	end
end

return Throwables
