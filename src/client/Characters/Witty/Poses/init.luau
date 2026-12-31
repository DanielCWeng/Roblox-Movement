--!nonstrict
-- Every pose of Knight Visitor, by name. The moves find theirs by the move's name.

local PARTS = {
	require("@self/Stance"),
	require("@self/AirJump"),
	require("@self/Strikes"),
	require("@self/Skills"),
	require("@self/Awake"),
	require("@self/Acting"),
	require("@self/Show"),
}

local all = {}
for _, part in PARTS do
	for name, anim in part do
		all[name] = anim
	end
end
return all
