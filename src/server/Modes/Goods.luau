--!strict
--[[
	Goods: what somebody owns and wears: emotes, title colours, K.O. effects, trails, costume colours.
	docs/v3/GAME.md, section 10. All of it is for show.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local GoodsData = require("@game/ReplicatedStorage/Shared/Config/Goods")
local Look = require("./Look")
local OwnEmotes = require("@game/ReplicatedStorage/Shared/Core/OwnEmotes")
local Profiles = require("./Profiles")
local Publish = require("./Publish")
local Titles = require("./Titles")

local Game = Config.Game

local Goods = {}

local byId: { [string]: GoodsData.Good } = {}
for _, good in GoodsData do
	byId[good.Id] = good
end

local function owns(data: Profiles.Data, id: string): boolean
	local good = byId[id]
	if not good then
		return false
	elseif good.Earned then
		return Titles.isEarned(data, good.Earned)
	end
	return good.Price == 0 or table.find(data.Owned, id) ~= nil
end

-- One of a character's own, and whether it is unlocked.
local function ownEmote(data: Profiles.Data, character: string, id: string): boolean
	local emotes = Characters.get(character).Emotes
	for i, emote in emotes do
		if emote.Id == id then
			local own = data.Characters[character]
			return (if own then own.Knockouts else 0) >= OwnEmotes.knockouts(i, #emotes, Game.Emotes.CharacterLocks)
		end
	end
	return false
end

function Goods.mayEmote(player: Player, character: string, id: string): boolean
	local data = Profiles.of(player)
	if not data then
		return byId[id] ~= nil and byId[id].Kind == "Emote" and byId[id].Price == 0
	end
	return ownEmote(data, character, id) or (owns(data, id) and byId[id].Kind == "Emote")
end

function Goods.buy(player: Player, id: string)
	local good, data = byId[id], Profiles.of(player)
	if not good then
		return
	elseif not data then
		Publish.refuse(player, "Your progress is still loading. Try again in a moment.")
	elseif owns(data, id) then
		Publish.refuse(player, "You already own this.")
	elseif good.Earned then
		Publish.refuse(player, "You can't buy this. You have to earn it.")
	elseif not Profiles.pay(player, good.Price) then
		Publish.refuse(player, `{good.Price - data.Pawns} Pawns short.`)
	else
		table.insert(data.Owned, id)
		Profiles.touch(player)
	end
end

-- "KnockoutEffect:KoBox", "CostumeColors/Gotham:ColorsGotham"; with nothing after the colon it is taken off.
function Goods.wear(player: Player, text: string)
	local slot, id = string.match(text, "^([%a/]+):(%w*)$")
	local data = Profiles.of(player)
	if not slot or not id or not data then
		return
	end
	local kind, character = string.match(slot, "^(%a+)/(%a+)$")
	if id == "" then
		if not data.Worn[slot] then
			return
		end
		data.Worn[slot] = nil
	else
		local good = byId[id]
		if not good or good.Kind == "Emote" or good.Kind ~= (kind or slot) or good.Character ~= character then
			return
		elseif not owns(data, id) then
			Publish.refuse(player, "You don't own this yet.")
			return
		end
		data.Worn[slot] = id
	end
	Profiles.touch(player)
	Look.refresh(player)
end

-- "3:Think"; "3:" empties the slot.
function Goods.setWheel(player: Player, text: string)
	local slotText, id = string.match(text, "^(%d):(%w*)$")
	local slot = tonumber(slotText)
	local data = Profiles.of(player)
	if not slot or not id or not data or slot < 1 or slot > Game.Emotes.WheelSlots then
		return
	end
	local allowed = id == "" or (owns(data, id) and byId[id].Kind == "Emote")
	for _, character in Characters.all() do
		allowed = allowed or ownEmote(data, character.Id, id)
	end
	if not allowed then
		Publish.refuse(player, "You don't own this yet.")
		return
	end
	for i = 1, Game.Emotes.WheelSlots do -- no holes: a list with holes can't be saved
		data.Wheel[i] = data.Wheel[i] or ""
	end
	data.Wheel[slot] = id
	Profiles.touch(player)
end

function Goods.setTitle(player: Player, id: string)
	local data = Profiles.of(player)
	if data and (id == "" or Titles.isEarned(data, id)) then
		data.Title = id
		Profiles.touch(player)
		Look.refresh(player)
	end
end

return Goods
