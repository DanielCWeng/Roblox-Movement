--!strict
--[[
	Cut: his lines. In the air the picture is cut open along a line and closes again; on the floor a line stays as a scratch.
	No sparks and no colour: white edges with nothing behind them.
]]

local Ink = require("../../Fx/Ink")
local Look = require("./Look")
local Paper = require("../../Fx/Paper")
local Pool = require("../../Fx/Pool")
local Quality = require("../../Fx/Quality")
local Timeline = require("../../Fx/Timeline")

local EDGE = 0.13 -- studs of white around the dark
local LIFT = 0.07
local LONGEST = 5 -- seconds that a held line may stay if nobody closes it

local Cut = {}

export type Line = { Draw: (from: Vector3, to: Vector3, width: number) -> (), Release: () -> () }

-- A lens with two sharp ends, always broadside to the eye. Draw it as often as you like, then release it.
function Cut.line(): Line
	local edge = { Color = Look.White, Material = Enum.Material.Neon }
	local dark = { Color = Look.Ink, Material = Enum.Material.SmoothPlastic }
	local shapes = { Ink.spike(edge), Ink.spike(edge), Ink.spike(dark), Ink.spike(dark) }
	return {
		Draw = function(from, to, width)
			local eye = workspace.CurrentCamera.CFrame.Position
			local way = to - from
			if way.Magnitude < 0.1 or width <= 0 then
				for _, shape in shapes do
					shape.Place(Pool.Away, 0.1, 0.05)
				end
				return
			end
			local middle = (from + to) / 2
			local toEye = (eye - middle).Unit * 0.08
			for i, direction in { way, -way, way, -way } do
				local isDark = i > 2
				local at = if isDark then middle + toEye else middle
				shapes[i].Place(
					Ink.facing(at, direction, eye),
					way.Magnitude / 2 * (if isDark then 0.94 else 1),
					if isDark then math.max(width - EDGE, 0.01) else width + math.min(EDGE, width / 2)
				)
			end
		end,
		Release = function()
			for _, shape in shapes do
				Ink.release(shape)
			end
		end,
	}
end

-- Opens at once, closes slowly.
function Cut.open(from: Vector3, to: Vector3, width: number, seconds: number, delay: number?)
	if Quality.at((from + to) / 2) == 0 then
		return
	end
	local line = Cut.line()
	line.Draw(from, to, 0)
	Timeline.add(seconds, function(t)
		local open = math.min(1, t / 0.12) * (1 - Look.smooth((t - 0.2) / 0.8))
		line.Draw(from, to, width * open)
	end, line.Release, delay)
end

-- A white line on the floor, drawn from one end to the other in `seconds`; then a scratch that slowly goes.
function Cut.floor(from: Vector3, to: Vector3, seconds: number, stays: number, width: number?)
	local detail = Quality.at((from + to) / 2)
	if detail == 0 then
		return
	end
	local wide = width or 0.3
	local steps = math.max(2, math.ceil((to - from).Magnitude / 4 * detail))
	local pieces: { { Part: BasePart, At: CFrame, Long: number, Begin: number } } = {}
	for i = 1, steps do
		local a, b = from:Lerp(to, (i - 1) / steps), from:Lerp(to, i / steps)
		local ha, hb = (Paper.floor(a + Vector3.yAxis, 9)), (Paper.floor(b + Vector3.yAxis, 9))
		if ha and hb and math.abs(ha - hb) < 3 then -- not across a ledge
			a, b = Vector3.new(a.X, ha + LIFT, a.Z), Vector3.new(b.X, hb + LIFT, b.Z)
			table.insert(pieces, {
				Part = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
					Color = Look.White,
					Material = Enum.Material.Neon,
				}),
				At = CFrame.lookAt((a + b) / 2, b),
				Long = (b - a).Magnitude + 0.02,
				Begin = (i - 1) / steps * seconds,
			})
		end
	end
	local total = seconds + stays
	Timeline.add(total, function(t)
		local now = t * total
		local old = Look.smooth((now - seconds - 0.12) / 0.3)
		local gone = math.clamp((now - total + 0.7) / 0.7, 0, 1)
		for _, piece in pieces do
			local part = piece.Part
			if now < piece.Begin then
				part.CFrame = Pool.Away
			else
				part.CFrame = piece.At
				part.Size = Vector3.new(wide * (1 - 0.55 * old), 0.05, piece.Long)
				part.Color = Look.White:Lerp(Look.Grey, old)
				part.Transparency = gone
			end
		end
		if old > 0 and pieces[1] and pieces[1].Part.Material ~= Enum.Material.SmoothPlastic then
			for _, piece in pieces do
				piece.Part.Material = Enum.Material.SmoothPlastic
			end
		end
	end, function()
		for _, piece in pieces do
			Pool.give(piece.Part)
		end
	end)
end

export type Held = { Grow: (to: Vector3) -> (), Close: (delay: number?) -> () }

-- A line that grows with him and stays open until it is closed. For what he draws with three lunges.
function Cut.hold(from: Vector3, width: number): Held
	local line = Cut.line()
	local to = from
	local closing: number?
	local stop: () -> ()
	stop = Timeline.add(LONGEST, function()
		local open = 1
		if closing then
			open = 1 - Look.smooth((os.clock() - closing) / 0.16)
			if open <= 0 then
				stop()
				return
			end
		end
		line.Draw(from, to, width * open)
	end, line.Release)
	return {
		Grow = function(point)
			to = point
		end,
		Close = function(delay)
			closing = closing or os.clock() + (delay or 0)
		end,
	}
end

return Cut
