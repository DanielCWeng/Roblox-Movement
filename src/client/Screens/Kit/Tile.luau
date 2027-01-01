--!strict
--[[
	Tile: the one button of the whole interface: a wooden tile. Pointed at it rises, pressed it sinks, chosen it is brass
	with a second line, impossible it lies flat and says why.
		Tile.new({ Parent = foot, Text = "Fight", Main = true, OnPress = function() ... end })
]]

local GuiService = game:GetService("GuiService")

local Input = require("../../Control/Input")
local KeyCap = require("./KeyCap")
local Look = require("./Look")
local Make = require("./Make")
local Motion = require("./Motion")
local Sign = require("./Sign")
local Signs = require("../Signs")
local Sounds = require("../../Sound/Sounds")
local Theme = require("./Theme")

export type Props = {
	Parent: Instance?,
	Name: string?, -- what tests and the focus know it by; the text if there is one
	Text: string?,
	Note: string?, -- a small second line
	Sign: string?, -- of Signs/Buttons or Signs/Pieces
	Drawing: string?, -- any other drawing
	Inks: Sign.Inks?,
	SignSize: number?,
	Key: string?, -- a button of Control/Input
	Size: UDim2?,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	LayoutOrder: number?,
	Main: boolean?, -- the brass one
	Color: Theme.Tint?,
	Stacked: boolean?, -- the sign above the text
	Align: string?, -- "Left", "Center"
	TextSize: number?,
	Lines: number?, -- how many the text may take; one if nothing is said
	Font: string?,
	Chosen: boolean?,
	Reason: string?, -- why not
	Sound: string?,
	OnPress: (() -> ())?,
	OnPoint: ((boolean) -> ())?, -- pointed at, by mouse, finger or gamepad
}

export type Tile = {
	Button: TextButton,
	Face: Frame, -- put more on it if you like
	Block: Frame, -- all of it but the shadow
	Label: TextLabel?,
	Note: TextLabel?,
	set: (Tile, change: { Text: string?, Note: string?, Chosen: boolean?, Reason: string? }) -> (),
	allow: (Tile) -> (), -- takes the reason away
	refuse: (Tile) -> (),
}

local Tile = {}
Tile.__index = Tile

local FACE_AT = UDim2.fromOffset(0, 0)

local function edgeOf(color: string): string?
	return if color == "Maple" then "MapleEdge" elseif color == "Brass" then "BrassEdge" else nil
end

function Tile._paint(self: any)
	local flat = self.Reason ~= nil
	local color = if self.Chosen then "Brass" elseif flat then "Rule" else self.Color
	self.Face.BackgroundColor3 = Theme.color(color)
	self.Light.BackgroundColor3 = Theme.color(edgeOf(color) or color)
	self.Light.Visible = not flat
	self.Shadow.Visible = not flat
	self.Inner.Visible = self.Chosen
	local ink = if flat then "Quiet" else Theme.inkOn(color)
	if self.Label then
		self.Label.TextColor3 = Theme.color(ink)
	end
	if self.Note then
		self.Note.Text = self.Reason or self.NoteText or ""
		self.Note.Visible = self.Note.Text ~= ""
		self.Note.TextColor3 = Theme.color(if ink == "Ebony" then "Quiet" else ink)
		if self.Chosen and not flat then
			self.Note.TextColor3 = Theme.color("Ebony")
		end
	end
	self:_move()
end

function Tile._move(self: any)
	local down = if self.Reason then 0 elseif self.Pressed then Look.Sink elseif self.Pointed then -Look.Rise else 0
	self.Block.Position = UDim2.fromOffset(down, down)
	self.Shadow.Visible = not self.Reason and not self.Pressed
end

function Tile.set(self: any, change: { Text: string?, Note: string?, Chosen: boolean?, Reason: string? })
	if change.Text and self.Label then
		self.Label.Text = change.Text
	end
	self.NoteText = change.Note or self.NoteText
	if change.Chosen ~= nil then
		self.Chosen = change.Chosen
	end
	self.Reason = change.Reason or self.Reason
	self:_paint()
end

function Tile.allow(self: any)
	self.Reason = nil
	self:_paint()
end

function Tile.refuse(self: any)
	Sounds.play("Refused")
	Motion.shake(self.Block, FACE_AT)
end

-- Sign, words and key, side by side or one above the other.
local function fill(self: any, props: Props)
	local face = self.Face
	local signSize = props.SignSize or (if props.Stacked then 36 else 24)
	local drawing = props.Drawing or (props.Sign and Signs.button(props.Sign))
	local sized = props.TextSize or (if props.Font == "Display" then Look.Big else Look.Body)
	local left = 10
	if drawing then
		local at = if props.Stacked
			then UDim2.new(0.5, 0, 0.5, if props.Text then -10 else 0)
			else UDim2.new(0, 10, 0.5, 0)
		if not props.Text then
			at = UDim2.fromScale(0.5, 0.5)
		end
		self.Sign = Sign(drawing, {
			AnchorPoint = if props.Stacked or not props.Text then Vector2.new(0.5, 0.5) else Vector2.new(0, 0.5),
			Position = at,
			Size = signSize,
			Parent = face,
		}, props.Inks)
		left += signSize + 8
	end
	if props.Text then
		local align = props.Align or (if drawing and not props.Stacked then "Left" else "Center")
		local under = props.Stacked and drawing ~= nil
		local noted = props.Note ~= nil or (props.Reason ~= nil and props.Reason ~= "")
		if align == "Center" and not (drawing and not props.Stacked) then
			left = 4
		end
		local high = sized * 1.3 * (props.Lines or 1)
		self.Label = Make("TextLabel", {
			Name = "Text",
			Text = props.Text,
			Font = props.Font,
			TextSize = sized,
			TextXAlignment = (Enum.TextXAlignment :: any)[align],
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextWrapped = props.Lines ~= nil,
			Position = if under
				then UDim2.new(0, 4, 1, -30)
				else UDim2.new(0, left, if noted then 0.38 else 0.5, -high / 2),
			Size = if under then UDim2.new(1, -8, 0, 24) else UDim2.new(1, -left - 4, 0, high),
			Parent = face,
		})
		if not under then
			self.Note = Make("TextLabel", {
				Name = "Note",
				TextSize = Look.Tiny,
				TextXAlignment = (Enum.TextXAlignment :: any)[align],
				TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.new(0, left, 0.7, -Look.Tiny * 0.65),
				Size = UDim2.new(1, -left - 4, 0, Look.Tiny * 1.3),
				Visible = noted,
				Parent = face,
			})
		end
	end
	if props.Key then
		KeyCap.of(props.Key, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(4, 2), Parent = face })
	end
end

local function listen(self: any, props: Props)
	local button = self.Button
	local function point(on: boolean)
		if self.Pointed ~= on then
			self.Pointed = on
			self:_move()
			if props.OnPoint then
				props.OnPoint(on)
			end
		end
	end
	local function press(on: boolean)
		self.Pressed = on
		self:_move()
	end
	button.MouseEnter:Connect(function()
		point(true)
	end)
	button.MouseLeave:Connect(function()
		press(false)
		point(GuiService.SelectedObject == button)
	end)
	button.SelectionGained:Connect(function()
		point(true)
	end)
	button.SelectionLost:Connect(function()
		press(false)
		point(false)
	end)
	button.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if
			kind == Enum.UserInputType.MouseButton1
			or kind == Enum.UserInputType.Touch
			or input.KeyCode == Enum.KeyCode.ButtonA
		then
			press(true)
		end
	end)
	button.InputEnded:Connect(function()
		press(false)
		if Input.device() == "Touch" then
			point(false)
		end
	end)
	button.Activated:Connect(function()
		press(false)
		if self.Reason then
			self:refuse()
		elseif props.OnPress then
			Sounds.play(props.Sound or (if props.Main then "Choose" else "Press"))
			props.OnPress()
		end
	end)
end

function Tile.new(props: Props): Tile
	local height = if props.Main then Look.MainHeight else Look.TileHeight
	local button = Make("TextButton", {
		Name = props.Name or props.Text or props.Sign or "Tile",
		Size = props.Size or UDim2.fromOffset(160, height),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		Selectable = true,
	})
	local shadow = Make("Frame", {
		Name = "Shadow",
		Position = UDim2.fromOffset(Look.Shadow, Look.Shadow),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = "Ebony",
		BackgroundTransparency = 1 - Look.ShadowOpacity,
		Parent = button,
	})
	local block = Make("Frame", {
		Name = "Block",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = "Ebony",
		Parent = button,
	})
	local line = Look.Line
	local face = Make("Frame", {
		Name = "Face",
		Position = line,
		Size = UDim2.new(1, -2 * line, 1, -2 * line),
		BackgroundColor3 = "Maple",
		Parent = block,
	})
	local light =
		Make("Frame", { Name = "Light", Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = "MapleEdge", Parent = face })
	local inner = Make("Frame", {
		Name = "Inner",
		Position = 3,
		Size = UDim2.new(1, -6, 1, -6),
		Visible = false,
		Parent = face,
	}, { Make("UIStroke", { Color = "Ebony", Thickness = 1.5 }) })

	local self: any = setmetatable({
		Button = button,
		Face = face,
		Block = block,
		Shadow = shadow,
		Light = light,
		Inner = inner,
		Color = props.Color or (if props.Main then "Brass" else "Maple"),
		Chosen = props.Chosen == true,
		Reason = props.Reason,
		NoteText = props.Note,
		Pointed = false,
		Pressed = false,
	}, Tile)
	if props.Main and not props.Font then
		props.Font = "Display"
	end
	fill(self, props)
	listen(self, props)
	self:_paint()
	button.Parent = props.Parent
	return self
end

return Tile
