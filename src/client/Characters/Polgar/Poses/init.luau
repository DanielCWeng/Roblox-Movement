--!nonstrict
-- Polgar's animations, by the name of the move or of the shared pose they replace. How they are written: Anim/Clip.

local poses = {}
for _, part in
	{
		require("@self/Stance"),
		require("@self/AirJump"),
		require("@self/Punches"),
		require("@self/Cords"),
		require("@self/Skills"),
		require("@self/Awake"),
		require("@self/Acting"),
		require("@self/Emotes"),
		require("@self/Clips"), -- last: what was made in Blender goes before what is written in code
	}
do
	for name, anim in part do
		poses[name] = anim
	end
end
return poses
