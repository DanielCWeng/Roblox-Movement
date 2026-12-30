--!strict
-- Muted: players whose duel requests one doesn't want to see. For this visit only; for good there is a setting.

local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

local Muted = {
	Changed = Signal.new() :: Signal.Signal<>,
}

local list: { [number]: boolean } = {}

function Muted.is(userId: number): boolean
	return list[userId] == true
end

function Muted.set(userId: number, on: boolean)
	list[userId] = (if on then true else nil) :: any
	Muted.Changed:Fire()
end

return Muted
