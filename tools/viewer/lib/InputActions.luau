--[[
	InputActions: the Input Action System (InputContext > InputAction > InputBinding), driven by the same key presses as
	UserInputService. Contexts run from high Priority to low; one with Sink keeps the keys it listens to from the lower
	ones. A binding contributes a value while its key or on-screen button is down, and the action's state is the
	strongest value among its bindings.

	Not modelled: analog input (sticks, triggers, mouse and touch movement), so thresholds, dead zones and response
	curves have nothing to act on; UIModifier; PointerIndex.
]]

local roblox = require("@lune/roblox")

local ClassDb = require("./ClassDb")
local Instances = require("./Instances")
local Types = require("./Types")

local F = Instances.Fields
local PROPS, CHILDREN, MACHINE, DATA, INFO = F.props, F.children, F.machine, F.data, F.info
local Vector2, Vector3, Enum = roblox.Vector2, roblox.Vector3, roblox.Enum

local InputActions = {}

-- UserInputService's names for the mouse buttons, and the key codes bindings use for them.
local MOUSE_KEYS =
	{ MouseButton1 = "MouseLeftButton", MouseButton2 = "MouseRightButton", MouseButton3 = "MouseMiddleButton" }
local POINTERS = { MousePosition = true, TouchPosition = true }

local COMPOSITES = {
	Up = Vector3.new(0, 1, 0),
	Down = Vector3.new(0, -1, 0),
	Left = Vector3.new(-1, 0, 0),
	Right = Vector3.new(1, 0, 0),
	Forward = Vector3.new(0, 0, -1),
	Backward = Vector3.new(0, 0, 1),
}

local STATES = {
	Bool = { kind = "boolean", rest = false },
	Direction1D = { kind = "number", rest = 0 },
	Direction2D = { kind = "Vector2", rest = Vector2.zero },
	Direction3D = { kind = "Vector3", rest = Vector3.zero },
	ViewportPosition = { kind = "Vector2", rest = Vector2.zero },
}

------------------------------------------------------------------------------------------------
-- State
------------------------------------------------------------------------------------------------

ClassDb.created("InputContext", function(self)
	table.insert(self[MACHINE].inputContexts, self)
end)
ClassDb.created("InputAction", function(self)
	self[DATA] = {}
end)
-- `held` has the binding's keys that are down and were accepted; `fired` is the value given to InputBinding:Fire.
ClassDb.created("InputBinding", function(self)
	self[DATA] = { held = {} }
end)

local function bindingsOf(action: any): { any }
	local list = {}
	for _, child in action[CHILDREN] do
		if child[INFO].name == "InputBinding" then
			table.insert(list, child)
		end
	end
	return list
end

local function actionsOf(context: any): { any }
	local list = {}
	Instances.eachDescendant(context, function(d)
		if d[INFO].name == "InputAction" then
			table.insert(list, d)
		end
	end)
	return list
end

local function contextOf(action: any): any
	return action:FindFirstAncestorOfClass("InputContext")
end

local function live(action: any): boolean
	local context = contextOf(action)
	return action.Enabled and context ~= nil and context.Enabled and context:IsDescendantOf(action[MACHINE].game)
end

local function valueOf(binding: any, kind: string): any
	local data = binding[DATA]
	if data.fired ~= nil then
		return data.fired
	end
	local down = data.held
	if kind == "Bool" then
		return (down.KeyCode or down.UIButton) == true
	elseif kind == "ViewportPosition" then
		return if POINTERS[binding.KeyCode.Name] then binding[MACHINE].mousePosition else Vector2.zero
	end
	local sum = Vector3.zero
	for name, direction in COMPOSITES do
		if down[name] then
			sum += direction
		end
	end
	if kind == "Direction1D" then
		return (sum.Y + (if down.KeyCode or down.UIButton then 1 else 0)) * binding.Scale
	elseif kind == "Direction2D" then
		sum = Vector3.new(sum.X, sum.Y, 0)
	end
	if binding.ClampMagnitudeToOne and sum.Magnitude > 1 then
		sum = sum.Unit
	end
	if kind == "Direction2D" then
		local scale = binding.Vector2Scale
		return Vector2.new(sum.X * scale.X, sum.Y * scale.Y) * binding.Scale
	end
	return sum * binding.Vector3Scale * binding.Scale
end

local function strength(value: any): number
	if type(value) == "boolean" then
		return if value then 1 else 0
	end
	return if type(value) == "number" then math.abs(value) else value.Magnitude
end

local function setState(action: any, value: any)
	local data = action[DATA]
	local old = action:GetState()
	data.state = value
	if old == value then
		return
	end
	Instances.fire(action, "StateChanged", value)
	if type(value) == "boolean" then
		Instances.fire(action, if value then "Pressed" else "Released")
	end
end

local function refresh(action: any)
	local kind = action.Type.Name
	local best = STATES[kind].rest
	if live(action) then
		for _, binding in bindingsOf(action) do
			local value = valueOf(binding, kind)
			if strength(value) > strength(best) then
				best = value
			end
		end
	end
	setState(action, best)
end

-- Turning an action or its context off ends whatever was held; it takes a new press to start again.
local function letGo(action: any)
	for _, binding in bindingsOf(action) do
		binding[DATA] = { held = {} }
	end
	refresh(action)
end

ClassDb.onChange("InputContext", "Enabled", function(self, enabled)
	if not enabled then
		for _, action in actionsOf(self) do
			letGo(action)
		end
	end
end)
ClassDb.onChange("InputAction", "Enabled", function(self, enabled)
	if not enabled then
		letGo(self)
	end
end)

------------------------------------------------------------------------------------------------
-- Presses
------------------------------------------------------------------------------------------------

local function modifiersDown(binding: any): boolean
	for _, name in { "PrimaryModifier", "SecondaryModifier" } do
		local key = binding[name].Name
		if key ~= "Unknown" and not binding[MACHINE].bindingKeys[key] then
			return false
		end
	end
	return true
end

-- Which of the binding's properties name this key, or this on-screen button.
local function slotFor(binding: any, key: string?, button: any?): string?
	if binding.Type.Name ~= "Automatic" then
		return nil
	elseif button then
		return if binding.UIButton == button then "UIButton" else nil
	elseif binding.KeyCode.Name == key then
		return "KeyCode"
	end
	for name in COMPOSITES do
		if binding[name].Name == key then
			return name
		end
	end
	return nil
end

local function release(machine: any, key: string?, button: any?)
	for _, context in table.clone(machine.inputContexts) do
		for _, action in actionsOf(context) do
			local changed = false
			for _, binding in bindingsOf(action) do
				local held = binding[DATA].held
				local slot = slotFor(binding, key, button)
				if slot and held[slot] then
					held[slot] = nil
					changed = true
				elseif
					key
					and next(held)
					and (binding.PrimaryModifier.Name == key or binding.SecondaryModifier.Name == key)
				then
					table.clear(held)
					changed = true
				end
			end
			if changed then
				refresh(action)
			end
		end
	end
end

local function press(machine: any, key: string?, button: any?)
	local contexts = {}
	for order, context in machine.inputContexts do
		if context.Enabled and context:IsDescendantOf(machine.game) and not contextOf(context) then
			table.insert(contexts, { context = context, priority = context.Priority, order = order })
		end
	end
	table.sort(contexts, function(a, b)
		if a.priority ~= b.priority then
			return a.priority > b.priority
		end
		return a.order < b.order
	end)
	local sunkBelow = -math.huge
	for _, entry in contexts do
		if entry.priority < sunkBelow then
			break
		end
		for _, action in actionsOf(entry.context) do
			local changed = false
			for _, binding in if action.Enabled then bindingsOf(action) else {} do
				local slot = slotFor(binding, key, button)
				if slot and modifiersDown(binding) then
					binding[DATA].held[slot] = true
					changed = true
					if entry.context.Sink then
						sunkBelow = entry.priority
					end
				end
			end
			if changed then
				refresh(action)
			end
		end
	end
end

-- A key, mouse button or gamepad button (by its UserInputService name) went down or up.
function InputActions.key(machine: any, name: string, down: boolean)
	local key = MOUSE_KEYS[name] or name
	if down then
		press(machine, key)
	else
		release(machine, key)
	end
	-- Afterwards, because a modifier has to be down before the key it modifies.
	machine.bindingKeys[key] = if down then true else nil
end

-- A GuiButton went down or up under a finger or the mouse.
function InputActions.button(machine: any, button: any, down: boolean)
	if down then
		press(machine, nil, button)
	else
		release(machine, nil, button)
	end
end

------------------------------------------------------------------------------------------------
-- Members
------------------------------------------------------------------------------------------------

local function checkState(kind: string, value: any)
	local expected = STATES[kind].kind
	if Types.typeof(value) ~= expected then
		error(`Expected a {expected} for an action of type {kind}, got {Types.typeof(value)}`, 3)
	end
end

local function deviceOf(binding: any): string
	local key = binding.KeyCode.Name
	if binding.UIButton or string.sub(key, 1, 5) == "Touch" then
		return "Touch"
	elseif string.sub(key, 1, 6) == "Button" or string.sub(key, 1, 4) == "DPad" or string.sub(key, 1, 5) == "Thumb" then
		return "Gamepad"
	end
	return "KeyboardAndMouse"
end

local function preferred(action: any): { any }
	local device = action[MACHINE]:service("UserInputService").PreferredInput.Name
	local list = {}
	for _, binding in bindingsOf(action) do
		if deviceOf(binding) == device then
			table.insert(list, binding)
		end
	end
	return list
end

ClassDb.method("InputContext", "GetInputActions", actionsOf)
ClassDb.getter("InputAction", "PreferredBinding", function(self)
	return preferred(self)[1]
end)
ClassDb.methods("InputAction", {
	GetInputBindings = bindingsOf,
	GetPreferredBindingList = preferred,
	GetState = function(self)
		local rest = STATES[self.Type.Name].rest
		local state = self[DATA].state
		return if typeof(state) == typeof(rest) then state else rest
	end,
	Fire = function(self, value)
		checkState(self.Type.Name, value)
		if live(self) then
			setState(self, value)
		end
	end,
})
ClassDb.method("InputBinding", "Fire", function(self, value)
	if self.Type.Name ~= "Scriptable" then
		error("InputBinding:Fire needs a binding whose Type is Scriptable", 2)
	end
	local action = self[F.parent]
	if action and action[INFO].name == "InputAction" then
		checkState(action.Type.Name, value)
		self[DATA].fired = value
		refresh(action)
	end
end)

return InputActions
