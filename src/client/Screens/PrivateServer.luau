--!strict
-- PrivateServer: the rules its owner may change. Changed rules earn nothing, and it says so.

local Choosers = require("./Kit/Choosers")
local ClientState = require("../Modes/ClientState")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local HttpService = game:GetService("HttpService")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Pages = require("./Kit/Pages")
local Scroll = require("./Kit/Scroll")
local Words = require("./Words")
local Write = require("./Kit/Write")

local function written(id: string, value: any): string
	if type(value) == "boolean" then
		return if value then Words.On else Words.Off
	elseif id == "Bots" then
		return if value == 0 then Words.None0 else tostring(value)
	end
	return `×{value}`
end

return {
	Title = Words.Pages.PrivateServer,
	Kind = "Side",
	page = function(page: Pages.Page)
		local server = ClientState.State.PrivateServer
		local now = if server then server.Options else {}
		local list = Scroll({ Size = UDim2.fromScale(1, 1), Gap = 4, Parent = page.Body }, page.Keep)
		Write.text(list, Words.PrivateNote, { TextSize = Look.Small, TextColor3 = "Quiet" })
		local stacked = page.Shape.Compact
		for i, option in Config.Game.PrivateServer.Options do
			local names = {}
			for j, value in option.Choices do
				names[j] = written(option.Id, value)
			end
			local value = now[option.Id]
			if value == nil then
				value = option.Choices[1]
			end
			local row = Make("Frame", {
				Name = option.Id,
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, if stacked then 84 else 58),
				Parent = list,
			})
			Write.line(row, option.Name, {
				Position = if stacked then UDim2.fromOffset(4, 4) else UDim2.new(0, 4, 0.5, -12),
				Size = UDim2.new(if stacked then 1 else 0.4, 0, 0, 24),
			})
			Choosers.choice(
				{
					Name = `Pick{option.Id}`,
					AnchorPoint = Vector2.new(1, if stacked then 1 else 0.5),
					Position = if stacked then UDim2.new(1, -4, 1, -4) else UDim2.new(1, -4, 0.5, 0),
					Size = UDim2.new(if stacked then 1 else 0.6, -4, 0, Look.TileHeight),
					Parent = row,
				},
				option.Choices,
				value,
				function(new)
					ClientState.ask("PrivateOption", `{option.Id}={HttpService:JSONEncode(new)}`)
				end,
				names
			)
		end
	end,
}
