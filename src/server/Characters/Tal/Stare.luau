--!strict
--[[
	Stare: his eyes light up, and whoever is looking his way at that moment is held. A block doesn't help, turning the view away does,
	and so does a wall. Players are judged by where their camera looks. A sparring partner looks where its body looks, and
	sometimes it has read about him and turns round in time.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")
local Puppets = require("../../Body/Puppets")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local TURNS_FROM = 14 -- frames after he has begun: as long as it takes to notice

local random = Random.new()

local function flat(way: Vector3): Vector3
	return Vector3.new(way.X, 0, way.Z)
end

local function angle(look: Vector3, way: Vector3): number
	local a, b = flat(look), flat(way)
	return if a.Magnitude < 0.01 or b.Magnitude < 0.01 then 0 else math.deg(a:Angle(b))
end

local function around(cast: Cast): { Fighter }
	local fighter, found = cast.Fighter, {}
	for _, other in Fighters.near(fighter.Arena, fighter.Root.Position, cast.Params.Range) do
		if Fighters.canHurt(fighter, other) then
			table.insert(found, other)
		end
	end
	return found
end

-- Partners that know what is coming. One that is in the middle of something can't turn round.
local function warned(cast: Cast): { [Fighter]: boolean }
	local found = {}
	for _, other in around(cast) do
		if not other.Player and next(other.Held) ~= nil then
			found[other] = random:NextNumber() < cast.Params.PartnerTurnsAway
		end
	end
	return found
end

local function looksAt(cast: Cast, other: Fighter): boolean
	local way = cast.Fighter.Root.Position - other.Root.Position
	local look = if other.Player then other.Aim.Look else other.Root.CFrame.LookVector
	return angle(look, way) <= cast.Params.Looks
end

return function(cast: Cast)
	local fighter, params, move = cast.Fighter, cast.Params, cast.Move
	cast:Say("Stare")
	local knows = warned(cast)
	cast:Wait(TURNS_FROM)
	while cast:Frame() <= move.Startup + move.Active do
		for other, turns in knows do
			if turns and not other.Cast and not other.State.dead then
				Puppets.face(other, other.Root.Position - fighter.Root.Position)
			end
		end
		cast:Wait(1)
	end
	local ahead, held, missed = cast:Here().LookVector, 0, 0
	for _, other in around(cast) do
		local way = other.Root.Position - fighter.Root.Position
		local isBehind = params.Front < 180 and angle(ahead, way) > params.Front
		if isBehind or not Hitbox.clear(fighter.Root.Position, other.Root.Position) then
			continue
		elseif looksAt(cast, other) then
			held += if cast:Give(other) == "Hit" then 1 else 0
		else
			missed += 1
			cast:Show("LookedAway", { Victim = other.Id })
		end
	end
	if held == 0 and missed > 0 then
		cast:Say("StareMissed")
	elseif held > 1 then
		Events.Deed:Fire(fighter, "EyeContact", 1)
	end
	cast:Recover()
end
