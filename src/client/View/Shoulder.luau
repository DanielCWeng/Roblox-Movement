--!strict
--[[
	Shoulder: how far the view stands beside the body. With the lock on it looks over the right shoulder,
	and in every mode it follows a part of the head's movement, so that leaps and falls are felt. From a saddle it looks from higher up. Never into a wall.
	Numbers: Config.Feel.Camera.
]]

local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Settings = require("../Modes/Settings")
local Stature = require("@game/ReplicatedStorage/Shared/Core/Stature")

local Rules = Config.Feel.Camera
local MOST_FOLLOW = 2 -- studs
local HEAD_HEIGHT = 0.8 -- where the head is on a standing body: this many root heights above its middle

local Shoulder = {}

local beside = 0 -- 0 behind the body, 1 at the shoulder
local follow = Vector3.zero
local behind = 0 -- studs the view hangs back below a body that has jumped in the air
local leaping = false
local eye = 0 -- studs the view is higher than on foot
local lastHeight = 0

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true

-- The part of the way that is free, for a camera of WallRadius.
local function free(from: Vector3, way: Vector3): number
	if way.Magnitude < 0.01 then
		return 1
	end
	local hit = workspace:Spherecast(from, Rules.WallRadius, way, rays)
	return if hit then math.clamp((hit.Distance - 0.05) / way.Magnitude, 0, 1) else 1
end

local function headMoved(body: ClientTypes.Body): Vector3
	local head = body.Model:FindFirstChild("Head") :: BasePart?
	if not head then
		return Vector3.zero
	end
	local rest = body.Root.Position + Vector3.new(0, body.Root.Size.Y * HEAD_HEIGHT + eye, 0)
	local moved = head.Position - rest
	return if moved.Magnitude > MOST_FOLLOW then moved.Unit * MOST_FOLLOW else moved
end

-- A second jump: the view stays behind a little and comes after, or it would be a jerk in the middle of the flight.
function Shoulder.leap()
	leaping = true
end

local function comeAfter(body: ClientTypes.Body, dt: number): Vector3
	local rules = Config.Feel.Jump.Air
	local height = body.Root.Position.Y
	local up = height - lastHeight
	lastHeight = height
	if leaping and up > 0 and up < MOST_FOLLOW then
		behind += up * rules.CameraLag
	else
		leaping = false
	end
	behind *= math.exp(-rules.CameraLagSharpness * dt)
	return Vector3.new(0, -behind, 0)
end

-- How far the view moves from Roblox's own, in the world. locked: over the shoulder.
function Shoulder.step(
	body: ClientTypes.Body?,
	focus: Vector3,
	look: Vector3,
	distance: number,
	locked: boolean,
	dt: number
): Vector3
	local firstPerson = distance < 1
	local goal = if locked and not firstPerson and body then 1 else 0
	beside += (goal - beside) * (1 - math.exp(-Rules.ShoulderSharpness * dt))
	if not body or firstPerson then
		follow, behind = Vector3.zero, 0
		return Vector3.zero
	end
	rays.FilterDescendantsInstances = { body.Model.Parent :: Instance }
	local high = Stature.of(body.Character, body.Model:GetAttribute("Style")).EyeStuds
	eye += (high - eye) * (1 - math.exp(-Rules.HeadFollowSharpness * dt))
	local wanted = headMoved(body) * Settings.get("HeadFollow")
	follow += (wanted - follow) * (1 - math.exp(-Rules.HeadFollowSharpness * dt))

	local right = look:Cross(Vector3.yAxis)
	right = if right.Magnitude > 0.01 then right.Unit else Vector3.xAxis
	local side = (right * Rules.ShoulderOffset[1] + Vector3.new(0, Rules.ShoulderOffset[2], 0)) * beside
	-- Both the point it circles around and the camera itself have to stay on this side of a wall.
	local share = math.min(free(focus, side), free(focus - look * distance, side))
	return side * share + follow + comeAfter(body, dt) + Vector3.new(0, eye, 0)
end

return Shoulder
