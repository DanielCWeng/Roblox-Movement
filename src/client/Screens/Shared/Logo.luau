--!strict
--[[
	Logo: a chess clock with two faces, and the name. The right side is running, its flag still up; the left one has just
	been stopped. Drawn from squares and circles like everything else.
]]

local Box = require("../Kit/Box")
local Look = require("../Kit/Look")
local Make = require("../Kit/Make")
local Words = require("../Words")
local Write = require("../Kit/Write")

local Logo = {}

local HOURS = 12

local function hand(face: Frame, length: number, width: number, color: string): Frame
	-- The frame turns about its middle, so only its upper half is painted.
	local turning = Make("Frame", {
		Name = "Hand",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, width, length, 0),
		ZIndex = 3,
		Parent = face,
	}, { Make("Frame", { Size = UDim2.fromScale(1, 0.54), BackgroundColor3 = color }) })
	return turning
end

local function dial(parent: Frame, x: number, size: number): (Frame, Frame)
	local round = Make("UICorner", { CornerRadius = UDim.new(0.5, 0) })
	local face = Make("Frame", {
		Name = "Dial",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, 0.52),
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = "Ivory",
		Parent = parent,
	}, { round, Make("UIStroke", { Color = "Ebony", Thickness = Look.Line }) })
	for i = 1, HOURS do
		local big = i % 3 == 0
		Make("Frame", {
			Name = "Mark",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0, if big then 4 else 2, 0.9, 0),
			Rotation = i * 360 / HOURS,
			Parent = face,
		}, { Make("Frame", { Size = UDim2.fromScale(1, if big then 0.13 else 0.07), BackgroundColor3 = "Ebony" }) })
	end
	return hand(face, 0.5, math.max(4, size * 0.05), "Ebony"), hand(face, 0.78, math.max(3, size * 0.034), "Flag")
end

-- width: of the clock, design pixels; the whole logo is a little wider and 1.12 times as high.
function Logo.new(props: { [string]: any }, width: number): (Frame, () -> ())
	local high = width * 0.5
	props.Name = "Logo"
	props.Size = UDim2.fromOffset(width * 1.3, width * 1.12)
	local whole = Make("Frame", props)
	for i, up in { false, true } do
		Make("Frame", {
			Name = "Plunger",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, (i - 1.5) * width * 0.5, 0, width * 0.1),
			Size = UDim2.fromOffset(width * 0.18, width * (if up then 0.1 else 0.05)),
			BackgroundColor3 = "Brass",
			Parent = whole,
		}, { Make("UIStroke", { Color = "Ebony", Thickness = Look.Line }) })
	end
	local case = Box({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, width * 0.1),
		Size = UDim2.fromOffset(width, high),
		Parent = whole,
	}, { Face = "Maple", Shadow = 6 })
	Make("Frame", { Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = "MapleEdge", Parent = case })
	local size = high * 0.74
	local stoppedHour, stoppedSecond = dial(case, 0.27, size)
	stoppedHour.Rotation, stoppedSecond.Rotation = -62, 140
	local hour, second = dial(case, 0.73, size)
	for i, word in Words.Logo do
		Write.over(whole, word:upper(), {
			Name = "Name",
			Font = "Display",
			TextSize = math.floor(width * (if i == 1 then 0.24 else 0.165)),
			Position = UDim2.new(0, 0, 0, high + width * (if i == 1 then 0.11 else 0.38)),
			Size = UDim2.new(1, 0, 0, width * (if i == 1 then 0.32 else 0.22)),
		})
	end
	return whole,
		function()
			-- Ticks, like the real thing: one step a second.
			local now = math.floor(os.clock())
			second.Rotation = now * 6 % 360
			hour.Rotation = -8 + now * 0.1
		end
end

return Logo
