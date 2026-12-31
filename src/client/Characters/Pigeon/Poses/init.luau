--!nonstrict
-- The Pigeon's animations, by the name of the move or of the shared pose they replace. How they are written: Anim/Clip, ./Steady.

local poses = {}
for _, part in
	{
		require("@self/Stance"),
		require("@self/AirJump"),
		require("@self/Punches"),
		require("@self/Skills"),
		require("@self/Awake"),
		require("@self/Acting"),
		require("@self/Emotes"),
	}
do
	for name, anim in part do
		poses[name] = anim
	end
end
return poses
