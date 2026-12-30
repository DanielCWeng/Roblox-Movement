--!strict
--[[
	Camera: shoulder, shake, field of view, and who may move the camera. Owner: CORE_FEEL.
	Roblox's own camera does orbit, zoom, touch and stick. This module adds to it one step later each frame; it takes its
	direction back from CurrentCamera, so turning the camera means turning that.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Settings = require("../Modes/Settings")
local Shake = require("./Shake")

type Kick = { Degrees: number, At: number, Seconds: number }

local Rules = Config.Feel.Camera

local Camera = {}

local look = Vector3.new(0, 0, -1) -- the player's own direction, also while a scene has the camera
local distance = Rules.Distance
local focus = Vector3.zero
local own = CFrame.identity -- the finished view without shake
local taker: string? = nil
local turned: Vector3? = nil -- somebody wants the camera to look there from now on
local kicks: { Kick } = {}
local sprint = 0
local blend = { From = CFrame.identity, Fov = Rules.FieldOfView, At = 0, Seconds = 0 }

-- kind: Tiny, Light, Medium, Heavy (Config.Feel.Shake). at: where it happened; nil = at the player.
function Camera.shake(kind: string, at: Vector3?, mine: boolean?)
	Shake.add(kind, if at then (at - focus).Magnitude else 0, mine ~= false)
end

-- Adds degrees for a moment. The largest one counts; they don't add up beyond Config.Feel.Camera.MaxFovAdd.
function Camera.kick(degrees: number, seconds: number?)
	table.insert(kicks, { Degrees = degrees, At = os.clock(), Seconds = seconds or Rules.HitFovSeconds })
end

-- Cutscenes and the character select take the camera and set it themselves. Taking it twice is an error.
function Camera.take(owner: string)
	assert(taker == nil or taker == owner, `{owner} wants the camera, but {taker} has it`)
	taker = owner
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
end

-- Gives it back, easing from where it is now to the player's own view.
function Camera.give(owner: string, blendSeconds: number?)
	if taker ~= owner then
		return
	end
	taker = nil
	local camera = workspace.CurrentCamera
	blend = {
		From = camera.CFrame,
		Fov = camera.FieldOfView,
		At = os.clock(),
		Seconds = blendSeconds or Rules.SceneBlendSeconds,
	}
	camera.CameraType = Enum.CameraType.Custom
	Camera.turn(look)
end

function Camera.isTaken(): boolean
	return taker ~= nil
end

-- Where the player's own camera would be now, also while somebody else has it.
function Camera.own(): CFrame
	return own
end

function Camera.look(): Vector3
	return look
end

-- Studs between the camera and what it circles around; next to nothing in first person.
function Camera.distance(): number
	return distance
end

-- Looks this way from the next frame on, level with the ground: after a teleport or a scene.
function Camera.turn(direction: Vector3)
	local flat = Vector3.new(direction.X, 0, direction.Z)
	if flat.Magnitude > 0.01 then
		local down = math.rad(12)
		turned = flat.Unit * math.cos(down) - Vector3.new(0, math.sin(down), 0)
	end
end

-- Part of the way towards a direction, every frame: the lock-on of the gamepad.
function Camera.turnTowards(direction: Vector3, share: number)
	if direction.Magnitude > 0.1 then
		turned = look:Lerp(direction.Unit, share).Unit
	end
end

------------------------------------------------------------------------------------------------
-- For CameraSystem, once a frame after Roblox's camera
------------------------------------------------------------------------------------------------

local function kicked(): number
	local now, most = os.clock(), 0
	local rise = Rules.FovInFrames / Config.Feel.FPS
	for i = #kicks, 1, -1 do
		local kick = kicks[i]
		local passed = now - kick.At
		if passed > rise + kick.Seconds then
			table.remove(kicks, i)
			continue
		end
		local u = if passed < rise then passed / rise else 1 - (passed - rise) / kick.Seconds
		local degrees = kick.Degrees * u * (2 - u)
		if math.abs(degrees) > math.abs(most) then
			most = degrees
		end
	end
	return most
end

local function fieldOfView(sprinting: boolean, dt: number): number
	local goal = if sprinting then Rules.SprintFov else 0
	local step = Rules.SprintFov / Rules.SprintFovSeconds * dt
	sprint += math.clamp(goal - sprint, -step, step)
	local kick = kicked()
	local add = if math.abs(kick) > math.abs(sprint) then kick else sprint
	return Settings.get("FieldOfView") + math.clamp(add, -Rules.MaxFovAdd, Rules.MaxFovAdd)
end

-- Reads what Roblox's camera has done. Returns where it looks from and at, or nil while somebody else has the camera.
function Camera.read(): (Vector3?, Vector3)
	if taker then
		return nil, look
	end
	local camera = workspace.CurrentCamera
	focus = camera.Focus.Position
	distance = (camera.CFrame.Position - focus).Magnitude
	look = turned or camera.CFrame.LookVector
	turned = nil
	return focus, look
end

-- offset: how far the shoulder and the head have moved the view, in the world.
function Camera.write(offset: Vector3, sprinting: boolean, dt: number)
	local camera = workspace.CurrentCamera
	local at = focus + offset - look * distance
	own = CFrame.lookAt(at, at + look)
	local fov = fieldOfView(sprinting, dt)
	if taker then
		return
	end
	local view = own * Shake.now(distance < 1)
	local since = os.clock() - blend.At
	if since < blend.Seconds then
		local u = since / blend.Seconds
		u = u * u * (3 - 2 * u)
		view = blend.From:Lerp(view, u)
		fov = blend.Fov + (fov - blend.Fov) * u
	end
	camera.CFrame = view
	camera.FieldOfView = fov
end

return Camera
