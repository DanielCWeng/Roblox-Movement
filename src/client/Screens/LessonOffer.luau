--!strict
--[[
	LessonOffer: one question at the top for whoever plays a character for the first time: do you want to learn them? It goes
	by itself, or with the first blow: whoever is already hitting somebody would rather find out by themselves.
]]

local Answer = require("./Shared/Answer")
local Bodies = require("../Bodies")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local KeyCap = require("./Kit/KeyCap")
local Look = require("./Kit/Look")
local Motion = require("./Kit/Motion")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Now = require("./Shared/Now")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local Sounds = require("../Sound/Sounds")
local Tile = require("./Kit/Tile")
local TopPlace = require("./Shared/TopPlace")
local Words = require("./Words")
local Write = require("./Kit/Write")

local WIDE, HIGH = 660, 72
local NARROW = 440
local PAD = 12
local YES, NO, NO_NARROW = 138, 116, 48 -- wide
local APART = 14

local LessonOffer = { Order = Look.Layers.Strips, Top = HIGH + 6 }

local offeredUntil = 0
local offered = "" -- whose lesson

local function isOffered(): boolean
	return os.clock() < offeredUntil and ClientState.State.Tutorial == nil
end

function LessonOffer.Shows(now: Now.Now): boolean
	return now.Phase == "Playing" and not now.InScene and not now.InDuel and now.Page == nil and isOffered()
end

function LessonOffer.start()
	ClientState.Toast:Connect(function(kind, data)
		if kind == "Offer" then
			offeredUntil, offered = os.clock() + Config.Game.Tutorial.OfferSeconds, data.Character
		end
	end)
	ClientState.Changed:Connect(function(field)
		if field == "Tutorial" then
			offeredUntil = 0
		end
	end)
	Events.HitSeen:Connect(function(hit)
		local own = Bodies.mine()
		if own and hit.Attacker == own.Id then
			offeredUntil = 0
		end
	end)
end

function LessonOffer.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local props, width = TopPlace.of(shape, WIDE)
	local narrow = width < NARROW
	local no = if narrow then NO_NARROW else NO
	props.Name = "LessonOffer"
	props.Size = UDim2.fromOffset(width, HIGH)
	props.Parent = root
	local face, whole = Sheet(props)
	local line = Write.text(face, "", {
		Name = "OfferLine",
		TextSize = if shape.Compact then Look.Tiny + 1 else Look.Body,
		TextYAlignment = Enum.TextYAlignment.Center,
		AutomaticSize = Enum.AutomaticSize.None,
		Position = UDim2.fromOffset(PAD, 0),
		Size = UDim2.new(1, -PAD * 2 - YES - no - 2 * APART, 1, 0),
	})
	local function tile(tileProps: Tile.Props, cap: string)
		tileProps.Parent = face
		tileProps.AnchorPoint = Vector2.new(1, 0.5)
		local made = Tile.new(tileProps)
		made.Button.Selectable = false
		KeyCap.new(cap, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(4, 2), Parent = made.Face })
	end
	local function accept()
		Sounds.play("Choose")
		ClientState.ask("Learn", offered) -- the line stays until it begins: the server may say "not now"
	end
	local function decline()
		Sounds.play("Press")
		offeredUntil = 0
	end
	local yesKey, noKey = Answer.keys()
	tile({
		Name = "LearnNow",
		Text = Words.ShowMe,
		TextSize = Look.Small,
		Color = "Brass",
		Position = UDim2.new(1, -PAD - no - APART, 0.5, 0),
		Size = UDim2.fromOffset(YES, Look.TileHeight),
		OnPress = accept,
	}, yesKey)
	tile({
		Name = "NotNow",
		Text = if narrow then nil else Words.NotNowLesson,
		Sign = if narrow then "Close" else nil,
		TextSize = Look.Small,
		Position = UDim2.new(1, -PAD, 0.5, 0),
		Size = UDim2.fromOffset(no, Look.TileHeight),
		OnPress = decline,
	}, noKey)
	maid:Add(Answer.listen("LessonOffer", root, accept, decline))

	local drawn = 0
	return function()
		if drawn ~= offeredUntil and isOffered() then
			drawn = offeredUntil
			line.Text = Words.newTo(Names.text(Characters.get(offered).Name))
			Motion.enter(whole, 0, -HIGH)
		end
	end
end

return LessonOffer
