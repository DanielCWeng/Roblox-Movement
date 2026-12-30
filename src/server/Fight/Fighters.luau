--!strict
--[[
	Fighters: who is in the fight. Owner: CORE_KIT. Spawning is asked for by Modes and Sparring, never done by them.
]]

local FightTypes = require("./FightTypes")

type Fighter = FightTypes.Fighter

export type Spawn = {
	Character: string,
	At: CFrame, -- the feet
	Player: Player?,
	Name: string?, -- for dummies
	Arena: string?, -- default "Town"
	Team: string?,
	SafeSeconds: number?, -- spawn protection; ends early when the fighter attacks
}

local Fighters = {}

local byId: { [number]: Fighter } = {}

-- Builds the body, dresses it, loads the character's plug-in and puts it on the map. Replaces the player's old body.
function Fighters.spawn(_spawn: Spawn): Fighter
	error("Fighters.spawn: built by CORE_KIT")
end

function Fighters.remove(_fighter: Fighter) end

function Fighters.get(id: number): Fighter?
	return byId[id]
end

function Fighters.ofPlayer(player: Player): Fighter?
	for _, fighter in byId do
		if fighter.Player == player then
			return fighter
		end
	end
	return nil
end

-- Any part of a body, or the model itself.
function Fighters.ofInstance(instance: Instance): Fighter?
	local at: Instance? = instance
	while at do
		local id = at:GetAttribute("FighterId")
		if type(id) == "number" then
			return byId[id]
		end
		at = at.Parent
	end
	return nil
end

function Fighters.all(): { [number]: Fighter }
	return byId
end

-- Everybody standing within the radius in the same arena, nearest first.
function Fighters.near(_arena: string, _at: Vector3, _radius: number): { Fighter }
	return {}
end

-- Same arena, not the same team, neither of them safe, both alive.
function Fighters.canHurt(attacker: Fighter, victim: Fighter): boolean
	return attacker ~= victim
		and attacker.Arena == victim.Arena
		and (attacker.Team == nil or attacker.Team ~= victim.Team)
		and not attacker.Safe
		and not victim.Safe
end

-- Moves a fighter for good (duels, domains, getting up from a scene) and tells the movement check that it was us.
function Fighters.place(_fighter: Fighter, _at: CFrame) end

function Fighters.setSafe(fighter: Fighter, safe: boolean)
	fighter.Safe = safe
end

-- The fighter's own time in seconds. Runs slower for the two fighters in a perfect dodge, and not at all in hitstop.
-- Everything a fighter's body does is timed with this, never with os.clock.
function Fighters.time(_fighter: Fighter): number
	return 0
end

-- 60 per second, called by FightSystem: statuses, regeneration, the plug-ins' Step.
function Fighters.step(_dt: number) end

return Fighters
