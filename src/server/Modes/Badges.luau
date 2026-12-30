--!strict
-- Badges: our own cards for the first time of something, and the Roblox badge where the owner has made one. Owner: MODES.

local BadgeService = game:GetService("BadgeService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Profiles = require("./Profiles")
local Publish = require("./Publish")

local LIST: { [string]: { Id: number?, Name: string, Task: string } } = Config.Game.Badges

local Badges = {}

function Badges.give(player: Player, key: string)
	local badge = LIST[key]
	Profiles.change(player, function(data)
		if table.find(data.Badges, key) then
			return
		end
		table.insert(data.Badges, key)
		Publish.toast(player, "Badge", { Id = key, Name = badge.Name })
	end)
end

-- Roblox's own, for whoever has the card already: also for those who earned it before the owner had made the badge.
local function award(player: Player, key: string)
	local id = LIST[key] and LIST[key].Id
	if id then
		local ok, problem = pcall(function()
			if not BadgeService:UserHasBadgeAsync(player.UserId, id) then
				BadgeService:AwardBadgeAsync(player.UserId, id)
			end
		end)
		if not ok then
			warn(`[Badges] {key}: {problem}`)
		end
	end
end

-- Asked when somebody arrives and when they leave the K.O. card behind; Roblox limits how often one may ask.
function Badges.settle(player: Player)
	local data = Profiles.of(player)
	if data then
		for _, key in table.clone(data.Badges) do
			award(player, key)
		end
	end
end

return Badges
