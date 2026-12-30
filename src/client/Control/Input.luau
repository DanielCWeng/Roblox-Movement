--!strict
--[[
	Input: devices become buttons. The touch buttons are drawn by Screens/Touch, which calls press.
	Button names are those of Net.Buttons, plus "Lock", "Emotes", "Players", "Menu" and "Interact", which stay on the client.
]]

local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local Aim = require("./Aim")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local LockOn = require("./LockOn")
local Movement = require("./Movement")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Predict = require("./Predict")
local Settings = require("../Modes/Settings")
local ShiftLock = require("./ShiftLock")

-- What a key does and what to print on a key cap.
type Key = { Button: string, Label: string }

local K, I = Enum.KeyCode, Enum.UserInputType

local KEYS: { [Enum.KeyCode]: Key } = {
	[K.F] = { Button = "Block", Label = "F" },
	[K.Q] = { Button = "Dash", Label = "Q" },
	[K.One] = { Button = "Skill1", Label = "1" },
	[K.Two] = { Button = "Skill2", Label = "2" },
	[K.Three] = { Button = "Skill3", Label = "3" },
	[K.Four] = { Button = "Skill4", Label = "4" },
	[K.R] = { Button = "Special", Label = "R" },
	[K.G] = { Button = "Awaken", Label = "G" },
	[K.Space] = { Button = "Jump", Label = "Space" },
	[K.B] = { Button = "Emotes", Label = "B" },
	[K.Tab] = { Button = "Players", Label = "Tab" },
	[K.M] = { Button = "Menu", Label = "M" },
	[K.C] = { Button = "Characters", Label = "C" },
	[K.E] = { Button = "Interact", Label = "E" },
}

local PAD: { [Enum.KeyCode]: Key } = {
	[K.ButtonR2] = { Button = "M1", Label = "RT" },
	[K.ButtonL2] = { Button = "Block", Label = "LT" },
	[K.ButtonB] = { Button = "Dash", Label = "B" },
	[K.ButtonX] = { Button = "Skill1", Label = "X" },
	[K.ButtonY] = { Button = "Skill2", Label = "Y" },
	[K.ButtonL1] = { Button = "Skill3", Label = "LB" },
	[K.ButtonR1] = { Button = "Skill4", Label = "RB" },
	[K.DPadUp] = { Button = "Special", Label = "D-pad up" },
	[K.DPadDown] = { Button = "Awaken", Label = "D-pad down" },
	[K.ButtonA] = { Button = "Jump", Label = "A" },
	[K.DPadRight] = { Button = "Emotes", Label = "D-pad right" },
	[K.DPadLeft] = { Button = "Menu", Label = "D-pad left" },
}
local PAD_LOCK = K.ButtonR3 -- Roblox's camera uses it for zooming, so it is caught before that
local LOCK_KEYS: { [string]: { Enum.KeyCode } } = {
	["Left Shift"] = { K.LeftShift },
	["Left Ctrl"] = { K.LeftControl },
	Both = { K.LeftShift, K.LeftControl },
}
local SCENE = "Scene" -- the one hold that ends by itself, so that a player can press ahead of its end
local KEPT_SECONDS = Config.Feel.Buffer.Frames / Config.Feel.FPS
local ABOVE_CAMERA = 3000 -- priority of the pad's lock button

local Input = {}

local device = "Mouse"
local holds: { [string]: boolean } = {} -- why fighting is off
local pressed: { [string]: boolean } = {} -- fight buttons that a finger is on
local down: { [string]: boolean } = {} -- those of them that Predict knows of
local early = { Button = "", At = -math.huge } -- the last one pressed during a scene
local handlers: { [string]: { (boolean) -> () } } = {}

local isFight: { [string]: boolean } = {}
for _, button in Net.Buttons do
	isFight[button] = true
end

local function onlyScene(): boolean
	for reason in holds do
		if reason ~= SCENE then
			return false
		end
	end
	return true
end

local function tell(button: string, isDown: boolean)
	if isDown or down[button] then
		down[button] = (if isDown then true else nil) :: any
		Predict.press(button, isDown)
	end
end

function Input.press(button: string, isDown: boolean)
	if button == "Lock" then
		if isDown and next(holds) == nil then
			LockOn.pressed(device)
		end
	elseif not isFight[button] then
		for _, handler in table.clone(handlers[button] or {} :: { (boolean) -> () }) do
			task.spawn(handler, isDown)
		end
	elseif isDown then
		pressed[button] = true
		if next(holds) == nil then
			tell(button, true)
		elseif button == "Jump" then
			return -- in a scene it skips
		elseif onlyScene() then
			early = { Button = button, At = os.clock() }
		elseif device == "Mouse" and button ~= "M1" then
			Events.Refused:Fire(button, "Menu") -- clicks and the pad's buttons work the menu itself
		end
	else
		pressed[button] = nil
		tell(button, false)
	end
end

local function letGo()
	for button in table.clone(down) do
		tell(button, false)
	end
end

-- The hands are free again: what was pressed a moment too early counts now, and a shield that is still held goes up.
local function pickUp()
	if next(holds) ~= nil then
		return -- one scene has only made way for the next
	end
	local button = early.Button
	if os.clock() - early.At <= KEPT_SECONDS then
		tell(button, true)
		if not pressed[button] then
			tell(button, false)
		end
	end
	early.At = -math.huge
	if pressed.Block and not down.Block then
		tell("Block", true)
	end
end

-- "Mouse", "Gamepad" or "Touch": what was used last. Events.DeviceChanged tells when it changes.
function Input.device(): string
	return device
end

-- What to print on a key cap: "F", "RT", or "" on touch.
function Input.label(button: string): string
	if device == "Touch" then
		return ""
	elseif button == "Lock" then
		return if device == "Gamepad" then "R3" else if Settings.get("LockKey") == "Left Ctrl" then "Ctrl" else "Shift"
	elseif button == "M1" and device == "Mouse" then
		return "Click"
	end
	local keys: { [Enum.KeyCode]: Key } = if device == "Gamepad" then PAD else KEYS
	for _, key in keys do
		if key.Button == button then
			return key.Label
		end
	end
	return ""
end

-- Menus turn fighting off while they are open. Every reason has to be taken back.
function Input.hold(reason: string, on: boolean)
	local before = next(holds) ~= nil
	holds[reason] = (if on then true else nil) :: any
	local held = next(holds) ~= nil
	Movement.Halted = held
	ShiftLock.freeMouse(held)
	if held then
		letGo()
	elseif before then
		task.defer(pickUp)
	end
end

-- The interface listens to "Emotes", "Players", "Menu" and "Interact" here.
function Input.on(button: string, handler: (down: boolean) -> ()): () -> ()
	local list = handlers[button] or {}
	handlers[button] = list
	table.insert(list, handler)
	return function()
		local at = table.find(list, handler)
		if at then
			table.remove(list, at)
		end
	end
end

local function setDevice(kind: Enum.UserInputType)
	local name = device
	if kind == I.Touch then
		name = "Touch"
	elseif string.sub(kind.Name, 1, 7) == "Gamepad" then
		name = "Gamepad"
	elseif kind == I.Keyboard or string.sub(kind.Name, 1, 5) == "Mouse" then
		name = "Mouse"
	end
	if name ~= device then
		device = name
		Aim.Device, Movement.Device = name, name
		Events.DeviceChanged:Fire(name)
	end
end

local function buttonOf(input: InputObject): string?
	if input.UserInputType == I.MouseButton1 then
		return "M1"
	end
	local key = KEYS[input.KeyCode] or PAD[input.KeyCode]
	if key then
		return key.Button
	elseif table.find(LOCK_KEYS[Settings.get("LockKey")] or {}, input.KeyCode) then
		return "Lock"
	end
	return nil
end

-- Called once, by ControlSystem.
function Input.listen()
	setDevice(UserInputService:GetLastInputType())
	if
		UserInputService.GamepadEnabled
		and not UserInputService.KeyboardEnabled
		and not UserInputService.TouchEnabled
	then
		setDevice(I.Gamepad1) -- a console, before the first button
	end
	UserInputService.LastInputTypeChanged:Connect(setDevice)
	UserInputService.InputBegan:Connect(function(input, taken)
		setDevice(input.UserInputType)
		-- Space is always "taken": Roblox's own controls listen to it too.
		local button = buttonOf(input)
		if button and (not taken or (button == "Jump" and not UserInputService:GetFocusedTextBox())) then
			Input.press(button, true)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		local button = buttonOf(input)
		if button then
			Input.press(button, false)
		end
	end)
	UserInputService.WindowFocusReleased:Connect(function()
		table.clear(pressed)
		letGo()
	end)
	ContextActionService:BindActionAtPriority("LockOn", function(_, state, input)
		if state == Enum.UserInputState.Begin then
			setDevice(input.UserInputType) -- bound actions hear of a button before InputBegan does
			Input.press("Lock", true)
		end
		return Enum.ContextActionResult.Sink
	end, false, ABOVE_CAMERA, PAD_LOCK)
	Settings.watch("Sensitivity", function(value)
		UserInputService.MouseDeltaSensitivity = value
	end)
end

return Input
