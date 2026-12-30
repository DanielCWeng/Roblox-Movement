--!strict
-- ProgressSystem: listens to the fight for everything that is counted: tasks, deeds, secrets, the walk of the two kings.
-- Owner: MODES.

local Bays = require("./Bays")
local Blows = require("./Blows")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Daily = require("./Daily")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Progress = require("./Progress")
local Sessions = require("./Sessions")
local Tasks = require("@game/ReplicatedStorage/Shared/Core/Tasks")
local Titles = require("./Titles")

type Fighter = FightTypes.Fighter

local EXPRESS = Config.Place.Express.Damage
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

-- The tram takes exactly so much, on its rails, and nobody's blow did it: then it was the tram.
local function watchTracks(fighter: Fighter)
	local before = fighter.State.hp
	fighter.Maid:Connect(fighter.Model:GetAttributeChangedSignal("Health"), function()
		local lost = before - fighter.State.hp
		before = fighter.State.hp
		if (lost == EXPRESS or (lost > 0 and before <= 0)) and Blows.onTracks(fighter) then
			local by = Blows.lastBy(fighter, SENT_SECONDS)
			if by and by.Player and not Blows.isFresh(fighter) then
				Daily.count(by.Player, "Express", 1)
			end
		end
	end)
end

return {
	Needs = { "KnockoutSystem" },
	start = function()
		Titles.watch()
		Progress.watch()
		Events.HitLanded:Connect(landed)
		Events.FighterSpawned:Connect(watchTracks)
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
