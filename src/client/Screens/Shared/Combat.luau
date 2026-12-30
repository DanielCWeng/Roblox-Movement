--!strict
--[[
	Combat: how long until the server counts us as out of the fight. It says so in State.FreeAt; until it has, we count
	from the last blow we saw.
]]

local Bodies = require("../../Bodies")
local ClientState = require("../../Modes/ClientState")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../../Events")

local Combat = {}

local lastBlow = -math.huge

Events.HitSeen:Connect(function(hit)
	local own = Bodies.mine()
	if own and (hit.Attacker == own.Id or hit.Victim == own.Id) then
		lastBlow = os.clock()
	end
end)

-- Seconds; 0 = free.
function Combat.left(): number
	local freeAt: number? = (ClientState.State :: any).FreeAt
	if freeAt then
		return math.max(0, freeAt - workspace:GetServerTimeNow())
	end
	return math.max(0, Config.Game.Spawn.ChangeOutOfCombatSeconds - (os.clock() - lastBlow))
end

return Combat
