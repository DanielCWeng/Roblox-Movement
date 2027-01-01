--!strict
--[[
	Motion: the few ways things move here. Panels slide in from the edge they belong to and overshoot a little, a refused
	button shakes its head, a number that changed pops. With reduced motion everything only fades.
]]

local GuiService = game:GetService("GuiService")

local Look = require("./Look")
local spr = require("@game/ReplicatedStorage/Shared/Vendor/Spr")
local Timeline = require("../../Fx/Timeline")

local BREATHS_PER_SECOND = 1.1

local Motion = {}

function Motion.isReduced(): boolean
	return GuiService.ReducedMotionEnabled
end

-- From 0 to 1 and back, a little slower than once a second: what waits to be pressed grows and shrinks by it, all together.
function Motion.breath(): number
	return if Motion.isReduced() then 0.5 else 0.5 - 0.5 * math.cos(os.clock() * BREATHS_PER_SECOND * 2 * math.pi)
end

-- Springs properties to where they belong.
function Motion.to(object: Instance, props: { [string]: any }, quick: boolean?)
	local spring = if quick then Look.Quick else Look.Slide
	if Motion.isReduced() then
		for name, value in props do
			(object :: any)[name] = value
		end
	else
		spr.target(object, spring.Damping, spring.Frequency, props)
	end
end

-- Brings a frame in from (x, y) design pixels away, to where it is now.
function Motion.enter(object: GuiObject, x: number, y: number)
	if Motion.isReduced() then
		return
	end
	local goal = object.Position
	object.Position = goal + UDim2.fromOffset(x, y)
	Motion.to(object, { Position = goal })
end

-- Lets it go the same way and removes it.
function Motion.leave(object: GuiObject, x: number, y: number, over: (() -> ())?)
	local from = object.Position
	local seconds = if Motion.isReduced() then 0 else 0.12
	Timeline.add(seconds, function(t)
		object.Position = from + UDim2.fromOffset(x * t * t, y * t * t)
	end, function()
		object:Destroy()
		if over then
			over()
		end
	end)
end

-- No. Side to side, three times, in a fifth of a second.
function Motion.shake(object: GuiObject, home: UDim2)
	if Motion.isReduced() then
		return
	end
	Timeline.add(0.22, function(t)
		object.Position = home + UDim2.fromOffset(math.sin(t * math.pi * 6) * 5 * (1 - t), 0)
	end, function()
		object.Position = home
	end)
end

-- A UIScale that comes from too big and settles.
function Motion.pop(scale: UIScale, from: number, seconds: number?)
	if Motion.isReduced() then
		scale.Scale = 1
		return
	end
	Timeline.add(seconds or 0.16, function(t)
		scale.Scale = 1 + (from - 1) * (1 - t) ^ 3
	end)
end

return Motion
