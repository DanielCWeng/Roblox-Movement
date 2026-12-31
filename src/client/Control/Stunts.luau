--!strict
--[[
	Stunts: what bodies do with the place: rolling off a high landing, hopping over things, pulling themselves up.
	Nobody sends a message for these. Every client reads them off the bodies it sees, its own included, so that all look the same.
]]

local Animator = require("../Anim/Animator")
local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../Fx/Fx")
local Sounds = require("../Sound/Sounds")
local StuntPoses = require("./StuntPoses")

type Body = ClientTypes.Body
type Watch = {
	Top: number, -- of the root, since it left the ground
	Falling: boolean,
	Busy: number, -- its own time until which a hop or a climb goes on
}

local Feel = Config.Feel
local FPS = Feel.FPS
local FALLING = 30 -- studs per second downwards: more than a step off a kerb
local LANDED = 6 -- slower than this again: there is ground
local RISING = 50 -- no jump is that fast (Feel.Jump.Power)
local WALL_AHEAD = 4
local KNEE = Feel.Walk.StepUp
local SLOPE = 0.6 -- the upward part of a normal: what lies flatter is run up
local ON_FLOOR = 0.8 -- studs from the feet to the floor
local MOVING = 6
local ROLL_FRAMES = 24
local LAYER = "Action"

local Stunts = {}

local watches: { [Body]: Watch } = setmetatable({}, { __mode = "k" }) :: any

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true

local function feetOf(body: Body): Vector3
	return body.Root.Position - Vector3.new(0, body.Humanoid.HipHeight + body.Root.Size.Y / 2, 0)
end

-- How high the thing right in front is, from the feet; nil if there is nothing one could get onto.
local function ledge(body: Body): number?
	rays.FilterDescendantsInstances = { body.Model.Parent :: Instance }
	local feet, ahead = feetOf(body), body.Root.CFrame.LookVector
	local wall = workspace:Raycast(feet + Vector3.new(0, KNEE, 0), ahead * WALL_AHEAD, rays)
	if not wall or wall.Normal.Y > SLOPE then
		return nil
	end
	local reach = Feel.Vault.MaxClimbHeight + 1
	local over = feet + ahead * (wall.Distance + 0.4) + Vector3.new(0, reach, 0)
	local top = workspace:Raycast(over, Vector3.new(0, -reach, 0), rays)
	return if top then top.Position.Y - feet.Y else nil
end

local function onFloor(body: Body): boolean
	rays.FilterDescendantsInstances = { body.Model.Parent :: Instance }
	local down = body.Humanoid.HipHeight + body.Root.Size.Y / 2 + ON_FLOOR
	return workspace:Raycast(body.Root.Position, Vector3.new(0, -down, 0), rays) ~= nil
end

local function busy(body: Body): boolean
	return Animator.isPlaying(body, LAYER) or body.Model:GetAttribute("Downed") == true
end

local function landed(body: Body, fallen: number)
	if fallen < Feel.Jump.HardLandingStuds then
		return
	end
	local speed = body.Root.AssemblyLinearVelocity
	Fx.dust(feetOf(body), 3)
	Sounds.play("BodyFall", body.Root, { Volume = 0.5 })
	if Vector3.new(speed.X, 0, speed.Z).Magnitude > MOVING and not busy(body) then
		Animator.playAnim(body, StuntPoses.Roll, LAYER, { Seconds = ROLL_FRAMES / FPS, FadeSeconds = 0.04 })
	end
end

local function climbs(body: Body, watch: Watch)
	local height = ledge(body)
	if not height or height < KNEE or busy(body) then
		return
	end
	local hop = height <= Feel.Vault.MaxHeight
	local seconds = (if hop then Feel.Vault.VaultFrames else Feel.Vault.ClimbFrames) / FPS
	watch.Busy = Bodies.time(body) + seconds
	Animator.playAnim(body, if hop then StuntPoses.Hop else StuntPoses.Climb, LAYER, {
		Seconds = seconds,
		FadeSeconds = 0.04,
	})
	Sounds.play("Swing", body.Root, { Volume = 0.6 })
end

local function look(body: Body)
	local watch = watches[body]
	local height, speed = body.Root.Position.Y, body.Root.AssemblyLinearVelocity.Y
	if not watch then
		watch = { Top = height, Falling = false, Busy = 0 }
		watches[body] = watch
	end
	if speed > RISING and Bodies.time(body) > watch.Busy then
		climbs(body, watch)
	end
	-- Fast downwards with the floor under the feet is a slope or a staircase, not a fall.
	local grounded = math.abs(speed) < LANDED or onFloor(body)
	if not grounded then
		if speed > LANDED then
			watch.Falling, watch.Top = false, height -- a second jump has ended the fall
		end
		watch.Falling = watch.Falling or speed < -FALLING
	else
		if watch.Falling and Bodies.time(body) > watch.Busy then
			landed(body, watch.Top - height)
		end
		watch.Falling, watch.Top = false, height
	end
	watch.Top = math.max(watch.Top, height)
end

-- Every frame, by ControlSystem.
function Stunts.step()
	for id, body in Bodies.all() do
		if id > 0 and body.Root.Parent then
			look(body)
		end
	end
end

return Stunts
