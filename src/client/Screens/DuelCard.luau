--!strict
--[[
	DuelCard: somebody wants a duel: a card at the edge that waits fifteen seconds, never in the middle, never taking the
	mouse. And the other way round: whom you are waiting for, with a way out.
]]

local Answer = require("./Shared/Answer")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Combat = require("./Shared/Combat")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Emblem = require("./Shared/Emblem")
local KeyCap = require("./Kit/KeyCap")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Muted = require("./Shared/Muted")
local Now = require("./Shared/Now")
local People = require("./Shared/People")
local Rival = require("./Shared/Rival")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local Sounds = require("../Sound/Sounds")
local Tile = require("./Kit/Tile")
local TopPlace = require("./Shared/TopPlace")
local Words = require("./Words")
local Write = require("./Kit/Write")

local WIDTH = 300
local HEAD = 58
local HIGH = HEAD + Look.TileHeight + 26

local DuelCard = { Order = Look.Layers.Strips, Top = HIGH + 6 }

local function request(): any
	local oldest = ClientState.State.Requests[1]
	-- In the middle of a fight one doesn't want to read letters.
	return if oldest and not Muted.is(oldest.From) and Combat.left() == 0 then oldest else nil
end

local function asking(): any
	local duel = ClientState.State.Duel
	return if duel and (duel.Stage == "Asked" or duel.Stage == "Waiting") then duel else nil
end

function DuelCard.Shows(now: Now.Now): boolean
	return now.Phase == "Playing"
		and not now.InScene
		and not now.InDuel
		and now.Page == nil
		and (asking() ~= nil or request() ~= nil)
end

local function characterOf(userId: number): string?
	for _, row in ClientState.State.Players do
		if row.UserId == userId then
			return row.Character
		end
	end
	return nil
end

function DuelCard.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local whole: Frame? = nil
	local clock: Frame? = nil
	local known: any = nil
	local stopListening: (() -> ())? = nil

	local function clear()
		if stopListening then
			stopListening()
			stopListening = nil
		end
		if whole then
			whole:Destroy()
			whole = nil
		end
	end
	maid:Add(clear)

	local function sheet(): Frame
		local props: { [string]: any }
		local width: number
		if shape.Compact then
			props, width = TopPlace.of(shape, WIDTH)
		else
			props, width = { Position = UDim2.new(0, Look.Margin, 0.3, 0) }, WIDTH
		end
		props.Name = "Card"
		props.Size = UDim2.fromOffset(width, HIGH)
		props.Parent = root
		local face, made = Sheet(props)
		whole = made
		Motion.enter(made, if shape.Compact then 0 else -WIDTH, if shape.Compact then -HIGH else 0)
		clock = Make("Frame", {
			Name = "Clock",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 5),
			BackgroundColor3 = "Brass",
			Parent = face,
		})
		return face
	end

	local function words(face: Frame, character: string?, big: string, small: string)
		local emblem = Emblem(character, 42, { Position = UDim2.fromOffset(10, 9), Parent = face })
		local left = if emblem then 62 else 14
		Write.fit(face, big, 13, {
			Font = "Display",
			TextSize = Look.Big,
			Position = UDim2.fromOffset(left, 6),
			Size = UDim2.new(1, -left - 10, 0, 28),
		})
		Write.fit(face, small, 11, {
			TextSize = Look.Small,
			TextColor3 = "Quiet",
			Position = UDim2.fromOffset(left, 33),
			Size = UDim2.new(1, -left - 10, 0, 20),
		})
	end

	local function tile(
		face: Frame,
		text: string,
		key: string,
		share: number,
		from: number,
		press: () -> (),
		main: boolean
	)
		local made = Tile.new({
			Parent = face,
			Text = text,
			Color = if main then "Brass" else nil,
			Position = UDim2.new(from, if from == 0 then 10 else 4, 0, HEAD + 4),
			Size = UDim2.new(share, -14, 0, Look.TileHeight),
			OnPress = press,
		})
		-- Not for the D-pad to walk on: its arrows answer.
		made.Button.Selectable = false
		KeyCap.new(key, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(4, 2), Parent = made.Face })
	end

	local function answer(yes: boolean)
		Sounds.play(if yes then "Choose" else "Press")
		ClientState.ask("DuelAnswer", yes)
		known = nil
		clear()
	end

	local function drawRequest(from: any)
		local face = sheet()
		words(face, characterOf(from.From), People.called(from.From, from.Name), `{Words.WantsDuel}  ·  {from.Rating}`)
		local yes, no = Answer.keys()
		tile(face, Words.ShakeHands, yes, 0.56, 0, function()
			answer(true)
		end, true)
		tile(face, Words.NotNow, no, 0.44, 0.56, function()
			answer(false)
		end, false)
		stopListening = Answer.listen("Duel", root, function()
			answer(true)
		end, function()
			answer(false)
		end)
		Sounds.play("Ready")
	end

	local function takeBack()
		Sounds.play("Press")
		ClientState.ask("DuelCancel")
	end

	local function drawAsking(duel: any)
		local face = sheet()
		local waits = duel.Stage == "Waiting"
		words(
			face,
			characterOf(duel.Opponent),
			if waits then Rival.name() else Words.waitingFor(Rival.name()),
			if waits then Words.WaitForBoard else Words.WaitForAnswer
		)
		local _, no = Answer.keys()
		tile(face, Words.TakeBack, no, 1, 0, takeBack, false)
		stopListening = Answer.listen("Duel", root, nil, takeBack)
	end

	return function()
		local mine, theirs = asking(), request()
		local wanted: any = if mine then `{mine.Id}{mine.Stage}` elseif theirs then theirs.From else nil
		if wanted ~= known then
			known = wanted
			clear()
			if mine then
				drawAsking(mine)
			elseif theirs then
				drawRequest(theirs)
			end
		end
		local current = mine or theirs
		if clock and current then
			local left = (current.EndsAt - workspace:GetServerTimeNow()) / Config.Game.Duel.RequestSeconds
			clock.Visible = not (mine and mine.Stage == "Waiting")
			clock.Size = UDim2.new(math.clamp(left, 0, 1), 0, 0, 5)
		end
	end
end

return DuelCard
