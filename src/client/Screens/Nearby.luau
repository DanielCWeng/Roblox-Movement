--!strict
--[[
	Nearby: the small offer beside somebody one could shake hands with or join in an emote. client/Modes/NearbySystem says
	who that is and listens to the key: tap to join, hold to ask. Here it is only drawn; on touch there are two tiles.
]]

local Bodies = require("../Bodies")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Input = require("../Control/Input")
local KeyCap = require("./Kit/KeyCap")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Now = require("./Shared/Now")
local Players = game:GetService("Players")
local Shape = require("./Kit/Shape")
local Tile = require("./Kit/Tile")
local Words = require("./Words")
local Write = require("./Kit/Write")

local TILE_WIDTH = 128
local LINE = 26

local Nearby = { Order = Look.Layers.Hud }

local function around(): { Duel: number?, Join: number? }
	return (ClientState.State :: any).Nearby or {}
end

function Nearby.Shows(now: Now.Now): boolean
	return now.Phase == "Playing"
		and now.HasBody
		and not now.Card
		and not now.InScene
		and not now.InDuel
		and not now.InBay
		and (Input.device() == "Touch" or KeyCap.text("Interact") ~= "") -- a gamepad asks in the list of players
		and now.Page == nil
end

local function touchTiles(root: Frame, shape: Shape.Shape): (number) -> ()
	local y = if shape.Portrait then 0.48 else 0.58
	local function tile(id: string, text: string, sign: string, side: number, press: () -> ()): Tile.Tile
		return Tile.new({
			Parent = root,
			Name = id,
			Text = text,
			Sign = sign,
			TextSize = Look.Small,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, side * (TILE_WIDTH / 2 + 5), y, 0),
			Size = UDim2.fromOffset(TILE_WIDTH, Look.TileHeight),
			OnPress = press,
		})
	end
	local duel = tile("AskDuel", Words.Duel, "Duel", -1, function()
		ClientState.ask("Duel", around().Duel)
	end)
	local join = tile("JoinIn", Words.JoinIn, "Emotes", 1, function()
		ClientState.ask("JoinEmote", around().Join)
	end)
	return function()
		duel.Button.Visible = around().Duel ~= nil
		join.Button.Visible = around().Join ~= nil
	end
end

function Nearby.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	if shape.Touch then
		return touchTiles(root, shape)
	end
	local board = Make("BillboardGui", {
		Name = "Offer",
		Size = UDim2.fromOffset(150 * shape.Factor, (2 * LINE + 4) * shape.Factor),
		StudsOffsetWorldSpace = Vector3.new(0, 0.6, 0),
		SizeOffset = Vector2.new(0.75, 0),
		LightInfluence = 0,
		AlwaysOnTop = true,
		Enabled = false,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
	maid:Add(board)
	local inner = Make("Frame", {
		Size = UDim2.fromScale(1 / shape.Factor, 1 / shape.Factor),
		Parent = board,
	}, { Make("UIScale", { Scale = shape.Factor }) })
	local function line(text: string): Frame
		local frame = Make("Frame", { Name = "Offer", Size = UDim2.new(1, 0, 0, LINE), Parent = inner })
		local cap = KeyCap.of("Interact", { Position = UDim2.fromOffset(2, 2), Parent = frame })
		local left = if cap then cap.Size.X.Offset + 10 else 4
		Write.over(frame, text, {
			TextSize = Look.Small,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(left, 0),
			Size = UDim2.new(1, -left, 1, 0),
		})
		return frame
	end
	local join, duel = line(Words.JoinIn), line(Words.HoldForDuel)
	return function()
		local near = around()
		local player = if near.Duel then Players:GetPlayerByUserId(near.Duel) else nil
		local model = player and player.Character
		local body = if near.Join then Bodies.get(near.Join) else nil
		local target = if body then body.Root else model and model.PrimaryPart
		board.Enabled = target ~= nil
		if target then
			board.Adornee = target
			join.Visible = near.Join ~= nil
			duel.Visible = near.Duel ~= nil
			duel.Position = UDim2.fromOffset(0, if join.Visible then LINE + 4 else 0)
		end
	end
end

return Nearby
