--!strict
--[[
	Private: the options of a private server's owner. Owner: MODES. With changed options nothing is earned: no Pawns, XP,
	rating, titles or boards. Which options there are: Config.Game.PrivateServer.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Rules = require("../Fight/Rules")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

local PLAN = Config.Game.PrivateServer

local Private = {
	Changed = Signal.new() :: Signal.Signal<string, any>,
	Values = {} :: { [string]: any },
}

for _, option in PLAN.Options do
	Private.Values[option.Id] = option.Choices[1] -- the first choice is always the usual rule
end

function Private.isPrivate(): boolean
	return game.PrivateServerId ~= "" and game.PrivateServerOwnerId ~= 0
end

function Private.isOwner(player: Player): boolean
	return Private.isPrivate() and player.UserId == game.PrivateServerOwnerId
end

local function isChanged(): boolean
	for _, option in PLAN.Options do
		if Private.Values[option.Id] ~= option.Choices[1] and option.Id ~= "Bots" then
			return true -- more partners give nothing anyway
		end
	end
	return false
end

-- Does what happens here count for anything?
function Private.counts(): boolean
	return not (PLAN.NoRewards and Private.isPrivate() and isChanged())
end

-- value: as text, the way it came from the client. False if there is no such choice.
function Private.choose(id: string, value: string): boolean
	for _, option in PLAN.Options do
		if option.Id == id then
			for _, choice in option.Choices do
				if tostring(choice) == value then
					Private.Values[id] = choice
					Rules.CooldownRate = Private.Values.CooldownRate
					Rules.EvalRate = Private.Values.EvalRate
					Rules.HealthShare = Private.Values.Health
					Rules.ThingsBreak = Private.Values.Breakables
					Private.Changed:Fire(id, choice)
					return true
				end
			end
		end
	end
	return false
end

return Private
