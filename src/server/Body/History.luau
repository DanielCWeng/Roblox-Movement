--!strict
--[[
	History: where everybody was a moment ago. Owner: CORE_FEEL.
	An attack is judged at the time its owner saw: now, minus their ping, minus the smoothing, at most
	Config.Feel.Network.MaxRewindSeconds. Dummies see the present.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local LagComp = require("@game/ReplicatedStorage/Shared/Core/LagComp")

type Fighter = FightTypes.Fighter

local Network = Config.Feel.Network

local History = {}

local histories: { [Fighter]: LagComp.History } = setmetatable({}, { __mode = "k" }) :: any

local function lerp(a: CFrame, b: CFrame, alpha: number): CFrame
	return a:Lerp(b, alpha)
end

function History.record()
	local now = os.clock()
	for _, fighter in Fighters.all() do
		local history = histories[fighter]
		if not history then
			history = LagComp.newHistory(Network.HistorySeconds)
			histories[fighter] = history
		end
		LagComp.push(history, now, fighter.Root.CFrame)
	end
end

-- GetNetworkPing is the way there and back, which is exactly how old the picture is that a player answers: half of it
-- on the way to them, half on the way of their button to us.
function History.rewindFor(attacker: Fighter): number
	local player = attacker.Player
	if not player then
		return 0
	end
	return LagComp.rewindFor(player:GetNetworkPing() + Network.SmoothingSeconds, Network.MaxRewindSeconds)
end

-- The victim's root as the attacker saw it.
function History.seenBy(attacker: Fighter, victim: Fighter): CFrame
	local rewind = History.rewindFor(attacker)
	local history = histories[victim]
	if rewind == 0 or not history then
		return victim.Root.CFrame
	end
	return LagComp.sample(history, os.clock() - rewind, lerp) or victim.Root.CFrame
end

-- We moved this body somewhere else: what was before must not be hit any more.
function History.forget(fighter: Fighter)
	histories[fighter] = nil
end

return History
