--!strict
--[[
	LockOn: what the lock button does, and on a gamepad the camera that keeps an enemy in view. Owner: CORE_FEEL.
	With an enemy near the middle of the screen R3 locks on to them; a flick of the right stick goes to the next one; R3
	again, distance, a wall or a K.O. ends it. Numbers: Config.Feel.Aim.
]]

local UserInputService = game:GetService("UserInputService")

local Aim = require("./Aim")
local Bodies = require("../Bodies")
local Camera = require("../View/Camera")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Overlay = require("./Overlay")
local Own = require("./Own")
local ShiftLock = require("./ShiftLock")

type Body = ClientTypes.Body

local Rules = Config.Feel.Aim
local PICK_DEGREES = 30
local HIDDEN_SECONDS = 1
local FLICK, FLICK_OVER = 0.8, 0.4 -- how far the stick has to go, and back before the next flick
local CHEST = Vector3.new(0, 1, 0)

local LockOn = {}

local hiddenFor = 0
local flicked = false
local wasLocked = false -- the lock as it was before we locked on

local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Exclude
sight.RespectCanCollide = true

function LockOn.target(): Body?
	return Aim.LockedOn
end

function LockOn.release()
	if Aim.LockedOn then
		Aim.LockedOn = nil
		ShiftLock.set(wasLocked)
	end
end

local function take(body: Body)
	if not Aim.LockedOn then
		wasLocked = ShiftLock.isOn()
	end
	Aim.LockedOn = body
	hiddenFor = 0
	ShiftLock.set(true)
end

function LockOn.pressed(device: string)
	if Aim.LockedOn then
		LockOn.release()
		return
	end
	local found = if device == "Gamepad" then Aim.sighted(Rules.LockOnRange, PICK_DEGREES) else nil
	if found then
		take(found)
	else
		ShiftLock.toggle()
	end
end

-- The next enemy on that side of the present one. side: 1 right, -1 left.
local function switch(from: Body, side: number)
	local own = Own.Body
	if not own then
		return
	end
	local here = Overlay.position(own)
	local to = Overlay.position(from) - here
	local best, least = nil, math.huge
	for _, one in Aim.enemies(Rules.LockOnRange) do
		local angle = math.atan2(to.X * one.Z - to.Z * one.X, to.X * one.X + to.Z * one.Z) * side
		if one.Id ~= from.Id and angle > 0 and angle < least then
			best, least = Bodies.get(one.Id), angle
		end
	end
	if best then
		take(best)
	end
end

local function rightStick(): number
	for _, input in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
		if input.KeyCode == Enum.KeyCode.Thumbstick2 then
			return input.Position.X
		end
	end
	return 0
end

function LockOn.step(dt: number)
	local target, own = Aim.LockedOn, Own.Body
	if not target then
		return
	elseif not own or not target.Model.Parent or not Aim.mayHurt(target) or Aim.isHidden(target) then
		LockOn.release()
		return
	end
	local from, to = Overlay.position(own), Overlay.position(target)
	if (to - from).Magnitude > Rules.LockOnBreakStuds then
		LockOn.release()
		return
	end
	sight.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	hiddenFor = if workspace:Raycast(from, to - from, sight) then hiddenFor + dt else 0
	if hiddenFor > HIDDEN_SECONDS then
		LockOn.release()
		return
	end
	local push = rightStick()
	if math.abs(push) > FLICK and not flicked then
		flicked = true
		switch(target, math.sign(push))
	elseif math.abs(push) < FLICK_OVER then
		flicked = false
	end
	Camera.turnTowards(to + CHEST - Camera.own().Position, 1 - math.exp(-Rules.LockOnStrength * dt))
end

return LockOn
