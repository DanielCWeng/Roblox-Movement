--!strict
--[[
	Hook: a cord is thrown, and at the end of the wind-up shared Core/HookChoice says what it is: a swing, a way to somebody, a
	way to a wall, or a miss. Awakened, a tap throws one for each of up to four people and fetches them.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Grips = require("@game/ReplicatedStorage/Shared/Grips")
local Hitbox = require("../../Fight/Hitbox")
local HookChoice = require("@game/ReplicatedStorage/Shared/Core/HookChoice")
local Moves = require("../../Fight/Moves")
local Push = require("../../Body/Push")
local SoftTarget = require("@game/ReplicatedStorage/Shared/Core/SoftTarget")
local Swings = require("./Swings")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

local SLACK = Config.Feel.Cord.Slack

local Hook = {}

local function inReach(cast: Cast, victim: Fighter): boolean
	local from, to = cast.Fighter.Root.Position, victim.Root.Position
	return not victim.State.dead
		and Fighters.canHurt(cast.Fighter, victim)
		and (to - from).Magnitude <= cast.Params.Range + SLACK
		and Hitbox.clear(from, to)
end

-- Everybody a cord can be thrown at, the ones nearest to the middle of the screen first.
local function sighted(cast: Cast): { Fighter }
	local fighter, params = cast.Fighter, cast.Params
	local here, look = fighter.Root.Position, cast:Here().LookVector
	local list, found = {}, {}
	for _, other in Fighters.near(fighter.Arena, here, params.Range) do
		if other ~= fighter and inReach(cast, other) then
			local way = other.Root.Position - here
			table.insert(list, { Id = other.Id, X = way.X, Z = way.Z })
		end
	end
	while #found < params.MaxTargets do
		local next = SoftTarget.inCone(list, look.X, look.Z, params.Range, params.AimDegrees)
		local victim = next and Fighters.get(next.Id)
		if not next or not victim then
			break
		end
		table.remove(list, table.find(list, next))
		table.insert(found, victim)
	end
	return found
end

local function miss(cast: Cast)
	Moves.cooldown(cast.Fighter, cast.Began, cast.Params.MissCooldown)
	cast:Show("CordMissed", { To = cast.Aim.Point })
end

local function fetch(cast: Cast)
	local hits, params, fighter = cast.Move.Hits :: any, cast.Params, cast.Fighter
	local held = {}
	for _, victim in sighted(cast) do
		local outcome = cast:Give(victim, hits[1])
		if outcome == "Hit" or outcome == "GuardBreak" then
			table.insert(held, victim)
		end
	end
	if #held == 0 then
		if not next(cast.Landed) then
			miss(cast)
		end
		return
	end
	local ids = {}
	for i, victim in held do
		ids[i] = victim.Id
		local way = fighter.Root.Position - victim.Root.Position
		local flat = Vector3.new(way.X, 0, way.Z)
		local studs = flat.Magnitude - params.EndDistance
		if studs > 0 then
			Push.slide(victim, flat.Unit, studs, params.PullFrames)
		end
	end
	cast:Show("StreetPull", { Victims = ids })
	cast:Wait(hits[2].At)
	cast:Strike(hits[2])
end

function Hook.run(cast: Cast)
	local fighter, point = cast.Fighter, cast.Aim.Point
	local rules = cast.Params.Rope
	cast:Show("Cord", { To = point })
	cast:Startup()
	local here, target = fighter.Root.Position, cast.Target
	if target and not inReach(cast, target) then
		target, cast.Target = nil, nil
	end
	local into = HookChoice.choose(cast.Move, {
		Held = cast:Holding(),
		Swings = Swings.used(fighter),
		CanSwing = Grips.check(here, point, rules, fighter.Arena, SLACK),
		HasTarget = target ~= nil,
		HasWall = Grips.check(here, point, { Range = rules.Range, Least = rules.PullLeast }, fighter.Arena, SLACK),
	})
	if into then
		cast:Become(into)
		return
	elseif cast.Move.Hits then
		fetch(cast)
	else
		miss(cast)
	end
	cast:Recover()
end

-- Along the cord to somebody. They see her coming; the blow is at the end of the way.
function Hook.zip(cast: Cast)
	local fighter, victim = cast.Fighter, cast.Target
	cast:Startup()
	for _ = 1, cast.Move.Active do
		if not victim or victim.State.dead then
			break
		elseif (victim.Root.Position - fighter.Root.Position).Magnitude <= cast.Params.Reach then
			cast:Strike()
			break
		end
		cast:Wait(1)
	end
	cast:Wait(cast.Move.Recovery)
end

-- To a wall. Every other button leaves it (Move.Loose), so that one can jump or dash on from there.
function Hook.pull(cast: Cast)
	Moves.cooldown(cast.Fighter, cast.Began, cast.Params.Cooldown)
	cast:Startup()
	cast:Recover()
end

return Hook
