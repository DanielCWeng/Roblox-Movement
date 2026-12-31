--!strict
-- Strings: "No Quiet Moves", the title: a whole string of punches after the move of that name.

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Punches = require("@game/ReplicatedStorage/Shared/Core/Punches")

local SECONDS = 3 -- from the move to the last punch
local LAST = { M1_4 = true, M1_Uppercut = true, M1_Downslam = true }

local Strings = {}

function Strings.count(fighter: FightTypes.Fighter, blow: FightTypes.Blow)
	if blow.Outcome ~= "Hit" then
		return
	end
	local memory, now = fighter.Memory, Fighters.time(fighter)
	if blow.MoveId == "NoQuietMoves" then
		memory.StringSince = now
	elseif LAST[Punches.plain(blow.MoveId)] and memory.StringSince then
		if now - memory.StringSince <= SECONDS then
			Events.Deed:Fire(fighter, "NoQuiet", 1)
		end
		memory.StringSince = nil
	end
end

return Strings
