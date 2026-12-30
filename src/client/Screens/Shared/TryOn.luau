--!strict
--[[
	TryOn: shows something from the shop on the figure of the Booth, before anybody pays. Emotes for everybody and the
	bought effects belong to MODES (client/Modes); whatever isn't there is simply not shown.
]]

local Booth = require("./Booth")
local MovePlayer = require("../../Moves/MovePlayer")

local TryOn = {}

local function part(name: string): any
	local folder = script.Parent.Parent.Parent:FindFirstChild("Modes")
	local module = folder and folder:FindFirstChild(name)
	return if module then (require :: any)(module) else nil
end

-- good: of Config.Goods. character: whose figure stands in front.
function TryOn.show(booth: Booth.Booth, good: any, character: string)
	if good.Kind == "CostumeColors" then
		booth:act(nil)
		booth:dress(character, good.Id)
	elseif good.Kind == "Emote" then
		booth:act(function(body)
			local shared = part("SharedEmotes")
			return MovePlayer.emote(body, good.Id, shared and shared[good.Id])
		end)
	elseif good.Kind ~= "TitleColor" then
		booth:act(function(body)
			local cosmetics = part("Cosmetics")
			return if cosmetics and cosmetics.preview then cosmetics.preview(body, good.Kind, good.Id) else nil
		end)
	end
end

return TryOn
