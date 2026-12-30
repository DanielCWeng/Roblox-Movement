--!strict
-- Progress: levels and ranks from the numbers in the profile. Pure.

local Config = require("@game/ReplicatedStorage/Shared/Config")

local Game = Config.Game

local Progress = {}

-- Level, XP into it, XP it takes. Level n to n + 1 costs LevelBase + LevelStep * n.
function Progress.level(xp: number): (number, number, number)
	local level = 1
	local left = math.max(0, xp)
	while true do
		local cost = Game.Xp.LevelBase + Game.Xp.LevelStep * level
		if left < cost then
			return level, left, cost
		end
		left -= cost
		level += 1
	end
end

-- The rank for so many K.O.s, and the next one, if there is one.
function Progress.rank(knockouts: number): ({ Name: string, At: number }, { Name: string, At: number }?)
	local ranks = Game.Ranks
	for i = #ranks, 1, -1 do
		if knockouts >= ranks[i].At then
			return ranks[i], ranks[i + 1]
		end
	end
	return ranks[1], ranks[2]
end

-- 12 345, as on a scoreboard.
function Progress.number(value: number): string
	local digits = tostring(math.floor(value + 0.5))
	local out = string.gsub(string.reverse(digits), "(%d%d%d)", "%1 ")
	return (string.gsub(string.reverse(out), "^%s+", ""))
end

return Progress
