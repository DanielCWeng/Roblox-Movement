--!strict
--[[
	Camera: shoulder, shake, field of view, and who may move the camera. Owner: CORE_FEEL.
	Roblox's own camera does orbit, zoom, touch and stick. This module adds to it one step later each frame.
]]

local Camera = {}

-- kind: Tiny, Light, Medium, Heavy (Config.Feel.Shake). at: where it happened; nil = at the player.
function Camera.shake(_kind: string, _at: Vector3?, _mine: boolean?) end

-- Adds degrees for a moment. The largest one counts; they don't add up beyond Config.Feel.Camera.MaxFovAdd.
function Camera.kick(_degrees: number, _seconds: number?) end

-- Cutscenes and the character select take the camera and set it themselves. Taking it twice is an error.
function Camera.take(_owner: string) end

-- Gives it back, easing from where it is now to the player's own view.
function Camera.give(_owner: string, _blendSeconds: number?) end

-- Where the player's own camera would be now, also while somebody else has it.
function Camera.own(): CFrame
	return workspace.CurrentCamera.CFrame
end

function Camera.look(): Vector3
	return workspace.CurrentCamera.CFrame.LookVector
end

return Camera
