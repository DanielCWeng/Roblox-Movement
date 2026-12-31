--!strict
--[[
	EmoteList: every emote there is: those of the shop, then each character's own. Which ones are yours, and what is
	still missing for the others.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientState = require("../../Modes/ClientState")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Mine = require("./Mine")
local OwnEmotes = require("@game/ReplicatedStorage/Shared/Core/OwnEmotes")

export type Emote = {
	Id: string,
	Name: string,
	Hint: string,
	Character: string?,
	Yours: boolean,
	Price: number?, -- in the shop
	Knockouts: number?, -- still needed with that character
}

local LOCKS = Config.Game.Emotes.CharacterLocks

local EmoteList = {}

function EmoteList.all(): { Emote }
	local list: { Emote } = {}
	for _, good in Config.Goods do
		if good.Kind == "Emote" then
			local owns = Mine.owns(good)
			table.insert(list, {
				Id = good.Id,
				Name = good.Name,
				Hint = good.Hint,
				Yours = owns,
				Price = if owns then nil else good.Price,
			})
		end
	end
	for _, character in Characters.all() do
		local done = Mine.with(character.Id).Knockouts
		for i, emote in character.Emotes do
			local missing = math.max(0, OwnEmotes.knockouts(i, #character.Emotes, LOCKS) - done)
			table.insert(list, {
				Id = emote.Id,
				Name = emote.Name,
				Hint = emote.Hint,
				Character = character.Id,
				Yours = missing == 0,
				Knockouts = if missing > 0 then missing else nil,
			})
		end
	end
	return list
end

function EmoteList.find(id: string?): Emote?
	for _, emote in EmoteList.all() do
		if emote.Id == id then
			return emote
		end
	end
	return nil
end

-- What lies on the eight squares: their own choice, and on the empty ones what the character they are playing does.
function EmoteList.wheel(): { string }
	local own = {}
	for _, emote in EmoteList.all() do
		if emote.Yours and emote.Character == ClientState.State.Character then
			table.insert(own, emote.Id)
		end
	end
	return OwnEmotes.fill(Mine.get("Wheel"), own, Config.Game.Emotes.WheelSlots)
end

return EmoteList
