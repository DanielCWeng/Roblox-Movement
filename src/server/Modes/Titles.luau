--!strict
--[[
	Titles: who has earned which, and the deeds that lead there. Owner: MODES. Characters report through Events.Deed; what
	happens in duels is reported by Duels. Ranks are titles too: their id is their name, and the K.O.s decide.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local Private = require("./Private")
local Profiles = require("./Profiles")
local Publish = require("./Publish")

type Deed = { Id: string, Name: string, Goal: number, Character: string? }

local Game = Config.Game

local Titles = {}

local byId: { [string]: Deed } = {}
for _, title in Game.Titles do
	byId[title.Id] = { Id = title.Id, Name = title.Name, Goal = 1 }
end
for _, character in Characters.all() do
	for _, title in character.Titles do
		byId[title.Id] = { Id = title.Id, Name = title.Name, Goal = title.Goal, Character = character.Id }
	end
end

function Titles.isEarned(data: Profiles.Data, id: string): boolean
	for _, rank in Game.Ranks do
		if rank.Name == id then
			return data.Knockouts >= rank.At
		end
	end
	return table.find(data.Titles, id) ~= nil
end

function Titles.earn(player: Player, id: string)
	local title = byId[id]
	Profiles.change(player, function(data)
		if not table.find(data.Titles, id) then
			table.insert(data.Titles, id)
			Publish.toast(player, "Title", { Character = title.Character, Id = id, Name = title.Name })
		end
	end)
end

-- key: counts once per key, e.g. one per card. What is counted is saved with the character it belongs to.
function Titles.deed(player: Player, id: string, amount: number, key: string?)
	local title = byId[id]
	if not title or not title.Character or not Private.counts() then
		return
	end
	Profiles.change(player, function(data)
		if table.find(data.Titles, id) then
			return
		end
		local deeds = Profiles.character(data, title.Character :: string).Deeds
		local count = 0
		if key then
			local done: { [string]: boolean } = deeds[id] or {}
			done[key] = true
			deeds[id] = done
			for _ in done do
				count += 1
			end
		else
			count = (deeds[id] or 0) + amount
			deeds[id] = count
		end
		if count >= title.Goal then
			deeds[id] = nil
			Titles.earn(player, id)
		end
	end)
end

-- Called once, by ProgressSystem.
function Titles.watch()
	Events.Deed:Connect(function(fighter, id, amount, key)
		if fighter.Player and next(fighter.Training) == nil then
			Titles.deed(fighter.Player, id, amount, key)
		end
	end)
end

return Titles
