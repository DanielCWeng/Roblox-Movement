--!strict
--[[
	Outfits: costumes that are more than other colours. Which one somebody wears stands on the body, and with it go other
	words for what the character says otherwise (Outfits in the character's data).
]]

local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Types = require("@game/ReplicatedStorage/Shared/Types")

local Outfits = {}

local byGood: { [string]: string } = {}
for _, good in Config.Goods do
	if good.Outfit then
		byGood[good.Id] = good.Outfit
	end
end

function Outfits.of(model: Model): string?
	local good = model:GetAttribute("CostumeColors")
	return if type(good) == "string" then byGood[good] else nil
end

-- What this body says where its character has `text`.
function Outfits.words(body: ClientTypes.Body, text: Types.Text): string
	local outfit = Outfits.of(body.Model)
	local own = outfit and body.Character.Outfits and body.Character.Outfits[outfit]
	local usual = if type(text) == "string" then text else text.Parody
	return (own and own[usual]) or Names.text(text)
end

return Outfits
