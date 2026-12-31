--!strict
-- What Wild Card's moves look like, by the name of the move or of the cue the server sends. How it works: ClientTypes.Cue

local effects: { [string]: any } = {}
local parts: { any } = {
	require("@self/Skills"),
	require("@self/Tap"),
	require("@self/Awake"),
	require("@self/Body"),
	require("@self/AirJump"),
}
for _, part in parts do
	for name, effect in part do
		effects[name] = effect
	end
end
return effects
