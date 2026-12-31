--!strict
-- Events: things that happened on this client, for systems that only want to know.

local ClientTypes = require("./ClientTypes")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

type Body = ClientTypes.Body

return {
	BodyAdded = Signal.new() :: Signal.Signal<Body>,
	BodyRemoved = Signal.new() :: Signal.Signal<Body>,
	LocalBodyChanged = Signal.new() :: Signal.Signal<Body?>,
	CastSeen = Signal.new() :: Signal.Signal<Body, string, number>, -- move id, cast id; for the frame bar
	CastOver = Signal.new() :: Signal.Signal<Body, number, string>, -- cast id, reason
	-- A blow as the server decided it: { Attacker, Victim, MoveId, Outcome, Damage, Badge, At, Killed }
	HitSeen = Signal.new() :: Signal.Signal<{ [string]: any }>,
	Refused = Signal.new() :: Signal.Signal<string, string>, -- button, reason code: the interface shakes the tile
	Said = Signal.new() :: Signal.Signal<Body?, string, number?>, -- a subtitle, already in the right version of the names; seconds
	Titled = Signal.new() :: Signal.Signal<string, string?>, -- big scene title, small line under it
	LetterboxChanged = Signal.new() :: Signal.Signal<boolean>,
	KnockoutSeen = Signal.new() :: Signal.Signal<{ [string]: any }>, -- { Victim, By, Assists, MoveId, Mine }
	-- Somebody hit something so hard that everything loose on this map jumps: where, and how many studs it is felt.
	TableShook = Signal.new() :: Signal.Signal<Vector3, number?>,
	RegionEntered = Signal.new() :: Signal.Signal<string>, -- a district of Config.Place, or "Domain"
	DeviceChanged = Signal.new() :: Signal.Signal<string>, -- "Mouse", "Gamepad", "Touch"
}
