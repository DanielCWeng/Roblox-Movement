--!strict
--[[
	Shape: what kind of screen this is. Pure. Everything is laid out in design pixels; Factor makes real ones of them.
	Width and Height are what is left inside the safe area, in design pixels.
]]

local Look = require("./Look")

export type Shape = {
	Width: number,
	Height: number,
	Factor: number,
	Compact: boolean, -- a phone, or a very small window
	Portrait: boolean,
	Touch: boolean,
	Gamepad: boolean,
	Far: boolean, -- a TV, seen from a sofa
	Top: number, -- what Roblox's bar takes away at the top, in design pixels
	Id: string, -- the same for screens that look the same
}

export type Screen = {
	Width: number, -- the whole screen, real pixels
	Height: number,
	SafeWidth: number,
	SafeHeight: number,
	BarHeight: number, -- of Roblox's bar inside the safe area
	Device: string, -- "Mouse", "Gamepad", "Touch"
	Far: boolean,
}

local Shape = {}

function Shape.of(screen: Screen): Shape
	local short = math.min(screen.Width, screen.Height)
	local compact = short < Look.CompactUnder
	local design = if compact then Look.DesignShortCompact else Look.DesignShort
	local factor = math.clamp(short / design, Look.LeastScale, Look.MostScale)
	-- A tall narrow window has room above and below, not beside.
	local portrait = screen.Height > screen.Width
	factor = math.floor(factor * 100 + 0.5) / 100
	local edge = if screen.Far then Look.TvEdge * 2 else 0
	local width = math.floor(screen.SafeWidth * (1 - edge) / factor)
	local height = math.floor(screen.SafeHeight * (1 - edge) / factor)
	return {
		Width = width,
		Height = height,
		Factor = factor,
		Compact = compact,
		Portrait = portrait,
		Touch = screen.Device == "Touch",
		Gamepad = screen.Device == "Gamepad",
		Far = screen.Far,
		Top = if screen.Far then 0 else math.ceil(screen.BarHeight / factor),
		Id = `{width}x{height}@{factor}/{screen.Device}/{screen.Far}`,
	}
end

return Shape
