--!strict
-- What the sisters' moves look like, by the name of the move or of the cue the server sends. How it works: ClientTypes.Cue

local effects: { [string]: any } = {}
for _, part in
	{
		require("@self/Punches") :: any,
		require("@self/Claps") :: any,
		require("@self/Decks") :: any,
		require("@self/Drop") :: any,
		require("@self/Cards") :: any,
		require("@self/EveryCard") :: any,
		require("@self/Bluff") :: any,
		require("@self/Gambit") :: any,
		require("@self/LooseQueen") :: any,
		require("@self/Together") :: any,
		require("@self/AirJump") :: any,
	}
do
	for name, effect in part do
		effects[name] = effect
	end
end
return effects
