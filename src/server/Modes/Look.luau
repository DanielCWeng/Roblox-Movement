--!strict
--[[
	Look: what a player has earned and wears, written on the body as attributes, so that everybody sees it, whenever they
	come. Owner: MODES. The attributes are listed in docs/v3/ARCHITECTURE.md, section 6.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Levels = require("@game/ReplicatedStorage/Shared/Core/Levels")
local Profiles = require("./Profiles")
local Sessions = require("./Sessions")

local Game = Config.Game

local Look = {}

local function worn(id: string?): string?
	return if id and id ~= "" then id else nil
end

function Look.put(fighter: FightTypes.Fighter)
	local player = fighter.Player
	local session = player and Sessions.of(player)
	if not player or not session then
		return
	end
	local model = fighter.Model
	model:SetAttribute("Streak", session.Streak)
	model:SetAttribute("Crown", session.Streak >= Game.Streaks.CrownAt)
	local data = Profiles.of(player)
	if data then
		local _, rank = Levels.rank(data.Knockouts, Game.Ranks)
		model:SetAttribute("Rank", rank.Name)
		model:SetAttribute("Title", worn(data.Title))
		model:SetAttribute("TitleColor", worn(data.Worn.TitleColor))
		model:SetAttribute("KnockoutEffect", worn(data.Worn.KnockoutEffect))
		model:SetAttribute("WalkTrail", worn(data.Worn.WalkTrail))
		model:SetAttribute("CostumeColors", worn(data.Worn[`CostumeColors/{fighter.Character.Id}`]))
	end
end

-- After something about it has changed.
function Look.refresh(player: Player)
	local fighter = Fighters.ofPlayer(player)
	if fighter then
		Look.put(fighter)
	end
end

Profiles.Loaded:Connect(Look.refresh)

return Look
