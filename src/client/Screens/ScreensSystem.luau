--!strict
--[[
	ScreensSystem: draws the interface. Owner: INTERFACE. Every module directly in this folder is a screen; to add one, add
	a file. There are two kinds:

	Something that lies over the game:
		return {
			Order = Look.Layers.Hud,
			Whole = true,                             -- optional: covers the notch as well
			Shows = function(now) return now.Phase == "Playing" end,    -- see Shared/Now
			build = function(root, maid, shape)       -- again for every other size, device or set of colours
				return function(dt) end               -- optional: every frame while it shows
			end,
			start = function() end,                   -- optional: once, before the first build
		}
	A page of the menus: see Kit/Pages.
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Bodies = require("../Bodies")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Events = require("../Events")
local Focus = require("./Kit/Focus")
local Input = require("../Control/Input")
local Layer = require("./Kit/Layer")
local Now = require("./Shared/Now")
local Pages = require("./Kit/Pages")
local Settings = require("../Modes/Settings")
local Shape = require("./Kit/Shape")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

export type Overlay = {
	Order: number,
	Whole: boolean?,
	Shows: (now: Now.Now) -> boolean,
	build: (root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape) -> ((dt: number) -> ())?,
	start: (() -> ())?,
}

type Shown = { Layer: Layer.Layer, Maid: ClientTypes.Maid, Step: ((number) -> ())? }

local NOT_SCREENS = { ScreensSystem = true, Words = true }
-- Roblox draws these by itself; ours replace them. The chat stays.
local ROBLOX_OFF = { "PlayerList", "Health", "Backpack", "EmotesMenu" }

local overlays: { [string]: Overlay } = {}
local shown: { [string]: Shown } = {}
local letterbox = false
local began = os.clock()
local shape: Shape.Shape
local probe: ScreenGui

local function load()
	for _, module in script.Parent:GetChildren() do
		if module:IsA("ModuleScript") and not NOT_SCREENS[module.Name] then
			local ok, result: any = pcall(require :: any, module)
			if not ok then
				warn(`[Screens] {module.Name} did not load: {result}`)
			elseif result.page then
				Pages.add(module.Name, result)
			elseif result.build then
				overlays[module.Name] = result
			end
		end
	end
end

local function measure(): Shape.Shape
	local view = workspace.CurrentCamera.ViewportSize
	local safe = probe.AbsoluteSize
	return Shape.of({
		Width = view.X,
		Height = view.Y,
		SafeWidth = if safe.X > 0 then safe.X else view.X,
		SafeHeight = if safe.Y > 0 then safe.Y else view.Y,
		BarHeight = math.max(0, -probe.AbsolutePosition.Y), -- positions count from under the bar
		Device = Input.device(),
		Far = GuiService:IsTenFootInterface(),
	})
end

local function erase(name: string)
	local old = shown[name]
	if old then
		shown[name] = nil
		old.Maid:Clean()
		old.Layer.Gui:Destroy()
	end
end

local function draw(name: string)
	erase(name)
	local overlay = overlays[name]
	local layer = Layer.new(name, overlay.Order, shape, overlay.Whole)
	local maid = Trove.new() :: any
	local ok, result: any = pcall(overlay.build :: any, layer.Root, maid, shape)
	if not ok then
		warn(`[Screens] {name}: {result}`)
		result = nil
	end
	shown[name] = { Layer = layer, Maid = maid, Step = result }
end

local function drawAll()
	for name in overlays do
		draw(name)
	end
	Pages.reshape(shape)
end

local function look()
	local state = ClientState.State
	local hasBody = Bodies.mine() ~= nil
	Now.set({
		Phase = Now.phase(state.Phase, hasBody, os.clock() - began),
		InScene = letterbox,
		Page = Pages.top(),
		PageKind = Pages.kind(),
		HasBody = hasBody,
		InDuel = Now.inDuel(state.Duel),
		InBay = state.Training.InBay ~= nil,
	})
end

local function step(dt: number)
	local new = measure()
	if new.Id ~= shape.Id then
		shape = new
		drawAll()
	end
	look()
	for name, one in shown do
		local isOn = overlays[name].Shows(Now.State)
		if one.Layer.Gui.Enabled ~= isOn then
			one.Layer.Gui.Enabled = isOn
		end
		if isOn and one.Step then
			one.Step(dt)
		end
	end
end

local function hideRobloxs()
	for _, name in ROBLOX_OFF do
		-- Roblox's own scripts may not be ready yet; then it throws, and we try again.
		task.spawn(function()
			for _ = 1, 20 do
				local ok = pcall(function()
					StarterGui:SetCoreGuiEnabled((Enum.CoreGuiType :: any)[name], false)
				end)
				if ok then
					return
				end
				task.wait(0.5)
			end
		end)
	end
end

-- The jump button of Roblox's touch controls lies where ours is; its stick stays.
local function hideJumpButton(gui: Instance)
	local touch = gui:WaitForChild("TouchGui", 30)
	local frame = touch and touch:WaitForChild("TouchControlFrame", 10)
	local jump = frame and frame:WaitForChild("JumpButton", 10) :: any
	if jump then
		local function hide()
			if jump.Visible then
				jump.Visible = false
			end
		end
		jump:GetPropertyChangedSignal("Visible"):Connect(hide)
		hide()
	end
end

return {
	Needs = { "ControlSystem", "VitalsSystem", "ScenesSystem" },
	init = function()
		Events.LetterboxChanged:Connect(function(on)
			letterbox = on
		end)
	end,
	start = function()
		local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
		hideRobloxs()
		probe = Instance.new("ScreenGui")
		probe.Name = "Probe"
		probe.ResetOnSpawn = false
		probe.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
		probe.Parent = gui
		Focus.start()
		load()
		shape = measure()
		Pages.reshape(shape)
		for _, overlay in overlays do
			if overlay.start then
				overlay.start()
			end
		end
		look()
		drawAll()
		Settings.Changed:Connect(function(id)
			if id == "ColorBlind" then
				drawAll()
			end
		end)
		-- After Vitals, which the HUD reads.
		RunService:BindToRenderStep("Screens", Enum.RenderPriority.Camera.Value + 4, step)
		if UserInputService.TouchEnabled then
			task.spawn(hideJumpButton, gui)
		end
	end,
}
