--[[
	Combat: turns fighter inputs (from players or the dummy's brain) into moves, and runs the server tick.

	Inputs (`action` tables):
	  { Type = "M1" }                                                        -- hit 4 picks its air version
	  { Type = "Dash", Forward = number, Right = number, Dir = Vector3? }   -- camera-relative input;
	                                                                         -- while knocked down: ragdoll escape
	  { Type = "Block", Down = boolean }
	  { Type = "Skill", Slot = "Skill1" | "Skill2" | "Skill3" | "Skill4", Right = number?, Dir = Vector3? }
	  { Type = "Special" }                                                   -- R (Gotham: Takeback)
	  { Type = "Awakening" }                                                 -- G: awaken at "M1", then the domain
	  { Type = "Move", MoveId = string, ... }                                -- dummy brain only

	Touch-move: while a move is in its wind-up, every input except the special is refused ("TouchMove").
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local CombatClock = require(Shared.CombatClock)
local FighterState = require(Shared.Core.FighterState)
local Guard = require(Shared.Core.Guard)
local DashRules = require(Shared.Core.DashRules)
local ComboChain = require(Shared.Core.ComboChain)
local Cooldowns = require(Shared.Core.Cooldowns)
local MoveTimeline = require(Shared.Core.MoveTimeline)
local ChessClock = require(Shared.Core.ChessClock)
local EvalBar = require(Shared.Core.EvalBar)
local M1Variant = require(Shared.Core.M1Variant)
local Takeback = require(Shared.Core.Takeback)
local KOVerdict = require(Shared.Core.KOVerdict)

local Services = require(script.Parent.Parent.Services)
local Registry = require(script.Parent.Registry)
local MoveRunner = require(script.Parent.MoveRunner)
local Hooks = require(script.Parent.Hooks)
local Broadcast = require(script.Parent.Broadcast)
local Physics = require(script.Parent.Physics)

local Combat = {}

local FPS = Config.FPS
local MAX_ACTIONS_PER_SECOND = 40

local function reject(fighter: any, action: any, reason: string?)
	if fighter.player then
		Broadcast.to(fighter.player, { Type = "Rejected", Action = action.Type, Slot = action.Slot, Reason = reason })
	end
	return false, reason
end

local function releaseBlock(fighter: any, now: number)
	if fighter.guard.blocking then
		Guard.endBlock(fighter.guard, now, Config.Block)
		fighter:sync(now)
	end
end

-- Should an input that arrives mid-move be remembered and fired when the move ends?
local function tryBuffer(fighter: any, action: any, now: number): boolean
	local inst = fighter.current
	if not inst then
		return false
	end
	if ComboChain.shouldBuffer(MoveTimeline.remaining(inst.timeline, now), Config.M1, FPS) then
		fighter.buffered = action
		return true
	end
	return false
end

-- On the ground, going up (jumping) or coming down? Decides hit 4's version.
local function airState(fighter: any): M1Variant.AirState
	local root = fighter.root
	local hum = fighter.humanoid
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { fighter.model }
	local toFeet = root.Size.Y / 2 + hum.HipHeight
	local result = workspace:Raycast(root.Position, Vector3.new(0, -(toFeet + 60), 0), params)
	local floorDistance = if result then math.max(0, (root.Position.Y - toFeet) - result.Position.Y) else math.huge
	return M1Variant.airState(floorDistance, root.AssemblyLinearVelocity.Y, Config.M1.Air)
end

-- What Takeback / touch-move need to know about a move.
local function moveInfo(move: any): any
	return {
		Category = move.Category,
		Startup = move.Startup,
		IsDash = move.IsDash == true,
		CooldownKey = move.CooldownKey,
		ComboIndex = move.Params and move.Params.ComboIndex,
	}
end

local function handleM1(fighter: any, action: any, pressTime: number, now: number)
	if fighter.guard.blocking then
		return reject(fighter, action, "Blocking")
	end
	if ComboChain.isLocked(fighter.combo, now) then
		return reject(fighter, action, "StringCooldown")
	end
	local index = ComboChain.nextIndex(fighter.combo, pressTime, Config.M1)
	local moveId = M1Variant.moveId(index, #Config.M1.Hits, airState(fighter))
	local move = fighter.def.Moves[moveId] or fighter.def.Moves["M1_" .. index]
	if not move then
		return reject(fighter, action, "NoMove")
	end
	local total = (move.Startup + move.Active + move.Recovery) / FPS
	local inst, why = MoveRunner.start(fighter, move, action, now, now)
	if not inst then
		return reject(fighter, action, why)
	end
	ComboChain.onSwingStart(fighter.combo, index, now, total, Config.M1, FPS)
	return true
end

local function handleDash(fighter: any, action: any, pressTime: number, now: number)
	local dashType, side = DashRules.classify(action.Forward or 0, action.Right or 0, Config.Dash)
	if action.ForceType then
		dashType = action.ForceType
	end
	local ok, why = DashRules.canDash(fighter.dash, dashType, now)
	if not ok then
		return reject(fighter, action, why)
	end
	releaseBlock(fighter, now)
	local moveId = if action.MoveId then action.MoveId else "Dash_" .. dashType
	local move = fighter.def.Moves[moveId]
	if not move then
		return reject(fighter, action, "NoMove")
	end
	-- Defensive actions are backdated by the player's latency so a dodge that looked clean on their screen counts.
	local start = math.max(pressTime, now - Config.LagComp.MaxRewindSeconds)
	if not action.MoveId then
		DashRules.commit(fighter.dash, dashType, start, Config.Dash, FPS)
	end
	local args = { DashType = dashType, Side = side, Dir = action.Dir }
	local inst, reason = MoveRunner.start(fighter, move, args, start, now)
	if not inst then
		return reject(fighter, action, reason)
	end
	return true
end

local function handleSkill(fighter: any, action: any, pressTime: number, now: number)
	local moveId = action.MoveId or fighter.def.Slots[action.Slot]
	local move = moveId and fighter.def.Moves[moveId]
	if not move then
		return reject(fighter, action, "NoMove")
	end
	if move.CooldownKey and not Cooldowns.isReady(fighter.cooldowns, move.CooldownKey, now) then
		return reject(fighter, action, "Cooldown")
	end
	releaseBlock(fighter, now)
	local start = now
	if move.Category == "Evasive" then
		start = math.max(pressTime, now - Config.LagComp.MaxRewindSeconds)
	end
	local inst, why = MoveRunner.start(fighter, move, action, start, now)
	if not inst then
		return reject(fighter, action, why)
	end
	return true
end

-- Ragdoll escape: Q while knocked down springs you up into a side dash, if the Clock allows it.
local function tryEscape(fighter: any, action: any, now: number)
	local s = fighter.state
	local knock = { ragdolled = FighterState.isRagdolled(s, now), unescapable = s.ragdollUnescapable, since = s.ragdollStart }
	local ok, why = ChessClock.escape(fighter.clock, Config.Clock, now, knock, FPS)
	if not ok then
		Broadcast.to(fighter.player, { Type = "EscapeRefused", Reason = why })
		return reject(fighter, action, "Escape" .. tostring(why))
	end
	-- Stand up on the spot (the scheduled get-up is dropped) and side-dash out with the dash's i-frames.
	fighter.extra.ragdollToken = (fighter.extra.ragdollToken or 0) + 1
	FighterState.escapeRagdoll(s, now)
	MoveRunner.cancel(fighter, "Escape")
	Physics.ragdoll(fighter, false)
	local side = if (action.Right or 0) < 0 then -1 else 1
	-- Camera-relative sideways direction from the player's input (plain Q = to the camera's right).
	local dir: Vector3? = nil
	if typeof(action.Dir) == "Vector3" then
		local d = action.Dir :: Vector3
		local flat = Vector3.new(d.X, 0, d.Z)
		if flat.Magnitude > 1e-3 then
			flat = flat.Unit
			dir = if (action.Right or 0) ~= 0 then flat else flat:Cross(Vector3.yAxis)
		end
	end
	DashRules.commit(fighter.dash, "Side", now, Config.Dash, FPS)
	local move = fighter.def.Moves.Dash_Side
	MoveRunner.start(fighter, move, { DashType = "Side", Side = side, Dir = dir, Escape = true }, now, now)
	Broadcast.all({
		Type = "RagdollEscape",
		Model = fighter.model,
		Cost = Config.Clock.EscapeCostSeconds,
		Clock = ChessClock.remaining(fighter.clock, Config.Clock, now),
	})
	Broadcast.sound("RagdollEscape", fighter.model)
	Hooks.fire("RagdollEscape", fighter, now)
	fighter:sync(now)
	MoveRunner.sendCooldowns(fighter)
	return true
end

-- R: the character's special. Gotham's is Takeback (Config.Characters.Gotham.Takeback).
local function handleSpecial(fighter: any, action: any, now: number)
	if fighter.def.Special ~= "Takeback" then
		return reject(fighter, action, "NoSpecial")
	end
	local inst = fighter.current
	local TB = Config.Characters.Gotham.Takeback
	local info = inst and moveInfo(inst.move)
	local ok, why = Takeback.check({
		move = info,
		phase = inst and MoveTimeline.phase(inst.timeline, now),
		takebackReady = Cooldowns.isReady(fighter.cooldowns, "Takeback", now),
	})
	if not ok or not inst then
		return reject(fighter, action, "Takeback" .. tostring(why))
	end
	local plan = Takeback.plan(info, TB)
	local moveId = inst.move.Id
	MoveRunner.cancel(fighter, "Takeback")
	if plan.clearCooldown then
		Cooldowns.clear(fighter.cooldowns, plan.clearCooldown)
	end
	if plan.stepBackCombo then
		ComboChain.takeBack(fighter.combo, plan.stepBackCombo, now, Config.M1, FPS)
	end
	Cooldowns.start(fighter.cooldowns, "Takeback", now, plan.takebackCooldown)
	local paid = EvalBar.spend(fighter.eval, plan.evalCost)
	Broadcast.all({ Type = "Takeback", Model = fighter.model, MoveId = moveId, EvalPaid = paid })
	Broadcast.sound("Takeback", fighter.model)
	fighter:sync(now)
	MoveRunner.sendCooldowns(fighter)
	return true
end

-- G: awaken when the Eval bar says "M1"; while awakened, open the domain.
local function handleAwakening(fighter: any, action: any, press: number, now: number)
	local aw = fighter.def.Awakening
	if not aw then
		return reject(fighter, action, "NoAwakening")
	end
	local r = EvalBar.pressG(fighter.eval, now, Config.Eval, Config.Awakening, aw.Domain ~= nil)
	if r == "Awaken" then
		EvalBar.awaken(fighter.eval, now, Config.Awakening)
		Broadcast.all({ Type = "Awaken", Model = fighter.model, Until = fighter.eval.awakenedUntil })
		Broadcast.sound("Awaken", fighter.model)
		Broadcast.sound("VO_Awaken", fighter.model)
		fighter:sync(now)
		return true
	elseif r == "Domain" then
		return handleSkill(fighter, { Type = "Skill", MoveId = aw.Domain, Dir = action.Dir }, press, now)
	end
	return reject(fighter, action, r)
end

-- Process one input. `pressTime` defaults to now (already backdated by the caller for players).
function Combat.handle(fighter: any, action: any, pressTime: number?): (boolean, string?)
	local now = CombatClock.now()
	local press = pressTime or now
	if not fighter:alive() then
		return false, "Dead"
	end

	if action.Type == "Block" then
		fighter.blockHeld = action.Down == true
		if fighter.blockHeld and not FighterState.canBlock(fighter.state, now) then
			-- Zugzwang: no blocking (the guard goes up once it wears off, if F is still held).
			fighter:sync(now)
			return reject(fighter, action, "Zugzwang")
		end
		if fighter.blockHeld then
			if not fighter.current and FighterState.canAct(fighter.state, now) then
				Guard.startBlock(
					fighter.guard,
					math.max(press, now - Config.LagComp.MaxRewindSeconds),
					Config.Block,
					Config.Parry,
					FPS
				)
				fighter.extra.blockPressedAt = now
			end
		else
			releaseBlock(fighter, now)
		end
		fighter:sync(now)
		return true
	end

	-- Knocked down: Q is a ragdoll escape.
	if action.Type == "Dash" and FighterState.isRagdolled(fighter.state, now) and not FighterState.isLocked(fighter.state, now) then
		return tryEscape(fighter, action, now)
	end

	-- Mid-move: Takeback, buffer, or refuse (touch-move during a wind-up).
	if fighter.current then
		if action.Type == "Special" then
			return handleSpecial(fighter, action, now)
		end
		if action.Type == "M1" or action.Type == "Dash" or action.Type == "Skill" then
			if tryBuffer(fighter, action, now) then
				return true, "Buffered"
			end
		end
		local inst = fighter.current
		local verdict = Takeback.touchMove(moveInfo(inst.move), MoveTimeline.phase(inst.timeline, now), action.Type)
		return reject(fighter, action, if verdict == "Busy" then "Busy" else "TouchMove")
	end

	local canAct, why = FighterState.canAct(fighter.state, now)
	if not canAct then
		return reject(fighter, action, why)
	end

	if action.Type == "M1" then
		return handleM1(fighter, action, press, now)
	elseif action.Type == "Dash" then
		return handleDash(fighter, action, press, now)
	elseif action.Type == "Skill" or action.Type == "Move" then
		return handleSkill(fighter, action, press, now)
	elseif action.Type == "Special" then
		return handleSpecial(fighter, action, now)
	elseif action.Type == "Awakening" then
		return handleAwakening(fighter, action, press, now)
	end
	return reject(fighter, action, "UnknownAction")
end

-- Ragdoll after the hitstop, then stand up with get-up + wake-up i-frames.
function Combat.scheduleRagdoll(target: any, delaySeconds: number, ragdollSeconds: number)
	local token = (target.extra.ragdollToken or 0) + 1
	target.extra.ragdollToken = token
	CombatClock.delay(delaySeconds, function()
		if target.extra.ragdollToken ~= token or not target.model.Parent then
			return
		end
		Physics.ragdoll(target, true)
		CombatClock.delay(ragdollSeconds, function()
			if target.extra.ragdollToken ~= token or not target.model.Parent then
				return
			end
			Physics.ragdoll(target, false)
			local s = target.state
			Broadcast.all({ Type = "GetUp", Model = target.model, Seconds = Config.Ragdoll.GetUpFrames / FPS })
			for _, w in s.iframes do
				if w.Source == "WakeUp" then
					Broadcast.all({ Type = "IFrames", Model = target.model, From = w.From, To = w.To, Source = "WakeUp" })
				end
			end
			-- The get-up itself is invulnerable too: show the tell for it.
			Broadcast.all({
				Type = "IFrames",
				Model = target.model,
				From = s.ragdollUntil,
				To = s.getUpUntil,
				Source = "GetUp",
			})
		end)
	end)
end

-- Checkmate finishers: every K.O. plays a short king-topple, unless the two fighters K.O.'d each other at the
-- same time ("Stalemate"). The verdict waits Config.Checkmate.StalemateWindowSeconds for a second K.O.
local koTracker = KOVerdict.new()

local function announceKO(target: any, position: Vector3)
	local CM = Config.Checkmate
	local verdict, otherId = KOVerdict.verdict(koTracker, target.id, CM.StalemateWindowSeconds)
	if verdict == "Checkmate" then
		Broadcast.all({ Type = "Checkmate", Model = target.model, Position = position })
		CombatClock.slowMo("Checkmate", CM.SlowMoScale, CM.SlowMoSeconds)
	elseif verdict == "Stalemate" then
		local models, positions = { target.model }, { position }
		for _, f in Registry.all() do
			if f.id == otherId then
				table.insert(models, f.model)
				table.insert(positions, f.extra.koPosition or f.root.Position)
			end
		end
		Broadcast.all({ Type = "Stalemate", Models = models, Positions = positions })
	end
end

function Combat.onKO(target: any, attacker: any?)
	local now = CombatClock.now()
	local position = target.root.Position
	target.extra.koPosition = position
	KOVerdict.prune(koTracker, now, 10)
	KOVerdict.record(koTracker, target.id, attacker and attacker.id, now)
	CombatClock.delay(Config.Checkmate.StalemateWindowSeconds, announceKO, target, position)
	Hooks.fire("KO", target, attacker)
	if target.isDummy then
		if Services.Dummy then
			Services.Dummy.onKO(target)
		end
	else
		target.humanoid.Health = 0
	end
end

-- Full reset of one fighter (dummy menu "Reset").
function Combat.resetFighter(fighter: any)
	local now = CombatClock.now()
	MoveRunner.cancel(fighter, "Reset")
	fighter.extra.ragdollToken = (fighter.extra.ragdollToken or 0) + 1
	if fighter.model:GetAttribute("Ragdolled") then
		Physics.ragdoll(fighter, false)
	end
	FighterState.reset(fighter.state)
	Guard.reset(fighter.guard)
	DashRules.reset(fighter.dash)
	ComboChain.reset(fighter.combo)
	Cooldowns.reset(fighter.cooldowns)
	ChessClock.reset(fighter.clock, Config.Clock, now)
	EvalBar.reset(fighter.eval)
	fighter.blockHeld = false
	fighter.buffered = nil
	fighter:sync(now)
	MoveRunner.sendCooldowns(fighter)
end

local actionCounts: { [Player]: { t: number, n: number } } = {}

local function onPlayerAction(player: Player, action: any)
	if type(action) ~= "table" or type(action.Type) ~= "string" then
		return
	end
	-- Light rate limit.
	local rc = actionCounts[player]
	local real = os.clock()
	if not rc or real - rc.t > 1 then
		rc = { t = real, n = 0 }
		actionCounts[player] = rc
	end
	rc.n += 1
	if rc.n > MAX_ACTIONS_PER_SECOND then
		return
	end
	local fighter = Registry.fromPlayer(player)
	if not fighter then
		return
	end
	-- Sanitise.
	local clean = {
		Type = action.Type,
		Down = action.Down == true,
		Forward = if type(action.Forward) == "number" then math.clamp(action.Forward, -1, 1) else 0,
		Right = if type(action.Right) == "number" then math.clamp(action.Right, -1, 1) else 0,
		Slot = if type(action.Slot) == "string" then action.Slot else nil,
		Dir = if typeof(action.Dir) == "Vector3" and action.Dir.Magnitude > 1e-3 then action.Dir.Unit else nil,
	}
	if clean.Type == "Move" then
		return -- dummy-only
	end
	-- Clicks are tiny; a player's dash press carries the camera-relative direction (also used by escapes).
	local now = CombatClock.now()
	Combat.handle(fighter, clean, now - fighter:rewind())
end

function Combat.tick(dt: number)
	local now = CombatClock.now()
	Registry.record(now)
	for _, f in Registry.all() do
		FighterState.pruneIFrames(f.state, now)
		Guard.update(f.guard, now, Config.Block)
		local canBlock = FighterState.canBlock(f.state, now)
		-- Holding block through a move or stun: start blocking as soon as you're free (no parry window).
		if f.blockHeld and canBlock and not f.guard.blocking and not f.current and FighterState.canAct(f.state, now) then
			Guard.startBlock(f.guard, now, Config.Block, Config.Parry, FPS)
			f.guard.parryEligible = false
		end
		if f.guard.blocking and (FighterState.isStunned(f.state, now) or f.state.dead or not canBlock) then
			Guard.endBlock(f.guard, now, Config.Block)
		end
	end
	MoveRunner.tick(now)
	Hooks.fire("Tick", now, dt)
	for _, f in Registry.all() do
		f:sync(now)
	end
end

function Combat.init()
	Net.get("Action").OnServerEvent:Connect(onPlayerAction)
	Players.PlayerRemoving:Connect(function(p)
		actionCounts[p] = nil
	end)
	RunService.Heartbeat:Connect(Combat.tick)
end

return Combat
