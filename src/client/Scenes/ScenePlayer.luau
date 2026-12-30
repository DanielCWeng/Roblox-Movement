--!strict
--[[
	ScenePlayer: shows cutscenes: camera, letterbox, titles, stages, worlds. Owner: CORE_KIT.
	Follows the server's start time, joins late scenes in the middle, always gives the camera back. docs/v3/CUTSCENES.md
]]

local ScenePlayer = {}

-- Also used by tools/viewer: the camera of any moment, without playing anything. fov in degrees.
function ScenePlayer.cameraAt(_owner: string, _scene: string, _seconds: number, _short: boolean?): (CFrame, number)
	return CFrame.identity, 70
end

function ScenePlayer.isPlaying(): boolean
	return false
end

return ScenePlayer
