--!strict
--[[
	Shop: the Pawn Shop. Everything can be tried on first: your own figure stands on the shelf and shows it. Only looks, for
	Pawns one plays for. What costs Robux appears once the owner of the game has made it on Roblox, and not a day earlier.
]]

local Ask = require("./Shared/Ask")
local Booth = require("./Shared/Booth")
local BoothPage = require("./Shared/BoothPage")
local CharacterData = require("@game/ReplicatedStorage/Shared/Characters")
local Choosers = require("./Kit/Choosers")
local ClientState = require("../Modes/ClientState")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Mine = require("./Shared/Mine")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Numbers = require("./Shared/Numbers")
local Pages = require("./Kit/Pages")
local Players = game:GetService("Players")
local Row = require("./Kit/Row")
local Scroll = require("./Kit/Scroll")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Tile = require("./Kit/Tile")
local Titles = require("./Shared/Titles")
local TryOn = require("./Shared/TryOn")
local Words = require("./Words")
local Write = require("./Kit/Write")

local HIGH, HIGH_COMPACT = 60, 52
local PRICE = 104
local PAIR, PAIR_FARTHER = 2, 1.3 -- the middle between the figure and a piece four studs beside it, and more of the shelf
local SIGNS: { [string]: string } =
	{ Emote = "Emotes", KnockoutEffect = "Fight", WalkTrail = "Trail", TitleColor = "Titles", CostumeColors = "Color" }

local booth: Booth.Booth? = nil

local function goodsOf(kind: string): { any }
	local list = {}
	for _, good in Config.Goods :: any do
		if good.Kind == kind then
			table.insert(list, good)
		end
	end
	return list
end

-- Under which name the server keeps what is worn of this kind.
local function wornAs(good: any): string
	return if good.Kind == "CostumeColors" then `CostumeColors/{good.Character}` else good.Kind
end

local function isWorn(good: any): boolean
	if good.Kind == "Emote" then
		return table.find(Mine.get("Wheel"), good.Id) ~= nil
	end
	return Mine.worn(wornAs(good)) == good.Id
end

local function purse(face: Frame)
	local at = -Look.TileHeight - 18
	Write.fit(face, Numbers.spaced(Mine.get("Pawns")), 12, {
		Name = "Purse",
		Font = "Clock",
		TextSize = Look.Big,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, at, 0, 12),
		Size = UDim2.fromOffset(88, 34),
	})
	Sign(Signs.button("Pawn"), {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, at - 92, 0, 17),
		Size = 24,
		Parent = face,
	}, { Paper = "Walnut" })
end

-- What it looks like, small: two colours, a character, or the sign of its kind.
local function sample(row: GuiObject, good: any)
	local place = Make("Frame", {
		Name = "Sample",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = "Walnut",
		Parent = row,
	})
	if good.Colors then
		for i, color in good.Colors do
			Make("Frame", {
				Position = UDim2.fromScale(0, (i - 1) / #good.Colors),
				Size = UDim2.fromScale(1, 1 / #good.Colors),
				BackgroundColor3 = Color3.fromRGB(color[1], color[2], color[3]),
				Parent = place,
			})
		end
		return
	end
	Sign(Signs.button(SIGNS[good.Kind]), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = 24,
		Parent = place,
	}, { Paper = "Ivory", Main = "Brass" })
end

local function line(scroll: Instance, good: any, index: number, chosen: boolean, high: number, press: () -> ())
	local row = Row({
		Name = `Good{good.Id}`,
		Size = UDim2.new(1, 0, 0, high),
		Parent = scroll,
	}, { Index = index, Chosen = chosen, OnPress = press })
	sample(row, good)
	local hint = if good.Character then Names.text(CharacterData.get(good.Character).Name) else good.Hint
	Write.fit(row, good.Name, 13, {
		Font = "Display",
		TextSize = Look.Big - 2,
		Position = UDim2.new(0, 66, 0.5, if hint == "" then -13 else -24),
		Size = UDim2.new(1, -70 - PRICE, 0, 26),
	})
	if hint ~= "" then
		Write.fit(row, hint, 11, {
			TextSize = Look.Tiny,
			TextColor3 = "Quiet",
			Position = UDim2.new(0, 66, 0.5, 3),
			Size = UDim2.new(1, -70 - PRICE, 0, 18),
		})
	end
	local owns, wears = Mine.owns(good), isWorn(good)
	if owns then
		Sign(Signs.button("Tick"), {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -70, 0.5, 0),
			Size = 24,
			Visible = wears,
			Parent = row,
		}, { Paper = "Felt", Main = "Felt" })
	else
		Sign(Signs.button(if good.Earned then "Titles" else "Pawn"), {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -66, 0.5, 0),
			Size = 24,
			Parent = row,
		}, { Paper = "Walnut" })
	end
	local isPriced = not owns and not good.Earned
	local state = if isPriced
		then Numbers.spaced(good.Price)
		elseif not owns then Words.Task
		elseif wears then Words.WornNow
		else Words.Owned
	Write.line(row, state, {
		Font = if not isPriced then "Text" else "Clock",
		TextSize = if not isPriced then Look.Small else Look.Body,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(54, 24),
	})
end

-- Your own name plate, large, in the colour one is looking at.
local function plate(page: Pages.Page, at: BoothPage.Places, good: any)
	local color = good.Colors[1]
	local top = if page.Shape.Portrait then page.Shape.Top + 14 else 56
	local width = at.Free.Width
	local x = at.Free.X - width / 2
	Write.over(page.Root, Titles.name(Mine.get("Title")) or Mine.rank(), {
		Name = "PlateTitle",
		TextSize = Look.Big,
		TextColor3 = Color3.fromRGB(color[1], color[2], color[3]),
		Position = UDim2.fromOffset(x, top),
		Size = UDim2.fromOffset(width, 30),
	})
	Write.over(page.Root, Players.LocalPlayer.DisplayName, {
		Name = "PlateName",
		TextSize = Look.Title,
		Position = UDim2.fromOffset(x, top + 28),
		Size = UDim2.fromOffset(width, 38),
	})
end

-- The brass button: whatever can be done with this thing now.
local function main(page: Pages.Page, face: Frame, good: any)
	local missing = good.Price - Mine.get("Pawns")
	local text, press
	local reason: string? = nil
	if good.Earned and not Mine.owns(good) then
		text = Words.Task
		reason = Words.earnedBy(Titles.task(good.Earned))
	elseif not Mine.owns(good) then
		text = `{Words.Buy}  {Numbers.spaced(good.Price)}`
		reason = if missing > 0 then Words.tooExpensive(Numbers.spaced(missing)) else nil
		press = function()
			Ask("Buy", good.Id, { "Profile" })
		end
	elseif good.Kind == "Emote" then
		text = Words.PutOnWheel
		press = function()
			page:open("Emotes", good.Id)
		end
	else
		local wears = isWorn(good)
		text = if wears then Words.TakeOff else Words.Wear
		press = function()
			Ask("Wear", `{wornAs(good)}:{if wears then "" else good.Id}`, { "Profile" })
		end
	end
	BoothPage.main(face, page.Shape, {
		Name = "Main",
		Text = text,
		TextSize = if #text > 12 then Look.Body + 1 else Look.Big,
		Reason = reason,
		OnPress = press,
	})
end

-- What costs Robux, if there is any.
local function offers(scroll: Instance, from: number)
	local list: { any } = (ClientState :: any).Offers or {}
	for i, offer in list do
		local name = if offer.Pawns
			then `{Numbers.spaced(offer.Pawns)} {Words.Pawns}`
			else Words.Passes[offer.Key] or offer.Key
		Tile.new({
			Parent = scroll,
			Name = `Offer{offer.Key}`,
			Text = name,
			Sign = "Gift",
			LayoutOrder = from + i,
			Size = UDim2.new(1, -6, 0, Look.TileHeight),
			OnPress = function()
				(ClientState :: any).buy(offer.Key)
			end,
		})
	end
end

local function show(page: Pages.Page, good: any)
	local character = good.Character or ClientState.State.Character
	page.Keep.Good = good.Id
	if booth then
		booth:choose(character)
		TryOn.show(booth, good, character)
	end
end

return {
	Title = Words.Pages.Shop,
	Kind = "Whole",
	Opened = function(page: Pages.Page)
		local kinds = {}
		for i, tab in Words.ShopTabs do
			kinds[i] = tab.Kind
		end
		page.Keep.Tab = if table.find(kinds, page.Args) then page.Args else kinds[1]
		local ids = {}
		for _, character in CharacterData.all() do
			table.insert(ids, character.Id)
		end
		booth = Booth.open(ids, ClientState.State.Character)
		page.Keep.Focus = `Good{goodsOf(page.Keep.Tab)[1].Id}`
	end,
	Closed = function()
		if booth then
			booth:close()
			booth = nil
		end
	end,
	page = function(page: Pages.Page)
		local shape = page.Shape
		local at = BoothPage.places(shape)
		local goods = goodsOf(page.Keep.Tab)
		local chosen = goods[1]
		for _, good in goods do
			if good.Id == page.Keep.Good then
				chosen = good
			end
		end
		if booth then
			-- A K.O. effect happens to somebody: they stand beside the figure.
			local isPair = chosen.Kind == "KnockoutEffect"
			booth:aim(
				at.Aim.X,
				at.Aim.Y,
				at.Aim.Distance * (if isPair then PAIR_FARTHER else 1),
				if isPair then PAIR else 0
			)
		end
		if chosen.Kind == "TitleColor" then
			plate(page, at, chosen)
		end
		local face = BoothPage.panel(page, at)
		Write.line(face, Words.Pages.Shop, {
			Name = "Title",
			Font = "Display",
			TextSize = if at.Panel.Width < 420 then Look.Big else Look.Title,
			Position = UDim2.fromOffset(16, 8),
			Size = UDim2.new(1, -220, 0, 42),
		})
		purse(face)
		local names, kinds = {}, {}
		for i, tab in Words.ShopTabs do
			names[i], kinds[i] = tab.Name, tab.Kind
		end
		-- On a narrow panel only signs would fit, so they stand in two rows there.
		local perRow = if at.Panel.Width < 440 and shape.Portrait then 3 else 5
		local rows = math.ceil(#kinds / perRow)
		Choosers.choice(
			{
				Name = "Tab",
				Position = UDim2.fromOffset(12, 62),
				Size = UDim2.new(1, -24, 0, rows * (Look.TileHeight + Look.Gap)),
				Parent = face,
			},
			kinds,
			page.Keep.Tab,
			function(kind)
				page.Keep.Tab = kind
				page.Keep.Scroll = Vector2.zero
				page.Keep.Good = nil
				if booth then
					booth:act(nil)
					booth:choose(ClientState.State.Character)
				end
				page:redraw()
			end,
			names,
			perRow
		)
		local top = 62 + rows * (Look.TileHeight + Look.Gap) + 4
		local scroll = Scroll({
			Position = UDim2.fromOffset(10, top),
			Size = UDim2.new(1, -20, 1, -top - BoothPage.Foot),
			Gap = 0,
			Parent = face,
		}, page.Keep)
		for i, good in goods do
			line(scroll, good, i, good == chosen, if shape.Compact then HIGH_COMPACT else HIGH, function()
				show(page, good)
				page:redraw()
			end)
		end
		Write.text(scroll, Words.ShopNote, {
			Name = "Note",
			TextSize = Look.Small,
			TextColor3 = "Quiet",
			LayoutOrder = #goods + 1,
		})
		offers(scroll, #goods + 1)
		main(page, face, chosen)
		page.Maid:Connect(ClientState.Changed, function(field: string)
			if field == "Profile" then
				page:redraw()
			end
		end)
	end,
}
