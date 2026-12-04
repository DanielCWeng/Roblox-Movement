--[[
	DashAttack: the forward dash (combat systems v2). It travels during its startup (Config.Dash.Front), then
	strikes with a hitbox during its active frames (Config.DashAttack). No i-frames anywhere.
	If the strike is blocked, the dasher is stunned for BlockedStunFrames: the blocker gets a free punish
	(the window is checked by a unit test, Core/DashAttack).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local FighterState = require(Shared.Core.FighterState)

local Combat = script.Parent.Parent.Combat
local Physics = require(Combat.Physics)
local Hitbox = require(Combat.Hitbox)
local HitService = require(Combat.HitService)
local Broadcast = require(Combat.Broadcast)
local Services = require(script.Parent.Parent.Services)

local DashAttack = { Kind = "DashAttack" }

local FPS = Config.FPS

function DashAttack.onStart(inst: any, _now: number)
	local f = inst.fighter
	local dir = inst.args.Dir
	if typeof(dir) == "Vector3" then
		local flat = Vector3.new(dir.X, 0, dir.Z)
		dir = if flat.Magnitude > 1e-3 then flat.Unit else f:look()
	else
		dir = f:look()
	end
	inst.data.dir = dir
	Physics.dash(f, dir, inst.move.Params.Distance, inst.move.Startup / FPS)
end

function DashAttack.startArgs(inst: any): any
	return { DashType = "Front", Side = 0, Dir = inst.data.dir, Distance = inst.move.Params.Distance }
end

function DashAttack.onActiveTick(inst: any, now: number)
	local hit = inst.move.Hit
	if not hit or not hit.Hitbox then
		return
	end
	local drawSeconds = nil
	if not inst.data.drawn then
		inst.data.drawn = true
		drawSeconds = inst.move.Active / FPS
	end
	local f = inst.fighter
	for _, target in Hitbox.box(f, hit.Hitbox, now, drawSeconds) do
		if not inst.hitTargets[target] then
			inst.hitTargets[target] = true
			local result = HitService.apply(f, target, inst.move, hit, { inst = inst })
			if f.current ~= inst then
				return -- parried or countered mid-swing
			end
			if result and result.outcome == "Blocked" then
				-- Blocked: the dasher is left open.
				local hitstop = (hit.HitstopFrames / FPS) * Config.Hitstop.BlockedMultiplier
				local stun = inst.move.Params.BlockedStunFrames / FPS
				inst.hitCount = math.max(inst.hitCount, 1) -- it connected (not a whiff)
				if Services.MoveRunner then
					Services.MoveRunner.cancel(f, "Blocked")
				end
				FighterState.applyStun(f.state, now, hitstop + stun, "Stun")
				Broadcast.annotate(f.model, "Mistake")
				Broadcast.all({ Type = "DashPunishable", Model = f.model, Seconds = hitstop + stun })
				f:sync(now)
				return
			end
		end
	end
end

return DashAttack
