--!nonstrict
-- Magnus's animations, by the name of the move or of the shared pose they replace. How they are written: Anim/Clip.

local poses = {}
for _, part in
	{
		require("@self/Stance"),
		require("@self/AirJump"),
		require("@self/String"),
		require("@self/Skills"),
		require("@self/Awake"),
		require("@self/Acting"),
		require("@self/Emoting"),
		require("@self/Slam"),
		require("@self/Late"),
	}
do
	for name, anim in part do
		poses[name] = anim
	end
end
return poses
