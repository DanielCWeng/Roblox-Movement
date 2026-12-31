--!nonstrict
--[[
	SharedPoses: how anybody moves who has nothing of their own: a wooden figure that has watched a lot of boxing.
	A character's Poses module replaces any of these by giving its own the same name.
]]

local poses = {}
for _, part in
	{
		require("./Shared/Moving"),
		require("./Shared/Punches"),
		require("./Shared/Guarding"),
		require("./Shared/Hurting"),
		require("./Shared/Showing"),
		require("./Shared/Acting"),
		require("./Shared/Emoting"),
		require("./Shared/EmotingTogether"),
		require("./Shared/Blundering"),
	}
do
	for name, anim in part do
		poses[name] = anim
	end
end
return poses
