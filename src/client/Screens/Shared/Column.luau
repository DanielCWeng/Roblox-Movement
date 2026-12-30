--!strict
--[[
	Column: on a phone held sideways a menu or the K.O. card leaves only a column at the left. Whatever has to be said
	meanwhile is said there.
]]

local Look = require("../Kit/Look")
local Now = require("./Now")
local Shape = require("../Kit/Shape")

local Column = {}

function Column.isUsed(shape: Shape.Shape, now: Now.Now): boolean
	return shape.Compact and not shape.Portrait and (now.PageKind == "Side" or now.Phase == "KnockedOut")
end

function Column.width(shape: Shape.Shape): number
	local menu = shape.Width * (1 - Look.PanelShareCompact)
	return math.min(menu, (shape.Width - Look.CardCompact) / 2) - 2 * Look.Shadow
end

return Column
