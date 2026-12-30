--!strict
--[[
	ShiftLock: our own lock; Roblox's is switched off. Owner: CORE_FEEL. The interface draws its button and its reticle.
	It only changes how you walk and where the camera sits: attacks go where you look either way.
]]

local Camera = require("../View/Camera")
local Settings = require("../Modes/Settings")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")
local UserInputService = game:GetService("UserInputService")

local FIRST_PERSON = 0.8 -- the camera is this close to the head: that counts as locked

local ShiftLock = {
	Changed = Signal.new() :: Signal.Signal<boolean>,
}

local on = false
local free = false -- a menu is open: the mouse is needed
local holding = false -- we have caught the mouse

function ShiftLock.isOn(): boolean
	return on
end

function ShiftLock.set(wanted: boolean)
	if on ~= wanted then
		on = wanted
		ShiftLock.Changed:Fire(on)
	end
end

function ShiftLock.toggle()
	ShiftLock.set(not on)
end

function ShiftLock.isFirstPerson(): boolean
	return Camera.distance() < FIRST_PERSON
end

-- Does the body look where the camera looks? True in first person as well.
function ShiftLock.facesCamera(): boolean
	return on or ShiftLock.isFirstPerson()
end

function ShiftLock.freeMouse(wanted: boolean)
	free = wanted
end

-- Every frame after Roblox's camera, which gives the mouse free again each time.
function ShiftLock.step()
	local wanted = on and not free
	if wanted then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	elseif holding then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
	if wanted ~= holding then
		holding = wanted
		UserInputService.MouseIconEnabled = not wanted
	end
end

-- Hit with the setting "Keep the lock when I am hit" off.
function ShiftLock.wasHit()
	if not Settings.get("LockOnStun") then
		ShiftLock.set(false)
	end
end

return ShiftLock
