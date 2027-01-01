--!strict
--[[
	KnockoutCard: you have been knocked out. By whom, what you say to that, how close it was, what hurt most, one useful
	sentence, and three ways on. The big one, "Get even" if somebody did it, comes by itself after three seconds; Change and
	Watch stop that clock. Behind it the camera goes slowly round the place.
]]

local Box = require("./Kit/Box")
local Camera = require("../View/Camera")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Bodies = require("../Bodies")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local Focus = require("./Kit/Focus")
local Ask = require("./Shared/Ask")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local Outfits = require("../Model/Outfits")
local Pages = require("./Kit/Pages")
local People = require("./Shared/People")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local Signs = require("./Signs")
local Sign = require("./Kit/Sign")
local Tile = require("./Kit/Tile")
local Words = require("./Words")
local Write = require("./Kit/Write")

local SPAWN = Config.Game.Spawn
local CAMERA = "Knockout"
local CLOSE = 35 -- health the winner had left: up to here it was close
local ORBIT = { Distance = 15, Height = 6, DegreesPerSecond = 7, EaseSeconds = 0.8 }

local OWN_WORDS = 0.3 -- how often it is the character's own line

local KnockoutCard = { Order = Look.Layers.Cards, Holds = true }

local fell: { At: Vector3, Since: number, From: CFrame }? = nil
local lastWords = Words.LastWords[1]
local random = Random.new()

local function sayTo(body: ClientTypes.Body)
	local own = body.Character.Lines.Knockout
	if own and random:NextNumber() < OWN_WORDS then
		lastWords = Outfits.words(body, own)
		return
	end
	-- Any but the one of last time.
	local before = table.find(Words.LastWords, lastWords) or 0
	lastWords = Words.LastWords[(before + random:NextInteger(0, #Words.LastWords - 2)) % #Words.LastWords + 1]
end

function KnockoutCard.Shows(now: Now.Now): boolean
	return now.Phase == "KnockedOut" and not now.InScene and now.Page == nil
end

function KnockoutCard.start()
	local last = Vector3.zero
	Events.KnockoutSeen:Connect(function(knockout)
		local own = Bodies.mine()
		if own and knockout.Victim == own.Id then
			last = own.Root.Position
			sayTo(own)
		end
	end)
	-- The camera circles as long as nobody else wants it; the body is gone or about to be.
	game:GetService("RunService").RenderStepped:Connect(function()
		local wanted = Now.State.Phase == "KnockedOut" and not Now.State.InScene and Now.State.PageKind ~= "Whole"
		if wanted and not fell and not Camera.isTaken() then
			Camera.take(CAMERA)
			fell = { At = last, Since = os.clock(), From = workspace.CurrentCamera.CFrame }
		elseif not wanted and fell then
			fell = nil
			Camera.give(CAMERA, 0)
		end
		if fell then
			local age = os.clock() - fell.Since
			local angle = math.rad(age * ORBIT.DegreesPerSecond)
				+ math.atan2(fell.From.LookVector.X, fell.From.LookVector.Z)
			local eye = fell.At
				- Vector3.new(math.sin(angle), 0, math.cos(angle)) * ORBIT.Distance
				+ Vector3.new(0, ORBIT.Height, 0)
			local goal = CFrame.lookAt(eye, fell.At)
			local share = math.min(age / ORBIT.EaseSeconds, 1)
			workspace.CurrentCamera.CFrame = fell.From:Lerp(goal, share * share * (3 - 2 * share))
		end
	end)
end

local function hurt(face: Frame, moves: { { Name: string, Damage: number } }, top: number)
	local most = 1
	for _, move in moves do
		most = math.max(most, move.Damage)
	end
	for i, move in moves do
		local row = Make("Frame", {
			Name = `Hurt{i}`,
			Position = UDim2.fromOffset(16, top + (i - 1) * 30),
			Size = UDim2.new(1, -32, 0, 28),
			Parent = face,
		})
		Make("Frame", {
			Name = "Share",
			Position = UDim2.fromOffset(0, 2),
			Size = UDim2.new(move.Damage / most * 0.86, 0, 0, 24),
			BackgroundColor3 = "Rule",
			Parent = row,
		})
		Write.line(
			row,
			move.Name,
			{ TextSize = Look.Small, Position = UDim2.fromOffset(8, 2), Size = UDim2.new(0.8, 0, 0, 24) }
		)
		Write.line(row, tostring(math.floor(move.Damage + 0.5)), {
			Font = "Clock",
			TextSize = Look.Body,
			TextXAlignment = Enum.TextXAlignment.Right,
			Position = UDim2.fromOffset(0, 2),
			Size = UDim2.new(1, -4, 0, 24),
		})
	end
end

function KnockoutCard.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local card: Frame? = nil
	local clock: Frame? = nil
	local again: Tile.Tile? = nil
	local drawnFor: any = nil
	local asked = false

	local function clear()
		if card then
			Focus.release(root)
			card:Destroy()
			card = nil
		end
	end

	local function ask(name: string, value: any?)
		asked = true
		Ask(name, value, { "Phase", "Watching" }, function()
			asked = false
		end)
	end

	local function draw(knockout: any)
		clear()
		local narrow = shape.Compact and not shape.Portrait
		local width = if narrow then Look.CardCompact else math.min(440, shape.Width - 24)
		local lines = knockout.Moves or {}
		local head = if narrow then 64 else 120
		local tipHeight = if knockout.Tip then 44 else 0
		local height = head + (if #lines > 0 then #lines * 30 + 8 else 0) + tipHeight + Look.MainHeight + 34
		local face, whole = Sheet({
			Name = "Card",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, if shape.Portrait then -40 else -math.max(10, shape.Height * 0.05)),
			Size = UDim2.fromOffset(width, height),
			Parent = root,
		})
		card = whole
		-- The result, stamped at the corner like on a scoresheet.
		local stamp = Box({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 12),
			Size = UDim2.fromOffset(if narrow then 74 else 96, if narrow then 40 else 52),
			Rotation = 4,
			Parent = face,
		}, { Face = "Flag", Shadow = 0 })
		Write.line(stamp, Words.KnockedOut, {
			Font = "Display",
			TextSize = if narrow then 28 else 38,
			TextColor3 = "Ivory",
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
		})
		-- Partners have a name but no player's id.
		local by = if knockout.By then People.called(knockout.By, knockout.ByName) else knockout.ByName
		local onward = if by then Words.GetEven else Words.Again
		Write.fit(face, if by then Words.takenBy(by) else Words.Alone, 17, {
			Font = "Display",
			TextSize = if narrow then 24 else Look.Title,
			Position = UDim2.fromOffset(16, if narrow then 8 else 14),
			Size = UDim2.new(1, -140, 0, 38),
		})
		local left = if by then knockout.Left else nil
		local isClose = left ~= nil and left <= CLOSE
		Write.line(face, if left then Words.leftWith(left, isClose) else Words.WhatHurt, {
			Name = "Left",
			TextSize = if isClose then Look.Body else Look.Small,
			TextColor3 = if isClose then "Flag" else "Quiet",
			Position = UDim2.fromOffset(16, head - 28),
			Size = UDim2.new(1, -140, 0, 22),
			Visible = (left ~= nil or #lines > 0) and (isClose or not narrow),
		})
		Write.fit(face, lastWords, 12, {
			Font = "Display",
			TextSize = if narrow then 17 else 21,
			Position = UDim2.fromOffset(16, if narrow then 38 else 62),
			Size = UDim2.new(1, if narrow then -110 else -32, 0, if narrow then 22 else 28),
			Visible = not (narrow and isClose), -- a phone has room for one of the two
		})
		hurt(face, lines, head)
		if knockout.Tip then
			local top = head + #lines * 30 + 4
			Sign(Signs.button("Lesson"), {
				Position = UDim2.fromOffset(14, top + 6),
				Size = 24,
				Parent = face,
			}, { Main = "Brass" })
			Write.text(face, knockout.Tip, {
				TextSize = Look.Small,
				Position = UDim2.fromOffset(48, top),
				Size = UDim2.new(1, -64, 0, 40),
				AutomaticSize = Enum.AutomaticSize.None,
				TextYAlignment = Enum.TextYAlignment.Center,
			})
		end
		local quarter = (width - 6 - 32 - 2 * Look.Gap) / 4
		local bottom = UDim2.new(0, 16, 1, -14)
		local somebody = People.watchable(knockout.By)
		Tile.new({
			Parent = face,
			Text = Words.Watch,
			Reason = if somebody then nil else "",
			AnchorPoint = Vector2.new(0, 1),
			Position = bottom,
			Size = UDim2.fromOffset(quarter, Look.MainHeight),
			OnPress = function()
				ask("Watch", somebody)
			end,
		})
		Tile.new({
			Parent = face,
			Text = Words.ChangeCharacter,
			Lines = 2,
			AnchorPoint = Vector2.new(0, 1),
			Position = bottom + UDim2.fromOffset(quarter + Look.Gap, 0),
			Size = UDim2.fromOffset(quarter, Look.MainHeight),
			OnPress = function()
				Pages.open("Characters")
			end,
		})
		local main = Tile.new({
			Parent = face,
			Text = onward,
			Main = true,
			TextSize = Look.Title,
			AnchorPoint = Vector2.new(0, 1),
			Position = bottom + UDim2.fromOffset(2 * (quarter + Look.Gap), 0),
			Size = UDim2.fromOffset(2 * quarter, Look.MainHeight),
			OnPress = function()
				ask("Again")
			end,
		})
		again = main
		clock = Make("Frame", {
			Name = "Clock",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(0, 0, 0, 5),
			BackgroundColor3 = "Ebony",
			Parent = main.Face,
		})
		Motion.enter(whole, 0, Look.SlideFrom)
		Focus.claim(root, onward)
	end

	maid:Add(clear)
	return function()
		local knockout = ClientState.State.Knockout
		if knockout ~= drawnFor then
			drawnFor = knockout
			clear()
			if knockout then
				draw(knockout)
			end
		end
		if knockout and again and clock then
			local left = knockout.ReadyAt - workspace:GetServerTimeNow()
			local first = left - (SPAWN.RespawnSeconds - SPAWN.MinSeconds)
			if (first > 0 or asked) ~= (again :: any).Waits then
				(again :: any).Waits = first > 0 or asked
				if first > 0 or asked then
					again:set({ Reason = "" })
				else
					again:allow()
				end
			end
			clock.Size = UDim2.new(1 - math.clamp(left / SPAWN.RespawnSeconds, 0, 1), 0, 0, 5)
		end
	end
end

return KnockoutCard
