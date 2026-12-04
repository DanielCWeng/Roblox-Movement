--[[
	Knight Fork (Gotham move 3, mobility slot). An L-shaped leap: up and forward, then a sharp sideways cut.
	On landing an AoE hits up to 2 targets and stuns each for 45f. Forked lightning links the targets; "Excellent" if
	it forks two, "Miss" if it hits no one. No armour: getting hit during the leap cancels it.
	Every target it hits is put in Zugzwang (combat systems v2): no blocking for Config.Zugzwang.Seconds.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Motion = require(Shared.Util.Motion)
local Vec = require(Shared.Util.Vec)

local Combat = script.Parent.Parent.Parent.Combat
local Broadcast = require(Combat.Broadcast)
local Hitbox = require(Combat.Hitbox)
local HitService = require(Combat.HitService)

local KnightFork = { Kind = "KnightFork" }

local FPS = Config.FPS

function KnightFork.onStart(inst: any, _now: number)
	local f = inst.fighter
	local p = inst.move.Params
	local forward = if inst.args.Dir then Vec.flat(inst.args.Dir) else f:look()
	local sideSign = if (inst.args.Right or 0) < 0 then -1 else 1
	local side = forward:Cross(Vector3.yAxis) * sideSign
	inst.data.forward = forward
	inst.data.side = side
	inst.data.sideSign = sideSign
	if not f.player then
		Motion.knightLeap(
			f.root,
			forward,
			side,
			p.ForwardStuds,
			p.SideStuds,
			p.RiseStuds,
			CombatClock.toReal(p.RiseFrames / FPS),
			CombatClock.toReal(p.CutFrames / FPS)
		)
	end
end

function KnightFork.startArgs(inst: any): any
	return { Dir = inst.data.forward, Side = inst.data.sideSign, Right = inst.data.sideSign }
end

function KnightFork.onActiveStart(inst: any, now: number)
	local f = inst.fighter
	local p = inst.move.Params
	local center = f.root.Position
	local targets = {}
	for _, t in Hitbox.sphere(f, center, p.Radius, now) do
		if #targets >= p.MaxTargets then
			break
		end
		table.insert(targets, t)
	end
	local landed = {}
	for _, t in targets do
		inst.hitTargets[t] = true
		local result = HitService.apply(f, t, inst.move, inst.move.Hit, {
			inst = inst,
			origin = center,
			direction = Vec.flat(t.root.Position - center, f:look()),
		})
		if result and result.outcome ~= "Dodged" and result.outcome ~= "Parried" and result.outcome ~= "Countered" then
			table.insert(landed, t.model)
		end
		if f.current ~= inst then
			break -- parried or countered
		end
	end
	Broadcast.sound("KnightLand", f.model)
	Broadcast.all({ Type = "KnightFork", Caster = f.model, Targets = landed, Position = center })
	if #landed >= 2 then
		Broadcast.annotate(f.model, "Excellent")
		Broadcast.sound("VO_KnightFork", f.model)
	elseif #landed == 0 and f.current == inst then
		Broadcast.annotate(f.model, "Miss") -- hit no one (a parried/countered fork already shows "?")
	end
end

return KnightFork
