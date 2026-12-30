--!strict
--[[
	BoardsSystem: writes on the boards of the map what changes: the lists in the Playing Hall, the three screens and the sign
	in Studio Row, the move list at the Practice Bays. Owner: MAP. Everything comes from ClientState and the client's Events.
]]

local CollectionService = game:GetService("CollectionService")

local Bodies = require("../Bodies")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientState = require("../Modes/ClientState")
local Events = require("../Events")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Regions = require("@game/ReplicatedStorage/Shared/Core/Regions")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Types = require("@game/ReplicatedStorage/Shared/Types")

local PIXELS = 24 -- per stud
local ROWS = 8
local ON_AIR_SECONDS = 4

local TITLES: { [string]: string } = {
	Knockouts = "MOST K.O.S",
	Rating = "DUEL RATING",
	Streak = "LONGEST STREAK",
	Server = "PLAYING NOW",
}

local function canvas(part: BasePart): SurfaceGui
	local old = part:FindFirstChild("List")
	if old then
		old:Destroy()
	end
	return Signs.canvas(part, Enum.NormalId.Front, PIXELS, "List")
end

local function rule(gui: Instance, y: number, paint: string)
	local line = Instance.new("Frame")
	line.BorderSizePixel = 0
	line.BackgroundColor3 = Paint.color(paint)
	line.Position = UDim2.fromScale(0.05, y)
	line.Size = UDim2.new(0.9, 0, 0, 2)
	line.Parent = gui
end

type Line = { Left: string, Right: string, Color: string? }

-- A title and lines of two columns.
local function write(part: BasePart, title: string, lines: { Line }, empty: string)
	local gui = canvas(part)
	Signs.label(gui, title, UDim2.fromScale(0.5, 0.1), UDim2.fromScale(0.9, 0.13), { Color = "Flag-" })
	rule(gui, 0.19, "Walnut")
	if #lines == 0 then
		Signs.label(
			gui,
			empty,
			UDim2.fromScale(0.5, 0.55),
			UDim2.fromScale(0.8, 0.24),
			{ Font = "Text", Lines = 2, Color = "Walnut" }
		)
	end
	for i, line in lines do
		if i > ROWS then
			break
		end
		local y = 0.17 + i * 0.095
		Signs.label(gui, line.Left, UDim2.fromScale(0.42, y), UDim2.fromScale(0.72, 0.08), {
			Font = "Text",
			Align = Enum.TextXAlignment.Left,
			Color = line.Color,
		})
		Signs.label(gui, line.Right, UDim2.fromScale(0.85, y), UDim2.fromScale(0.2, 0.08), {
			Font = "Clock",
			Align = Enum.TextXAlignment.Right,
			Color = line.Color,
		})
	end
end

local function list(part: BasePart)
	local which = part:GetAttribute("List") :: string
	local lines: { Line } = {}
	if which == "Server" then
		local players = table.clone(ClientState.State.Players)
		table.sort(players, function(a, b)
			return a.Knockouts > b.Knockouts
		end)
		for i, row in players do
			table.insert(lines, { Left = `{i}. {row.Name}`, Right = `{row.Knockouts}` })
		end
	else
		for i, row in ClientState.State.Boards[which] or {} :: { { Name: string, Value: number, UserId: number } } do
			table.insert(lines, { Left = `{i}. {row.Name}`, Right = `{row.Value}` })
		end
	end
	write(part, TITLES[which] or which, lines, "This line is still free.")
end

------------------------------------------------------------------------------------------------
-- The moves of the character one is
------------------------------------------------------------------------------------------------

local function moveList(part: BasePart)
	local body = Bodies.mine()
	local character = if body then body.Character else Characters.get(ClientState.State.Character)
	local gui = canvas(part)
	Signs.label(
		gui,
		Names.text(character.Name :: any),
		UDim2.fromScale(0.5, 0.08),
		UDim2.fromScale(0.9, 0.11),
		{ Color = "Flag-" }
	)
	rule(gui, 0.155, "Walnut")
	local function row(index: number, key: string, id: string)
		local move: Types.Move? = character.Moves[id]
		if not move then
			return
		end
		local y = 0.09 + index * 0.158
		Signs.label(gui, key, UDim2.fromScale(0.09, y), UDim2.fromScale(0.1, 0.085), { Color = "Felt" })
		Signs.label(gui, Names.text(move.Name :: any), UDim2.fromScale(0.56, y - 0.02), UDim2.fromScale(0.78, 0.06), {
			Align = Enum.TextXAlignment.Left,
		})
		Signs.label(gui, Names.text(move.Hint :: any), UDim2.fromScale(0.56, y + 0.05), UDim2.fromScale(0.78, 0.07), {
			Font = "Text",
			Lines = 2,
			Color = "Walnut",
			Align = Enum.TextXAlignment.Left,
		})
	end
	for i, id in character.Slots do
		row(i, tostring(i), id)
	end
	row(5, "R", character.Special)
end

------------------------------------------------------------------------------------------------
-- Studio Row
------------------------------------------------------------------------------------------------

local feed: { string } = {}
local onAirUntil = 0

local function screens()
	for _, item in CollectionService:GetTagged("Screen") do
		local part = item :: BasePart
		local words = feed[part:GetAttribute("Screen") :: number]
		local gui = canvas(part)
		gui.LightInfluence = 0
		gui.Brightness = 1.3
		if words then
			Signs.label(
				gui,
				words,
				UDim2.fromScale(0.5, 0.5),
				UDim2.fromScale(0.9, 0.7),
				{ Lines = 3, Color = "Ivory" }
			)
		else
			-- Nothing has happened yet: a test card of our own.
			for i, paint in { "Ivory", "Brass", "Sky", "Mint", "Flag", "Ink+" } do
				local bar = Instance.new("Frame")
				bar.BorderSizePixel = 0
				bar.BackgroundColor3 = Paint.color(paint)
				bar.Position = UDim2.fromScale((i - 1) / 6, 0)
				bar.Size = UDim2.fromScale(1 / 6, 0.74)
				bar.Parent = gui
			end
			Signs.label(
				gui,
				"STARTING SOON",
				UDim2.fromScale(0.5, 0.87),
				UDim2.fromScale(0.8, 0.18),
				{ Color = "Ivory" }
			)
		end
	end
end

local function nameOf(id: number?): string?
	local body = if id then Bodies.get(id) else nil
	if not body then
		return nil
	end
	return if body.Player then body.Player.DisplayName else Names.text(body.Character.Name :: any)
end

local function knockout(what: { [string]: any })
	local victim, by = nameOf(what.Victim), nameOf(what.By)
	if victim then
		table.insert(feed, 1, if by then `{by} takes {victim}` else `{victim} resigns`)
		feed[4] = nil
		screens()
	end
end

local function onAir(on: boolean)
	for _, item in CollectionService:GetTagged("OnAir") do
		local sign = item :: BasePart
		sign.Color = Paint.color(if on then "Flag" else "Ebony")
		sign.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
end

local function hit(blow: { [string]: any })
	local at: Vector3 = blow.At
	if Regions.at(at.X, at.Z) ~= "StudioRow" then
		return
	end
	local dark = os.clock() > onAirUntil
	onAirUntil = os.clock() + ON_AIR_SECONDS
	if dark then
		onAir(true)
		task.spawn(function()
			while os.clock() < onAirUntil do
				task.wait(0.5)
			end
			onAir(false)
		end)
	end
end

local function each(tag: string, draw: (BasePart) -> ())
	for _, item in CollectionService:GetTagged(tag) do
		draw(item :: BasePart)
	end
end

local function keep(tag: string, draw: (BasePart) -> ())
	each(tag, draw)
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(item)
		draw(item :: BasePart)
	end)
end

return {
	Needs = { "BodiesSystem" },
	start = function()
		keep("Board", list)
		keep("MoveList", moveList)
		keep("Screen", screens)
		ClientState.Changed:Connect(function(field)
			if field == "Boards" or field == "Players" then
				each("Board", list)
			elseif field == "Character" then
				each("MoveList", moveList)
			end
		end)
		Events.LocalBodyChanged:Connect(function()
			each("MoveList", moveList)
		end)
		Events.KnockoutSeen:Connect(knockout)
		Events.HitSeen:Connect(hit)
	end,
}
