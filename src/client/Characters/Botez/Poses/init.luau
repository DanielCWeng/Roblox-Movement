--!nonstrict
--[[
	The sisters' animations, by the name of the move or of the shared pose they replace. A name with :Elder or :Younger is for
	that one only (Anim/Animator.find). How they are written: Anim/Clip.
]]

local poses = {}
for _, part in
	{
		require("@self/Younger"),
		require("@self/Elder"),
		require("@self/AirJump"),
		require("@self/Boxing"),
		require("@self/Kicks"),
		require("@self/Decks"),
		require("@self/Cards"),
		require("@self/Both"),
		require("@self/Helper"),
		require("@self/Acting"),
		require("@self/Turns"),
		require("@self/Winning"),
		require("@self/Emotes"),
	}
do
	for name, anim in part do
		poses[name] = anim
	end
end
return poses
