--!strict
--[[
	Driver: the hands and feet of a body nobody plays. Whatever steers one says where to look, where to walk
	and which button to press; from there on everything is as with a player (Body/InputIntake, Body/Puppets).
]]

local AirJumps = require("../Body/AirJumps")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local InputIntake = require("../Body/InputIntake")
local Puppets = require("../Body/Puppets")
local Shuffle = require("@game/ReplicatedStorage/Shared/Core/Shuffle")
local Statuses = require("../Fight/Statuses")

type Fighter = FightTypes.Fighter

local TURN_PER_SECOND = 7 -- how quickly it turns to whoever it watches while it stands, in shares of the way

local Driver = {}

local led: { [Fighter]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local learnt: { [Fighter]: { Order: { number }, From: number } } = setmetatable({}, { __mode = "k" }) :: any

function Driver.flat(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

function Driver.isFree(fighter: Fighter): boolean
	return (FighterState.canAct(fighter.State, Fighters.time(fighter)))
end

-- Looks at a point as a player's camera would.
function Driver.aim(fighter: Fighter, point: Vector3, target: Fighter?)
	local way = point - fighter.Root.Position
	fighter.Aim = {
		Look = if way.Magnitude > 0.1 then way.Unit else fighter.Root.CFrame.LookVector,
		Point = point,
		Move = fighter.Aim.Move,
		Locked = false,
		Target = target,
	}
end

-- wish: flat, length 0 to 1.
function Driver.walk(fighter: Fighter, wish: Vector3)
	Puppets.steer(fighter, wish)
end

-- Turns on the spot, for whoever stands and watches.
function Driver.watch(fighter: Fighter, point: Vector3, dt: number)
	local way = Driver.flat(point - fighter.Root.Position)
	if way.Magnitude < 0.5 or fighter.Cast or not Driver.isFree(fighter) then
		return
	end
	local look = Driver.flat(fighter.Root.CFrame.LookVector)
	local next = look:Lerp(way.Unit, math.min(1, TURN_PER_SECOND * dt))
	Puppets.face(fighter, if next.Magnitude > 0.05 then next else way)
end

function Driver.press(fighter: Fighter, button: string)
	InputIntake.press(fighter, button, true)
	InputIntake.press(fighter, button, false)
end

-- Somebody else decides every button of this one: it has no habits of its own.
function Driver.lead(fighter: Fighter)
	led[fighter] = true
end

-- For the habits of a character (Characters/<Id>/Habits): whom a partner is fighting. nil for players, for a dummy that
-- never touches a button, and for whoever is led.
function Driver.opponent(fighter: Fighter): Fighter?
	local target = fighter.Aim.Target
	if
		fighter.Player
		or led[fighter]
		or next(fighter.Held) == nil
		or not target
		or not Fighters.canHurt(fighter, target)
	then
		return nil
	end
	return target
end

-- Where it looks for its nth skill. Shuffled, its fingers know the old places for a while, as anybody's would: it then gets
-- whatever lies there.
function Driver.button(fighter: Fighter, skill: number): string
	local order = Statuses.order(fighter)
	if order then
		local before = learnt[fighter]
		local known = if before and before.Order == order
			then before
			else { Order = order, From = Fighters.time(fighter) + Config.Practice.Sparring.ShuffleLearnSeconds }
		learnt[fighter] = known
		if Fighters.time(fighter) < known.From then
			return `Skill{skill}`
		end
	end
	return `Skill{Shuffle.buttonOf(order, skill)}`
end

-- Presses the button a skill is on. False: it isn't on any, or isn't back yet.
function Driver.use(fighter: Fighter, moveId: string): boolean
	local slot = table.find(fighter.Slots, moveId)
	if slot and Cooldowns.isReady(fighter.Cooldowns, moveId, Fighters.time(fighter)) then
		Driver.press(fighter, Driver.button(fighter, slot))
		return true
	end
	return false
end

function Driver.hold(fighter: Fighter, button: string, down: boolean)
	if (fighter.Held[button] == true) ~= down then
		InputIntake.press(fighter, button, down)
	end
end

-- direction: in the world, flat. Which dash it becomes follows from where the fighter looks, as with a player's stick.
function Driver.dash(fighter: Fighter, direction: Vector3)
	local aim = table.clone(fighter.Aim)
	aim.Move = direction
	InputIntake.press(fighter, "Dash", true, aim)
	InputIntake.press(fighter, "Dash", false)
end

function Driver.jump(fighter: Fighter)
	if fighter.Humanoid.FloorMaterial == Enum.Material.Air or not Driver.isFree(fighter) then
		return
	end
	Puppets.jump(fighter, Config.Feel.Jump.Power)
end

-- The second jump, once it is in the air. False: it can't now.
function Driver.jumpAgain(fighter: Fighter): boolean
	return AirJumps.leap(fighter, fighter.Aim.Move)
end

-- Goes back to its place on foot. True once it is there.
function Driver.home(fighter: Fighter, home: CFrame, tolerance: number): boolean
	local way = Driver.flat(home.Position - fighter.Root.Position)
	if way.Magnitude <= tolerance then
		Driver.walk(fighter, Vector3.zero)
		return true
	end
	Driver.walk(fighter, way.Unit * math.min(1, way.Magnitude / 4))
	return false
end

return Driver
