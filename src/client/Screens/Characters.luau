--!strict
--[[
	Characters: everybody on the shelf under the lamp; the chosen one steps forward and says something. Beside them who that
	is and what they can do, and every move is shown on the figure when one points at it. Fight changes at once.

	It opens before the server has answered. Only Fight needs the server, and that button says how long a fight still keeps
	you from changing.
]]

local Ask = require("./Shared/Ask")
local Bodies = require("../Bodies")
local Booth = require("./Shared/Booth")
local BoothPage = require("./Shared/BoothPage")
local CharacterData = require("@game/ReplicatedStorage/Shared/Characters")
local Choosers = require("./Kit/Choosers")
local ClientState = require("../Modes/ClientState")
local Combat = require("./Shared/Combat")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Emblem = require("./Shared/Emblem")
local Events = require("../Events")
local Hands = require("../World/Hands")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Mine = require("./Shared/Mine")
local MoveFacts = require("./Shared/MoveFacts")
local MoveRows = require("./Shared/MoveRows")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Now = require("./Shared/Now")
local Numbers = require("./Shared/Numbers")
local Pages = require("./Kit/Pages")
local Scroll = require("./Kit/Scroll")
local Shape = require("./Kit/Shape")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Tile = require("./Kit/Tile")
local Words = require("./Words")
local Write = require("./Kit/Write")

local PAGE = "Characters"
local PAWNS = 5
local LESSON = -1 -- instead of the seconds a fight still lasts
local HEAD = 142
local HEAD_COMPACT = 92
local HEAD_NARROW = 88
local THUMB = 44 -- smaller than this nobody hits with a thumb: then they stand in two rows
local ROWED = 48 -- and may be this large
local WIDEST = 104 -- on a large screen
local NAMED = 76 -- from this width on there is room for a name under the emblem; a large screen takes a second row for it
local NAME_HIGH = 20
local STATS_HIGH = 64
local ABOVE_ROWS = { Y = 0.1, Distance = 2 } -- the figure steps up and back from two rows with names
local KIT_COMPACT = 180 -- on a phone held sideways it stands beside the name, or two moves would be all one sees

local booth: Booth.Booth? = nil
local leaving = false

local function openChoosing()
	if ClientState.State.Phase == "Playing" and Combat.left() == 0 and not ClientState.State.Tutorial then
		ClientState.ask("OpenChoosing")
	end
end

-- A line of theirs, at the moment they step forward. Whatever they'd say when they win suits everybody.
local function speak(character: any)
	local line = character.Lines.Win or character.Tagline
	Events.Said:Fire(
		if booth and booth.Figures[character.Id] then booth.Figures[character.Id].Body else nil,
		Names.text(line),
		2.4
	)
end

-- An emblem for everybody: always there, so that one can go straight to anybody. Returns how many rows they take.
local function shelf(page: Pages.Page, at: BoothPage.Places, chosen: string, pick: (string) -> ()): number
	local all = CharacterData.all()
	local compact = page.Shape.Compact
	local gap = if compact then 6 else 10
	local perRow = #all
	local function fits(): number
		return math.floor((at.Free.Width - (perRow - 1) * gap) / perRow)
	end
	local size = math.min(fits(), if compact then 52 else WIDEST)
	if size < (if compact then THUMB else NAMED) then
		perRow = math.ceil(#all / 2)
		size = math.min(fits(), if compact then ROWED else WIDEST)
	end
	local rows = math.ceil(#all / perRow)
	local named = size >= NAMED
	local high = if named then 68 + NAME_HIGH else math.min(size, 68)
	for i, character in all do
		local isChosen = character.Id == chosen
		local row = math.floor((i - 1) / perRow)
		local inRow = math.min(perRow, #all - row * perRow)
		local x = ((i - 1) % perRow - inRow / 2) * (size + gap) + gap / 2
		local tile = Tile.new({
			Parent = page.Root,
			Name = `Pick{character.Id}`,
			Chosen = isChosen,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromOffset(at.Free.X + x, at.Free.Y - (rows - 1 - row) * (high + gap)),
			Size = UDim2.fromOffset(size, high),
			OnPress = function()
				pick(character.Id)
			end,
			OnPoint = function(on)
				-- With a gamepad going there is choosing.
				if on and page.Shape.Gamepad and not isChosen then
					pick(character.Id)
				end
			end,
		})
		local inner = (if named then 68 else high) - 6 - 8
		Emblem(character.Id, inner, {
			AnchorPoint = Vector2.new(0.5, if named then 0 else 0.5),
			Position = if named then UDim2.new(0.5, 0, 0, 4) else UDim2.fromScale(0.5, 0.5),
			Parent = tile.Face,
		})
		if named then
			Write.fit(tile.Face, Names.text(character.Name), 10, {
				Name = "Who",
				TextSize = Look.Tiny,
				TextXAlignment = Enum.TextXAlignment.Center,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 2, 1, -1),
				Size = UDim2.new(1, -4, 0, NAME_HIGH),
			})
		end
	end
	BoothPage.ShelfHeight = rows * (high + gap) - gap
	return rows
end

local function header(face: Frame, character: any, width: number, shape: Shape.Shape)
	local compact = shape.Compact
	local narrow = compact and not shape.Portrait
	local side = Look.TileHeight + 12 + (if narrow then KIT_COMPACT + 8 else 0)
	Write.fit(face, Names.text(character.Name), 18, {
		Name = "Name",
		Font = "Display",
		TextSize = if compact then Look.Title else 42,
		Position = UDim2.fromOffset(16, if compact then 4 else 10),
		Size = UDim2.new(1, -32 - side, 0, if compact then 36 else 48),
	})
	Write.line(face, character.Role, {
		Name = "Role",
		TextSize = Look.Body,
		Position = UDim2.fromOffset(16, if compact then 40 else 60),
		Size = UDim2.fromOffset(110, 24),
	})
	for i = 1, PAWNS do
		Sign(Signs.button("Pawn"), {
			Position = UDim2.fromOffset(if narrow then 62 + i * 13 else 88 + i * 22, if compact then 39 else 59),
			Size = 24,
			Parent = face,
		}, { Paper = if i <= character.Difficulty then "Ebony" else "Rule" })
	end
	if width > 380 and not narrow then
		Write.line(face, Words.Difficulty[character.Difficulty], {
			TextSize = Look.Tiny,
			TextColor3 = "Quiet",
			Position = UDim2.fromOffset(110 + PAWNS * 22 + 10, if compact then 42 else 62),
			Size = UDim2.new(1, -110 - PAWNS * 22 - 26, 0, 20),
		})
	end
	-- What to expect of them comes first; the joke is for whoever has the room.
	Write.fit(face, character.Plays, 12, {
		Name = "Plays",
		TextSize = Look.Body,
		Position = UDim2.fromOffset(16, if compact then 62 else 86),
		Size = UDim2.new(1, -32, 0, 24),
	})
	if compact then
		return
	end
	Write.fit(face, character.Tagline, 12, {
		Name = "Tagline",
		TextSize = Look.Small,
		TextColor3 = "Quiet",
		Position = UDim2.fromOffset(16, 110),
		Size = UDim2.new(1, -32, 0, 22),
	})
end

-- Four numbers to compare them by, all from the data files.
local function stats(scroll: Instance, character: any)
	local skills = 0
	for _, entry in MoveFacts.skills(character, false) do
		if entry.Button ~= "Special" and not entry.Later then
			skills += entry.Damage or 0
		end
	end
	local row = Make("Frame", {
		Name = "Stats",
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, STATS_HIGH),
		Parent = scroll,
	})
	local list: { { any } } = {
		{ Words.Stats.Health, character.Health },
		{ Words.Stats.Speed, character.Walk or Config.Feel.Walk.Speed },
		{ Words.Stats.Punches, MoveFacts.punches(character).Damage },
		{ Words.Stats.Skills, skills },
	}
	for i, stat in list do
		local left = UDim2.fromScale((i - 1) / #list, 0)
		Write.line(row, tostring(math.floor(stat[2] + 0.5)), {
			Font = "Clock",
			TextSize = Look.Big,
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = left + UDim2.fromOffset(0, 2),
			Size = UDim2.new(1 / #list, 0, 0, 28),
		})
		Write.fit(row, stat[1] :: string, 10, {
			TextSize = Look.Tiny,
			TextColor3 = "Quiet",
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = left + UDim2.fromOffset(0, 29),
			Size = UDim2.new(1 / #list, 0, 0, 18),
		})
	end
end

-- Below the moves: what you have done with this one, and their other costumes if you own them.
local function record(scroll: Instance, page: Pages.Page, character: any)
	local own = Mine.with(character.Id)
	Write.text(scroll, Words.record(Numbers.spaced(own.Knockouts), Numbers.spaced(own.Falls)), {
		Name = "Record",
		TextSize = Look.Small,
		TextColor3 = "Quiet",
		LayoutOrder = 900,
	})
	local ids, names = { "" }, { Words.OwnColors }
	for _, good in Config.Goods do
		if good.Kind == "CostumeColors" and good.Character == character.Id and Mine.owns(good) then
			table.insert(ids, good.Id)
			table.insert(names, good.Name)
		end
	end
	if #ids > 1 then
		local kind = `CostumeColors/{character.Id}`
		Choosers.choice({ Name = "Colours", Parent = scroll, LayoutOrder = 901 }, ids, Mine.worn(kind), function(new)
			Ask("Wear", `{kind}:{new}`, { "Profile" })
			if booth then
				booth:dress(character.Id, new)
			end
		end, names)
	end
end

local function opened(page: Pages.Page)
	local first = page.Args or ClientState.State.Character
	page.Keep.Chosen = if type(first) == "string"
			and CharacterData.has(first)
			and CharacterData.get(first).Order
		then first
		else CharacterData.all()[1].Id
	local ids = {}
	for _, character in CharacterData.all() do
		table.insert(ids, character.Id)
	end
	booth = Booth.open(ids, page.Keep.Chosen)
	page.Keep.Focus = "Fight"
	openChoosing()
end

local function closed()
	BoothPage.ShelfHeight = 0
	if booth then
		booth:close()
		booth = nil
	end
	if ClientState.State.Phase == "Choosing" and not leaving then
		ClientState.ask("CloseChoosing")
	end
	leaving = false
end

local function draw(page: Pages.Page)
	local shape = page.Shape
	local chosen = page.Keep.Chosen
	local character = CharacterData.get(chosen)
	local at = BoothPage.places(shape)
	local function pick(id: string)
		if id ~= page.Keep.Chosen then
			page.Keep.Chosen = id
			page.Keep.Move = nil
			page.Keep.Scroll = Vector2.zero
			page:redraw()
			speak(CharacterData.get(id))
		end
	end
	local compact = shape.Compact
	local rows = shelf(page, at, chosen, pick)
	if booth then
		local above = if rows > 1 and not compact then ABOVE_ROWS else { Y = 0, Distance = 0 }
		booth:aim(at.Aim.X, at.Aim.Y + above.Y, at.Aim.Distance + above.Distance)
		booth:choose(chosen)
	end

	local face = BoothPage.panel(page, at)
	local narrow = compact and not shape.Portrait
	header(face, character, at.Panel.Width, shape)
	local head = if compact then HEAD_COMPACT else HEAD
	Choosers.choice(
		{
			Name = "Kit",
			Position = if narrow
				then UDim2.new(1, -Look.TileHeight - 14 - KIT_COMPACT, 0, 6)
				else UDim2.fromOffset(12, head),
			Size = if narrow
				then UDim2.fromOffset(KIT_COMPACT, Look.TileHeight)
				else UDim2.new(1, -24, 0, Look.TileHeight),
			Parent = face,
		},
		{ false, true },
		page.Keep.Awakened == true,
		function(awakened)
			page.Keep.Awakened = awakened
			page.Keep.Move = nil
			page.Keep.Scroll = Vector2.zero
			page:redraw()
		end,
		Words.Kits
	)
	local top = if narrow then HEAD_NARROW else head + Look.TileHeight + 8
	local scroll = Scroll({
		Position = UDim2.fromOffset(10, top),
		Size = UDim2.new(1, -20, 1, -top - BoothPage.Foot),
		Gap = 0,
		Parent = face,
	}, page.Keep)
	stats(scroll, character)
	MoveRows.fill(scroll, {
		Character = character,
		Awakened = page.Keep.Awakened == true,
		Open = page.Keep.Move,
		OnPick = function(id, move)
			page.Keep.Move = if page.Keep.Move == id then nil else id
			page:redraw()
			if booth and move and page.Keep.Move then
				booth:preview(move)
			end
		end,
	})
	record(scroll, page, character)
	local fightWide = if compact then 140 else 230
	local fight = BoothPage.main(face, shape, {
		Name = "Fight",
		Text = Words.Fight,
		Size = UDim2.fromOffset(fightWide, Look.MainHeight),
		OnPress = function()
			if chosen ~= ClientState.State.Character or ClientState.State.Phase == "KnockedOut" then
				leaving = true -- "Play" ends the choosing by itself
				Ask("Play", chosen, { "Character", "Phase" })
			end
			page:close()
		end,
	})
	-- Between the way back and "Fight", for whoever wants to be shown how this one works.
	local name = Names.text(character.Name)
	local left = BoothPage.FootEdge + BoothPage.backWidth(shape) + 10
	Tile.new({
		Parent = face,
		Name = "Learn",
		Text = if compact then Words.Learn else Words.learn(name),
		Note = if compact then name else nil,
		TextSize = Look.Small,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, left, 1, -BoothPage.FootEdge),
		Size = UDim2.new(1, -left - fightWide - 24, 0, Look.TileHeight),
		Reason = if ClientState.State.Tutorial then "" else nil,
		OnPress = function()
			leaving = true -- the lesson ends the choosing by itself
			Ask("Learn", chosen, { "Tutorial" })
			page:close()
		end,
	})
	-- How long a fight still keeps you from changing; after a K.O. nothing does. The lesson is held as one character.
	local shown = 0
	page.Maid:Connect(game:GetService("RunService").Heartbeat, function()
		local free = ClientState.State.Phase == "KnockedOut" or chosen == ClientState.State.Character
		local left = if free then 0 elseif ClientState.State.Tutorial then LESSON else math.ceil(Combat.left())
		if left ~= shown then
			shown = left
			if left == LESSON then
				fight:set({ Text = Words.LessonFirst, Reason = "" })
			elseif left > 0 then
				fight:set({ Text = Words.waitForFight(left), Reason = "" })
			else
				fight:set({ Text = Words.Fight })
				fight:allow()
				openChoosing()
			end
		end
	end)
	-- Whoever is hit here has other worries.
	page.Maid:Connect(Events.HitSeen, function(hit: any)
		local own = Bodies.mine()
		if own and hit.Victim == own.Id and hit.Damage > 0 then
			page:close()
		end
	end)
	page.Maid:Connect(ClientState.Changed, function(field: string)
		if field == "Profile" then
			page:redraw()
		end
	end)
end

return {
	Title = Words.Pages.Characters,
	Kind = "Whole",
	-- The server opens it as well: at a bust, before a duel. And closes it, when it is time to go.
	start = function()
		-- Everybody has a bust somewhere in town.
		Hands.on("Bust", function(part)
			if Now.State.Phase == "Playing" then
				Pages.open(PAGE, part:GetAttribute("Character"))
			end
		end)
		ClientState.Changed:Connect(function(field)
			if field == "Phase" then
				local wants = ClientState.State.Phase == "Choosing"
				if wants and Pages.top() ~= PAGE then
					Pages.open(PAGE)
				end
			end
		end)
	end,
	Opened = opened,
	Closed = closed,
	page = draw,
}
