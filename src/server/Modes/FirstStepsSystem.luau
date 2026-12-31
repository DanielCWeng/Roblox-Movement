--!strict
--[[
	FirstStepsSystem: ticks off the first evening's goals (Config.Game.FirstSteps) and pays for them, each once. The client
	reads the list of those done from the profile and shows the next one: Screens/NextStep.
]]

local Bays = require("./Bays")
local Combos = require("./Combos")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Ladder = require("./Ladder")
local Private = require("./Private")
local Profiles = require("./Profiles")
local Town = require("./Town")

type Fighter = FightTypes.Fighter

local PAWNS: { [string]: number } = {}
for _, step in Config.Game.FirstSteps do
	PAWNS[step.Id] = step.Pawns
end

local ULTIMATE = "Ultimate$" -- the scene of a character who has that instead of a domain

local function done(fighter: Fighter, id: string)
	local player = fighter.Player
	if not player or next(fighter.Training) ~= nil or Town.Busy.Lesson(player) or not Private.counts() then
		return -- what one is given in the lesson or in a bay hasn't been earned yet
	end
	Profiles.change(player, function(data)
		if not table.find(data.FirstSteps, id) then
			table.insert(data.FirstSteps, id)
			Profiles.give(player, { Pawns = PAWNS[id], Reason = "FirstStep" })
		end
	end)
end

local function knockedOut(victim: Fighter, winner: Fighter?)
	local player = winner and winner.Player
	if not winner or not player or winner == victim or Bays.isPractice(victim) then
		return
	end
	done(winner, "Knockout")
	Profiles.change(player, function(data)
		if data.FirstWith == "" then
			data.FirstWith = winner.Character.Id
		elseif data.FirstWith ~= winner.Character.Id then
			done(winner, "Another")
		end
	end)
end

return {
	Needs = { "ProgressSystem" },
	init = function()
		Events.KnockedOut:Connect(knockedOut)
		Combos.Landed:Connect(function(fighter, victim)
			if not Bays.isPractice(victim) then
				done(fighter, "Combo")
			end
		end)
		Ladder.Beaten:Connect(function(winner, step)
			if step == Ladder.last() then
				done(winner, "Strongest")
			end
		end)
		Events.Awakened:Connect(function(fighter)
			done(fighter, "Awaken")
		end)
		Events.DomainOpened:Connect(function(domain)
			done(domain.Owner, "Inside")
		end)
		Events.SceneStarted:Connect(function(name, cast)
			if cast[1] and string.find(name, ULTIMATE) then
				done(cast[1], "Inside")
			end
		end)
	end,
}
