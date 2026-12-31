--!strict
--[[
	Ladder: how strong the partners in town are for each player. Everybody starts with one that is easy to read; a K.O.
	against a partner is one step up, a K.O. by one a step down, so that the next fight is about as good as the player is.
	The steps: Config.Practice.Sparring.Ladder. Kept for the visit, not saved.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Publish = require("./Publish")
local Sessions = require("./Sessions")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

type Fighter = FightTypes.Fighter

local STEPS = Config.Practice.Sparring.Ladder

local Ladder = {
	Beaten = Signal.new() :: Signal.Signal<Fighter, string>, -- a player, and the step they have just beaten
}

function Ladder.first(): string
	return STEPS[1]
end

function Ladder.last(): string
	return STEPS[#STEPS]
end

function Ladder.difficultyFor(opponent: Fighter): string
	local session = opponent.Player and Sessions.of(opponent.Player)
	return STEPS[if session then session.Rung else 1]
end

-- A partner was knocked out by a player, or the other way round.
function Ladder.settle(winner: Fighter, loser: Fighter)
	local player = winner.Player or loser.Player
	local session = player and Sessions.of(player)
	if not session then
		return
	end
	local rung = session.Rung
	session.Rung = math.clamp(rung + (if winner.Player then 1 else -1), 1, #STEPS)
	Publish.set(session.Player, "Rung", session.Rung)
	if winner.Player then
		Ladder.Beaten:Fire(winner, STEPS[rung])
	end
end

return Ladder
