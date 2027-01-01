--!strict
--[[
	Menu: a small chessboard, light and dark squares in turn, one for each place to go. On top who you are. Fight on is the
	way out.
]]

local ClientState = require("../Modes/ClientState")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Mine = require("./Shared/Mine")
local Numbers = require("./Shared/Numbers")
local Pages = require("./Kit/Pages")
local Players = game:GetService("Players")
local Ask = require("./Shared/Ask")
local Box = require("./Kit/Box")
local Now = require("./Shared/Now")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Tile = require("./Kit/Tile")
local Words = require("./Words")
local Write = require("./Kit/Write")

type Place = { Id: string, Page: string?, Sign: string }

local PLACES: { Place } = {
	{ Id = "Characters", Page = "Characters", Sign = "Characters" },
	{ Id = "Moves", Page = "Moves", Sign = "Moves" },
	{ Id = "Players", Page = "Players", Sign = "Players" },
	{ Id = "Tasks", Page = "Tasks", Sign = "Tasks" },
	{ Id = "Titles", Page = "Titles", Sign = "Titles" },
	{ Id = "Shop", Page = "Shop", Sign = "Shop" },
	{ Id = "Emotes", Page = "Emotes", Sign = "Emotes" },
	{ Id = "Boards", Page = "Boards", Sign = "Boards" },
	{ Id = "Lesson", Sign = "Lesson" },
	{ Id = "Settings", Page = "Settings", Sign = "Settings" },
}
local STRIP = 58

local function strip(page: Pages.Page)
	local own = Players.LocalPlayer
	local rank = Mine.rank()
	local level, into, cost = Mine.level()
	local frame = Make("Frame", { Name = "Who", Size = UDim2.new(1, 0, 0, STRIP), Parent = page.Body })
	local piece = Box({ Size = UDim2.fromOffset(50, 50), Parent = frame }, { Face = "Felt", Shadow = 0 })
	Sign(Signs.button(rank), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = 36,
		Parent = piece,
	}, { Paper = "Ivory", Main = "Brass" })
	Write.fit(frame, own.DisplayName, 13, {
		Font = "Display",
		TextSize = Look.Big,
		Position = UDim2.fromOffset(62, 0),
		Size = UDim2.new(1, -190, 0, 26),
	})
	Write.line(frame, `{rank}  ·  {Words.Level} {level}`, {
		TextSize = Look.Small,
		TextColor3 = "Quiet",
		Position = UDim2.fromOffset(62, 24),
		Size = UDim2.new(1, -190, 0, 18),
	})
	local bar = Box({
		Position = UDim2.fromOffset(62, 43),
		Size = UDim2.new(1, -200, 0, 9),
		Parent = frame,
	}, { Face = "Rule", Line = 2, Shadow = 0 })
	Make("Frame", { Size = UDim2.fromScale(into / cost, 1), BackgroundColor3 = "Mint", Parent = bar })
	local purse = Box({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, 4),
		Size = UDim2.fromOffset(122, 42),
		Parent = frame,
	}, { Face = "Paper", Shadow = 0, Line = 2 })
	Sign(Signs.button("Pawn"), { Position = UDim2.fromOffset(6, 7), Size = 24, Parent = purse }, { Paper = "Walnut" })
	Write.fit(purse, Numbers.spaced(Mine.get("Pawns")), 12, {
		Font = "Clock",
		TextSize = Look.Body + 1,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -42, 1, 0),
	})
end

return {
	Title = Words.Pages.Menu,
	Kind = "Side",
	Foot = true,
	page = function(page: Pages.Page)
		local shape = page.Shape
		local narrow = shape.Compact and not shape.Portrait
		local top = 0
		if not narrow then
			strip(page)
			top = STRIP + 10
		end
		local places = table.clone(PLACES)
		if Now.State.InBay then
			table.insert(places, { Id = "Training", Page = "Training", Sign = "Lesson" })
		end
		if ClientState.State.PrivateServer and ClientState.State.PrivateServer.Mine then
			table.insert(places, { Id = "PrivateServer", Page = "PrivateServer", Sign = "Private" })
		end
		local columns = if shape.Portrait then 3 else 4
		local rows = math.ceil(#places / columns)
		local gap = Look.Gap + 2
		local wide = (page.Width - 6 - (columns - 1) * gap) / columns
		local high = math.min((page.Height - top - 6 - (rows - 1) * gap) / rows, 118)
		for i, place in places do
			local column, row = (i - 1) % columns, math.floor((i - 1) / columns)
			local dark = (column + row) % 2 == 1
			local isRunning = place.Id == "Lesson" and ClientState.State.Tutorial ~= nil
			local reason = if place.Id == "Lesson" and Now.State.InDuel then "" else nil
			Tile.new({
				Parent = page.Body,
				Text = if isRunning then Words.EndLesson else Words.Menu[place.Id],
				Name = `Menu{place.Id}`,
				Sign = place.Sign,
				Stacked = high >= 76,
				SignSize = if high >= 100 then 48 elseif high >= 76 then 36 else 24,
				TextSize = if high >= 76 then nil else Look.Small,
				Color = if place.Id == "Characters" then "Brass" elseif dark then "Walnut" else "Maple",
				Inks = if dark and place.Id ~= "Characters"
					then { Paper = "Ivory", Main = "Brass" }
					else { Paper = "Ebony", Main = "Walnut" },
				Position = UDim2.fromOffset(column * (wide + gap), top + row * (high + gap)),
				Size = UDim2.fromOffset(wide, high),
				Reason = reason,
				OnPress = function()
					if place.Page then
						page:open(place.Page)
					else
						page:close()
						if isRunning then
							Ask("Lesson", "Stop", { "Tutorial" })
						else
							Ask("Learn", ClientState.State.Character, { "Tutorial" })
						end
					end
				end,
			})
		end
		page:main({
			Text = Words.Menu.Fight,
			OnPress = function()
				page:close()
			end,
		})
	end,
}
