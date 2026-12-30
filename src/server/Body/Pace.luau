--!strict
--[[
	Pace: what makes a body walk faster or slower than its character does, by reason: a status, a pawn on the shoulders, an
	awakening. The shares are multiplied. A player's own client walks by them (Control/Movement), dummies and partners by
	Puppets, and MoveBudget allows what they allow.
]]

local FightTypes = require("../Fight/FightTypes")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter

local Pace = {}

local shares: { [Fighter]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any

-- share: 1 = as always, 0 = not at all, 1.15 = faster.
function Pace.set(fighter: Fighter, reason: string, share: number)
	local own = shares[fighter]
	if not own then
		own = {}
		shares[fighter] = own
	end
	if (own[reason] or 1) ~= share then
		own[reason] = if share == 1 then nil :: any else share
		Tell.body(fighter, { Kind = "Pace", Reason = reason, Share = share })
	end
end

function Pace.of(fighter: Fighter): number
	local product = 1
	for _, share in shares[fighter] or {} :: { [string]: number } do
		product *= share
	end
	return product
end

return Pace
