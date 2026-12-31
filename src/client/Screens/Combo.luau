--!strict
-- Combo: how many hits in a row and what they did, right of the middle. Stamped anew with every hit, tilted like a stamp.

local ClientTypes = require("../ClientTypes")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local Numbers = require("./Kit/Numbers")
local Shape = require("./Kit/Shape")
local Theme = require("./Kit/Theme")
local Vitals = require("../Vitals")
local Words = require("./Words")
local Write = require("./Kit/Write")

local FROM = 2 -- one hit is no combo
local BRASS_FROM = 8

local Combo = { Order = Look.Layers.Hud }

function Combo.Shows(now: Now.Now): boolean
	return now.Phase == "Playing" and not now.Card and not now.InScene and now.Page == nil
end

function Combo.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local frame = Make("Frame", {
		Name = "Combo",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = if shape.Portrait
			then UDim2.fromScale(0.82, 0.36)
			elseif shape.Compact then UDim2.fromScale(0.26, 0.42)
			else UDim2.fromScale(0.68, 0.3),
		Size = UDim2.fromOffset(150, 90),
		Rotation = -5,
		Visible = false,
		Parent = root,
	})
	local scale = Make("UIScale", { Parent = frame })
	local number = Write.over(frame, "", { Font = "Display", TextSize = Look.Huge + 6, Size = UDim2.new(1, 0, 0, 60) })
	local below = Write.over(frame, "", { TextSize = Look.Body, Position = UDim2.fromOffset(0, 60) })
	local known = 0
	return function()
		local combo = Vitals.read().Combo
		local hits = combo.Hits
		if hits == known then
			return
		end
		if hits >= FROM then
			number.Text = tostring(hits)
			number.TextColor3 = Theme.color(if hits >= BRASS_FROM then "Brass" else "Ivory")
			below.Text = `{Words.Hits}  {Numbers.write(math.floor(combo.Damage + 0.5))}`
			Motion.pop(scale, 1.5)
		end
		frame.Visible = hits >= FROM
		known = hits
	end
end

return Combo
