--!strict
--[[
	Training: the board in the bay. What the dummy does, whether a partner spars with you instead, what the rules let you off,
	and what is shown.
]]

local Ask = require("./Shared/Ask")
local CharacterData = require("@game/ReplicatedStorage/Shared/Characters")
local Choosers = require("./Kit/Choosers")
local ClientState = require("../Modes/ClientState")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Emblem = require("./Shared/Emblem")
local Hands = require("../World/Hands")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Now = require("./Shared/Now")
local Pages = require("./Kit/Pages")
local Practice = require("./Shared/Practice")
local Scroll = require("./Kit/Scroll")
local Tile = require("./Kit/Tile")
local Words = require("./Words")
local Write = require("./Kit/Write")

local PARTNER = "Sparring" -- what the server calls it when a partner stands there
local ANSWER = { "Training" }
local OPTIONS = { "NoCooldowns", "FullMeter", "EndlessAwakening" }
local SHOWS = { "Frames", "Hitboxes", "Numbers" }

return {
	Title = Words.Pages.Training,
	Kind = "Side",
	start = function()
		-- The board on the map that stands in every bay.
		Hands.on("Bay", function()
			if Now.State.Phase == "Playing" then
				Pages.open("Training")
			end
		end)
	end,
	page = function(page: Pages.Page)
		local training: any = ClientState.State.Training
		page.Maid:Connect(ClientState.Changed, function(field: string)
			if field ~= "Training" then
				return
			elseif ClientState.State.Training.InBay then
				page:redraw()
			else
				page:close() -- walked out, or was carried
			end
		end)
		local scroll = Scroll({ Size = UDim2.fromScale(1, 1), Gap = 8, Parent = page.Body }, page.Keep)
		local order = 0
		local narrow = page.Width < 440
		local function nextOrder(): number
			order += 1
			return order
		end
		local function heading(text: string, note: string?)
			local row = Make("Frame", {
				Name = "Heading",
				LayoutOrder = nextOrder(),
				Size = UDim2.new(1, 0, 0, 30),
				Parent = scroll,
			})
			Write.line(row, text, { Font = "Display", TextSize = Look.Big - 1, Size = UDim2.new(0.5, 0, 1, 0) })
			if note then
				Write.fit(row, note, 10, {
					TextSize = Look.Tiny,
					TextColor3 = "Quiet",
					TextXAlignment = Enum.TextXAlignment.Right,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -4, 0, 4),
					Size = UDim2.new(0.52, 0, 0, 22),
				})
			end
		end
		if training.Mine == false then
			Write.text(scroll, Words.NotYourBay, {
				TextSize = Look.Small,
				TextColor3 = "Quiet",
				LayoutOrder = nextOrder(),
			})
		end

		heading(Words.DummyDoes)
		Choosers.choice(
			{ Name = "Dummy", LayoutOrder = nextOrder(), Parent = scroll },
			Config.Practice.Dummy.Modes,
			training.Dummy,
			function(mode)
				Ask("Dummy", mode, ANSWER)
			end,
			nil,
			if narrow then 2 else 3
		)

		heading(Words.Partner, Config.Practice.PartnerName)
		local levels = table.clone(Config.Practice.Sparring.DifficultyOrder)
		local names = table.clone(levels)
		table.insert(levels, "Stop")
		table.insert(names, Words.StopPartner)
		Choosers.choice(
			{ Name = "Partner", LayoutOrder = nextOrder(), Parent = scroll },
			levels,
			if training.Dummy == PARTNER then training.Difficulty else nil,
			function(level)
				Ask("Sparring", level, ANSWER)
			end,
			names
		)
		local all = CharacterData.all()
		local row = Make("Frame", {
			Name = "PartnerPlays",
			LayoutOrder = nextOrder(),
			Size = UDim2.new(1, 0, 0, Look.TileHeight + 4),
			Parent = scroll,
		})
		for i, character in all do
			local tile = Tile.new({
				Parent = row,
				Name = `Partner{character.Id}`,
				Chosen = training.Character == character.Id,
				Position = UDim2.fromScale((i - 1) / #all, 0),
				Size = UDim2.new(1 / #all, -6, 1, 0),
				OnPress = function()
					Ask("SparringCharacter", character.Id, ANSWER)
				end,
			})
			Emblem(character.Id, 36, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Parent = tile.Face,
			})
		end
		local plays = if training.Character and CharacterData.has(training.Character)
			then Names.text(CharacterData.get(training.Character).Name)
			else nil
		if plays then
			Write.line(scroll, `{Words.PartnerPlays}: {plays}`, {
				TextSize = Look.Small,
				TextColor3 = "Quiet",
				LayoutOrder = nextOrder(),
			})
		end
		if training.Dummy == PARTNER then
			Tile.new({
				Parent = scroll,
				Text = Words.DuelPartner,
				Sign = "Duel",
				LayoutOrder = nextOrder(),
				Color = "Brass",
				Size = UDim2.fromOffset(240, Look.TileHeight),
				OnPress = function()
					page:close()
					Ask("DuelPartner", training.Difficulty or Config.Practice.Sparring.DefaultDifficulty, { "Duel" })
				end,
			})
		end

		local function switches(
			ids: { string },
			names_: { [string]: string },
			value: (string) -> boolean,
			set: (string, boolean) -> ()
		)
			for _, id in ids do
				local line = Make("Frame", {
					Name = `Switch{id}`,
					LayoutOrder = nextOrder(),
					Size = UDim2.new(1, 0, 0, Look.TileHeight + 4),
					Parent = scroll,
				})
				Write.line(line, names_[id], {
					Position = UDim2.new(0, 4, 0.5, -12),
					Size = UDim2.new(1, -120, 0, 24),
				})
				Choosers.switch(
					{
						Name = id,
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -6, 0.5, 0),
						Parent = line,
					},
					value(id),
					function(on)
						set(id, on)
					end
				)
			end
		end
		heading(Words.ForMe)
		local options: { [string]: boolean } = training.Options or {}
		switches(OPTIONS, Words.TrainingOptions, function(id)
			return options[id] == true
		end, function(id)
			Ask("TrainingOption", id, ANSWER)
		end)
		heading(Words.Show)
		switches(SHOWS, Words.TrainingShows, function(id)
			return (Practice :: any)[id]
		end, function(id, on)
			Practice.set(id, on, Now.State.InBay)
		end)

		local own = ClientState.State.Character
		heading(Words.Lessons)
		Tile.new({
			Parent = scroll,
			Name = "Learn",
			Text = Words.learn(Names.text(CharacterData.get(own).Name)),
			Sign = "Lesson",
			LayoutOrder = nextOrder(),
			Size = UDim2.fromOffset(280, Look.TileHeight),
			OnPress = function()
				page:close()
				Ask("Learn", own, { "Tutorial" })
			end,
		})
		Tile.new({
			Parent = scroll,
			Text = Words.MovesTabs[2],
			Sign = "Moves",
			LayoutOrder = nextOrder(),
			Size = UDim2.fromOffset(200, Look.TileHeight),
			OnPress = function()
				page:open("Moves", "Combos")
			end,
		})
		heading(Words.Together, Words.TogetherNote)
		Tile.new({
			Parent = scroll,
			Text = if training.Together
				then Words.TogetherYes
				elseif training.TogetherWith then Words.TogetherAsked
				else Words.TogetherAsk,
			Name = "Together",
			Chosen = training.TogetherWith ~= nil,
			LayoutOrder = nextOrder(),
			Size = UDim2.new(1, -6, 0, Look.TileHeight),
			OnPress = function()
				Ask("PracticeTogether", nil, ANSWER)
			end,
		})
	end,
}
