--!strict
-- What Magnus's moves look like, by the name of the move or of the cue the server sends. How it works: ClientTypes.Cue

local effects: { [string]: any } = {}
for _, part in
	{
		require("@self/Skills") :: any,
		require("@self/Awake") :: any,
		require("@self/Marks") :: any,
		require("@self/AirJump") :: any,
	}
do
	for name, effect in part do
		effects[name] = effect
	end
end
return effects
