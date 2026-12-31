--!strict
-- What Fischer's moves look like, by the name of the move or of the cue the server sends. How it works: ClientTypes.Cue

local effects: { [string]: any } = {}
local parts: { any } = {
	require("@self/Body").Effects,
	require("@self/Bishop"),
	require("@self/Pawn"),
	require("@self/Rook").Effects,
	require("@self/Queen"),
	require("@self/Rooms"),
	require("@self/Awake"),
	require("@self/Visit"),
	require("@self/Tally"),
	require("@self/AirJump"),
}
for _, part in parts do
	for name, effect in part do
		effects[name] = effect
	end
end
return effects
