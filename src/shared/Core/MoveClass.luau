--!strict
--[[
	MoveClass: small questions about moves that the server and the predicting client must answer alike.
	Pure module.
]]

local Feel = require("../Config/Feel")
local Punches = require("./Punches")
local Types = require("../Types")

local MoveClass = {}

-- "M1" for everything the punch button and the front dash do, "Skill" for the rest. The words of Move.Chain.Into.
function MoveClass.of(moveId: string): string
	local plain = Punches.plain(moveId)
	return if string.sub(plain, 1, 3) == "M1_" or plain == "DashStrike" then "M1" else "Skill"
end

-- Does the string of punches begin again after it? After every skill that hits; a change of piece between two punches or a
-- takeback leaves it where it was.
function MoveClass.startsAfresh(moveId: string, move: Types.Move): boolean
	return MoveClass.of(moveId) == "Skill" and (move.Hit ~= nil or move.Hits ~= nil)
end

-- How many frames longer it leaves its owner open when it has got through to nobody. What flies or walks by itself may miss.
function MoveClass.missed(moveId: string, move: Types.Move): number
	local own = move.Family == nil or move.Family == "Melee" or move.Family == "Grab"
	if not own or move.Loose or not MoveClass.startsAfresh(moveId, move) then
		return 0
	end
	return math.min(Feel.Miss.MostFrames, move.Recovery * (Feel.Miss.RecoveryMultiplier - 1))
end

-- Awakening cuts into a running punch, not into a skill: whoever hammers on the punch button gets it with the first press.
function MoveClass.yieldsToAwakening(moveId: string): boolean
	return MoveClass.of(moveId) == "M1"
end

local bases: { [Types.Character]: { [string]: string } } = {}

-- Air versions share the cooldown of the skill they stand in for.
function MoveClass.cooldownKey(character: Types.Character, moveId: string): string
	if not bases[character] then
		local own: { [string]: string } = {}
		for id, move in character.Moves do
			if move.Air then
				own[move.Air] = id
			end
		end
		bases[character] = own
	end
	return bases[character][moveId] or moveId
end

-- Move.Chain: after it has hit, a move may be left for these from a certain frame on. A loose one may be left at any time.
function MoveClass.chains(move: Types.Move, frame: number, hasHit: boolean, into: string): boolean
	if move.Loose then
		return true
	end
	local chain = move.Chain
	return chain ~= nil and hasHit and frame >= chain.From and table.find(chain.Into, into) ~= nil
end

--[[
	Moves that may cut into the fighter's own running move say when in Params.CutsInto:
	"Startup" while the other one winds up, "Hit" as soon as it has hit somebody.
]]
function MoveClass.cutsIn(move: Types.Move, running: Types.Move, frame: number, hasHit: boolean): boolean
	local when = move.Params and move.Params.CutsInto
	if not when then
		return false
	end
	return (table.find(when, "Startup") ~= nil and frame <= running.Startup)
		or (table.find(when, "Hit") ~= nil and hasHit)
end

--[[
	In how many frames the running move makes room for this one: at its end, or where one of them allows it earlier.
	hits: it has hit somebody, or still may. extra: frames of recovery on top.
]]
function MoveClass.roomIn(
	move: Types.Move,
	into: string,
	running: Types.Move,
	frame: number,
	hits: boolean,
	extra: number
): number
	local rest = running.Startup + running.Active + running.Recovery + extra - frame + 1
	for wait = 0, math.max(0, rest) do
		local at = frame + wait
		if MoveClass.chains(running, at, hits, into) or MoveClass.cutsIn(move, running, at, hits) then
			return wait
		end
	end
	return math.max(0, rest)
end

-- Takeback: is there a wind-up to take back?
function MoveClass.canTakeBack(running: Types.Move?, frame: number, hasHit: boolean): boolean
	return running ~= nil
		and running.Kind ~= "Domain"
		and running.Kind ~= "Takeback"
		and not hasHit
		and frame <= running.Startup
end

return MoveClass
