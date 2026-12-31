--!strict
--[[
	Entrances: Grand Entrance, Mic Drop and the Rollercoaster: he comes in, one way or another.
	The kick through his own standing boards is the good one: it bursts them, breaks a block and throws further.
]]

local Boards = require("./Boards")
local FightTypes = require("../../Fight/FightTypes")
local Ground = require("../../Body/Ground")

type Cast = FightTypes.Cast

local LONGEST_FALL = 40 -- frames he may still be in the air when the active ones begin

local Entrances = {}

function Entrances.kick(cast: Cast)
	local move, params = cast.Move, cast.Params
	Boards.open(cast)
	cast:Say("GrandEntrance")
	local from = cast:Here().Position -- he is through somebody close by before the first active frame
	cast:Startup()
	local rush = (move.Motion :: any)[1]
	local ahead = Boards.ahead(cast.Fighter, cast:Here(), rush.Distance)
	if not ahead then
		cast:Sweep(move.Active, nil, from)
		cast:Recover()
		return
	end
	-- They burst when his foot gets there, not his belt: whoever stands right behind them has to get the better kick.
	local foot = ahead - (move.Hit :: any).Shape.Size[3]
	local before = math.clamp(math.floor(foot / rush.Distance * rush.Frames), 0, move.Active - 4)
	cast:Sweep(before, nil, from)
	Boards.burst(cast.Fighter)
	cast:Show("ThroughBoards")
	local better: any = table.clone(move.Hit :: any)
	for name, value in params.ThroughBoards do
		better[name] = value
	end
	cast:Sweep(move.Active - before, better)
	cast:Recover()
end

-- Hits when his feet arrive, however long that takes. What the fall costs in time comes off the recovery.
function Entrances.drop(cast: Cast)
	local move, params, fighter = cast.Move, cast.Params, cast.Fighter
	local fall = Ground.height(fighter)
	cast:Startup()
	local waited = 0
	while waited < LONGEST_FALL and Ground.isAirborne(fighter) do
		cast:Wait(1)
		waited += 1
	end
	local hit: any = move.Hit
	if fall >= params.HighFallStuds and fall < math.huge then
		hit = table.clone(hit)
		hit.Damage, hit.Shake = params.HighFallDamage, "Heavy"
	end
	cast:Show("MicDropLands", { High = hit ~= move.Hit })
	cast:Strike(hit)
	cast:Wait(math.max(params.LeastRecovery, move.Active + move.Recovery - waited))
end

-- Up, a moment of nothing, and down through everybody. The way itself is in the data (Motion).
function Entrances.ride(cast: Cast)
	cast:Startup()
	cast:Sweep(cast.Move.Active)
	cast:Recover()
end

return Entrances
