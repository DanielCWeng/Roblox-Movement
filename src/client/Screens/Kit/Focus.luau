--!strict
--[[
	Focus: which button the gamepad is on. Whoever opens a panel claims the focus for it and gives it back when it closes;
	the panel underneath gets it back on the button where it was. With mouse or finger nothing is selected.
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")

local Events = require("../../Events")
local Input = require("../../Control/Input")
local Look = require("./Look")
local Make = require("./Make")

type Claim = { Root: GuiObject, Last: string? }

local Focus = {}

local claims: { Claim } = {}

local function buttons(root: Instance): { GuiButton }
	local found = {}
	for _, item in root:GetDescendants() do
		if item:IsA("GuiButton") and item.Selectable and item.Visible and item.AbsoluteSize.X > 0 then
			table.insert(found, item)
		end
	end
	return found
end

-- The button called `name`; otherwise the one highest up, and of those the one farthest left.
local function pick(root: Instance, name: string?): GuiButton?
	local best: GuiButton? = nil
	local least = math.huge
	for _, button in buttons(root) do
		if button.Name == name then
			return button
		end
		local place = button.AbsolutePosition.Y * 4 + button.AbsolutePosition.X
		if place < least then
			best, least = button, place
		end
	end
	return best
end

-- The newest claim that can be seen: a card that is only hidden keeps its claim for when it comes back.
local function topmost(): Claim?
	for i = #claims, 1, -1 do
		local layer = claims[i].Root:FindFirstAncestorWhichIsA("ScreenGui")
		if layer and layer.Enabled then
			return claims[i]
		end
	end
	return nil
end

local function select()
	local top = topmost()
	local now = GuiService.SelectedObject
	if top and now and now:IsDescendantOf(top.Root) and Input.device() == "Gamepad" then
		return -- somebody is walking through it
	end
	local wanted = if top and Input.device() == "Gamepad" then pick(top.Root, top.Last) else nil
	GuiService.SelectedObject = wanted
end

-- first: the name of the button to start on.
function Focus.claim(root: GuiObject, first: string?)
	root.SelectionGroup = true
	for _, side in { "Up", "Down", "Left", "Right" } do
		(root :: any)[`SelectionBehavior{side}`] = Enum.SelectionBehavior.Stop
	end
	local top = topmost()
	if top and GuiService.SelectedObject then
		top.Last = GuiService.SelectedObject.Name
	end
	table.insert(claims, { Root = root, Last = first })
	-- A frame later everything has its size and its place.
	task.defer(select)
end

function Focus.release(root: GuiObject)
	for i = #claims, 1, -1 do
		if claims[i].Root == root then
			table.remove(claims, i)
		end
	end
	task.defer(select)
end

-- The name of the selected button, to find it again after everything has been drawn anew.
function Focus.current(): string?
	local selected = GuiService.SelectedObject
	return if selected then selected.Name else nil
end

-- Lets go for the moment, or looks again: after a list has got other lines.
function Focus.refresh()
	task.defer(select)
end

-- Called once, by ScreensSystem.
function Focus.start()
	GuiService.AutoSelectGuiEnabled = false
	Events.DeviceChanged:Connect(select)
	local gui = Players.LocalPlayer:WaitForChild("PlayerGui") :: any
	local outside = Look.Line + 2
	gui.SelectionImageObject = Make("Frame", {
		Name = "Selection",
		Position = UDim2.fromOffset(-outside, -outside),
		Size = UDim2.new(1, 2 * outside, 1, 2 * outside),
	}, {
		Make("UIStroke", { Color = "Ebony", Thickness = 6 }),
		Make("Frame", { Size = UDim2.fromScale(1, 1) }, { Make("UIStroke", { Color = "Brass", Thickness = 3 }) }),
	})
end

return Focus
