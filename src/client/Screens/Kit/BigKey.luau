--!strict
--[[
	BigKey: a button as a picture, so large that nobody has to look for it: a key cap with its letter, a mouse with its left
	button, the four keys one walks with, a stick, or on touch the sign of the button itself. Red and breathing: press it now.
	Pale: not yet. Green with a tick: done. A button that is held fills the frame around it.
]]

local Input = require("../../Control/Input")
local KeyCap = require("./KeyCap")
local Look = require("./Look")
local Make = require("./Make")
local Motion = require("./Motion")
local Sign = require("./Sign")
local Signs = require("../Signs")
local Theme = require("./Theme")

export type State = "Now" | "Later" | "Done"
export type BigKey = {
	Whole: Frame,
	Width: number,
	set: (BigKey, state: State) -> (),
	breathe: (BigKey) -> (), -- every frame
	fill: (BigKey, share: number?) -> (), -- how long it has been held; nil: no frame
}

local WALK: { { Letter: string, Column: number, Row: number } } = {
	{ Letter = "W", Column = 1, Row = 0 },
	{ Letter = "A", Column = 0, Row = 1 },
	{ Letter = "S", Column = 1, Row = 1 },
	{ Letter = "D", Column = 2, Row = 1 },
}
local SHARE_OF_LETTER = 0.66 -- of the cap
local LONG_FROM = 3 -- letters: smaller, or they don't fit
local LIGHT = 4 -- the light edge of a cap
local RING = 7
local GROWS = 0.07 -- of its size, while it breathes
local FACES: { [string]: string } = { Now = "Flag", Later = "Rule", Done = "Mint" }
local INKS: { [string]: string } = { Now = "Ivory", Later = "Quiet", Done = "Ebony" }

local BigKey = {}
BigKey.__index = BigKey

type Painted = { [GuiObject]: { [string]: string } } -- which colour a part has in which state

local function cap(parent: Frame, size: number, at: UDim2): Frame
	local edge = Make("Frame", {
		Name = "Cap",
		Position = at,
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = "Ivory",
		Parent = parent,
	}, { Make("UIStroke", { Color = "Ebony", Thickness = Look.Line }) })
	return Make("Frame", {
		Name = "Face",
		Position = UDim2.fromOffset(LIGHT, LIGHT),
		Size = UDim2.new(1, -2 * LIGHT, 1, -2 * LIGHT),
		BackgroundColor3 = "Rule",
		Parent = edge,
	})
end

local function letter(face: Frame, text: string, size: number): TextLabel
	local label = Make("TextLabel", {
		Name = "Letter",
		Text = text,
		Font = "Display",
		TextSize = math.floor(size * SHARE_OF_LETTER),
		TextScaled = #text >= LONG_FROM,
		Size = UDim2.fromScale(1, 1),
		Parent = face,
	})
	return label
end

local function lettered(self: any, text: string, size: number, at: UDim2)
	local face = cap(self.Whole, size, at)
	self.Faces[face] = FACES
	self.Letters[letter(face, text, size)] = INKS
end

local function mouse(self: any, size: number)
	local wide, cord = math.floor(size * 0.7), math.floor(size * 0.12)
	local function round(): UICorner
		return Make("UICorner", { CornerRadius = UDim.new(0, math.floor(size * 0.2)) })
	end
	Make("Frame", {
		Name = "Cord",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(math.max(3, math.floor(size * 0.07)), cord),
		BackgroundColor3 = "Ivory",
		Parent = self.Whole,
	})
	local body = Make("Frame", {
		Name = "Mouse",
		Position = UDim2.fromOffset((size - wide) / 2, cord),
		Size = UDim2.fromOffset(wide, size - cord),
		BackgroundColor3 = "Ivory",
		Parent = self.Whole,
	}, { round(), Make("UIStroke", { Color = "Ebony", Thickness = Look.Line }) })
	local button = math.floor(size * 0.46)
	local left = Make("Frame", {
		Name = "Left",
		Size = UDim2.new(0.5, -1, 0, button),
		BackgroundColor3 = "Rule",
		Parent = body,
	}, { round() })
	self.Faces[left] = FACES
	Make("Frame", { -- between the two buttons, and under them
		Position = UDim2.new(0.5, -1, 0, 0),
		Size = UDim2.fromOffset(3, button),
		BackgroundColor3 = "Ebony",
		Parent = body,
	})
	Make("Frame", {
		Position = UDim2.fromOffset(0, button),
		Size = UDim2.new(1, 0, 0, 3),
		BackgroundColor3 = "Ebony",
		Parent = body,
	})
	Make("Frame", {
		Name = "Wheel",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, math.floor(button * 0.3)),
		Size = UDim2.fromOffset(math.max(6, math.floor(size * 0.11)), math.floor(button * 0.45)),
		BackgroundColor3 = "Ebony",
		Parent = body,
	})
end

-- Round, like the one under the thumb, pushed forward.
local function stick(self: any, size: number)
	local function disc(name: string, parent: Instance, share: number, y: number, color: string): Frame
		return Make("Frame", {
			Name = name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, y),
			Size = UDim2.fromScale(share, share),
			BackgroundColor3 = color,
			Parent = parent,
		}, {
			Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Make("UIStroke", { Color = "Ebony", Thickness = Look.Line }),
		})
	end
	local base = disc("Base", self.Whole, 1, 0.5, "Ivory")
	self.Faces[disc("Knob", base, 0.56, 0.36, "Rule")] = FACES
end

local function drawn(self: any, drawing: string, size: number, inks: Sign.Inks)
	local face = cap(self.Whole, size, UDim2.new())
	self.Faces[face] = FACES
	Sign(drawing, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = math.floor((size - 2 * LIGHT - 6) / 12) * 12,
		Parent = face,
	}, inks)
end

local function ring(self: any)
	local bars: { Frame } = {}
	for i = 1, 4 do
		bars[i] = Make("Frame", { Name = `Ring{i}`, BackgroundColor3 = "Brass", Visible = false, Parent = self.Whole })
	end
	return bars
end

-- sign: the drawing on that button, for a device without letters.
function BigKey.new(button: string, size: number, sign: string, props: { [string]: any }): BigKey
	local device, text = Input.device(), KeyCap.text(button)
	local isWalk = button == "Move" and device == "Mouse"
	local key = math.floor(size * 0.5) - 1 -- of the four one walks with
	local width = if isWalk then key * 3 + 4 else size
	props.Name = "BigKey"
	props.Size = UDim2.fromOffset(width, size)
	local self: any = setmetatable({
		Whole = Make("Frame", props),
		Width = width,
		Size = size,
		State = "",
		Faces = {} :: Painted,
		Letters = {} :: Painted,
	}, BigKey)
	self.Scale = Make("UIScale", { Parent = self.Whole })
	if isWalk then
		for _, one in WALK do
			lettered(self, one.Letter, key, UDim2.fromOffset(one.Column * (key + 2), one.Row * (key + 2)))
		end
	elseif button == "Move" then
		stick(self, size)
	elseif button == "M1" and device == "Mouse" then
		mouse(self, size)
	elseif KeyCap.drawing(text) then
		drawn(self, KeyCap.drawing(text) :: string, size, { Paper = "Ebony", Main = "Ivory" })
	elseif text == "" then
		drawn(self, sign, size, { Paper = "Ivory", Main = "Ebony" })
	else
		lettered(self, text, size, UDim2.new())
	end
	self.Ring = ring(self)
	self.Tick = Sign(Signs.button("Tick"), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = math.floor(size * 0.8 / 12) * 12,
		ZIndex = 5,
		Visible = false,
		Parent = self.Whole,
	}, { Paper = "Ebony" })
	self:set("Later")
	return self
end

function BigKey.set(self: any, state: State)
	if self.State == state then
		return
	end
	self.State = state
	for part, colors in self.Faces :: Painted do
		part.BackgroundColor3 = Theme.color(colors[state])
	end
	for label, colors in self.Letters :: Painted do
		(label :: any).TextColor3 = Theme.color(colors[state])
		label.Visible = state ~= "Done"
	end
	self.Tick.Visible = state == "Done"
	self.Scale.Scale = 1
end

function BigKey.breathe(self: any)
	if self.State == "Now" then
		self.Scale.Scale = 1 + GROWS * Motion.breath()
	end
end

-- Round the key from the upper left corner on, one side after the other.
function BigKey.fill(self: any, share: number?)
	local size = self.Size
	local long = size + 2 * RING
	for i, bar in self.Ring :: { Frame } do
		local part = if share then math.clamp(share * 4 - i + 1, 0, 1) else 0
		bar.Visible = part > 0
		local run = long * part
		if i == 1 then
			bar.Position, bar.Size = UDim2.fromOffset(-RING, -RING), UDim2.fromOffset(run, RING)
		elseif i == 2 then
			bar.Position, bar.Size = UDim2.fromOffset(size, -RING), UDim2.fromOffset(RING, run)
		elseif i == 3 then
			bar.Position, bar.Size = UDim2.fromOffset(size + RING - run, size), UDim2.fromOffset(run, RING)
		else
			bar.Position, bar.Size = UDim2.fromOffset(-RING, size + RING - run), UDim2.fromOffset(RING, run)
		end
	end
end

return BigKey
