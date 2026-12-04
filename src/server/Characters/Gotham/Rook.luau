--[[
	THE ROOOOK! (Gotham move 1, big-hit slot).
	  Cast: costs 10% of current HP, 18f wind-up while a gold rook forms in his hand, voice line.
	  Release: a rook projectile flies straight, medium speed, one target. The thrower's camera tracks it 6 frames.
	  Hit: knockdown, 12f hitstop, medium shake, "!!", and the HP paid is refunded (heal stream).
	  Blocked: "?" (mistake), no refund. Miss (expires or is dodged): the rook shatters, "??", no refund.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local FighterState = require(Shared.Core.FighterState)
local RookRules = require(Shared.Core.RookRules)
local Vec = require(Shared.Util.Vec)

local Combat = script.Parent.Parent.Parent.Combat
local Broadcast = require(Combat.Broadcast)
local Projectiles = require(Combat.Projectiles)
local CutsceneService = require(Combat.CutsceneService)

local Rook = { Kind = "Rook" }


local R = Config.Characters.Gotham.Rook

function Rook.onStart(inst: any, now: number)
	local f = inst.fighter
	local cost = RookRules.cost(f.state.hp, R)
	inst.data.paid = FighterState.payHealth(f.state, cost, R.MinHealthAfterCost)
	f:sync(now)
	Broadcast.sound("VO_TheRook", f.model)
	Broadcast.sound("RookCast", f.model)
end

-- Takeback during the wind-up: the sacrifice is taken back too (HP refunded). Hit out of it: the HP is gone.
function Rook.onCancel(inst: any, now: number, reason: string)
	if reason == "Takeback" and not inst.activeStarted and (inst.data.paid or 0) > 0 then
		local f = inst.fighter
		FighterState.heal(f.state, inst.data.paid)
		inst.data.paid = 0
		f:sync(now)
	end
end

function Rook.startArgs(inst: any): any
	return { Paid = inst.data.paid }
end

function Rook.onActiveStart(inst: any, _now: number)
	local f = inst.fighter
	local look = if inst.args.Dir then Vec.flat(inst.args.Dir) else f:look()
	local origin = (f.root.CFrame * CFrame.new(Vec.v3(R.SpawnOffset))).Position
	local paid = inst.data.paid or 0
	local resolved = false
	local proj
	proj = Projectiles.spawn({
		owner = f,
		move = inst.move,
		hit = inst.move.Hit,
		origin = origin,
		direction = look,
		speed = inst.move.Params.Speed,
		range = inst.move.Params.Range,
		radius = inst.move.Params.Radius,
		visual = "Rook",
		inst = inst,
		onHit = function(_p, target, result)
			resolved = true
			if result.outcome == "Hit" then
				local before = f.state.hp
				f.state.hp = RookRules.refund(f.state.hp, paid, f.state.maxHp)
				f:sync()
				Broadcast.annotate(f.model, "Brilliant")
				Broadcast.all({
					Type = "RookHit",
					Caster = f.model,
					Target = target.model,
					Position = target.root.Position,
					Refund = f.state.hp - before,
				})
				Broadcast.sound("RookImpact", target.model)
			else
				Broadcast.annotate(f.model, "Mistake")
				Broadcast.all({ Type = "RookBlocked", Caster = f.model, Target = target.model, Position = target.root.Position })
			end
		end,
		onEnd = function(_p, reason, position)
			if resolved then
				return
			end
			if reason == "Captured" then
				return -- an enemy En Passant'd it; that has its own reaction
			end
			Broadcast.annotate(f.model, "Blunder")
			Broadcast.all({ Type = "RookMiss", Caster = f.model, Position = position })
			Broadcast.sound("RookShatter")
			Broadcast.sound("VO_RookMiss", f.model)
		end,
	})
	-- Camera beat for the thrower (camera only, nobody is locked).
	CutsceneService.play("RookTrack", { f }, { data = { ProjectileId = proj.id } })
end

return Rook
