--!strict
--[[
	BoothPage: the frame of the two pages that show the shelf with the figures behind them, character select and shop: where
	the panel lies, where the figure stands in the picture, the cross, the way back, the brass button.
]]

local KeyCap = require("../Kit/KeyCap")
local Look = require("../Kit/Look")
local Make = require("../Kit/Make")
local Motion = require("../Kit/Motion")
local Pages = require("../Kit/Pages")
local Shape = require("../Kit/Shape")
local Sheet = require("../Kit/Sheet")
local Tile = require("../Kit/Tile")
local Words = require("../Words")

export type Places = {
	Panel: { X: number, Y: number, Width: number, Height: number }, -- upper left corner
	Free: { X: number, Y: number, Width: number }, -- middle of the lower edge of what the panel leaves free
	Aim: { X: number, Y: number, Distance: number }, -- for Booth.aim
}

local SAYS_ABOVE = 14 -- the emblems have an edge and a shadow

local BoothPage = {}

BoothPage.Foot = Look.MainHeight + 18
-- The foot, from left to right: the way back, room for something in between, the brass button.
function BoothPage.backWidth(shape: Shape.Shape): number
	return if shape.Compact then 84 else 130
end
BoothPage.FootEdge = 10
BoothPage.ShelfHeight = 0 -- of what stands at the lower edge of the free part now; set by the page

function BoothPage.places(shape: Shape.Shape): Places
	local margin = if shape.Compact then Look.MarginCompact else Look.Margin
	if shape.Portrait then
		-- The figure above, the panel below.
		local top = math.floor(shape.Height * 0.44)
		return {
			Panel = {
				X = margin,
				Y = top,
				Width = shape.Width - 2 * margin - Look.Shadow,
				Height = shape.Height - top - margin - Look.Shadow,
			},
			Free = { X = shape.Width / 2, Y = top - 14, Width = shape.Width - 2 * margin },
			Aim = { X = 0, Y = 0.57, Distance = 37 },
		}
	end
	local width = math.min(shape.Width * (if shape.Compact then 0.55 else 0.47), 600)
	local free = shape.Width - width - margin
	return {
		Panel = {
			X = shape.Width - width - margin - Look.Shadow,
			Y = margin,
			Width = width,
			Height = shape.Height - 2 * margin - Look.Shadow,
		},
		Free = { X = free / 2, Y = shape.Height - margin - (if shape.Compact then 0 else 12), Width = free - margin },
		Aim = {
			X = -(1 - free / shape.Width),
			Y = if shape.Compact then 0.24 else 0.12,
			Distance = if shape.Compact then 18 else 20,
		},
	}
end

-- Where a line stands that somebody on the shelf says: middle of its lower edge, and how wide it may be.
function BoothPage.saysAt(shape: Shape.Shape): (UDim2, number)
	local free = BoothPage.places(shape).Free
	return UDim2.fromOffset(free.X, free.Y - BoothPage.ShelfHeight - SAYS_ABOVE), free.Width
end

-- The panel with everything that is always on it. Write between its top and BoothPage.Foot.
function BoothPage.panel(page: Pages.Page, at: Places): Frame
	local shape = page.Shape
	local face, whole = Sheet({
		Name = "Panel",
		Position = UDim2.fromOffset(at.Panel.X, at.Panel.Y),
		Size = UDim2.fromOffset(at.Panel.Width, at.Panel.Height),
		Parent = page.Root,
	})
	if not page.Keep.Drawn then
		page.Keep.Drawn = true
		Motion.enter(whole, if shape.Portrait then 0 else Look.SlideFrom, if shape.Portrait then Look.SlideFrom else 0)
	end
	Tile.new({
		Parent = face,
		Name = "Close",
		Sign = "Close",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 6),
		Size = UDim2.fromOffset(Look.TileHeight, Look.TileHeight),
		OnPress = function()
			page:close()
		end,
	})
	Make("Frame", {
		Name = "FootLine",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -BoothPage.Foot + 4),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = "Ebony",
		Parent = face,
	})
	local back = Tile.new({
		Parent = face,
		Text = Words.Back,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, BoothPage.FootEdge, 1, -BoothPage.FootEdge),
		Size = UDim2.fromOffset(BoothPage.backWidth(shape), Look.TileHeight),
		OnPress = function()
			page:back()
		end,
	})
	local key = if shape.Gamepad then "B" elseif shape.Touch then "" else Words.Keys.Backspace
	KeyCap.new(key, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(4, 2), Parent = back.Face })
	return face
end

function BoothPage.main(face: Frame, shape: Shape.Shape, props: Tile.Props): Tile.Tile
	props.Parent = face
	props.Main = true
	props.TextSize = props.TextSize or Look.Title
	props.AnchorPoint = Vector2.one
	props.Position = UDim2.new(1, -12, 1, -9)
	props.Size = props.Size or UDim2.fromOffset(if shape.Compact then 180 else 230, Look.MainHeight)
	return Tile.new(props)
end

return BoothPage
