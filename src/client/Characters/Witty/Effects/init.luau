--!strict
-- What Knight Visitor's moves and helpers look like, by the names the server uses. docs/v3/characters/witty.md

local all = {}
for _, part in
	{
		require("@self/Body"),
		require("@self/Storm"),
		require("@self/Bonjour"),
		require("@self/Gambits"),
		require("@self/Beam"),
		require("@self/Loyal"),
		require("@self/King"),
		require("@self/Orders"),
		require("@self/AirJump"),
	} :: { { [string]: any } }
do
	for name, effect in part do
		all[name] = effect
	end
end
return all
