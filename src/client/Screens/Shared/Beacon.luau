--!strict
--[[
	Beacon: this button, the real one, is to be pressed now: a red frame that breathes around it and an arrow that bounces
	over it. The same red as the key in the prompt (Kit/BigKey), so that one sees they are the same. Nothing blinks.
]]

local Make = require("../Kit/Make")
local Motion = require("../Kit/Motion")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")

export type Beacon = { step: (Beacon) -> (), remove: (Beacon) -> () }

local LIGHT = 3 -- the pale line between the button and the red
local THICK, GROWS = 5, 4
local ARROW = 36
local BOUNCE = 9
local SHADE = 3

local Beacon = {}
Beacon.__index = Beacon

local function frame(parent: GuiObject, name: string, color: string, zIndex: number): Frame
	return Make("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = color,
		ZIndex = zIndex,
		Parent = parent,
	})
end

-- Only the arrow, over something that has a frame of its own.
function Beacon.arrow(button: GuiObject): Beacon
	local arrow = Make("Frame", {
		Name = "BeaconArrow",
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(ARROW, ARROW),
		ZIndex = 20,
		Parent = button,
	})
	Sign(Signs.button("Down"), { Position = SHADE, Size = UDim2.fromScale(1, 1), Parent = arrow }, { Paper = "Ebony" })
	Sign(Signs.button("Down"), { Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = arrow }, { Paper = "Flag" })
	local self: any = setmetatable({ Arrow = arrow }, Beacon)
	self:step()
	return self
end

-- button: whatever is as large as it. Everything lies behind it but the arrow.
function Beacon.new(button: GuiObject): Beacon
	local red, pale = frame(button, "BeaconRed", "Flag", -2), frame(button, "BeaconPale", "Ivory", -1)
	pale.Size = UDim2.new(1, 2 * LIGHT, 1, 2 * LIGHT)
	local self: any = Beacon.arrow(button)
	self.Red, self.Pale = red, pale
	self:step()
	return self
end

function Beacon.step(self: any)
	local breath = Motion.breath()
	local out = LIGHT + THICK + GROWS * breath
	if self.Red then
		self.Red.Size = UDim2.new(1, 2 * out, 1, 2 * out)
	end
	self.Arrow.Position = UDim2.new(0.5, 0, 0, -out - 1 - BOUNCE * breath)
end

function Beacon.remove(self: any)
	for _, part in { self.Red, self.Pale, self.Arrow } do
		part:Destroy()
	end
end

return Beacon
