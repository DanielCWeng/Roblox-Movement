--!strict
--[[
	AirJumps: the second jump as the server sees it. A player's client has made it at the press (Control/Movement) and says
	so; here it is counted, for the movement check, and told to everybody near. Bodies nobody plays are sent up from here.

	The word of a client may come a little before or after what it belongs to: the end of a stun, the floor that gave the
	jump back. So a claim is asked again for a moment. One that stays wrong is not shown to anybody, and a body that went up
	all the same is put back by the movement check.
]]

local AirJump = require("@game/ReplicatedStorage/Shared/Core/AirJump")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Dashes = require("./Dashes")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Ground = require("./Ground")
local MoveBudget = require("./MoveBudget")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Puppets = require("./Puppets")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter
type Claim = { Until: number, Direction: Vector3, Counted: boolean }

local Rules = Config.Feel.Jump.Air
local CLAIM_SECONDS = 0.3

local AirJumps = {}

local claims: { [Fighter]: Claim } = setmetatable({}, { __mode = "k" }) :: any
local used: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any -- by bodies nobody plays, since the last floor

-- Is there anything that holds them? The same questions as on the player's own screen.
local function isFree(fighter: Fighter): boolean
	if fighter.State.dead or not FighterState.canAct(fighter.State, Fighters.time(fighter)) then
		return false
	elseif fighter.Guard.blocking or Dashes.isDashing(fighter) then
		return false
	end
	local cast = fighter.Cast
	return not cast or (cast.Move.AirJump == true and MovePhase.at(cast.Move, cast:Frame()) == "Recovery")
end

local function tell(fighter: Fighter, direction: Vector3)
	Events.AirJumped:Fire(fighter)
	Tell.near(fighter, { Kind = "AirJump", Fighter = fighter.Id, Direction = direction })
end

-- True once nothing is left to do about it.
local function settle(fighter: Fighter, claim: Claim): boolean
	claim.Counted = claim.Counted or MoveBudget.jumpAgain(fighter)
	if claim.Counted and isFree(fighter) then
		tell(fighter, claim.Direction)
		return true
	end
	return os.clock() > claim.Until
end

-- The player's client has jumped a second time.
function AirJumps.claim(fighter: Fighter, direction: Vector3)
	local claim: Claim = { Until = os.clock() + CLAIM_SECONDS, Direction = direction, Counted = false }
	claims[fighter] = if settle(fighter, claim) then nil :: any else claim
end

-- For bodies that nobody plays. wish: flat, length 0 to 1. False: not now.
function AirJumps.leap(fighter: Fighter, wish: Vector3): boolean
	if not Ground.isAirborne(fighter) or (used[fighter] or 0) >= Rules.PerJump or not isFree(fighter) then
		return false
	end
	used[fighter] = (used[fighter] or 0) + 1
	Puppets.jump(fighter, Rules.Power, function(x, z)
		return AirJump.turned(x, z, wish.X, wish.Z, fighter.Character.Walk or Config.Feel.Walk.Speed)
	end)
	tell(fighter, wish)
	return true
end

function AirJumps.step()
	for fighter, claim in claims do
		if settle(fighter, claim) then
			claims[fighter] = nil
		end
	end
	for fighter in used do
		if not Ground.isAirborne(fighter) then
			used[fighter] = nil
		end
	end
end

return AirJumps
