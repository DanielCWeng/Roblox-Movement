--[[
	En Passant (Gotham move 2, counter slot). A diagonal sidestep with i-frames on frames 2-14.
	  Against a standing enemy it's just a dodge (a perfect one if timed in the last 4 frames).
	  If an enemy DASH or PROJECTILE passes through Gotham during the i-frames, he captures it: 0.2s slow-mo, the
	  camera snaps to the side, a ghost pawn strikes the enemy from behind for bonus damage (10f hitstop),
	  "HOLY HELL". The capture runs through the shared cutscene system (both fighters locked, ~0.8s).
	  Captures are counted on Gotham's HUD.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Vec = require(Shared.Util.Vec)
local Frames = require(Shared.Core.Frames)

local Combat = script.Parent.Parent.Parent.Combat
local Broadcast = require(Combat.Broadcast)
local Physics = require(Combat.Physics)
local HitService = require(Combat.HitService)
local CutsceneService = require(Combat.CutsceneService)
local Registry = require(Combat.Registry)
local Hooks = require(Combat.Hooks)

local EnPassant = { Kind = "EnPassant" }

local E = Config.Characters.Gotham.EnPassant
local FPS = Config.FPS

local function inIFrames(inst: any, now: number): boolean
	local a, b = Frames.windowToSeconds(inst.move.IFrames, FPS)
	return now >= inst.start + a and now < inst.start + b
end

function EnPassant.onStart(inst: any, _now: number)
	local f = inst.fighter
	local look = if inst.args.Dir then Vec.flat(inst.args.Dir) else f:look()
	-- The diagonal is relative to where Gotham is facing; A/D (Right < 0 / > 0) picks the side, default right.
	local facing = f:look()
	local sideSign = if (inst.args.Right or 0) < 0 then -1 else 1
	local right = facing:Cross(Vector3.yAxis)
	inst.data.sideSign = sideSign
	inst.data.dir = (facing + right * sideSign).Unit
	inst.data.look = look
	local travel = inst.move.Active / FPS
	Physics.dash(f, inst.data.dir, inst.move.Params.Distance, travel)
end

function EnPassant.startArgs(inst: any): any
	return { Side = inst.data.sideSign, Right = inst.data.sideSign, Dir = inst.data.dir }
end

-- The capture: lock both into the cutscene, then the ghost pawn's strike lands on cue.
local function capture(inst: any, enemy: any, viaProjectile: boolean)
	if inst.data.captured then
		return
	end
	inst.data.captured = true
	local g = inst.fighter
	local move = inst.move
	CombatClock.slowMo("EnPassant", E.CaptureSlowMoScale, E.CaptureSlowMoSeconds)
	local behind = enemy.root.Position - enemy:look() * 3
	local ok, _start, duration = CutsceneService.play("EnPassantCapture", { g, enemy }, {
		data = { Gotham = g.model, Enemy = enemy.model, Behind = behind, ViaProjectile = viaProjectile },
	})
	if not ok then
		return
	end
	g.extra.captures = (g.extra.captures or 0) + 1
	Broadcast.to(g.player, { Type = "Capture", Count = g.extra.captures })
	local strikeAt = CutsceneService.shotStart("EnPassantCapture", "GhostStrike")
	local holyHellAt = CutsceneService.shotStart("EnPassantCapture", "HolyHell")
	CombatClock.delay(strikeAt, function()
		if not enemy:alive() then
			return
		end
		HitService.apply(g, enemy, move, move.Hit, {
			force = true,
			noCancel = true,
			origin = behind,
			direction = enemy:look(),
			knockbackDelay = math.max(0, duration - strikeAt),
			extraEvent = { Capture = true },
		})
	end)
	CombatClock.delay(holyHellAt, function()
		Broadcast.all({ Type = "HolyHell", Gotham = g.model, Enemy = enemy.model })
		Broadcast.sound("VO_HolyHell", g.model)
		Broadcast.annotate(g.model, "Brilliant")
	end)
end

function EnPassant.onActiveTick(inst: any, now: number)
	if inst.data.captured or not inIFrames(inst, now) then
		return
	end
	local g = inst.fighter
	local radius = inst.move.Params.CaptureRadius
	for _, enemy in Registry.all() do
		if enemy ~= g and enemy:alive() and enemy.current and enemy.current.move.IsDash then
			if (enemy.root.Position - g.root.Position).Magnitude <= radius then
				capture(inst, enemy, false)
				return
			end
		end
	end
end

-- Ran its whole course without capturing anything: "Miss" (unless it perfect-dodged something, which is "!!").
function EnPassant.onEnd(inst: any, _now: number)
	if inst.data.captured then
		return
	end
	local dodgedAt = inst.fighter.extra.lastPerfectDodgeAt
	if dodgedAt and dodgedAt >= inst.start then
		return
	end
	Broadcast.annotate(inst.fighter.model, "Miss")
end

function EnPassant.init(_Services: any)
	-- Projectiles flying past Gotham during En Passant's i-frames are captured too.
	Hooks.on("ProjectileTick", function(proj, now)
		for _, g in Registry.all() do
			local inst = g.current
			if inst and inst.move.Kind == "EnPassant" and g ~= proj.owner and not inst.data.captured then
				if inIFrames(inst, now) and (proj.position - g.root.Position).Magnitude <= inst.move.Params.CaptureRadius then
					local owner = proj.owner
					if owner:alive() and (owner.root.Position - g.root.Position).Magnitude <= E.CaptureCounterMaxRange then
						capture(inst, owner, true)
					else
						inst.data.captured = true
					end
					return true
				end
			end
		end
		return nil
	end)
end

return EnPassant
