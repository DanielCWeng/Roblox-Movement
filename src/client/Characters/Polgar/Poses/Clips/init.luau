--!nonstrict
-- Animations made in Blender, one file each, written by tools/blender/export_poses.py. They replace the coded pose of the same
-- name. Delete a file and the coded one is back.

local clips = {}
for _, module in script:GetChildren() do
	if module:IsA("ModuleScript") then
		local clip = (require)(module)
		clips[clip.Name] = clip
	end
end
return clips
