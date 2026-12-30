--!strict
--[[
	Players: everybody here: rank, name with title, character, K.O.s, streak, duel rating. Pressing a line opens what one can
	do with them: ask for a duel, watch, stop hearing from them.
]]

local Ask = require("./Shared/Ask")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientState = require("../Modes/ClientState")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Muted = require("./Shared/Muted")
local Now = require("./Shared/Now")
local Pages = require("./Kit/Pages")
local People = require("./Shared/People")
local PlayersService = game:GetService("Players")
local Row = require("./Kit/Row")
local Scroll = require("./Kit/Scroll")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Theme = require("./Kit/Theme")
local Tile = require("./Kit/Tile")
local Titles = require("./Shared/Titles")
local Words = require("./Words")
local Write = require("./Kit/Write")

type PlayerRow = ClientState.PlayerRow

local HIGH = 50
local REDRAW_SECONDS = 1

local asked: { [number]: number } = {} -- user id -> until when one shouldn't ask again

-- Without the server's list, the players Roblox knows: the page is never empty.
local function everybody(): { PlayerRow }
	local rows = table.clone(ClientState.State.Players)
	if #rows == 0 then
		for _, player in PlayersService:GetPlayers() do
			local model = player.Character
			table.insert(rows, {
				UserId = player.UserId,
				Name = player.DisplayName,
				Character = (model and model:GetAttribute("Character") :: string?) or "Gotham",
				Knockouts = 0,
				Falls = 0,
				Streak = 0,
				Rank = Config.Game.Ranks[1].Name,
				Title = "",
				Rating = Config.Game.Duel.Rating.Start,
				Place = "Town",
			})
		end
	end
	table.sort(rows, function(a, b)
		if a.Knockouts ~= b.Knockouts then
			return a.Knockouts > b.Knockouts
		end
		return a.Name < b.Name
	end)
	return rows
end

type Column = { Id: string, Width: number }

local function columns(page: Pages.Page): { Column }
	if page.Width < 420 then
		return { { Id = "Knockouts", Width = 48 }, { Id = "Rating", Width = 56 } }
	end
	return { { Id = "Knockouts", Width = 60 }, { Id = "Streak", Width = 60 }, { Id = "Rating", Width = 66 } }
end

local function header(page: Pages.Page, list: { Column })
	local x = 16
	for i = #list, 1, -1 do
		Write.line(page.Body, (Words.Columns :: any)[list[i].Id], {
			TextSize = Look.Tiny,
			TextColor3 = "Quiet",
			TextXAlignment = Enum.TextXAlignment.Right,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -x, 0, 0),
			Size = UDim2.fromOffset(list[i].Width, 18),
		})
		x += list[i].Width
	end
	Write.line(page.Body, Words.Columns.Name, {
		TextSize = Look.Tiny,
		TextColor3 = "Quiet",
		Position = UDim2.fromOffset(86, 0),
		Size = UDim2.fromOffset(120, 18),
	})
end

local function actions(page: Pages.Page, scroll: Instance, row: PlayerRow, order: number)
	local frame = Make("Frame", {
		Name = "Actions",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, Look.TileHeight + 14),
		BackgroundColor3 = "Rule",
		Parent = scroll,
	})
	local wide = (page.Width - 14 - 4 * Look.Gap) / 3
	local wait = (asked[row.UserId] or 0) - os.clock()
	local reason = if wait > 0
		then Words.DuelAsked
		elseif row.Place ~= "Town" or Now.State.InDuel then Words.NotNow
		else nil
	local muted = Muted.is(row.UserId)
	local tiles: { any } = {
		{
			Text = Words.Duel,
			Sign = "Duel",
			Reason = reason,
			Main = true,
			OnPress = function()
				asked[row.UserId] = os.clock() + Config.Game.Duel.RequestCooldownSeconds
				Ask("Duel", row.UserId, { "Duel" })
				page:redraw()
			end,
		},
		{
			Text = Words.Watch,
			Sign = "Eye",
			Reason = if row.Place == "Choosing" then "" else nil,
			OnPress = function()
				page:close()
				Ask("Watch", row.UserId, { "Watching", "Phase" })
			end,
		},
		{
			Text = if muted then Words.Unmute else Words.MuteRequests,
			Name = "Mute",
			Sign = if muted then "Bell" else "Mute",
			TextSize = Look.Tiny + 1,
			OnPress = function()
				Muted.toggle(row.UserId)
				page:redraw()
			end,
		},
	}
	for i, tile in tiles do
		tile.Parent = frame
		tile.Position = UDim2.fromOffset(Look.Gap + (i - 1) * (wide + Look.Gap), 5)
		tile.Size = UDim2.fromOffset(wide, Look.TileHeight)
		tile.Font = "Text"
		if page.Width < 420 then
			tile.Sign = nil
		end
		Tile.new(tile)
	end
end

return {
	Title = Words.Pages.Players,
	Kind = "Side",
	page = function(page: Pages.Page)
		local list = columns(page)
		local own = PlayersService.LocalPlayer
		header(page, list)
		local scroll = Scroll({
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, 0, 1, -20),
			Gap = 0,
			Parent = page.Body,
		}, page.Keep)
		local rows = everybody()
		for i, one in rows do
			local isMine = one.UserId == own.UserId
			local isOpen = page.Keep.Open == one.UserId and not isMine
			local row = Row({
				Name = `Player{one.UserId}`,
				LayoutOrder = i * 2,
				Size = UDim2.new(1, 0, 0, HIGH),
				Parent = scroll,
			}, {
				Index = i,
				Mine = isMine,
				Chosen = isOpen,
				Walkable = true,
				OnPress = if isMine
					then nil
					else function()
						page.Keep.Open = if isOpen then nil else one.UserId
						page:redraw()
					end,
			})
			Sign(Signs.button(one.Rank), {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = 24,
				Parent = row,
			}, { Paper = "Walnut", Main = "Brass" })
			if Characters.has(one.Character) then
				local colors = Theme.character(Characters.get(one.Character))
				local inlay = Make("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 42, 0.5, 0),
					Size = UDim2.fromOffset(32, 32),
					BackgroundColor3 = colors.Ink,
					Parent = row,
				})
				Sign(Signs.emblem(one.Character), {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = 24,
					Parent = inlay,
				}, { Paper = colors.Main, Main = "Ivory" })
			end
			local taken = 16
			for _, column in list do
				taken += column.Width
			end
			local title = Titles.name(one.Title)
			Write.fit(row, if isMine then one.Name else People.called(one.UserId, one.Name), 11, {
				Position = UDim2.new(0, 84, 0.5, if title then -20 else -12),
				Size = UDim2.new(1, -84 - taken, 0, 24),
			})
			if title then
				Write.line(row, title, {
					TextSize = Look.Tiny,
					TextColor3 = "Quiet",
					Position = UDim2.new(0, 84, 0.5, 3),
					Size = UDim2.new(1, -84 - taken, 0, 16),
				})
			end
			local x = 8
			for j = #list, 1, -1 do
				local value = (one :: any)[list[j].Id]
				Write.line(row, if list[j].Id == "Streak" and value == 0 then "" else tostring(value), {
					Font = "Clock",
					TextSize = Look.Body,
					TextXAlignment = Enum.TextXAlignment.Right,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -x, 0.5, 0),
					Size = UDim2.fromOffset(list[j].Width, 24),
				})
				x += list[j].Width
			end
			if isOpen then
				actions(page, scroll, one, i * 2 + 1)
			end
		end
		if #rows == 1 then
			Write.text(scroll, Words.OnlyYou, { TextColor3 = "Quiet", TextSize = Look.Small, LayoutOrder = 999 })
		end
		local waits = false
		page.Maid:Connect(ClientState.Changed, function(field: string)
			if field == "Players" and not waits then
				waits = true
				task.delay(REDRAW_SECONDS, function()
					page:redraw() -- does nothing if the page is gone by then
				end)
			end
		end)
	end,
}
