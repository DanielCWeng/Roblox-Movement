--!strict
-- SlowMotion: slows single fighters, never the server. Owner: CORE_FEEL. Fighters.time follows it.

local FightTypes = require("../Fight/FightTypes")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter
type Slow = { Rate: number, EndsAt: number }

local HALF_STEP = 1 / 120

local SlowMotion = {}

local running: { [Fighter]: { Slow } } = setmetatable({}, { __mode = "k" }) :: any

-- Everything they do runs at this rate for that many real seconds. The world and everybody else go on as normal.
function SlowMotion.give(fighters: { Fighter }, rate: number, seconds: number)
	if #fighters == 0 or seconds <= 0 then
		return
	end
	local ids, told, players = {}, {}, {}
	for _, fighter in fighters do
		table.insert(ids, fighter.Id)
		local list = running[fighter] or {}
		running[fighter] = list
		table.insert(list, { Rate = rate, EndsAt = os.clock() + seconds })
		for _, player in Tell.audience(fighter) do
			if not told[player] then
				told[player] = true
				table.insert(players, player)
			end
		end
	end
	Net.tell("Fight", players, {
		Kind = "Time",
		Fighters = ids,
		Rate = rate,
		Seconds = seconds,
		At = Tell.now(),
	})
end

-- How fast this fighter's time runs now: 1 normally, 0 in hitstop. Fighters.step reads it.
function SlowMotion.rateOf(fighter: Fighter): number
	local list = running[fighter]
	if not list then
		return 1
	end
	local now, rate = os.clock() - HALF_STEP, 1
	for i = #list, 1, -1 do
		if list[i].EndsAt < now then
			table.remove(list, i)
		else
			rate = math.min(rate, list[i].Rate)
		end
	end
	if #list == 0 then
		running[fighter] = nil
	end
	return rate
end

-- Hitstop: a rate of zero for a few frames.
function SlowMotion.freeze(fighters: { Fighter }, frames: number)
	SlowMotion.give(fighters, 0, frames / 60)
end

return SlowMotion
