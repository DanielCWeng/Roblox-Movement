--!strict
-- KeyCap: the little ivory key that says which button does it, in the language of the device in use. Nothing on touch.

local Input = require("../../Control/Input")
local Look = require("./Look")
local Make = require("./Make")

-- "D-pad up" is a key cap with an arrow.
local SHORT: { [string]: string } = {
	["D-pad up"] = "↑",
	["D-pad down"] = "↓",
	["D-pad left"] = "←",
	["D-pad right"] = "→",
}

local KeyCap = {}

function KeyCap.text(button: string): string
	local label = Input.label(button)
	return SHORT[label] or label
end

-- text: what is on it, or nil to look up a button of Control/Input.
function KeyCap.new(text: string, props: { [string]: any }): Frame?
	if text == "" then
		return nil
	end
	props.Name = "Key"
	props.BackgroundColor3 = "Ivory"
	props.Size = props.Size or UDim2.fromOffset(if #text > 1 then 12 + #text * 8 else 22, 22)
	local size = props.TextSize or Look.Small
	props.TextSize = nil
	return Make("Frame", props, {
		Make("UIStroke", { Color = "Ebony", Thickness = Look.ThinLine }),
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
