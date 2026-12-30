--!strict
-- KeyCap: the little ivory key that says which button does it, in the language of the device in use. Nothing on touch.

local Input = require("../../Control/Input")
local Look = require("./Look")
local Make = require("./Make")
local Sign = require("./Sign")
local Signs = require("../Signs")
local Words = require("../Words")

local LEAST_PAD = 24 -- pixels; smaller, and nobody sees which arm is meant

local KeyCap = {}

function KeyCap.text(button: string): string
	return Input.label(button)
end

-- For a sentence: on touch it is what stands on the button.
function KeyCap.name(button: string): string
	local label = KeyCap.text(button)
	return if label == "" then Words.Touch[button] or button else label
end

-- Texts of the character files name the keys of a keyboard ("press G again"): here they get the ones of this device.
function KeyCap.spell(text: string): string
	for key, button in Words.KeysInTexts do
		for _, before in { "press ", "Press ", "USES " } do
			text = string.gsub(text, `{before}{key}%f[%W]`, before .. KeyCap.name(button))
		end
	end
	return text
end

-- The drawing of a key that has no letter: the D-pad.
function KeyCap.drawing(text: string): string?
	return Signs.find("Pad", text)
end

function KeyCap.new(text: string, props: { [string]: any }): Frame?
	if text == "" then
		return nil
	end
	props.Name = "Key"
	props.BackgroundColor3 = "Ivory"
	props.Size = props.Size or UDim2.fromOffset(if #text > 1 then 12 + #text * 8 else 22, 22)
	local size = props.TextSize or Look.Small
	props.TextSize = nil
	local edge = Make("UIStroke", { Color = "Ebony", Thickness = Look.ThinLine })
	local drawing = KeyCap.drawing(text)
	if drawing then
		local side = math.max(LEAST_PAD, props.Size.Y.Offset)
		props.Size = UDim2.fromOffset(side, side)
		local cap = Make("Frame", props, { edge })
		Sign(drawing, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -4, 1, -4),
			Parent = cap,
		}, { Paper = "Maple", Main = "Ebony" })
		return cap
	end
	return Make("Frame", props, {
		edge,
		Make("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			Text = text,
			TextSize = size,
		}),
	})
end

function KeyCap.of(button: string, props: { [string]: any }): Frame?
	return KeyCap.new(KeyCap.text(button), props)
end

return KeyCap
