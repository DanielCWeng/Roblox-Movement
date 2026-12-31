--!strict
--[[
	Flights: Take Off and The Sky Is Ours, up and down again. A second press brings it down sooner; without one it comes down by
	itself at the end of the way up, so nobody hangs in the air. The blow comes when its feet arrive, however far that is.
]]

local FightTypes = require("../../Fight/FightTypes")
local Ground = require("../../Body/Ground")

type Cast = FightTypes.Cast

local LEAST_RECOVERY = 14 -- frames, however long the way down was

local Flights = {}

function Flights.up(cast: Cast)
	local move, params = cast.Move, cast.Params
	cast:Startup()
	while cast:Frame() < move.Startup + move.Active do
		if cast:Frame() >= params.Earliest and cast:Again() then
			break
		end
		cast:Wait(1)
	end
	cast:Become(params.Into)
end

function Flights.down(cast: Cast)
	local move, fighter = cast.Move, cast.Fighter
	cast:Startup()
	local waited = 0
	while waited < move.Active and Ground.isAirborne(fighter) do
		cast:Wait(1)
		waited += 1
	end
	cast:Show(cast.MoveId .. "Lands", {})
	cast:Strike()
	cast:Wait(math.max(LEAST_RECOVERY, move.Recovery))
end

return Flights
