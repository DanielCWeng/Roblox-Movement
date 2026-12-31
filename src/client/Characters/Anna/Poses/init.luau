--!nonstrict
--[[
	Anna's animations, by the name of the move or of the shared pose they replace. A name with :Riding is for the saddle only
	(Anim/Animator.find); what has no such pose of its own gets one here, made from the one for people on foot.
]]

local Saddle = require("@self/Saddle")
local SharedPoses = require("../../Anim/SharedPoses")

local RIDING = ":Riding"

local poses = {}
for _, part in
	{
		require("@self/Stance"),
		require("@self/AirJump"),
		require("@self/Bell"),
		require("@self/Skills"),
		require("@self/Acting"),
		require("@self/Emotes"),
	}
do
	for name, anim in part do
		poses[name] = anim
	end
end
local raised = {}
for _, part in { SharedPoses, poses } do
	for name, anim in part do
		raised[name .. RIDING] = Saddle.raise(anim)
	end
end
for name, anim in Saddle.Poses do
	raised[name .. RIDING] = anim
	poses[name] = poses[name] or anim -- skills that there are in the saddle only
end
for name, anim in raised do
	poses[name] = anim
end
return poses
