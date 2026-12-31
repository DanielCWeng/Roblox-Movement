--!strict
--[[
	Swings: hanging on a cord, as the server sees it. Her own client swings (Control/Grapple, shared/Mover), a partner is swung
	by Body/Puppets. Here is what keeps it honest: how long, how far from where the cord is caught, and how often before she
	has to touch the ground again. The button let go or jump pressed ends it, and so does every hit.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")
local MoveBudget = require("../../Body/MoveBudget")
local Moves = require("../../Fight/Moves")
local Puppets = require("../../Body/Puppets")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local FPS = Config.Feel.FPS
local CORD = Config.Feel.Cord
local FREE = "FreeSwings" -- attribute: in her own hall nobody counts

local Swings = {}

function Swings.used(fighter: Fighter): number
	return if fighter.Model:GetAttribute(FREE) then 0 else fighter.Memory.Swings or 0
end

-- In her hall the crowns are made for it. seconds: between two swings; nil: as everywhere.
function Swings.free(fighter: Fighter, seconds: number?)
	fighter.Memory.FreeSwings = seconds
	fighter.Model:SetAttribute(FREE, if seconds then true else nil)
end

local function allow(fighter: Fighter)
	local studs = fighter.Memory.SwingSpeed / FPS
	MoveBudget.allow(fighter, studs, studs)
end

function Swings.run(cast: Cast)
	local fighter, rules, anchor = cast.Fighter, cast.Params.Rope, cast.Aim.Point
	local memory = fighter.Memory
	local throw: any = Characters.move(fighter.Character.Id, cast.Began).Params
	memory.Swings = (memory.Swings or 0) + 1
	memory.SwingMove, memory.SwingSpeed = cast.Began, rules.TopSpeed
	Moves.cooldown(fighter, cast.Began, memory.FreeSwings or throw.BetweenSeconds)

	local jumped = false
	cast.Maid:Add(function()
		Puppets.stop(fighter, jumped)
		memory.FastUntil = Fighters.time(fighter) + CORD.AfterSeconds
	end)
	local longest = (anchor - fighter.Root.Position).Magnitude + CORD.Slack
	local wasDown = fighter.Held.Jump == true
	for _ = 1, cast.Move.Active do
		cast:Wait(1)
		allow(fighter)
		local down = fighter.Held.Jump == true
		jumped = down and not wasDown
		wasDown = down
		if jumped or not cast:Holding() or (anchor - fighter.Root.Position).Magnitude > longest then
			break
		end
	end
	cast:Finish()
end

-- The speed of a swing is hers for a moment longer; and once she is down, the count starts again.
function Swings.step(fighter: Fighter)
	local memory = fighter.Memory
	if not memory.Swings then
		return
	elseif fighter.Cast and fighter.Cast.Move.Kind == "HookSwing" then
		return
	elseif memory.FastUntil and Fighters.time(fighter) < memory.FastUntil then
		allow(fighter)
	end
	if not Ground.isAirborne(fighter) then
		local throw: any = Characters.move(fighter.Character.Id, memory.SwingMove).Params
		memory.Swings = nil
		if not memory.FreeSwings then
			Moves.cooldown(fighter, memory.SwingMove, throw.SwingCooldown)
		end
	end
end

return Swings
