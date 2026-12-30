--!strict
--[[
	Counter: stands open and answers whoever hits it. Hits puts the attacker into cast.Caught.
	Data: Counter { Catches, Into }; Params.CooldownWhenItLands; Params.ProjectileDodge { Distance }: shots don't start the
	answer, he slips past them towards the shooter; Params.SendsProjectilesBack is carried out by Projectiles.
]]

local FightTypes = require("../FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fighters")
local Moves = require("../Moves")
local Push = require("../../Body/Push")

local DODGE_FRAMES = 12
local KEEP_STUDS = 4 -- he stops in front of the shooter, not inside

local function slip(cast: FightTypes.Cast, shooter: FightTypes.Fighter)
	local fighter = cast.Fighter
	local way = shooter.Root.Position - fighter.Root.Position
	way = Vector3.new(way.X, 0, way.Z)
	local studs = math.clamp(way.Magnitude - KEEP_STUDS, 0, cast.Params.ProjectileDodge.Distance)
	local now = Fighters.time(fighter)
	FighterState.addIFrames(fighter.State, now, now + DODGE_FRAMES / 60, "Move", false)
	cast:Show(cast.MoveId .. "Dodge", { Shooter = shooter.Id })
	if studs > 1 then
		Push.motion(fighter, { Kind = "Rush", At = 1, Frames = DODGE_FRAMES, Distance = studs, Exit = 0 }, way.Unit)
	end
	cast:Wait(DODGE_FRAMES)
end

return function(cast: FightTypes.Cast)
	local move, params = cast.Move, cast.Params
	cast:Startup()
	for _ = 1, move.Active do
		local attacker = cast.Caught
		if attacker then
			if params.CooldownWhenItLands then
				Moves.cooldown(cast.Fighter, cast.MoveId, params.CooldownWhenItLands)
			end
			cast.Target = attacker
			if cast.CaughtFamily == "Projectile" and params.ProjectileDodge then
				slip(cast, attacker)
				cast:Finish()
			elseif not params.SendsProjectilesBack or cast.CaughtFamily ~= "Projectile" then
				local into = (move.Counter :: any).Into
				cast:Show(cast.MoveId .. "Caught", { Attacker = attacker.Id })
				if cast.Fighter.Character.Lines.Counter then
					cast:Say("Counter")
				end
				cast:Become(into)
				return
			end
			cast.Caught = nil -- sent back; the board stays up for the next one
		end
		cast:Wait(1)
	end
	cast:Recover()
end
