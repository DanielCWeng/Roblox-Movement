--[[
	Core visuals: M1s, dashes, the dummy's strike/throw, and every hit reaction (hitstop freeze, screen shake,
	sparks, flinch / guard-break / parry animations, sounds).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Motion = require(Shared.Util.Motion)

local Client = script.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Fighters = require(Client.Fighters)
local AnimPlayer = require(Client.Animation.AnimPlayer)
local Shake = require(Client.Effects.Shake)
local Sound = require(Client.Effects.Sound)
local Impact = require(Client.Effects.Impact)
local Annotations = require(Client.Effects.Annotations)
local Afterimage = require(Client.Effects.Afterimage)
local SlowMoFx = require(Client.Effects.SlowMoFx)
local MoveVisuals = require(script.Parent.MoveVisuals)

local Core = { Kinds = { "Melee", "Dash", "Projectile", "DashAttack" } }

local FPS = Config.FPS

function Core.onStart(ctx: any)
	local move = ctx.Move
	local model = ctx.Model
	local extra = ctx.ExtraStartup or 0
	if move.Kind == "Melee" then
		CombatClock.delay(move.Startup / FPS + extra, function()
			if MoveVisuals.current(model) == ctx then
				Sound.play("M1Swing", model)
			end
		end)
		local lunge = move.Params and move.Params.LungeSpeed or 0
		local lift = move.Params and move.Params.LiftSpeed or 0
		if ctx.IsOwn and lift > 0 then
			-- Uppercut: you rise with it.
			local root = Fighters.root(model)
			if root then
				local look = root.CFrame.LookVector
				local seconds = CombatClock.toReal((move.Startup + move.Active) / FPS)
				local v = Vector3.new(look.X, 0, look.Z).Unit * lunge + Vector3.new(0, lift, 0)
				Motion.push(root, v * CombatClock.scale(), seconds, false)
			end
		elseif ctx.IsOwn and lunge > 0 and move.Startup > 0 then
			local root = Fighters.root(model)
			if root then
				local look = root.CFrame.LookVector
				local seconds = CombatClock.toReal(move.Startup / FPS)
				Motion.push(root, Vector3.new(look.X, 0, look.Z).Unit * lunge * CombatClock.scale(), seconds, true)
			end
		end
	elseif move.Kind == "DashAttack" then
		-- Forward dash: travel during the startup, then the strike (swing sound on the first active frame).
		Sound.play("DashWhoosh", model)
		CombatClock.delay(move.Startup / FPS, function()
			if MoveVisuals.current(model) == ctx then
				Sound.play("M1Swing", model)
			end
		end)
		if ctx.IsOwn then
			local root = Fighters.root(model)
			local hum = Fighters.humanoid(model)
			local dir: Vector3? = ctx.Args and ctx.Args.Dir
			if root and hum and dir then
				local flat = Vector3.new(dir.X, 0, dir.Z)
				if flat.Magnitude > 1e-3 then
					root.CFrame = CFrame.lookAt(root.Position, root.Position + flat.Unit)
				end
				hum.AutoRotate = false
				Motion.dash(root, dir, move.Params.Distance, CombatClock.toReal(move.Startup / FPS))
				CombatClock.delay(MoveVisuals.totalSeconds(move), function()
					if hum.Parent then
						hum.AutoRotate = true
					end
				end)
			end
		end
	elseif move.Kind == "Dash" then
		Sound.play("DashWhoosh", model)
		if ctx.IsOwn then
			local root = Fighters.root(model)
			local hum = Fighters.humanoid(model)
			local dir: Vector3? = ctx.Args and ctx.Args.Dir
			if root and hum and dir then
				local travel = move.Active / FPS
				-- Keep facing the camera direction during side/back dashes (strafe).
				local cam = workspace.CurrentCamera
				if cam and move.Params.DashType ~= "Front" then
					local look = cam.CFrame.LookVector
					local flat = Vector3.new(look.X, 0, look.Z)
					if flat.Magnitude > 1e-3 then
						root.CFrame = CFrame.lookAt(root.Position, root.Position + flat.Unit)
					end
				elseif move.Params.DashType == "Front" then
					root.CFrame = CFrame.lookAt(root.Position, root.Position + Vector3.new(dir.X, 0, dir.Z))
				end
				hum.AutoRotate = false
				Motion.dash(root, dir, move.Params.Distance, CombatClock.toReal(travel))
				CombatClock.delay(MoveVisuals.totalSeconds(move), function()
					if hum.Parent then
						hum.AutoRotate = true
					end
				end)
			end
		end
		if ctx.Predicted and move.IFrames then
			local start = ctx.Start
			Afterimage.window(model, start + (move.IFrames.From - 1) / FPS, start + move.IFrames.To / FPS)
		end
	end
end

function Core.onCancel(ctx: any)
	if ctx.IsOwn then
		local root = Fighters.root(ctx.Model)
		if root then
			Motion.stop(root)
		end
		local hum = Fighters.humanoid(ctx.Model)
		if hum then
			hum.AutoRotate = true
		end
	end
end

local HEAVY_MOVES = { M1_4 = true }

local function onHit(e: any)
	local attacker, target = e.Attacker, e.Target
	local involved = Fighters.isMe(attacker) or Fighters.isMe(target)
	local shakeScale = if involved then 1 else Config.Shake.BystanderScale
	local hs = e.Hitstop or 0
	if hs > 0 then
		if attacker then
			AnimPlayer.freeze(attacker, hs)
		end
		if target then
			AnimPlayer.freeze(target, hs)
		end
	end
	local pos = e.Position
	if e.Outcome == "Hit" then
		local heavy = HEAVY_MOVES[e.MoveId] == true or e.Shake ~= "Light"
		Shake.add(e.Shake or "Light", shakeScale)
		Impact.sparks(pos, heavy)
		Sound.play(if heavy then "M1HitHeavy" else "M1Hit", target)
		if target then
			MoveVisuals.cancel(target)
			if e.Ragdoll then
				AnimPlayer.stopPriority(target, 0, 0.05)
			elseif e.StunSeconds and e.StunSeconds > 0 then
				AnimPlayer.play(target, "Hitstun", { Priority = AnimPlayer.Priority.Reaction, Length = e.StunSeconds + hs })
			end
		end
	elseif e.Outcome == "Blocked" then
		Shake.add("Light", shakeScale * 0.6)
		Impact.sparks(pos, false, Color3.fromRGB(150, 200, 255))
		Sound.play("Block", target)
	elseif e.Outcome == "GuardBreak" then
		Shake.add(e.Shake or "Light", shakeScale)
		Impact.sparks(pos, true)
		if target then
			MoveVisuals.cancel(target)
			AnimPlayer.play(target, "GuardBroken", {
				Priority = AnimPlayer.Priority.Reaction,
				Length = (e.StunSeconds or Config.Block.GuardBreakStunFrames / FPS) + hs,
			})
		end
	elseif e.Outcome == "Countered" then
		-- The counter-strike cutscene follows (Visuals/Gotham/Counter).
		Shake.add("Light", shakeScale)
		Impact.sparks(pos, true, Color3.fromRGB(255, 214, 110))
	elseif e.Outcome == "Parried" then
		Shake.add("Light", shakeScale)
		Impact.sparks(pos, true, Color3.fromRGB(120, 255, 140))
		Sound.play("Parry", target)
		if target then
			AnimPlayer.play(target, "Parry", { Priority = AnimPlayer.Priority.Reaction })
		end
		if attacker then
			MoveVisuals.cancel(attacker)
			AnimPlayer.play(attacker, "GuardBroken", {
				Priority = AnimPlayer.Priority.Reaction,
				Length = (e.StunSeconds or Config.Parry.AttackerStunFrames / FPS) + hs,
			})
		end
	end
end

function Core.init()
	ClientBus.on("Hit", onHit)
	ClientBus.on("IFrames", function(e)
		if e.Model then
			Afterimage.window(e.Model, e.From, e.To)
		end
	end)
	ClientBus.on("Annotation", function(e)
		Annotations.show(e.Model, e.Kind)
	end)
	ClientBus.on("Sound", function(e)
		Sound.play(e.Slot, e.Model)
	end)
	ClientBus.on("PerfectDodge", function(e)
		Sound.play("PerfectDodge", e.Model, { Ungrouped = true })
		SlowMoFx.silence(e.Seconds or Config.PerfectDodge.SlowMoSeconds)
		if Fighters.isMe(e.Model) or Fighters.isMe(e.Attacker) then
			Impact.fovPunch(Config.Camera.FovPunchDegrees * 0.6)
		end
	end)
	ClientBus.on("GetUp", function(e)
		if e.Model then
			AnimPlayer.play(e.Model, "GetUp", { Priority = AnimPlayer.Priority.Reaction, Length = e.Seconds })
		end
	end)
	ClientBus.on("MoveCancel", function(e)
		if e.Model then
			MoveVisuals.cancel(e.Model)
		end
	end)
end

return Core
