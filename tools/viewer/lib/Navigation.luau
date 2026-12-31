--[[
	Navigation: walking through buttons with a gamepad, the way the engine does it once GuiService.SelectedObject is set:
	the D-pad goes to the nearest selectable object on that side, A presses it. Groups with SelectionBehavior Stop keep the
	selection inside, and NextSelectionLeft and its like go first. The left stick, which does the same in Roblox, isn't modelled.
]]
local roblox = require("@lune/roblox")

local ClassDb = require("./ClassDb")
local Gui = require("./Gui")
local Instances = require("./Instances")

local F = Instances.Fields
local PARENT, INFO = F.parent, F.info
local MACHINE = F.machine
local Enum = roblox.Enum

local Navigation = {}

local WAYS = {
	DPadUp = { 0, -1, "Up" },
	DPadDown = { 0, 1, "Down" },
	DPadLeft = { -1, 0, "Left" },
	DPadRight = { 1, 0, "Right" },
}
local ASIDE = 2.5 -- how much worse a step to the side is than one straight ahead

local function selected(machine: any): any
	local object = machine:service("GuiService").SelectedObject
	return if object and object[PARENT] then object else nil
end

ClassDb.onChange("GuiService", "SelectedObject", function(self, new, old)
	if self[MACHINE] and old ~= new then
		if old and old[PARENT] then
			Instances.fire(old, "SelectionLost")
		end
		if new then
			Instances.fire(new, "SelectionGained")
		end
	end
end)

-- The innermost group round an object that doesn't let the selection out on this side.
local function fence(object: any, side: string): any
	local at = object[PARENT]
	while at and at[INFO].isA.GuiObject do
		if at.SelectionGroup and at[`SelectionBehavior{side}`] == Enum.SelectionBehavior.Stop then
			return at
		end
		at = at[PARENT]
	end
	return nil
end

local function shown(object: any): boolean
	while object and object[INFO].isA.GuiObject do
		if not object.Visible then
			return false
		end
		object = object[PARENT]
	end
	return object ~= nil and (object[INFO].name ~= "ScreenGui" or object.Enabled)
end

local function next(machine: any, from: any, way: any): any
	local told = from[`NextSelection{way[3]}`]
	if told and told[PARENT] and shown(told) then
		return told
	end
	local a = Gui.nodeOf(from)
	local best, least = nil, math.huge
	local root = fence(from, way[3]) or machine.player:FindFirstChildOfClass("PlayerGui")
	Instances.eachDescendant(root, function(d)
		if d == from or not d[INFO].isA.GuiObject or not d.Selectable or not shown(d) then
			return
		end
		local b = Gui.nodeOf(d)
		if not b or b.w <= 0 then
			return
		end
		local dx, dy = b.x + b.w / 2 - a.x - a.w / 2, b.y + b.h / 2 - a.y - a.h / 2
		local ahead = dx * way[1] + dy * way[2]
		local aside
		if way[1] == 0 then
			aside = math.max(0, math.abs(dx) - (a.w + b.w) / 2 + 1)
		else
			aside = math.max(0, math.abs(dy) - (a.h + b.h) / 2 + 1)
		end
		local off = if way[1] == 0 then math.abs(dx) else math.abs(dy)
		local cost = ahead + aside * ASIDE + off * 0.2
		if ahead > 2 and cost < least then
			best, least = d, cost
		end
	end)
	return best
end

-- Where the D-pad would go from there; nil: nowhere. name: "DPadUp" ...
function Navigation.next(machine: any, from: any, name: string): any
	return next(machine, from, WAYS[name])
end

-- Returns whether the interface took the button.
function Navigation.input(machine: any, name: string, down: boolean, input: any): boolean
	local object = selected(machine)
	if not object then
		return false
	end
	if name == "ButtonA" then
		Instances.fire(object, if down then "InputBegan" else "InputEnded", input)
		if not down and object[INFO].isA.GuiButton and object.Active ~= false then
			Instances.fire(object, "Activated", input, 1)
		end
		return true
	end
	local way = WAYS[name]
	if way and down then
		local to = next(machine, object, way)
		if to then
			machine.scheduler:spawn(function()
				machine:service("GuiService").SelectedObject = to
			end)
		end
	end
	return way ~= nil
end

-- Where the selection is, to draw it; nil without one.
function Navigation.box(machine: any): any
	local object = selected(machine)
	return object and shown(object) and Gui.nodeOf(object) or nil
end

return Navigation
