--!strict
-- ProgressSystem: listens to the fight for everything that is counted: tasks, deeds, secrets, the walk of the two kings.

local Bays = require("./Bays")
local Blows = require("./Blows")
local Combos = require("./Combos")
local Daily = require("./Daily")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Progress = require("./Progress")
local Sessions = require("./Sessions")
local Tasks = require("@game/ReplicatedStorage/Shared/Core/Tasks")
local Titles = require("./Titles")

type Fighter = FightTypes.Fighter

local SENT_SECONDS = 3 -- a push onto the rails counts this long
local FIRST_PUNCHES = "^M1_[123]" -- whatever else begins with M1_ ends a string

-- Dummies teach; they are no opponents.
local function counts(fighter: Fighter, other: Fighter): Player?
	return if Bays.isPractice(other) then nil else fighter.Player
end

local function landed(blow: FightTypes.Blow)
	if blow.Outcome == "Parried" then
		local player = counts(blow.Victim, blow.Attacker)
		if player then
			Daily.count(player, "Parries", 1)
		end
	elseif blow.Outcome == "Dodged" and blow.Perfect then
		local player = counts(blow.Victim, blow.Attacker)
		if player then
			Daily.count(player, "Dodges", 1)
		end
	elseif
		blow.Outcome == "Hit"
		and string.find(blow.MoveId, "^M1_")
		and not string.find(blow.MoveId, FIRST_PUNCHES)
	then
		local player = counts(blow.Attacker, blow.Victim)
		if player then
			Daily.count(player, "Strings", 1)
		end
	end
end

-- Whoever had just pushed them onto the rails has sent them there.
local function hurt(victim: Fighter, _: number, source: string)
	if source == "RookExpress" then
		local by = Blows.lastBy(victim, SENT_SECONDS)
		if by and by.Player then
			Daily.count(by.Player, "Express", 1)
		end
	end
end

return {
	Needs = { "KnockoutSystem" },
	start = function()
		Titles.watch()
		Progress.watch()
		Events.HitLanded:Connect(landed)
		Events.HitLanded:Connect(Combos.blow)
		Events.Hurt:Connect(hurt)
		Events.Awakened:Connect(function(fighter)
			if fighter.Player and next(fighter.Training) == nil then
				Daily.count(fighter.Player, "Awakenings", 1)
			end
		end)
		while true do -- midnight
			local day = Tasks.day(DateTime.now().UnixTimestamp)
			task.wait(20)
			if Tasks.day(DateTime.now().UnixTimestamp) ~= day then
				for player in Sessions.all() do
					Daily.turn(player)
				end
			end
		end
	end,
}
