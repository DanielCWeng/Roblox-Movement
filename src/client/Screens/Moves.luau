--!strict
--[[
	Moves: the book. Every move of every character with its numbers, the combos that always work, what the small words on the
	tiles mean, and what can be wrong with one. In a training bay a combo can be tried on the spot.
]]

local CharacterData = require("@game/ReplicatedStorage/Shared/Characters")
local Choosers = require("./Kit/Choosers")
local ClientState = require("../Modes/ClientState")
local Emblem = require("./Shared/Emblem")
local KeyCap = require("./Kit/KeyCap")
local Labels = require("@game/ReplicatedStorage/Shared/Core/Labels")
local Lay = require("./Kit/Lay")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local MoveRows = require("./Shared/MoveRows")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Now = require("./Shared/Now")
local Pages = require("./Kit/Pages")
local Practice = require("./Shared/Practice")
local RouteSteps = require("./Shared/RouteSteps")
local Routes = require("@game/ReplicatedStorage/Shared/Core/Routes")
local Row = require("./Kit/Row")
local Scroll = require("./Kit/Scroll")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Tile = require("./Kit/Tile")
local Words = require("./Words")
local Write = require("./Kit/Write")

local AWAKENED = 100
local TABS = { "Moves", "Combos", "Words", "Effects" }
local THUMB = 44 -- smaller than this nobody hits with a thumb

-- Everybody, to look something up about anybody. Under a thumb no tile gets too small: then the row can be pushed sideways, with
-- the chosen one in the middle of it. Returns how high it is.
local function who(page: Pages.Page, chosen: string, top: number, width: number): number
	local all = CharacterData.all()
	local gap = 5
	local size = math.floor(math.min((width - (#all - 1) * gap) / #all, Look.TileHeight + 4))
	local parent: Instance = page.Body
	if page.Shape.Touch and size < THUMB then
		size = THUMB
		local step, middle = size + gap, 0
		for i, character in all do
			if character.Id == chosen then
				middle = (i - 0.5) * step
			end
		end
		parent = Make("ScrollingFrame", {
			Name = "Everybody",
			Position = UDim2.fromOffset(0, top),
			Size = UDim2.fromOffset(width, size + 6), -- the shadow of a tile
			CanvasSize = UDim2.fromOffset(#all * step, 0),
			CanvasPosition = Vector2.new(math.clamp(middle - width / 2, 0, #all * step - width), 0),
			ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollBarThickness = 0,
			Selectable = false,
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Parent = page.Body,
		})
		top = 0
	end
	for i, character in all do
		local tile = Tile.new({
			Parent = parent,
			Name = `Who{character.Id}`,
			Chosen = character.Id == chosen,
			Position = UDim2.fromOffset((i - 1) * (size + gap), top),
			Size = UDim2.fromOffset(size, size),
			OnPress = function()
				page.Keep.Who = character.Id
				page.Keep.Open = nil
				page.Keep.Scroll = Vector2.zero
				page:redraw()
			end,
		})
		Emblem(character.Id, size - 14, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Parent = tile.Face,
		})
	end
	return size
end

local function combos(page: Pages.Page, scroll: Instance, character: any)
	for i, route in Routes.of(character) do
		local canTry = Now.State.InBay and ClientState.State.Character == character.Id
		local row = Make("Frame", {
			Name = `Combo{i}`,
			LayoutOrder = i,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = if i % 2 == 0 then "Paper" else "Ivory",
			Parent = scroll,
		}, { Lay.column(8), Lay.pad(10, 10) })
		Write.line(row, route.Name, { Font = "Display", TextSize = Look.Big, LayoutOrder = 1 })
		local steps = Make("Frame", {
			Name = "Route",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, RouteSteps.height()),
			Parent = row,
		})
		RouteSteps.draw(steps, character, route.Steps, UDim2.new(), page.Width - 40)
		Write.text(row, KeyCap.spell(route.Note), { TextSize = Look.Small, LayoutOrder = 3 })
		if canTry then
			Tile.new({
				Parent = row,
				Text = Words.TryIt,
				Name = `Try{i}`,
				LayoutOrder = 4,
				Color = "Brass",
				Size = UDim2.fromOffset(150, Look.TileHeight),
				OnPress = function()
					Practice.try(character, route)
					page:close()
				end,
			})
		end
	end
end

local function labels(scroll: Instance)
	local names = {}
	for name: string in Labels :: any do
		table.insert(names, name)
	end
	table.sort(names)
	for i, name in names do
		local row = Row({
			Size = UDim2.new(1, 0, 0, 56),
			AutomaticSize = Enum.AutomaticSize.Y,
			Name = `Word{i}`,
			Parent = scroll,
		}, { Index = i, Walkable = true })
		Make("TextLabel", {
			Text = KeyCap.spell(name),
			TextSize = Look.Tiny,
			TextColor3 = "Ivory",
			BackgroundColor3 = "Ebony",
			Position = UDim2.fromOffset(12, 6),
			Size = UDim2.fromOffset(0, 20),
			AutomaticSize = Enum.AutomaticSize.X,
			Parent = row,
		}, { Lay.pad(6, 0) })
		local hint = Write.text(row, KeyCap.spell((Labels :: any)[name]), {
			TextSize = Look.Small,
			Position = UDim2.fromOffset(12, 30),
			Size = UDim2.new(1, -20, 0, 0),
		})
		Lay.pad(0, 0, 0, 8).Parent = hint
	end
end

local function effects(scroll: Instance)
	local ids = {}
	for id in Words.Status do
		table.insert(ids, id)
	end
	table.sort(ids)
	for i, id in ids do
		local text = Words.Status[id]
		local row = Row({
			Size = UDim2.new(1, 0, 0, 60),
			AutomaticSize = Enum.AutomaticSize.Y,
			Name = `Effect{id}`,
			Parent = scroll,
		}, { Index = i, Walkable = true })
		local inlay = Make("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(42, 42),
			BackgroundColor3 = "Flag",
			Parent = row,
		}, {
			Make("Frame", {
				Position = UDim2.fromOffset(2, 2),
				Size = UDim2.new(1, -4, 1, -4),
				BackgroundColor3 = "Ebony",
			}),
		})
		Sign(Signs.status(id), {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = 36,
			ZIndex = 2,
			Parent = inlay,
		}, { Paper = "Ivory", Main = "Flag" })
		Write.line(row, text.Name, {
			Font = "Display",
			TextSize = Look.Body + 1,
			Position = UDim2.fromOffset(66, 6),
			Size = UDim2.new(1, -74, 0, 24),
		})
		local hint = Write.text(row, text.Hint, {
			TextSize = Look.Small,
			TextColor3 = "Quiet",
			Position = UDim2.fromOffset(66, 31),
			Size = UDim2.new(1, -74, 0, 0),
		})
		Lay.pad(0, 0, 0, 8).Parent = hint
	end
end

return {
	Title = Words.Pages.Moves,
	Kind = "Side",
	Opened = function(page: Pages.Page)
		page.Keep.Tab = page.Args or "Moves"
		page.Keep.Who = ClientState.State.Character
	end,
	page = function(page: Pages.Page)
		local tab = page.Keep.Tab
		Choosers.choice({ Name = "Tab", Parent = page.Body }, TABS, tab, function(new)
			page.Keep.Tab = new
			page.Keep.Scroll = Vector2.zero
			page:redraw()
		end, Words.MovesTabs)
		local top = Look.TileHeight + 12
		local character = CharacterData.get(page.Keep.Who)
		local isMoves = tab == "Moves"
		if isMoves or tab == "Combos" then
			-- The kit has a line of its own, so that the emblems are as large as on the other tab. A phone held sideways
			-- has room for one line only: there the second kit is a single tile.
			local short = page.Shape.Compact and not page.Shape.Portrait
			local width = if isMoves and short then page.Width - AWAKENED - 10 else page.Width
			local high = who(page, character.Id, top, width)
			local function show(awakened: boolean)
				page.Keep.Awakened = awakened
				page.Keep.Open = nil
				page:redraw()
			end
			if isMoves and short then
				Tile.new({
					Parent = page.Body,
					Text = Words.Kits[2],
					TextSize = Look.Small,
					Chosen = page.Keep.Awakened == true,
					Position = UDim2.new(1, -AWAKENED - 6, 0, top),
					Size = UDim2.fromOffset(AWAKENED, Look.TileHeight),
					OnPress = function()
						show(not page.Keep.Awakened)
					end,
				})
			elseif isMoves then
				Choosers.choice({
					Name = "Kit",
					Position = UDim2.fromOffset(0, top + high + 10),
					Size = UDim2.new(1, -4, 0, Look.TileHeight),
					Parent = page.Body,
				}, { false, true }, page.Keep.Awakened == true, show, Words.Kits)
			end
			top += high + 10 + (if isMoves and not short then Look.TileHeight + 10 else 0)
		end
		local scroll = Scroll({
			Position = UDim2.fromOffset(0, top),
			Size = UDim2.new(1, 0, 1, -top),
			Gap = 0,
			Parent = page.Body,
		}, page.Keep)
		if isMoves then
			if not page.Shape.Compact or page.Shape.Portrait then
				Write.line(scroll, Names.text(character.Name), {
					Font = "Display",
					TextSize = Look.Big,
					LayoutOrder = 0,
					Size = UDim2.new(1, 0, 0, 38),
				})
			end
			MoveRows.fill(scroll, {
				Character = character,
				Awakened = page.Keep.Awakened == true,
				Open = page.Keep.Open,
				OnPick = function(id)
					page.Keep.Open = if page.Keep.Open == id then nil else id
					page:redraw()
				end,
			})
		elseif tab == "Combos" then
			combos(page, scroll, character)
		elseif tab == "Words" then
			labels(scroll)
		else
			effects(scroll)
		end
	end,
}
