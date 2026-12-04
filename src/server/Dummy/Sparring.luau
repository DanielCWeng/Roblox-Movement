--[[
	Sparring: the Roblox side of the sparring dummy (dummy 2). Thin on purpose: every decision is made by the pure
	SparringBrain (src/shared/Core/SparringBrain.luau). This module
	  - owns the "Hold E" ProximityPrompt (keyboard, gamepad and touch) that switches it on and off;
	  - shows the on/off look: dim grey eyes when off, red glowing eyes + red outline + "(active)" name plate when on;
	  - describes the fight to the brain every tick and carries out its commands through Combat.handle, exactly
	    like a player pressing buttons (so hitstop, i-frames, block, parry, guard break, the Clock-gated ragdoll
	    escape, Zugzwang and touch-move all apply);
	  - turns itself off when the brain's stop rules say so, then walks back to its spot with full HP.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Vec = require(Shared.Util.Vec)
local FighterState = require(Shared.Core.FighterState)
local DashRules = require(Shared.Core.DashRules)
local MoveTimeline = require(Shared.Core.MoveTimeline)
local SparringBrain = require(Shared.Core.SparringBrain)
local ChessClock = require(Shared.Core.ChessClock)

local Services = require(script.Parent.Parent.Services)
local Registry = require(script.Parent.Parent.Combat.Registry)

local Sparring = {}

local SC = Config.Sparring
local random = Random.new()

local function rng(): number
	return random:NextNumber()
end

local function flatDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function face(f: any, target: Vector3)
	local pos = f.root.Position
	local flat = Vector3.new(target.X, pos.Y, target.Z)
	if (flat - pos).Magnitude > 0.5 then
		f.root.CFrame = CFrame.lookAt(pos, flat)
	end
end

local function wakingUp(s: any, now: number): boolean
	for _, w in s.iframes do
		if w.Source == "WakeUp" and now >= w.From and now < w.To then
			return true
		end
	end
	return false
end

------------------------------------------------------------------------------------------------
-- Look
------------------------------------------------------------------------------------------------

local function makeEye(head: BasePart, x: number): BasePart
	local eye = Instance.new("Part")
	eye.Name = "SparringEye"
	eye.Size = Vector3.new(0.2, 0.12, 0.06)
	eye.CanCollide = false
	eye.CanQuery = false
	eye.CanTouch = false
	eye.Massless = true
	eye.CastShadow = false
	eye.CFrame = head.CFrame * CFrame.new(x, 0.12, -head.Size.Z / 2 - 0.01)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = head
	weld.Part1 = eye
	weld.Parent = eye
	eye.Parent = head
	return eye
end

local function setLook(ctrl: any, active: boolean)
	for _, eye in ctrl.eyes do
		eye.Color = Vec.color(if active then SC.EyeOnColor else SC.EyeOffColor)
		eye.Material = if active then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	ctrl.outline.Enabled = active
	local model = ctrl.f.model
	model:SetAttribute("SparringActive", active)
	model:SetAttribute("DummyTitle", if active then "Sparring dummy (active)" else "Sparring dummy")
	model:SetAttribute("SparringPartner", if active and ctrl.partner then ctrl.partner.DisplayName else "")
	ctrl.prompt.ActionText = if active then "Stop sparring" else "Start sparring"
end

------------------------------------------------------------------------------------------------
-- Carrying out the brain's commands (the same inputs a player sends)
------------------------------------------------------------------------------------------------

local function walk(ctrl: any, c: any, target: any)
	local f = ctrl.f
	local pos = f.root.Position
	local tp = target.root.Position
	local offset = Vector3.new(pos.X - tp.X, 0, pos.Z - tp.Z)
	local away = if offset.Magnitude > 1e-3 then offset.Unit else -target:look()
	if c.Mode == "Hold" then
		f.humanoid:MoveTo(pos)
	elseif c.Mode == "Strafe" then
		local side = Vector3.yAxis:Cross(away) * (c.Side or 1)
		local dir = (away + side * (SC.StrafeStepStuds / math.max(c.Range, 1))).Unit
		f.humanoid:MoveTo(tp + dir * c.Range)
	else
		f.humanoid:MoveTo(tp + away * c.Range)
	end
end

local function execute(ctrl: any, cmds: { any }, target: any?)
	local f = ctrl.f
	local Combat = Services.Combat
	for _, c in cmds do
		if c.Type == "Block" then
			Combat.handle(f, { Type = "Block", Down = c.Down == true })
		elseif not target then
			continue
		elseif c.Type == "Walk" then
			walk(ctrl, c, target)
		elseif c.Type == "M1" then
			face(f, target.root.Position)
			Combat.handle(f, { Type = "M1" })
		elseif c.Type == "Dash" and c.Escape then
			-- Ragdoll escape: side-dash out sideways relative to the player (no turning a ragdoll).
			local to = target.root.Position - f.root.Position
			local flat = Vector3.new(to.X, 0, to.Z)
			local dir = if flat.Magnitude > 1e-3 then flat.Unit:Cross(Vector3.yAxis) * (c.Side or 1) else nil
			Combat.handle(f, { Type = "Dash", Forward = 0, Right = c.Side or 1, Dir = dir })
		elseif c.Type == "Dash" then
			face(f, target.root.Position)
			if c.Kind == "Front" then
				Combat.handle(f, { Type = "Dash", Forward = 1, Right = 0 })
			else
				Combat.handle(f, { Type = "Dash", Forward = 0, Right = c.Side or 1 })
			end
		end
	end
end

------------------------------------------------------------------------------------------------
-- On / off
------------------------------------------------------------------------------------------------

function Sparring.isActive(ctrl: any): boolean
	return SparringBrain.isActive(ctrl.brain)
end

local function start(ctrl: any, player: Player, pf: any)
	ctrl.partner = player
	ctrl.partnerFighter = pf
	ctrl.returning = false
	ctrl.lastTargetInst = pf.current
	ctrl.f.humanoid.AutoRotate = false
	SparringBrain.activate(ctrl.brain, CombatClock.now())
	setLook(ctrl, true)
end

function Sparring.stop(ctrl: any, _reason: string)
	if not Sparring.isActive(ctrl) then
		return
	end
	local f = ctrl.f
	local now = CombatClock.now()
	execute(ctrl, SparringBrain.deactivate(ctrl.brain), nil)
	ctrl.partner = nil
	ctrl.partnerFighter = nil
	setLook(ctrl, false)
	-- Refill HP and walk back to its spot.
	FighterState.heal(f.state, f.state.maxHp)
	f:sync(now)
	f.humanoid.AutoRotate = true
	ctrl.returning = true
	ctrl.returnDeadline = now + SC.ReturnTimeoutSeconds
end

local function onTriggered(ctrl: any, player: Player)
	if player == ctrl.partner then
		Sparring.stop(ctrl, "Stopped")
		return
	end
	local pf = Registry.fromPlayer(player)
	if not pf or not pf:alive() or not ctrl.f:alive() then
		return
	end
	-- Someone else holding E while it's busy takes over the sparring session.
	start(ctrl, player, pf)
end

function Sparring.setDifficulty(ctrl: any, name: string)
	SparringBrain.setDifficulty(ctrl.brain, name)
	ctrl.f.model:SetAttribute("SparringDifficulty", name)
end

-- After a Reset or a KO respawn: back to its spot, and if it was sparring, start a fresh round.
function Sparring.restart(ctrl: any)
	ctrl.returning = false
	ctrl.lastSelfInst = nil
	if Sparring.isActive(ctrl) then
		SparringBrain.activate(ctrl.brain, CombatClock.now())
	end
end

------------------------------------------------------------------------------------------------
-- Tick
------------------------------------------------------------------------------------------------

local function updateWalkSpeed(f: any, now: number)
	local speed = SC.WalkSpeed
	if f.current or not FighterState.canAct(f.state, now) then
		speed = 0
	elseif f.guard.blocking then
		speed = Config.Fighter.BlockWalkSpeed
	end
	f.humanoid.WalkSpeed = speed * CombatClock.scale()
end

local function buildView(ctrl: any, pf: any, now: number): any
	local f = ctrl.f
	local s = f.state
	-- Count its own M1 swings and the player's attacks as they start.
	if f.current and f.current ~= ctrl.lastSelfInst then
		ctrl.lastSelfInst = f.current
		if f.current.move.Params and f.current.move.Params.ComboIndex then
			ctrl.swingSerial += 1
		end
	end
	local pinst = pf.current
	if pinst and pinst ~= ctrl.lastTargetInst then
		ctrl.lastTargetInst = pinst
		if pinst.move.Category == "Attack" then
			ctrl.targetSerial += 1
		end
	end
	local activeAt = nil
	if pinst and pinst.move.Category == "Attack" then
		local phase = MoveTimeline.phase(pinst.timeline, now)
		if phase == "Startup" or phase == "Active" then
			activeAt = MoveTimeline.clockTimeOf(pinst.timeline, MoveTimeline.startupSeconds(pinst.timeline))
		end
	end
	local ps = pf.state
	local ragdolled = FighterState.isRagdolled(s, now)
	local knock = { ragdolled = ragdolled, unescapable = s.ragdollUnescapable, since = s.ragdollStart }
	return {
		now = now,
		distance = flatDistance(f.root.Position, pf.root.Position),
		selfCanAct = (FighterState.canAct(s, now)),
		selfStunned = FighterState.isStunned(s, now) or FighterState.isRagdolled(s, now) or FighterState.isGettingUp(s, now),
		selfBusy = f.current ~= nil,
		selfBlocking = f.guard.blocking,
		selfSwingSerial = ctrl.swingSerial,
		targetDown = FighterState.isRagdolled(ps, now) or FighterState.isGettingUp(ps, now) or wakingUp(ps, now),
		targetAttackSerial = ctrl.targetSerial,
		targetActiveAt = activeAt,
		sideDashReady = (DashRules.canDash(f.dash, "Side", now)),
		frontDashReady = (DashRules.canDash(f.dash, "Front", now)),
		selfRagdolled = ragdolled,
		selfCanEscape = ragdolled and (ChessClock.canEscape(f.clock, Config.Clock, now, knock, Config.FPS)),
		selfCanBlock = FighterState.canBlock(s, now),
	}
end

function Sparring.step(ctrl: any, now: number)
	local f = ctrl.f
	updateWalkSpeed(f, now)
	if not f:alive() then
		return
	end
	if Sparring.isActive(ctrl) then
		local player = ctrl.partner
		local pf = ctrl.partnerFighter
		local reason = SparringBrain.stopReason(SC, {
			partnerInGame = player ~= nil and player.Parent ~= nil,
			sameCharacter = player ~= nil and Registry.fromPlayer(player) == pf and pf.model.Parent ~= nil,
			partnerAlive = pf ~= nil and pf:alive(),
			distance = if pf then flatDistance(f.root.Position, pf.root.Position) else math.huge,
		})
		if reason then
			Sparring.stop(ctrl, reason)
			return
		end
		local canTurn = (FighterState.canAct(f.state, now)) and (not f.current or f.guard.blocking)
		if canTurn then
			face(f, pf.root.Position)
		end
		execute(ctrl, SparringBrain.update(ctrl.brain, buildView(ctrl, pf, now)), pf)
	elseif ctrl.returning then
		local home = ctrl.home.Position
		if flatDistance(f.root.Position, home) <= SC.HomeToleranceStuds then
			ctrl.returning = false
			f.humanoid:MoveTo(f.root.Position)
			f.root.CFrame = CFrame.lookAt(f.root.Position, f.root.Position + ctrl.home.LookVector)
		elseif now > ctrl.returnDeadline then
			ctrl.returning = false
			f.model:PivotTo(ctrl.home)
			f.root.AssemblyLinearVelocity = Vector3.zero
		elseif FighterState.canAct(f.state, now) then
			f.humanoid:MoveTo(home)
		end
	end
end

------------------------------------------------------------------------------------------------
-- Setup
------------------------------------------------------------------------------------------------

function Sparring.new(f: any, home: CFrame, difficulty: string): any
	local model = f.model
	local head = model:FindFirstChild("Head") :: BasePart
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "SparringPrompt"
	prompt.ObjectText = "Sparring dummy"
	prompt.ActionText = "Start sparring"
	prompt.HoldDuration = SC.PromptHoldSeconds
	prompt.MaxActivationDistance = SC.PromptRangeStuds
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.RequiresLineOfSight = false
	prompt.Parent = f.root

	local outline = Instance.new("Highlight")
	outline.Name = "SparringOutline"
	outline.Adornee = model
	outline.FillTransparency = 1
	outline.OutlineColor = Vec.color(SC.OutlineColor)
	outline.OutlineTransparency = 0
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.Enabled = false
	outline.Parent = model

	local ctrl = {
		f = f,
		home = home,
		brain = SparringBrain.new(SC, difficulty, rng),
		prompt = prompt,
		outline = outline,
		eyes = if head then { makeEye(head, -0.22), makeEye(head, 0.22) } else {},
		partner = nil :: Player?,
		partnerFighter = nil :: any,
		returning = false,
		returnDeadline = 0,
		lastSelfInst = nil :: any,
		lastTargetInst = nil :: any,
		swingSerial = 0,
		targetSerial = 0,
	}
	model:SetAttribute("SparringDifficulty", difficulty)
	setLook(ctrl, false)
	prompt.Triggered:Connect(function(player)
		onTriggered(ctrl, player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		if player == ctrl.partner then
			Sparring.stop(ctrl, "Left")
		end
	end)
	return ctrl
end

return Sparring
