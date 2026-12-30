--!strict
--[[
	Beam: Tractor Beam, and the half of the Martian Gambit that comes from above. He points at the sky, then at them; the mark
	runs after them and stops a moment before the light comes down. Whoever dashes in that moment is out of it.
]]

local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")
local Aiming = require("./Aiming")
local Push = require("../../Body/Push")
local Summons = require("./Summons")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

local KNIGHT, KNIGHT_BUTTON = "AlienGambit", "Skill2"
local REACH_SPARE = 8 -- studs they may run on after they were marked

local Beam = {}

-- Whom he marked last: the Martian Gambit goes on with the same one.
function Beam.remembered(fighter: Fighter): Fighter?
	local target = fighter.Memory.Marked
	return if target and Fighters.canHurt(fighter, target) then target else nil
end

-- Waits out the wind-up. Returns the spot on the floor where the light comes down.
function Beam.mark(cast: Cast): Vector3
	local fighter, target, params = cast.Fighter, cast.Target, cast.Params
	fighter.Memory.Marked = target
	cast:Show("BeamMark", { Target = target and target.Id, Frames = cast.Move.Startup - params.LockFrames })
	cast:Wait(cast.Move.Startup - params.LockFrames)
	local spot = Aiming.spot(cast, params.Range + REACH_SPARE)
	cast:Show("BeamLock", { At = CFrame.new(spot), Frames = params.LockFrames, Radius = params.BeamRadius })
	cast:Startup()
	return spot
end

-- Is the one it was meant for still there? Returns them if the light has them.
function Beam.catch(cast: Cast, spot: Vector3, hit: Types.Hit?): Fighter?
	local fighter, target = cast.Fighter, cast.Target
	if not (target and Fighters.canHurt(fighter, target)) then
		return nil
	end
	local feet = Fighters.feet(target).Position
	local off = Vector3.new(feet.X - spot.X, 0, feet.Z - spot.Z).Magnitude
	if off > cast.Params.BeamRadius or not Hitbox.clear(fighter.Root.Position, target.Root.Position) then
		return nil
	end
	return if Summons.connected(cast:Give(target, hit)) then target else nil
end

function Beam.pull(cast: Cast, victim: Fighter, studs: number, frames: number)
	cast:Show("BeamPull", { Victim = victim.Id, Frames = frames })
	if studs > 0 then
		local way = cast.Fighter.Root.Position - victim.Root.Position
		Push.slide(victim, Aiming.flat(way), studs, frames)
	end
end

-- They dodged the first idea. As long as the light is on, the knight's button is the second one.
local function hasSecondIdea(cast: Cast): boolean
	local fighter = cast.Fighter
	local wasDown = fighter.Held[KNIGHT_BUTTON] == true
	for _ = 1, cast.Move.Active do
		cast:Wait(1)
		local down = fighter.Held[KNIGHT_BUTTON] == true
		if down and not wasDown and Cooldowns.isReady(fighter.Cooldowns, KNIGHT, Fighters.time(fighter)) then
			return true
		end
		wasDown = down
	end
	return false
end

function Beam.run(cast: Cast)
	local spot = Beam.mark(cast)
	local victim = Beam.catch(cast, spot)
	if not victim then
		if hasSecondIdea(cast) then
			cast:Become("MartianGambit")
			return
		end
	else
		local way = victim.Root.Position - cast.Fighter.Root.Position
		local distance = Vector3.new(way.X, 0, way.Z).Magnitude
		Beam.pull(cast, victim, distance - cast.Params.EndDistance, cast.Move.Active)
	end
	cast:Recover()
end

return Beam
