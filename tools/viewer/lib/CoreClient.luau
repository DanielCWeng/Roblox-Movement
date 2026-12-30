--[[
	CoreClient: the parts of Roblox's PlayerModule that a player's machine always runs: movement keys, the
	third-person camera with zoom and wall avoidance, and shift lock. Game code can replace either half, disable the
	controls through PlayerModule, or take the camera over with CameraType.Scriptable.
]]

local roblox = require("@lune/roblox")

local Humanoids = require("./Humanoids")
local Instances = require("./Instances")
local Parts = require("./Parts")

local CoreClient = {}

local F = Instances.Fields
local PROPS, DATA, PARENT = F.props, F.data, F.parent
local Vector3, CFrame, Enum = roblox.Vector3, roblox.CFrame, roblox.Enum

local SHIFT_LOCK_OFFSET = Vector3.new(1.75, 0, 0)
local TURNED = math.cos(math.rad(0.1))
local HEAD_OFFSET = Vector3.new(0, 1.5, 0)

-- Camera and control state of one client.
function CoreClient.new(machine: any): any
	return {
		yaw = 0, -- radians; 0 looks along -Z
		pitch = math.rad(-12),
		zoom = 12.5,
		shiftLock = false,
		controls = true,
		hidden = 0, -- how much of the own character is hidden
		stick = Vector3.zero, -- thumbstick or touch input, camera-relative
		machine = machine,
	}
end

local function humanoidOf(machine: any): any
	local character = machine.player and machine.player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

-- Camera-relative movement asked for by the player.
function CoreClient.moveVector(core: any): any
	local keys = core.machine.keys
	local x = (if keys.D then 1 else 0) - (if keys.A then 1 else 0)
	local z = (if keys.S or keys.Down then 1 else 0) - (if keys.W or keys.Up then 1 else 0)
	local v = Vector3.new(x, 0, z) + core.stick
	return if v.Magnitude > 1 then v.Unit else v
end

function CoreClient.control(core: any)
	local humanoid = humanoidOf(core.machine)
	if not humanoid then
		return
	end
	if core.controls then
		humanoid:Move(CoreClient.moveVector(core), true)
		if core.machine.keys.Space or core.machine.keys.ButtonA then
			humanoid.Jump = true
		end
	end
end

function CoreClient.camera(core: any)
	local machine = core.machine
	local camera = machine:service("Workspace").CurrentCamera
	local input = machine:service("UserInputService")
	if core.shiftLock and machine.player.DevEnableMouseLock then
		input.MouseBehavior = Enum.MouseBehavior.LockCenter
		core.locked = true
	elseif core.locked then
		input.MouseBehavior = Enum.MouseBehavior.Default
		core.locked = false
	end
	-- Roblox's camera starts from CurrentCamera's direction, so a game turns it by turning that.
	local look = camera.CFrame.LookVector
	if core.looked and look:Dot(core.looked) < TURNED then
		core.yaw, core.pitch = math.atan2(-look.X, -look.Z), math.asin(math.clamp(look.Y, -1, 1))
	end
	local humanoid = humanoidOf(machine)
	local rotation = CFrame.fromEulerAnglesYXZ(core.pitch, core.yaw, 0)
	if humanoid then
		-- In shift lock and first person the character turns with the camera.
		local follow = (core.locked or core.zoom < 0.6) and camera.CameraType ~= Enum.CameraType.Scriptable
		humanoid[DATA].cameraYaw = if follow then core.yaw else nil
	end
	if camera.CameraType == Enum.CameraType.Scriptable then
		return
	end
	local subject = camera.CameraSubject or humanoid
	local focus
	if subject and Instances.isA(subject, "Humanoid") then
		local root = Humanoids.rootOf(subject)
		if not root then
			return
		end
		local offset = subject.CameraOffset
		focus = root[PROPS].CFrame.Position + HEAD_OFFSET + root[PROPS].CFrame:VectorToWorldSpace(offset)
	elseif subject and Instances.isA(subject, "BasePart") then
		focus = subject[PROPS].CFrame.Position
	else
		return
	end
	local zoom = math.clamp(core.zoom, machine.player.CameraMinZoomDistance, machine.player.CameraMaxZoomDistance)
	if core.locked and zoom > 0.6 then
		focus += rotation:VectorToWorldSpace(SHIFT_LOCK_OFFSET)
	end
	-- Pull the camera in when something solid is between it and the character.
	local back = -rotation.LookVector * zoom
	local model = subject[PARENT]
	local hit, t = Parts.cast(machine.space, focus, back, 0.3, function(part)
		if part.CanCollide == false or (part.Transparency or 0) >= 0.25 then
			return false
		end
		local node = part
		while node do
			if node == model then
				return false
			end
			node = node[PARENT]
		end
		-- Other characters never block the camera.
		return not (part[PARENT] and part[PARENT]:FindFirstChildOfClass("Humanoid"))
	end)
	if hit then
		back *= math.max(0.05, t)
	end
	camera.CFrame = rotation + (focus + back)
	core.looked = camera.CFrame.LookVector
	camera.Focus = CFrame.new(focus)
	if model == (machine.player and machine.player.Character) then
		CoreClient.hideNear(core, model, back.Magnitude)
	end
end

-- Roblox hides the own character when the camera comes close to its head.
function CoreClient.hideNear(core: any, model: any, distance: number)
	local hidden = if distance < 2 then math.clamp(1 - (distance - 0.5) / 1.5, 0, 1) else 0
	if hidden == core.hidden then
		return
	end
	core.hidden = hidden
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			item.LocalTransparencyModifier = hidden
		end
	end
end

-- What `require(PlayerScripts.PlayerModule)` returns.
function CoreClient.module(core: any): any
	local controls = {
		Enable = function(_, on: boolean?)
			core.controls = on ~= false
		end,
		Disable = function()
			core.controls = false
			local humanoid = humanoidOf(core.machine)
			if humanoid then
				humanoid:Move(Vector3.zero)
			end
		end,
		GetMoveVector = function()
			return CoreClient.moveVector(core)
		end,
		GetActiveController = function()
			return nil
		end,
	}
	local cameras = {
		activeMouseLockController = {
			GetIsMouseLocked = function()
				return core.locked == true
			end,
			OnMouseLockToggled = function()
				core.shiftLock = not core.shiftLock
			end,
			EnableMouseLock = function(_, on: boolean)
				core.shiftLock = core.shiftLock and on
			end,
		},
		activeCameraController = {
			SetIsMouseLocked = function(_, on: boolean)
				core.shiftLock = on
			end,
			GetIsMouseLocked = function()
				return core.locked == true
			end,
			SetCameraToSubjectDistance = function(_, distance: number)
				core.zoom = distance
			end,
			GetCameraToSubjectDistance = function()
				return core.zoom
			end,
		},
	}
	return {
		GetControls = function()
			return controls
		end,
		GetCameras = function()
			return cameras
		end,
	}
end

return CoreClient
