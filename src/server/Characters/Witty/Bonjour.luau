--!strict
--[[
	Bonjour: he tips a hat that isn't there and sinks into a pool of light. While he holds the button he slides along under the
	floor, two antennae showing; when he lets go he comes up behind whoever is near. He can be hit down there, but not grabbed.
	Skill 1 calls the pawns to lift him out.
]]

local Aiming = require("./Aiming")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")
local Moves = require("../../Fight/Moves")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local BEHIND = Config.Feel.M1.IdealDistance
local STORM, STORM_BUTTON = "PawnStorm", "Skill1"

local Bonjour = {}

function Bonjour.isUnder(fighter: Fighter): boolean
	return fighter.Memory.Under ~= nil and fighter.Memory.Under == fighter.Cast
end

-- From BeforeHit: nobody can take hold of somebody who is a puddle.
function Bonjour.slipAway(fighter: Fighter, blow: FightTypes.Blow)
	if blow.Family == "Grab" and Bonjour.isUnder(fighter) then
		blow.Outcome = "Dodged"
	end
end

local function stormReady(fighter: Fighter): boolean
	return fighter.Slots[1] == STORM and Cooldowns.isReady(fighter.Cooldowns, STORM, Fighters.time(fighter))
end

function Bonjour.surf(cast: Cast)
	Moves.cooldown(cast.Fighter, STORM, Characters.move("Witty", STORM).Cooldown :: number)
	cast:Startup()
	cast:Sweep(cast.Move.Active)
	cast:Recover()
end

-- The wind-up of Bonjour takes the button of Pawn Storm by itself (With). Without a storm he simply goes on sinking.
function Bonjour.surfOrSink(cast: Cast)
	if stormReady(cast.Fighter) then
		Bonjour.surf(cast)
	else
		cast:Become("Bonjour")
	end
end

local function comeUp(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	local feet = Fighters.feet(fighter)
	local victim = Aiming.nearest(fighter, fighter.Root.Position, params.ExitBehindWithin)
	local to = feet * CFrame.new(0, 0, -params.ExitStep)
	if victim and Hitbox.clear(fighter.Root.Position, victim.Root.Position) then
		local theirs = Fighters.feet(victim)
		local behind = theirs * CFrame.new(0, 0, BEHIND)
		to = CFrame.lookAt(behind.Position, theirs.Position)
		cast.Target = victim
	end
	if Hitbox.clear(fighter.Root.Position, Fighters.rootAt(fighter, to).Position) then
		Fighters.place(fighter, to)
	end
	cast:Turn("ComeUp")
	cast:Say("Bonjour")
	cast:Startup()
	cast:Recover()
end

function Bonjour.run(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Startup()
	fighter.Memory.Under = cast
	local wasDown = fighter.Held[STORM_BUTTON] == true
	for frame = 1, cast.Move.Active do
		local down = fighter.Held[STORM_BUTTON] == true
		if down and not wasDown and stormReady(fighter) then
			fighter.Memory.Under = nil
			cast:Turn("StormSurf")
			Bonjour.surf(cast)
			return
		end
		wasDown = down
		if frame > params.LeastFrames and not cast:Holding() then
			break
		end
		cast:Wait(1)
	end
	fighter.Memory.Under = nil
	comeUp(cast)
end

return Bonjour
