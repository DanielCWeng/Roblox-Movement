--!strict
-- Tallies: the fifty-two of Bullet Brawl, counted while they land.

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local Tallies = {}

local counts: { [Cast]: { [Fighter]: number } } = setmetatable({}, { __mode = "k" }) :: any

function Tallies.count(fighter: Fighter, blow: FightTypes.Blow)
	local cast = blow.Cast
	if not cast or cast.MoveId ~= "BulletBrawl" or (blow.Outcome ~= "Hit" and blow.Outcome ~= "GuardBreak") then
		return
	end
	local own = counts[cast] or {}
	counts[cast] = own
	own[blow.Victim] = (own[blow.Victim] or 0) + 1
	if own[blow.Victim] == cast.Params.Hits then
		Events.Deed:Fire(fighter, "FiftyTwo", 1)
	end
end

return Tallies
