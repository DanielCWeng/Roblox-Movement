--!strict
--[[
	Input: devices become buttons. Owner: CORE_FEEL. The touch buttons are drawn by Screens/Touch, which calls press.
	Button names are those of Net.Buttons, plus "Lock", "Emotes", "Players", "Menu" and "Interact", which stay on the client.
]]

local Input = {}

function Input.press(_button: string, _down: boolean) end

-- "Mouse", "Gamepad" or "Touch": what was used last. Events.DeviceChanged tells when it changes.
function Input.device(): string
	return "Mouse"
end

-- What to print on a key cap: "F", "RT", or "" on touch.
function Input.label(_button: string): string
	return ""
end

-- Menus turn fighting off while they are open. Every reason has to be taken back.
function Input.hold(_reason: string, _on: boolean) end

-- The interface listens to "Emotes", "Players", "Menu" and "Interact" here.
function Input.on(_button: string, _handler: (down: boolean) -> ()): () -> ()
	return function() end
end

return Input
