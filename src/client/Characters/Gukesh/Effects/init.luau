--!strict
-- What Gukesh's moves look like, by the name of the move or of the cue the server sends. How it works: ClientTypes.Cue

local effects: { [string]: any } = {}
for _, part in
	{
		require("@self/Punches") :: any,
		require("@self/AirJump") :: any,
		require("@self/Lines") :: any,
		require("@self/Deep") :: any,
		require("@self/King") :: any,
		require("@self/Eyes") :: any,
		require("@self/Lights") :: any,
		require("@self/Aura") :: any,
	}
do
	for name, effect in part do
		effects[name] = effect
	end
end
return effects
