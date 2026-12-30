--!strict
-- Notice: a small sentence of our own for the player, shown by Screens/Toasts like the server's.

local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

return {
	Said = Signal.new() :: Signal.Signal<string>,
}
