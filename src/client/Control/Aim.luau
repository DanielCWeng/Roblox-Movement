--!strict
--[[
	Aim: where the player's attacks go. Owner: CORE_FEEL. With the lock on, and for skills on the mouse, that is where the
	camera looks. With the lock off a punch takes the best enemy near the stick or near the middle of the screen, and skills
	get a little help on touch and gamepad. The rules are in docs/v3/FEEL.md, section 7; choosing is Core/SoftTarget.
]]

local Bodies = require("../Bodies")
local Camera = require("../View/Camera")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Overlay = require("./Overlay")
local Own = require("./Own")
local Settings = require("../Modes/Settings")
local ShiftLock = require("./ShiftLock")
local SoftTarget = require("@game/ReplicatedStorage/Shared/Core/SoftTarget")

type Body = ClientTypes.Body

local Rules = Config.Feel.Aim
local SIGHT = 300 -- how far the middle of the screen reaches
local HELP: { [string]: number } = { Off = 0, Light = 0.5, Normal = 1 }

local Aim = {
	Device = "Mouse", -- written by Input
	LockedOn = nil :: Body?, -- gamepad lock-on, written by LockOn
}

local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Exclude
sight.RespectCanCollide = true

local walls = RaycastParams.new()
walls.FilterType = Enum.RaycastFilterType.Exclude
walls.RespectCanCollide = true

function Aim.mayHurt(body: Body): boolean
	local own = Own.Body
	return own ~= nil
		and body ~= own
		and body.Model:GetAttribute("Arena") == own.Model:GetAttribute("Arena")
		and body.Model:GetAttribute("Safe") ~= true
		and ((body.Model:GetAttribute("Health") :: number?) or 1) > 0
end

-- Out of sight by a move of their own (Fischer's No Cameras): blows still reach them, but nothing helps to find them.
function Aim.isHidden(body: Body): boolean
	return body.Model:GetAttribute("Hidden") == true
end

-- No wall in between, by the server's rule (Fight/Hitbox): nobody turns to, dashes at or flashes on somebody behind one.
function Aim.sees(body: Body): boolean
	local own = Own.Body
	if not own then
		return false
	end
	walls.FilterDescendantsInstances = { own.Model.Parent :: Instance }
	return workspace:Raycast(own.Root.Position, Overlay.position(body) - own.Root.Position, walls) == nil
end

-- Enemies within range as they are drawn, seen from the own body.
function Aim.enemies(range: number): { SoftTarget.Candidate }
	local list = {}
	local own = Own.Body
	if own then
		local here = Overlay.position(own)
		for id, body in Bodies.all() do
			local way = Overlay.position(body) - here
			if way.Magnitude <= range + 4 and Aim.mayHurt(body) and not Aim.isHidden(body) and Aim.sees(body) then
				table.insert(list, { Id = id, X = way.X, Z = way.Z })
			end
		end
	end
	return list
end

local function flat(v: Vector3): Vector3
	local level = Vector3.new(v.X, 0, v.Z)
	return if level.Magnitude > 0.01 then level.Unit else Vector3.new(0, 0, -1)
end

-- Where a punch goes now, flat, and at whom. stick: the direction that is held, in the world.
function Aim.punch(stick: Vector3, range: number?): (Vector3, Body?)
	local look = flat(Camera.look())
	if ShiftLock.isOn() then
		return look, nil
	end
	local cones = Aim.Device == "Touch"
	local stickCone = if cones then Rules.TouchConeDegrees else Rules.StickConeDegrees
	local cameraCone = if cones then Rules.TouchConeDegrees else Rules.CameraConeDegrees
	local reach = range or Rules.M1Range
	local found = SoftTarget.pick(Aim.enemies(reach), stick.X, stick.Z, look.X, look.Z, reach, stickCone, cameraCone)
	if found then
		return flat(Vector3.new(found.X, 0, found.Z)), Bodies.get(found.Id)
	end
	return look, nil
end

-- Where a skill goes now, up and down included. Aim help pulls it onto somebody it would nearly hit.
function Aim.skill(range: number?): (Vector3, Body?)
	local look = Camera.look()
	local pull = ((Rules.SkillPullDegrees :: any)[Aim.Device] or 0) * (HELP[Settings.get("AimHelp")] or 1)
	local level = flat(look)
	local own = Own.Body
	if pull <= 0 or not own then
		return look, nil
	end
	local reach = range or Rules.LockOnRange
	local found = SoftTarget.inCone(Aim.enemies(reach), level.X, level.Z, reach, pull)
	local body = found and Bodies.get(found.Id)
	if not body then
		return look, nil
	end
	return (Overlay.position(body) - Overlay.position(own)).Unit, body
end

-- What is in the middle of the screen. Never the own body, and nothing between the camera and it.
function Aim.point(): Vector3
	local camera, own = Camera.own(), Own.Body
	if not own then
		return camera.Position + camera.LookVector * SIGHT
	end
	sight.FilterDescendantsInstances = { own.Model }
	local past = math.max(0, (own.Root.Position - camera.Position):Dot(camera.LookVector))
	local from = camera.Position + camera.LookVector * past
	local hit = workspace:Raycast(from, camera.LookVector * SIGHT, sight)
	return if hit then hit.Position else from + camera.LookVector * SIGHT
end

-- The enemy nearest to the middle of the screen, for moves that need somebody.
function Aim.sighted(range: number, degrees: number): Body?
	if Aim.LockedOn and Aim.mayHurt(Aim.LockedOn) then
		return Aim.LockedOn
	end
	local look = flat(Camera.look())
	local found = SoftTarget.inCone(Aim.enemies(range), look.X, look.Z, range, degrees)
	return if found then Bodies.get(found.Id) else nil
end

return Aim
