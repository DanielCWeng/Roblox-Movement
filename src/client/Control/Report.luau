--!strict
--[[
	Report: what the own client tells the server: buttons, and where the attacks go.
	A button is sent the moment it goes down or up; the aim only while something is going on that uses it.
]]

local Aim = require("./Aim")
local Camera = require("../View/Camera")
local Facing = require("./Facing")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Movement = require("./Movement")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Own = require("./Own")
local ShiftLock = require("./ShiftLock")

local AIM_SECONDS = 0.05 -- between two messages about where we look
local AIM_DEGREES = 0.5

local Report = {}

local told = { At = 0, Look = Vector3.zero, Locked = false }
local judgedUntil = 0 -- on os.clock

-- Where the server should think our attacks go: the direction the body is turning to, with the camera's up and down.
local function lookNow(): Vector3
	local camera = Camera.look()
	local cast = Own.Cast
	local phase = if cast then MovePhase.at(cast.Move, Own.castFrame()) else "Done"
	if not cast or phase == "Recovery" or phase == "Done" then
		return camera
	elseif phase == "Startup" and cast.Move.Kind ~= "M1" then
		return (Aim.skill())
	end
	local flat = Facing.direction()
	local level = math.sqrt(math.max(0, 1 - camera.Y * camera.Y))
	return Vector3.new(flat.X * level, camera.Y, flat.Z * level).Unit
end

function Report.button(
	button: string,
	down: boolean,
	seq: number,
	look: Vector3?,
	target: number?,
	meant: string?,
	point: Vector3?
)
	Net.ask("Input", {
		Seq = seq,
		Button = button,
		Down = down,
		At = workspace:GetServerTimeNow() % 1e6,
		Look = look or Camera.look(),
		Point = point or Aim.point(),
		Move = Movement.wish(),
		Target = target,
		Meant = meant,
	})
end

-- Somebody's move asks where this player looks: for so long the server hears of every turn, also from somebody standing about.
function Report.judged(seconds: number)
	judgedUntil = os.clock() + seconds
	told.Look = -lookNow()
end

-- Every frame.
function Report.aim()
	local now = os.clock()
	local active = Own.Cast ~= nil or Own.Dash ~= nil or Own.Blocking or now < judgedUntil
	local locked = ShiftLock.facesCamera()
	if (active or locked ~= told.Locked) and now - told.At >= AIM_SECONDS then
		local look = lookNow()
		if locked ~= told.Locked or math.deg(look:Angle(told.Look)) > AIM_DEGREES then
			told.At, told.Look, told.Locked = now, look, locked
			Net.ask("Aim", { Look = look, Locked = locked })
		end
	end
end

return Report
