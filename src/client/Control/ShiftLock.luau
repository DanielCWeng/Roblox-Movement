--!strict
-- ShiftLock: our own lock; Roblox's is switched off. Owner: CORE_FEEL. The interface draws its button and its reticle.

local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

local ShiftLock = {
	Changed = Signal.new() :: Signal.Signal<boolean>,
}

function ShiftLock.isOn(): boolean
	return false
end

function ShiftLock.set(_on: boolean) end

function ShiftLock.toggle()
	ShiftLock.set(not ShiftLock.isOn())
end

return ShiftLock
