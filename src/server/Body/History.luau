--!strict
--[[
	History: where everybody was a moment ago.
	An attack is judged at the time its owner saw: now, minus their ping, minus the smoothing, at most
	Config.Feel.Network.MaxRewindSeconds. Dummies see the present.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local LagComp = require("@game/ReplicatedStorage/Shared/Core/LagComp")

type Fighter = FightTypes.Fighter

local Network = Config.Feel.Network
local FAR = 12 -- studs in one step: nobody runs that fast, so something else has put the body there

local History = {}

local histories: { [Fighter]: LagComp.History } = setmetatable({}, { __mode = "k" }) :: any

local function lerp(a: CFrame, b: CFrame, alpha: number): CFrame
	return a:Lerp(b, alpha)
end

function History.record()
	local now = os.clock()
	for _, fighter in Fighters.all() do
		local history, at = histories[fighter], Fighters.stand(fighter)
		local last = history and history.samples[#history.samples]
		local wasPlaced = last and Fighters.placedAt(fighter) >= last.t
		if not last or wasPlaced or (at.Position - last.v.Position).Magnitude > FAR then
			-- What was before a teleport must not be hit any more, nor the way in between.
			history = LagComp.newHistory(Network.HistorySeconds)
			histories[fighter] = history
		end
		LagComp.push(history, now, at)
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
		return Fighters.stand(victim)
	end
	return LagComp.sample(history, os.clock() - rewind, lerp) or Fighters.stand(victim)
end

return History
