--!strict
-- Tallies: what his moves count while they land: the second kick of Increment, the fifty-two of Bullet Brawl.

local ChessClock = require("@game/ReplicatedStorage/Shared/Core/ChessClock")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local Tallies = {}

local counts: { [Cast]: { [Fighter]: number } } = setmetatable({}, { __mode = "k" }) :: any

local function gainTime(fighter: Fighter, cast: Cast)
	local clock, rule = fighter.Clock, Config.Feel.Clock
	ChessClock.settle(clock, rule, Fighters.time(fighter))
	clock.time = math.min(rule.MaxSeconds, clock.time + cast.Params.ClockGain)
	Tell.vitals(fighter, { Kind = "Clock", Seconds = clock.time, At = Tell.now(), PerSecond = rule.RefillPerSecond })
	cast:Show("IncrementGain", { Seconds = cast.Params.ClockGain })
end

function Tallies.count(fighter: Fighter, blow: FightTypes.Blow)
	local cast = blow.Cast
	if not cast or (blow.Outcome ~= "Hit" and blow.Outcome ~= "GuardBreak") then
		return
	elseif cast.MoveId ~= "Increment" and cast.MoveId ~= "BulletBrawl" then
		return
	end
	local own = counts[cast] or {}
	counts[cast] = own
	own[blow.Victim] = (own[blow.Victim] or 0) + 1
	local count = own[blow.Victim]
	if cast.MoveId == "Increment" and count == 2 and not cast.Params.Gained then
		cast.Params = table.clone(cast.Params) -- once per use, however many he kicked
		cast.Params.Gained = true
		gainTime(fighter, cast)
	elseif cast.MoveId == "BulletBrawl" and count == cast.Params.Hits then
		Events.Deed:Fire(fighter, "FiftyTwo", 1)
	end
end

return Tallies
