--!strict
-- Boards: the best fifty of the whole game, in three lists. The big boards on the map show the same.

local Choosers = require("./Kit/Choosers")
local ClientState = require("../Modes/ClientState")
local Look = require("./Kit/Look")
local Pages = require("./Kit/Pages")
local People = require("./Shared/People")
local Players = game:GetService("Players")
local Progress = require("./Shared/Progress")
local Row = require("./Kit/Row")
local Scroll = require("./Kit/Scroll")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Words = require("./Words")
local Write = require("./Kit/Write")

local PODIUM = { "King", "Queen", "Rook" }

return {
	Title = Words.Pages.Boards,
	Kind = "Side",
	page = function(page: Pages.Page)
		page.Maid:Connect(ClientState.Changed, function(field: string)
			if field == "Boards" then
				page:redraw()
			end
		end)
		local tab = page.Keep.Tab or Words.BoardOrder[1]
		local names = {}
		for i, id in Words.BoardOrder do
			names[i] = (Words.BoardTabs :: any)[id]
		end
		Choosers.choice({ Name = "Tab", Parent = page.Body }, Words.BoardOrder, tab, function(new)
			page.Keep.Tab = new
			page.Keep.Scroll = Vector2.zero
			page:redraw()
		end, names)
		local top = Look.TileHeight + 12
		local lines: { { Name: string, Value: number } } = ClientState.State.Boards[tab] or {} :: any
		if #lines == 0 then
			Write.text(page.Body, Words.BoardEmpty, { Position = UDim2.fromOffset(4, top + 8) })
			return
		end
		local list = Scroll({
			Position = UDim2.fromOffset(0, top),
			Size = UDim2.new(1, 0, 1, -top),
			Gap = 0,
			Parent = page.Body,
		}, page.Keep)
		local own = Players.LocalPlayer
		for i, line in lines do
			local isMine = line.Name == own.Name or line.Name == own.DisplayName
			local row = Row({ Size = UDim2.new(1, 0, 0, if i <= 3 then 44 else 34), Parent = list }, {
				Index = i,
				Mine = isMine,
				Walkable = true,
			})
			if PODIUM[i] then
				Sign(Signs.button(PODIUM[i]), {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 12, 0.5, 0),
					Size = 36,
					Parent = row,
				}, { Paper = if i == 1 then "BrassDark" else "Walnut" })
			else
				Write.line(row, tostring(i), {
					Font = "Clock",
					TextSize = Look.Small,
					TextColor3 = "Quiet",
					TextXAlignment = Enum.TextXAlignment.Right,
					Position = UDim2.new(0, 8, 0.5, -10),
					Size = UDim2.fromOffset(34, 20),
				})
			end
			Write.line(row, if isMine then line.Name else People.called(line.Name, line.Name), {
				Font = if i <= 3 then "Display" else nil,
				TextSize = if i <= 3 then Look.Big - 2 else Look.Body,
				Position = UDim2.new(0, 60, 0.5, -13),
				Size = UDim2.new(1, -180, 0, 26),
			})
			Write.line(row, Progress.number(line.Value), {
				Font = "Clock",
				TextSize = if i <= 3 then Look.Big - 2 else Look.Body,
				TextXAlignment = Enum.TextXAlignment.Right,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(110, 24),
			})
		end
	end,
}
