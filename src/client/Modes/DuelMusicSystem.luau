--!strict
-- DuelMusicSystem: a duel has its own music, the last seconds of a round another, and a won duel a fanfare. Owner: MODES.

local RunService = game:GetService("RunService")

local ClientState = require("./ClientState")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Sounds = require("../Sound/Sounds")

local WARN_SECONDS = Config.Game.Duel.WarnSeconds
local PRIORITY = 5
local FANFARE_SECONDS = 8
local WITH_MUSIC = { Countdown = true, Fighting = true, BetweenRounds = true }

local playing: string? = nil
local resultAt: number? = nil

local function wanted(): string?
	local duel = ClientState.State.Duel
	if not duel then
		return nil
	elseif duel.Stage == "Fighting" then
		local isLate = duel.SuddenDeath or duel.EndsAt - workspace:GetServerTimeNow() <= WARN_SECONDS
		return if isLate then "DuelEnd" else "Duel"
	elseif duel.Stage == "Result" and duel.Result == "Won" then
		resultAt = resultAt or os.clock()
		return if os.clock() - (resultAt :: number) < FANFARE_SECONDS then "Fanfare" else nil
	end
	return if WITH_MUSIC[duel.Stage] then "Duel" else nil
end

return {
	Needs = { "ModesSystem" },
	start = function()
		RunService.Heartbeat:Connect(function()
			local duel = ClientState.State.Duel
			if not duel or duel.Stage ~= "Result" then
				resultAt = nil
			end
			local name = wanted()
			if name ~= playing then
				playing = name
				Sounds.music("Duel", name, PRIORITY)
			end
		end)
	end,
}
