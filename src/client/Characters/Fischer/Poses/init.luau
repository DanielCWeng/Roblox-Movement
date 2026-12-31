--!nonstrict
-- Fischer's animations, by the name of the move or of the shared pose they replace. How they are written: Anim/Clip.

local poses = {}
local parts = {
	require("@self/Stance"),
	require("@self/AirJump"),
	require("@self/Punches"),
	require("@self/Hammer"),
	require("@self/Skills"),
	require("@self/Pawn"),
	require("@self/Heavy"),
	require("@self/Awake"),
	require("@self/Acting"),
	require("@self/Gestures"),
	require("@self/Blackboard"),
}
for _, part in parts do
	for name, anim in part do
		poses[name] = anim
	end
end
return poses
