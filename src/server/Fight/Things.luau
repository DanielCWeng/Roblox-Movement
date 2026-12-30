--!strict
--[[
	Things: what can be struck without being a fighter: minions, the shell of a domain. Owner: CORE_KIT.
	A thing is an upright cylinder on the floor. Attacks find it with the same shapes as people.
]]

local FightTypes = require("./FightTypes")

type Fighter = FightTypes.Fighter

export type Thing = {
	Arena: string,
	At: CFrame, -- the middle of its foot
	Radius: number,
	Height: number,
	Owner: Fighter?, -- never struck by its owner
	Struck: (by: Fighter, damage: number, at: Vector3) -> (),
}

local Things = {}

local all: { [Thing]: boolean } = {}

-- Returns what takes it out again.
function Things.add(thing: Thing): () -> ()
	all[thing] = true
	return function()
		all[thing] = nil
	end
end

function Things.all(): { [Thing]: boolean }
	return all
end

function Things.mayStrike(by: Fighter, thing: Thing): boolean
	return thing.Arena == by.Arena
		and thing.Owner ~= by
		and not by.Safe
		and not (by.Team and thing.Owner and thing.Owner.Team == by.Team)
end

return Things
