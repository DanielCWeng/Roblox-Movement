--!strict
--[[
	Puppets: the bodies of dummies and partners, which have no player whose client could move them.
	They walk with the same Gait, are carried by the same Mover and turned by the same Turner as a player's body, only on the
	server. Whoever controls one says where it wants to go with Puppets.steer; attacks go through InputIntake.press.
]]

local Bodies = require("./Neighbours")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Gait = require("@game/ReplicatedStorage/Shared/Core/Gait")
local Ground = require("./Ground")
local Mover = require("@game/ReplicatedStorage/Shared/Mover")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Pace = require("./Pace")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")
local RoomAhead = require("@game/ReplicatedStorage/Shared/Core/RoomAhead")
local Rope = require("@game/ReplicatedStorage/Shared/Core/Rope")
local SlowMotion = require("./SlowMotion")
local Stature = require("@game/ReplicatedStorage/Shared/Core/Stature")
local Turner = require("@game/ReplicatedStorage/Shared/Turner")
local Turning = require("@game/ReplicatedStorage/Shared/Core/Turning")

type Fighter = FightTypes.Fighter
type Puppet = {
	Mover: Mover.Mover,
	Turner: Turner.Turner,
	Gait: Gait.State,
	Turn: Turning.State,
	Moved: boolean, -- carried in the last step: the gait has to pick up the real speed
	HoldUntil: number, -- own time until which it keeps looking where it attacked
	Held: boolean, -- in somebody's hands: whoever holds it moves and turns it
}

local Feel = Config.Feel

local Puppets = {}

local puppets: { [Fighter]: Puppet } = {}

function Puppets.add(fighter: Fighter)
	local look = fighter.Root.CFrame.LookVector
	puppets[fighter] = {
		Mover = Mover.new(fighter.Root, fighter.Humanoid),
		Turner = Turner.new(fighter.Root, fighter.Humanoid),
		Gait = Gait.new(),
		Turn = Turning.new(Turning.of(look.X, look.Z)),
		Moved = false,
		HoldUntil = 0,
		Held = false,
	}
end

function Puppets.remove(fighter: Fighter)
	local puppet = puppets[fighter]
	if puppet then
		puppets[fighter] = nil
		puppet.Mover:destroy()
		puppet.Turner:destroy()
	end
end

-- Where this dummy wants to walk: flat, length 0 to 1. It keeps going until told otherwise.
function Puppets.steer(fighter: Fighter, wish: Vector3)
	fighter.Aim.Move = Vector3.new(wish.X, 0, wish.Z)
end

function Puppets.play(fighter: Fighter, path: Paths.Path, direction: Vector3, options: Mover.Options?)
	local puppet = puppets[fighter]
	if puppet then
		local own: Mover.Options = options or {}
		own.Room = own.Room or function(ahead, stopShort)
			return Bodies.room(fighter, ahead, stopShort)
		end
		own.Steer = own.Steer or function()
			return fighter.Aim.Look
		end
		puppet.Mover:play(path, direction, own)
	end
end

-- On a cord from that place, until it is stopped. The stick pushes.
function Puppets.swing(fighter: Fighter, at: Vector3, rules: Rope.Rules, direction: Vector3)
	local puppet = puppets[fighter]
	if puppet then
		puppet.Mover:swing(at, rules, direction, {
			Drift = function()
				return fighter.Aim.Move
			end,
		})
	end
end

-- jumps: off a cord with a push.
function Puppets.stop(fighter: Fighter, jumps: boolean?)
	local puppet = puppets[fighter]
	if puppet then
		puppet.Mover:stop("Stopped", jumps)
	end
end

-- turned: what becomes of its speed along the floor; without it that stays.
function Puppets.jump(fighter: Fighter, power: number, turned: ((x: number, z: number) -> (number, number))?)
	local puppet = puppets[fighter]
	if not puppet then
		return
	end
	fighter.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	if turned then
		local gait = puppet.Gait
		local x, z = turned(gait.X, gait.Z)
		Gait.take(gait, x, z, gait.Sprinting)
		puppet.Mover:jump(power, Vector3.new(x, 0, z))
	else
		puppet.Mover:jump(power)
	end
end

function Puppets.setHeld(fighter: Fighter, held: boolean)
	local puppet = puppets[fighter]
	if puppet and puppet.Held ~= held then
		puppet.Held = held
		puppet.Turner:rest(held)
		if held then
			puppet.Mover:stop()
			fighter.Humanoid:Move(Vector3.zero, false)
		else
			local look = fighter.Root.CFrame.LookVector
			puppet.Turn = Turning.new(Turning.of(look.X, look.Z))
		end
	end
end

-- Points it somewhere at once: grabs, scenes, teleports.
function Puppets.face(fighter: Fighter, direction: Vector3)
	local puppet = puppets[fighter]
	if puppet and direction.Magnitude > 0.01 then
		puppet.Turn = Turning.new(Turning.of(direction.X, direction.Z))
	end
end

local function shareOf(fighter: Fighter): number
	local cast = fighter.Cast
	local doing = if fighter.Guard.blocking
		then Feel.SpeedDuring.Block
		elseif cast then MovePhase.share(cast.Move, cast:Frame())
		else 1
	return doing * Pace.of(fighter)
end

local function turn(fighter: Fighter, puppet: Puppet, wish: Vector3, free: boolean, dt: number)
	local now = Fighters.time(fighter)
	local state = puppet.Turn
	if not free and not fighter.Cast then
		puppet.Turner:point(state.Yaw) -- stunned or down
		return
	end
	local look = fighter.Aim.Look
	if (fighter.Cast or fighter.Guard.blocking) and Vector3.new(look.X, 0, look.Z).Magnitude > 0.01 then
		puppet.HoldUntil = now + Feel.Aim.HoldAfterAttackSeconds
		Turning.limited(state, Turning.of(look.X, look.Z), Feel.Walk.TurnDegreesPerSecond, dt)
	elseif wish.Magnitude > 0.05 and now > puppet.HoldUntil then
		Turning.limited(state, Turning.of(wish.X, wish.Z), Feel.Walk.TurnDegreesPerSecond, dt)
	end
	puppet.Turner:point(state.Yaw)
end

-- Before each physics step of the server.
function Puppets.step(dt: number)
	for fighter, puppet in puppets do
		local root, humanoid = fighter.Root, fighter.Humanoid
		if not root.Parent or puppet.Held then
			continue
		end
		local rate = SlowMotion.rateOf(fighter)
		local free = FighterState.canAct(fighter.State, Fighters.time(fighter))
		local wish = if free then fighter.Aim.Move else Vector3.zero
		local moving = puppet.Mover.Path ~= nil and puppet.Mover.Path.Mode ~= "Add"
		if puppet.Moved and not moving then
			local speed = root.AssemblyLinearVelocity
			Gait.take(puppet.Gait, speed.X, speed.Z, false)
		end
		puppet.Moved = moving
		local x, z = Gait.step(puppet.Gait, {
			X = wish.X,
			Z = wish.Z,
			Grounded = not Ground.isAirborne(fighter),
			Share = shareOf(fighter),
			SprintAllowed = true,
			Walk = fighter.Character.Walk or Feel.Walk.Speed,
			Sprint = fighter.Character.Sprint or Feel.Walk.SprintSpeed,
			SteerDegrees = Stature.of(fighter.Character, fighter.Style).TurnDegrees,
		}, dt * rate)
		local px, pz = RoomAhead.pushOut(Bodies.around(fighter), Feel.Walk.BodyRadius, Feel.Walk.MakeRoomSpeed)
		local walking = Vector3.new(x + px, 0, z + pz)
		humanoid.WalkSpeed = walking.Magnitude * rate
		humanoid:Move(if walking.Magnitude > 0.05 then walking.Unit else Vector3.zero, false)
		turn(fighter, puppet, wish, free, dt * rate)
		puppet.Mover:step(dt, rate, walking)
	end
end

return Puppets
