--!strict
--[[
	Answer: two keys for a card that comes by itself in the middle of a game, when the mouse may be caught by the shift
	lock: Y and N, or left and right on the D-pad. On touch the card's own tiles do.
]]

local ContextActionService = game:GetService("ContextActionService")

local Input = require("../../Control/Input")

local ABOVE_EVERYTHING = 3900 -- a page's Back comes first

local Answer = {}

-- What to print on the two tiles.
function Answer.keys(): (string, string)
	local device = Input.device()
	if device == "Gamepad" then
		return "D-pad left", "D-pad right"
	elseif device == "Touch" then
		return "", ""
	end
	return "Y", "N"
end

-- card: any part of it; while it can't be seen the keys do what they always do. yes or no may be left out. Returns what
-- takes the keys back.
function Answer.listen(name: string, card: GuiObject, yes: (() -> ())?, no: (() -> ())?): () -> ()
	local function bind(which: string, answer: (() -> ())?, ...: Enum.KeyCode)
		if answer then
			ContextActionService:BindActionAtPriority(name .. which, function(_, state)
				local layer = card:FindFirstAncestorWhichIsA("ScreenGui")
				if not layer or not layer.Enabled then
					return Enum.ContextActionResult.Pass
				elseif state == Enum.UserInputState.Begin then
					answer()
				end
				return Enum.ContextActionResult.Sink
			end, false, ABOVE_EVERYTHING, ...)
		end
	end
	bind("Yes", yes, Enum.KeyCode.Y, Enum.KeyCode.DPadLeft)
	bind("No", no, Enum.KeyCode.N, Enum.KeyCode.DPadRight)
	return function()
		ContextActionService:UnbindAction(name .. "Yes")
		ContextActionService:UnbindAction(name .. "No")
	end
end

return Answer
