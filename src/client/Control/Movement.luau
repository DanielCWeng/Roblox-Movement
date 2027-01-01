--!strict
--[[
	Movement: the only owner of WalkSpeed, sprint, jump and vault for the local body.
	What the speed should be is Core/Gait; here it meets the stick, the slowdowns and the ground.
]]

local AirJump = require("@game/ReplicatedStorage/Shared/Core/AirJump")
local Camera = require("../View/Camera")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Gait = require("@game/ReplicatedStorage/Shared/Core/Gait")
local Motion = require("./Motion")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Neighbours = require("./Neighbours")
local Own = require("./Own")
local Players = game:GetService("Players")
local Release = require("./Release")
local RoomAhead = require("@game/ReplicatedStorage/Shared/Core/RoomAhead")
local Settings = require("../Modes/Settings")
local ShiftLock = require("./ShiftLock")
local Slip = require("./Slip")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")
local Stature = require("@game/ReplicatedStorage/Shared/Core/Stature")
local Surroundings = require("./Surroundings")
local Vault = require("./Vault")

type Body = ClientTypes.Body

local Feel = Config.Feel
local FPS = Feel.FPS
local DOUBLE_TAP_SECONDS = 0.3
local FULL_STICK = 0.97
local STUCK_SHARE = 0.4 -- slower than this share of what the feet want: something is in the way
local STUCK_SECONDS = 0.04 -- for so long: on steep stairs a step stops the body for one frame now and then

local Movement = {
	Landed = Signal.new() :: Signal.Signal<number, boolean>, -- studs fallen; true: rolled
	Jumped = Signal.new() :: Signal.Signal<>,
	JumpedAgain = Signal.new() :: Signal.Signal<Vector3>, -- in the air; the stick, flat in the world
	Halted = false, -- menus: the stick does nothing. Written by Input
	Device = "Mouse", -- written by Input
}

local gait = Gait.new()
local walking = Vector3.zero -- what the feet want now
local steps = Vector3.zero -- the same and the step to the side, past an edge (Slip)
local carried = false -- in the last frame
local lastGround = -math.huge
local jumpAsked = -math.huge
local jumpHeld = false
local jumpPressed = false -- asked for by a press; holding the button from one floor to the next is none
local jumping = false -- since the last take-off by our own jump
local highest = 0 -- of the feet, since they left the ground
local airborne = false
local stoppedFor = 0 -- seconds of running against something
local crouchUntil = 0
local tapAt, tapped, wasForward = -math.huge, false, false
local controls: any

function Movement.isSprinting(): boolean
	return gait.Sprinting
end

function Movement.isAirborne(): boolean
	return airborne
end

-- Studs per second along the floor that the feet go.
function Movement.walking(): Vector3
	return steps
end

-- Roblox's own controls read the keys, the thumbstick and the touch stick; we only turn what they say into the world.
function Movement.stick(): Vector3
	if Movement.Halted then
		return Vector3.zero
	end
	if not controls then
		local scripts = (Players.LocalPlayer :: any).PlayerScripts
		local module = scripts:FindFirstChild("PlayerModule")
		if not module then
			return Vector3.zero
		end
		controls = (require :: any)(module):GetControls()
	end
	return controls:GetMoveVector()
end

-- A stick seen from the camera as it is now, in the world, length 0 to 1.
function Movement.inWorld(held: Vector3): Vector3
	local look = Camera.look()
	local ahead = Vector3.new(look.X, 0, look.Z)
	if held.Magnitude < 0.05 or ahead.Magnitude < 0.01 then
		return Vector3.zero
	end
	ahead = ahead.Unit
	local wish = Vector3.new(-ahead.Z, 0, ahead.X) * held.X - ahead * held.Z
	return if wish.Magnitude > 1 then wish.Unit else wish
end

function Movement.wish(): Vector3
	return Movement.inWorld(Movement.stick())
end
Motion.Wish = Movement.wish

------------------------------------------------------------------------------------------------
-- Speed
------------------------------------------------------------------------------------------------

local function shareNow(): number
	local share = 1
	for _, pace in Own.Paces do
		share *= pace
	end
	local can, why = Own.canAct()
	if not can and why ~= "Blockstun" then
		return 0
	elseif Own.time() < crouchUntil then
		return 0
	end
	local cast = Own.Cast
	if cast then
		local frames = MovePhase.length(cast.Move)
		share *= MovePhase.share(cast.Move, math.min(Own.castFrame(), frames))
	elseif Own.Blocking then
		share *= Feel.SpeedDuring.Block * (if airborne then 0 else 1)
	end
	return share
end

-- The setting "Sprint by itself" off: push the stick all the way, or tap forward twice.
local function sprintAsked(held: Vector3): (boolean, boolean)
	local forward = held.Z < -0.5
	if forward and not wasForward then
		tapped = os.clock() - tapAt < DOUBLE_TAP_SECONDS
		tapAt = os.clock()
	elseif held.Magnitude < 0.1 then
		tapped = false
	end
	wasForward = forward
	if Settings.get("AutoSprint") then
		return true, tapped
	end
	local pushed = tapped or (Movement.Device ~= "Mouse" and held.Magnitude >= FULL_STICK)
	return pushed, pushed
end

local function walk(body: Body, wish: Vector3, dt: number)
	local real = Motion.speed()
	local moving = Motion.isCarried()
	if carried and not moving then
		Gait.take(gait, real.X, real.Z, Vector3.new(real.X, 0, real.Z).Magnitude > Feel.Walk.Speed + 3)
	elseif not moving and walking.Magnitude > 4 then
		-- Running against a wall: don't save up speed for the moment it ends.
		local got = real:Dot(walking.Unit)
		stoppedFor = if got < walking.Magnitude * STUCK_SHARE and Own.rate() == 1 then stoppedFor + dt else 0
		if stoppedFor > STUCK_SECONDS then
			Gait.take(gait, gait.X * 0.8, gait.Z * 0.8, false)
		end
	end
	carried = moving

	local allowed, full = sprintAsked(Movement.stick())
	local look = Camera.look()
	local ahead = Vector3.new(look.X, 0, look.Z)
	local locked = ShiftLock.facesCamera() and ahead.Magnitude > 0.01
	ahead = if locked then ahead.Unit else Vector3.zero
	local character = body.Character
	local x, z = Gait.step(gait, {
		X = wish.X,
		Z = wish.Z,
		Grounded = not airborne,
		Share = shareNow(),
		SprintAllowed = allowed and Own.Cast == nil and not Own.Blocking,
		FullSprint = full,
		ForwardX = if locked then ahead.X else nil,
		ForwardZ = if locked then ahead.Z else nil,
		Walk = character.Walk or Feel.Walk.Speed,
		Sprint = character.Sprint or Feel.Walk.SprintSpeed,
		SteerDegrees = Stature.of(character, body.Model:GetAttribute("Style")).TurnDegrees,
	}, dt)
	local px, pz = 0, 0
	if not Own.isDown() then
		px, pz = RoomAhead.pushOut(Neighbours.around(body), Feel.Walk.BodyRadius, Feel.Walk.MakeRoomSpeed)
	end
	walking = Vector3.new(x + px, 0, z + pz)
	-- Gait keeps what the feet want; the step to the side is no speed of theirs.
	local runs = wish.Magnitude > 0.1 and not moving and not Own.Cast and not Own.Blocking and Own.rate() == 1
	local aside = if runs and Own.canAct() then Slip.aside(body, wish, real) else Vector3.zero
	steps = walking + aside
	local humanoid = body.Humanoid
	humanoid.WalkSpeed = steps.Magnitude * Own.rate()
	humanoid:Move(if steps.Magnitude > 0.05 then steps.Unit else Vector3.zero, false)
end

------------------------------------------------------------------------------------------------
-- Jumping and landing
------------------------------------------------------------------------------------------------

-- taken: this press has already done something else, such as jumping off a cord.
function Movement.jump(down: boolean, taken: boolean?)
	jumpHeld = down
	if down and not taken then
		jumpAsked, jumpPressed = os.clock(), true
	end
end

function Movement.isJumpHeld(): boolean
	return jumpHeld
end

local function mayJump(): boolean
	local late = os.clock() - lastGround > Feel.Jump.CoyoteFrames / FPS
	if jumping or late or not Own.canAct() or Own.time() < crouchUntil then
		return false
	end
	-- In the recovery of a punch you may leave; everything else holds you on the ground.
	local cast = Own.Cast
	if cast then
		return cast.Move.Kind == "M1" and MovePhase.at(cast.Move, Own.castFrame()) == "Recovery"
	end
	return not Motion.isCarried() and Own.rate() > 0
end

local function feetOf(body: Body): number
	return body.Root.Position.Y - body.Humanoid.HipHeight - body.Root.Size.Y / 2
end

local function leap(body: Body, power: number, flat: Vector3?)
	jumpAsked = -math.huge
	jumping = true
	local humanoid = body.Humanoid
	-- The state is switched off otherwise, so that Roblox's own jump (and its touch button) stays out of the way.
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
	humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	Motion.jump(power, flat)
	task.delay(0.1, function()
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	end)
end

local function takeOff(body: Body)
	leap(body, Feel.Jump.Power)
	Movement.Jumped:Fire()
end

-- The second jump: nothing else may be going on. Out of the recovery of a move only if its data says so.
local function mayJumpAgain(): boolean
	if not airborne or Own.AirJumps >= Feel.Jump.Air.PerJump or not Own.canAct() or Own.rate() <= 0 then
		return false
	elseif Own.Blocking or Own.Dash or Motion.isCarried() then
		return false
	end
	local cast = Own.Cast
	return not cast or (cast.Move.AirJump == true and MovePhase.at(cast.Move, Own.castFrame()) == "Recovery")
end

local function jumpAgain(body: Body, wish: Vector3)
	Own.AirJumps += 1
	local x, z = AirJump.turned(gait.X, gait.Z, wish.X, wish.Z, body.Character.Walk or Feel.Walk.Speed)
	Gait.take(gait, x, z, gait.Sprinting)
	walking = Vector3.new(x, 0, z)
	steps = walking
	highest = feetOf(body) -- the fall is over; the next one begins at the top of this jump
	leap(body, Feel.Jump.Air.Power, walking * Own.rate())
	Movement.JumpedAgain:Fire(wish)
end

local function land(fallen: number)
	jumping = false
	if jumpHeld then
		jumpAsked, jumpPressed = os.clock(), false -- holding the button hops on
	end
	if fallen < Feel.Jump.HardLandingStuds or not Own.canAct() then
		Movement.Landed:Fire(fallen, false)
		return
	end
	local rolls = Feel.Jump.RollKeepsSpeed and Movement.wish().Magnitude > 0.1
	if not rolls then
		crouchUntil = Own.time() + Feel.Jump.HardLandingFrames / FPS
	end
	Movement.Landed:Fire(fallen, rolls)
end

local function touchGround(body: Body)
	local feet = feetOf(body)
	local rising = body.Root.AssemblyLinearVelocity.Y > 1
	local onFloor = body.Humanoid.FloorMaterial ~= Enum.Material.Air or Motion.isGrounded()
	local onGround = onFloor and not (jumping and rising)
	if onGround then
		lastGround = os.clock()
		if airborne then
			airborne = false
			land(highest - feet)
		end
		highest = feet
		jumping = false
		if not Own.Dash then
			Own.AirDashes, Own.AirJumps = 0, 0
		end
		if not Own.Cast then
			Own.Swings = 0
		end
	else
		airborne = true
		highest = math.max(highest, feet)
	end
end

------------------------------------------------------------------------------------------------
-- Every frame
------------------------------------------------------------------------------------------------

function Movement.become(body: Body?)
	gait, walking, steps, carried = Gait.new(), Vector3.zero, Vector3.zero, false
	jumping, airborne, jumpHeld, crouchUntil = false, false, false, 0
	Release.become()
	if body then
		local humanoid = body.Humanoid
		highest = body.Root.Position.Y
		humanoid.UseJumpPower = true
		humanoid.JumpPower = Feel.Jump.Power
		for _, state in
			{
				Enum.HumanoidStateType.Jumping,
				Enum.HumanoidStateType.FallingDown,
				Enum.HumanoidStateType.Ragdoll,
				Enum.HumanoidStateType.Seated,
				-- Roblox takes thin edges and stacked boxes for ladders and hangs the body on them. We have no ladders.
				Enum.HumanoidStateType.Climbing,
			}
		do
			humanoid:SetStateEnabled(state, false)
		end
	end
end

local function jumpIfAsked(body: Body, wish: Vector3)
	local left = Feel.Jump.BufferFrames / FPS - (os.clock() - jumpAsked)
	if left < 0 then
		return
	elseif mayJump() then
		takeOff(body)
	elseif
		jumpPressed
		and mayJumpAgain()
		and not AirJump.waitsForGround(Surroundings.landsIn(body, Feel.Jump.Air.LandingFrames / FPS), left)
	then
		jumpAgain(body, wish)
	end
end

local function vault(body: Body, wish: Vector3)
	if gait.Sprinting and not airborne and not Own.Cast and not Motion.isMoving() and Settings.get("AutoVault") then
		local path, way = Vault.find(body, wish, walking.Magnitude)
		if path then
			Motion.carry(path, way, {
				GiveUp = Feel.Vault.GiveUpStuds,
				Ended = function(reason)
					if reason == "Blocked" then
						Vault.failed()
					end
				end,
			})
		end
	end
end

function Movement.step(dt: number)
	local body = Own.Body
	if not body or not body.Root.Parent then
		return
	end
	touchGround(body)
	local wish = Movement.wish()
	walk(body, wish, dt * Own.rate())
	jumpIfAsked(body, wish)
	vault(body, wish)
	-- Whoever is hit, held or in a scene is where somebody else wants them.
	Release.step(body, dt, airborne, Own.canAct() and not Motion.isCarried() and Own.rate() == 1, wish)
end

return Movement
