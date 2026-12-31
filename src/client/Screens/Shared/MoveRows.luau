--!strict
--[[
	MoveRows: a character's moves as lines one can open: sign, name, what it is for, key, damage, how long until it is there
	again; opened, how it works, what its labels mean and what else is on the same key. Used by the character select and the move page.
]]

local KeyCap = require("../Kit/KeyCap")
local Lay = require("../Kit/Lay")
local Look = require("../Kit/Look")
local Make = require("../Kit/Make")
local MoveFacts = require("./MoveFacts")
local Labels = require("@game/ReplicatedStorage/Shared/Core/Labels")
local Row = require("../Kit/Row")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")
local Theme = require("../Kit/Theme")
local Words = require("../Words")
local Write = require("../Kit/Write")

local HIGH = 50
local NUMBERS = 146
local KEYS = 50 -- a column for the keys, where the device has any

type Line = {
	Id: string,
	Drawing: string,
	Button: string?,
	Name: string,
	Small: string?,
	Hint: string,
	Damage: number?,
	Cooldown: number?,
	Move: string?,
	Entry: MoveFacts.Entry?,
}

local MoveRows = {}

local function lines(character: any, awakened: boolean): { Line }
	local list: { Line } = {}
	if awakened then
		table.insert(list, {
			Id = "Awakening",
			Drawing = Signs.button("Awaken"),
			Button = "Awaken",
			Name = character.Awakening.Name,
			Hint = character.Awakening.Hint,
		})
	else
		local punches = MoveFacts.punches(character)
		table.insert(list, {
			Id = "Punches",
			Drawing = Signs.button("Punch"),
			Button = "M1",
			Name = Words.PunchesName,
			Hint = if punches.Hint and punches.Hint ~= "" then punches.Hint else Words.PunchesHint,
			Damage = punches.Damage,
			Move = "M1_1",
		})
		local jump = character.SecondJump or Words.SecondJump
		table.insert(list, {
			Id = "SecondJump",
			Drawing = Signs.button("Jump"),
			Button = "Jump",
			Name = jump.Name,
			Small = Words.SecondJump.Name,
			Hint = jump.Hint,
		})
	end
	for _, entry in MoveFacts.skills(character, awakened) do
		table.insert(list, {
			Id = entry.Id,
			Drawing = Signs.move(character, entry.Id),
			Button = entry.Button,
			Name = entry.Name,
			Small = if entry.Style and entry.Does then `{entry.Style}: {entry.Does}` else entry.Does or entry.Style,
			Hint = entry.Hint,
			Damage = entry.Damage,
			Cooldown = entry.Cooldown,
			Move = entry.Move,
			Entry = entry,
		})
	end
	if awakened and character.Domain then
		table.insert(list, {
			Id = "Domain",
			Drawing = Signs.button("Awaken"),
			Button = "Awaken",
			Name = character.Domain.Name,
			Small = Words.Domain,
			Hint = character.Domain.Hint,
		})
	elseif not awakened then
		table.insert(list, {
			Id = "Passive",
			Drawing = Signs.button("Eye"),
			Name = character.Passive.Name,
			Small = Words.Passive,
			Hint = character.Passive.Hint,
		})
	end
	return list
end

local function chip(parent: Instance, text: string, order: number)
	Make("TextLabel", {
		Name = "Label",
		Text = text,
		TextSize = Look.Tiny,
		TextColor3 = "Ivory",
		BackgroundColor3 = "Ebony",
		LayoutOrder = order,
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		Parent = parent,
	}, { Lay.pad(6, 0) })
end

local function details(parent: Instance, line: Line, order: number)
	local frame = Make("Frame", {
		Name = "Details",
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = "Paper",
		Parent = parent,
	}, { Lay.column(6), Lay.pad(12, 8) })
	Write.text(frame, KeyCap.spell(line.Hint), { TextSize = Look.Small, LayoutOrder = 1 })
	local entry = line.Entry
	if not entry then
		return
	end
	local at = 1
	for _, label in entry.Labels do
		at += 1
		local row = Make("Frame", {
			Name = "Explained",
			LayoutOrder = at,
			Size = UDim2.new(1, 0, 0, 22),
			AutomaticSize = Enum.AutomaticSize.Y,
			Parent = frame,
		}, { Lay.row(8, "Center", "Left", true) })
		chip(row, KeyCap.spell(label), 1)
		Write.line(row, KeyCap.spell(Labels[label] or ""), {
			TextSize = Look.Small,
			TextColor3 = "Quiet",
			LayoutOrder = 2,
			Size = UDim2.fromOffset(0, 22),
			AutomaticSize = Enum.AutomaticSize.X,
		})
	end
	for _, variant in entry.Variants do
		at += 1
		local how = if variant.How == "Air"
			then Words.InTheAir
			elseif variant.How == "Again" then Words.PressAgain
			else `{Words.WithButton} {KeyCap.name(variant.Button :: string)}`
		Write.text(
			frame,
			KeyCap.spell(`{how}: {variant.Name}. {variant.Hint}`),
			{ TextSize = Look.Small, LayoutOrder = at }
		)
	end
end

export type Options = {
	Character: any,
	Awakened: boolean,
	Open: string?, -- id of the line that is open
	OnPick: (id: string, move: string?) -> (),
}

-- Fills a Kit/Scroll. from: first LayoutOrder.
function MoveRows.fill(scroll: Instance, options: Options, from: number?)
	local character = options.Character
	local colors = Theme.character(character)
	local left = if KeyCap.text("M1") == "" then 12 else 8 + KEYS
	for i, line in lines(character, options.Awakened) do
		local order = (from or 0) + i * 2
		local isOpen = options.Open == line.Id
		local row = Row({
			Name = `Move{line.Id}`,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, HIGH),
			Parent = scroll,
		}, {
			Index = i,
			Chosen = isOpen,
			OnPress = function()
				options.OnPick(line.Id, line.Move)
			end,
		})
		local inlay = Make("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, left, 0.5, 0),
			Size = UDim2.fromOffset(40, 40),
			BackgroundColor3 = colors.Ink,
			Parent = row,
		})
		Sign(line.Drawing, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = 36,
			Parent = inlay,
		}, { Paper = "Ivory", Main = colors.Main, Accent = colors.Accent })
		if line.Button then
			local long = #KeyCap.text(line.Button) > 2
			KeyCap.of(line.Button, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0, 6 + KEYS / 2, 0.5, 0),
				Size = UDim2.fromOffset(if long then KEYS - 8 else 26, 24),
				TextSize = if long then Look.Tiny else Look.Small,
				Parent = row,
			})
		end
		Write.fit(row, line.Name, 13, {
			Font = "Display",
			TextSize = Look.Big - 2,
			Position = UDim2.new(0, left + 50, 0.5, if line.Small then -22 else -13),
			Size = UDim2.new(1, -left - 50 - NUMBERS, 0, 26),
		})
		if line.Small then
			Write.fit(row, line.Small, 10, {
				Name = "Does",
				TextSize = Look.Tiny,
				TextColor3 = "Quiet",
				Position = UDim2.new(0, left + 50, 0.5, 4),
				Size = UDim2.new(1, -left - 50 - NUMBERS, 0, 16),
			})
		end
		local function number(text: string, sign: string, right: number)
			Sign(Signs.button(sign), {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -right - 38, 0.5, 0),
				Size = 24,
				Parent = row,
			}, { Paper = "Quiet", Main = "Quiet" })
			Write.line(row, text, {
				Font = "Clock",
				TextSize = Look.Small,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -right, 0.5, 0),
				Size = UDim2.fromOffset(34, 24),
			})
		end
		if line.Damage then
			number(tostring(math.floor(line.Damage + 0.5)), "Punch", 74)
		end
		if line.Cooldown then
			number(tostring(line.Cooldown), "Clock", 6)
		end
		if isOpen then
			details(scroll, line, order + 1)
		end
	end
end

return MoveRows
