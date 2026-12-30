--!strict
--[[
	Emotes: what is on the wheel. Pick a square, then what goes on it. Emotes that aren't yours yet say what it takes.
]]

local Ask = require("./Shared/Ask")
local ClientState = require("../Modes/ClientState")
local Emblem = require("./Shared/Emblem")
local EmoteList = require("./Shared/EmoteList")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Mine = require("./Shared/Mine")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Notice = require("./Shared/Notice")
local Pages = require("./Kit/Pages")
local Progress = require("./Shared/Progress")
local Row = require("./Kit/Row")
local Scroll = require("./Kit/Scroll")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local WheelBoard = require("./Shared/WheelBoard")
local Words = require("./Words")
local Write = require("./Kit/Write")

local HIGH = 52

local function needs(emote: EmoteList.Emote): string
	if emote.Knockouts then
		return Words.emoteNeeds(emote.Knockouts, Names.text(Characters.get(emote.Character :: string).Name))
	end
	return `{Progress.number(emote.Price or 0)} {Words.Pawns}`
end

return {
	Title = Words.Pages.Emotes,
	Kind = "Side",
	Opened = function(page: Pages.Page)
		page.Keep.InHand = page.Args
	end,
	page = function(page: Pages.Page)
		page.Maid:Connect(ClientState.Changed, function(field: string)
			if field == "Profile" then
				page:redraw()
			end
		end)
		local field = page.Keep.Field or 1
		local inHand = EmoteList.find(page.Keep.InHand) -- from the shop: waits for a square
		local wheel: { string } = Mine.get("Wheel")
		-- The board beside the list where there is room, above it on a phone held upright.
		local beside = page.Width > 460
		local square = if beside then math.min(80, (page.Height - 60) / 3) else 74
		square = math.floor(math.max(square, Look.TileHeight + 8))
		local whole = 3 * square + 12
		WheelBoard.new({
			Position = if beside then UDim2.fromOffset(2, 4) else UDim2.new(0.5, -whole / 2, 0, 2),
			Parent = page.Body,
		}, {
			Square = square,
			Chosen = if inHand then nil else field,
			OnPress = function(new)
				page.Keep.Field = new
				if inHand then
					page.Keep.InHand = nil
					Ask("WheelSet", `{new}:{inHand.Id}`, { "Profile" })
				end
				page:redraw()
			end,
		})
		Sign(Signs.button("King"), {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = if beside
				then UDim2.fromOffset(2 + whole / 2, 4 + whole / 2)
				else UDim2.new(0.5, 0, 0, 2 + whole / 2),
			Size = 48,
			Parent = page.Body,
		}, { Paper = "Walnut", Main = "Brass" })
		if beside then
			Write.text(page.Body, if inHand then Words.wheelPlace(inHand.Name) else Words.WheelEditing, {
				TextSize = Look.Small,
				TextColor3 = "Quiet",
				Position = UDim2.fromOffset(4, whole + 14),
				Size = UDim2.fromOffset(whole, 44),
				AutomaticSize = Enum.AutomaticSize.None,
			})
		end
		local scroll = Scroll({
			Position = if beside then UDim2.fromOffset(whole + 16, 0) else UDim2.fromOffset(0, whole + 12),
			Size = if beside then UDim2.new(1, -whole - 16, 1, 0) else UDim2.new(1, 0, 1, -whole - 12),
			Gap = 0,
			Parent = page.Body,
		}, page.Keep)
		for i, emote in EmoteList.all() do
			local at = table.find(wheel, emote.Id)
			local row = Row({
				Name = `Emote{emote.Id}`,
				Size = UDim2.new(1, 0, 0, HIGH),
				Parent = scroll,
			}, {
				Index = i,
				Chosen = at == field,
				OnPress = function()
					if emote.Yours then
						Ask("WheelSet", `{field}:{emote.Id}`, { "Profile" })
					elseif emote.Price then
						page:open("Shop", "Emote")
					else
						Notice.Said:Fire(needs(emote))
					end
				end,
			})
			if
				not Emblem(emote.Character, 32, {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 12, 0.5, 0),
					Parent = row,
				})
			then
				Sign(Signs.button("Emotes"), {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 16, 0.5, 0),
					Size = 24,
					Parent = row,
				}, { Paper = if emote.Yours then "Walnut" else "MapleDark" })
			end
			Write.fit(row, emote.Name, 12, {
				Font = "Display",
				TextSize = Look.Body + 1,
				TextColor3 = if emote.Yours then "Ebony" else "Quiet",
				Position = UDim2.new(0, 54, 0, 4),
				Size = UDim2.new(1, -94, 0, 24),
			})
			Write.fit(row, if emote.Yours then emote.Hint else needs(emote), 10, {
				TextSize = Look.Tiny,
				TextColor3 = "Quiet",
				Position = UDim2.new(0, 54, 0, 28),
				Size = UDim2.new(1, -94, 0, 18),
			})
			local mark = if at then tostring(at) else nil
			if mark or not emote.Yours then
				if mark then
					Make("TextLabel", {
						Name = "OnField",
						Font = "Clock",
						Text = mark,
						TextSize = Look.Small,
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -10, 0.5, 0),
						Size = UDim2.fromOffset(26, 26),
						BackgroundColor3 = if at == field then "Brass" else "Maple",
						Parent = row,
					})
				else
					Sign(Signs.button("Lock"), {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -11, 0.5, 0),
						Size = 24,
						Parent = row,
					}, { Paper = "MapleDark" })
				end
			end
		end
	end,
}
