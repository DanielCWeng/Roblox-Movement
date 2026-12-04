--[[
	Melee: a hitbox in front of the attacker during the active frames (M1s incl. hit 4's air versions, dummy
	strike/counter).
	Every target is hit at most once per swing.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)

local Combat = script.Parent.Parent.Combat
local Hitbox = require(Combat.Hitbox)
local HitService = require(Combat.HitService)
local Physics = require(Combat.Physics)

local Melee = { Kind = "Melee" }

local FPS = Config.FPS

function Melee.onStart(inst: any, _now: number)
	local f = inst.fighter
	local lunge = inst.move.Params and inst.move.Params.LungeSpeed or 0
	if lunge > 0 and inst.move.Startup > 0 then
		local seconds = inst.move.Startup / FPS
		Physics.dash(f, f:look(), lunge * seconds, seconds)
	end
	-- The uppercut lifts its user (players lift themselves on their client).
	local lift = inst.move.Params and inst.move.Params.LiftSpeed or 0
	if lift > 0 then
		Physics.lift(f, f:look() * lunge + Vector3.new(0, lift, 0), (inst.move.Startup + inst.move.Active) / FPS)
	end
end

function Melee.onActiveTick(inst: any, now: number)
	local hit = inst.move.Hit
	if not hit or not hit.Hitbox then
		return
	end
	local drawSeconds = nil
	if not inst.data.drawn then
		inst.data.drawn = true
		drawSeconds = inst.move.Active / FPS
	end
	for _, target in Hitbox.box(inst.fighter, hit.Hitbox, now, drawSeconds) do
		if not inst.hitTargets[target] then
			inst.hitTargets[target] = true
			HitService.apply(inst.fighter, target, inst.move, hit, { inst = inst })
			if inst.fighter.current ~= inst then
				return -- we got parried mid-swing
			end
		end
	end
end

return Melee
