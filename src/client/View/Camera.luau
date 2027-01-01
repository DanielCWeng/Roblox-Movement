--!strict
--[[
	Camera: shoulder, shake, field of view, and who may move the camera.
	Roblox's own camera does orbit, zoom, touch and stick. This module adds to it one step later each frame; it takes its
	direction back from CurrentCamera, so turning the camera means turning that.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Settings = require("../Modes/Settings")
local Shake = require("./Shake")
local Walls = require("./Walls")

type Kick = { Degrees: number, At: number, Seconds: number }

local Rules = Config.Feel.Camera

local Camera = {}

local look = Vector3.new(0, 0, -1) -- the player's own direction, also while a scene has the camera
local distance = Rules.Distance
local returning = false -- on the way back out from in front of a wall
local focus = Vector3.zero
local own = CFrame.identity -- the finished view without shake
local taker: string? = nil
local turned: Vector3? = nil -- somebody wants the camera to look there from now on
local kicks: { Kick } = {}
local sprint = 0
local lastOffset = Vector3.zero -- how far the shoulder had moved the view
local lowered, lowerTo = 0, 0 -- studs the eye is further down: see Camera.lower
local open = 1 -- share of the way from the head to the eye that nothing solid stands in
local blend = { From = CFrame.identity, Fov = Rules.FieldOfView, At = 0, Seconds = 0 }

local EYES = Vector3.new(0, 1.5, 0) -- above the middle of the body: what Roblox's camera circles around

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

-- The player's own view, as far as it is known before Roblox's camera has worked again.
local function home(): CFrame
	local subject = workspace.CurrentCamera.CameraSubject
	local root = subject and subject:IsA("Humanoid") and subject.RootPart
	if root then
		focus = root.Position + EYES
	end
	local at = focus + lastOffset - look * distance
	return CFrame.lookAt(at, at + look)
end

--[[
	Gives it back, easing from where it is now to the player's own view: where they looked before, or towards `direction`.
	A way home that is long or turns far is cut: nobody wants to fly through the sky or be spun around.
]]
function Camera.give(owner: string, blendSeconds: number?, direction: Vector3?)
	if taker ~= owner then
		return
	end
	taker = nil
	local camera = workspace.CurrentCamera
	Camera.turn(direction or look)
	look = turned or look
	own = home()
	local from = camera.CFrame
	local seconds = blendSeconds or Rules.SceneBlendSeconds
	if
		(from.Position - own.Position).Magnitude > Rules.CutHomeStuds
		or math.deg(from.LookVector:Angle(own.LookVector)) > Rules.CutHomeDegrees
	then
		seconds = 0
	end
	blend = { From = from, Fov = camera.FieldOfView, At = os.clock(), Seconds = seconds }
	if seconds <= 0 then
		camera.CFrame = own -- now, or this frame would show an empty set
		camera.FieldOfView = Settings.get("FieldOfView")
	end
	camera.CameraType = Enum.CameraType.Custom
end

-- Looks from so many studs further down, until told otherwise: the fighters stand higher in the picture, and there is room
-- for writing below them. 0: as always.
function Camera.lower(studs: number)
	lowerTo = studs
end

function Camera.isTaken(): boolean
	return taker ~= nil
end

-- Where the player's own camera would be now, also while somebody else has it.
function Camera.own(): CFrame
	return own
end

-- From where one aims: Camera.lower moves the picture, and a throw at the king would end in the floor in front of him.
function Camera.sight(): CFrame
	return own + Vector3.new(0, if distance < 1 then 0 else lowered * open, 0)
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

-- Just before Roblox's camera, which takes its direction from CurrentCamera: while the view blends home, CurrentCamera holds
-- a mixture, and the player would end up looking the way the last shot of a scene looked.
function Camera.before()
	if not taker and os.clock() - blend.At < blend.Seconds + 0.1 then
		workspace.CurrentCamera.CFrame = own
	end
end

-- The straight way home from in front of somebody leads through their head: go round it.
local function round(from: Vector3, to: CFrame, u: number): Vector3
	local way = to.Position - from
	local along = math.clamp((focus - from):Dot(way) / math.max(way:Dot(way), 0.01), 0, 1)
	local near = (from + way * along - focus).Magnitude
	local push = math.clamp(1 - near / Rules.AroundHeadStuds, 0, 1) * 1.4 * Rules.AroundHeadStuds
	return to.RightVector * push * math.sin(u * math.pi)
end

-- The part of the way back out from in front of a wall that one frame takes.
local function ease(dt: number): number
	return 1 - math.exp(-Rules.WallEaseSharpness * dt)
end

-- Reads what Roblox's camera has done. Returns where it looks from and at, or nil while somebody else has the camera.
function Camera.read(dt: number): (Vector3?, Vector3)
	if taker then
		return nil, look
	end
	local camera = workspace.CurrentCamera
	focus = camera.Focus.Position
	local wanted = (camera.CFrame.Position - focus).Magnitude
	-- Roblox's camera leaps out again as soon as nothing solid is behind it. A wheel or a pinch never moves it that far at once.
	returning = wanted > distance and (returning or (wanted - distance > Rules.WallLeapStuds and distance > 1))
	distance = if returning then distance + (wanted - distance) * ease(dt) else wanted
	returning = returning and wanted - distance > 0.05
	look = turned or camera.CFrame.LookVector
	turned = nil
	return focus, look
end

-- offset: how far the shoulder and the head have moved the view, in the world.
function Camera.write(offset: Vector3, sprinting: boolean, dt: number)
	local camera = workspace.CurrentCamera
	lowered += (lowerTo - lowered) * ease(dt)
	offset -= Vector3.new(0, if distance < 1 then 0 else lowered, 0)
	if not taker then
		lastOffset = offset
	end
	local way = offset - look * distance
	local free = Walls.behind(focus, way)
	open = if free < open then free else open + (free - open) * ease(dt)
	local at = focus + way * open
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
		local past = if distance < 1 then Vector3.zero else round(blend.From.Position, view, u)
		view = blend.From:Lerp(view, u) + past
		fov = blend.Fov + (fov - blend.Fov) * u
	end
	camera.CFrame = view
	camera.FieldOfView = fov
end

return Camera
