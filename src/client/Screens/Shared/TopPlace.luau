--!strict
--[[
	TopPlace: the strip at the top between Roblox's buttons and ours: a duel's score, the frame bar, the lesson, a request.
	Upright phones have no room there; the strip lies under the buttons instead.
]]

local Look = require("../Kit/Look")
local Shape = require("../Kit/Shape")

local TopPlace = {
	Taken = 0, -- design pixels somebody needs there now; ScreensSystem keeps it. On phones the toasts move down by it
}

local ROBLOX_BUTTONS = 122
local OUR_BUTTONS = 196
local OUR_BUTTONS_COMPACT = 252 -- four squares: "Change character" is one of them there
local BUTTON_ROW = 60

-- wanted: how wide it would like to be. Returns the props for the frame, and how wide it may be.
function TopPlace.of(shape: Shape.Shape, wanted: number): ({ [string]: any }, number)
	if shape.Portrait then
		local width = math.min(wanted, shape.Width - 2 * Look.MarginCompact - Look.Shadow)
		return {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, shape.Top + BUTTON_ROW),
		},
			width
	elseif shape.Compact then
		local width = math.min(wanted, shape.Width - ROBLOX_BUTTONS - OUR_BUTTONS_COMPACT)
		local middle = ROBLOX_BUTTONS + (shape.Width - ROBLOX_BUTTONS - OUR_BUTTONS_COMPACT) / 2
		return { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(middle, 6) }, width
	end
	return {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, Look.Margin / 2),
	},
		math.min(wanted, shape.Width - 2 * OUR_BUTTONS)
end

return TopPlace
