--[[
	Fighter: server-side wrapper around one character model (a player's character or a dummy).
	Owns the pure combat state (FighterState, Guard, DashRules, ComboChain, Cooldowns) and mirrors the parts
	clients need into model attributes.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Characters = require(Shared.Characters)
local FighterState = require(Shared.Core.FighterState)
local Guard = require(Shared.Core.Guard)
local DashRules = require(Shared.Core.DashRules)
local ComboChain = require(Shared.Core.ComboChain)
local Cooldowns = require(Shared.Core.Cooldowns)
local ComboMeter = require(Shared.Core.ComboMeter)
local LagComp = require(Shared.Core.LagComp)
local ChessClock = require(Shared.Core.ChessClock)
local EvalBar = require(Shared.Core.EvalBar)
local CombatClock = require(Shared.CombatClock)

local Fighter = {}
Fighter.__index = Fighter

local nextId = 0

export type Fighter = typeof(setmetatable(
	{} :: {
		id: number,
		model: Model,
		humanoid: Humanoid,
		root: BasePart,
		player: Player?,
		characterId: string,
		def: any,
		state: any,
		guard: any,
		dash: any,
		combo: any,
		cooldowns: any,
		meter: any,
		history: any,
		clock: any,
		eval: any,
		current: any?,
		buffered: any?,
		blockHeld: boolean,
		isDummy: boolean,
		extra: { [string]: any },
	},
	Fighter
))

function Fighter.new(model: Model, characterId: string, player: Player?): Fighter
	nextId += 1
	local def = Characters.get(characterId)
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	assert(humanoid and root, "Fighter model needs a Humanoid and HumanoidRootPart")
	local self = setmetatable({
		id = nextId,
		model = model,
		humanoid = humanoid,
		root = root,
		player = player,
		characterId = characterId,
		def = def,
		state = FighterState.new(def.MaxHealth),
		guard = Guard.new(),
		dash = DashRules.new(),
		combo = ComboChain.new(),
		cooldowns = Cooldowns.new(),
		meter = ComboMeter.new(),
		history = LagComp.newHistory(Config.LagComp.HistorySeconds),
		clock = ChessClock.new(Config.Clock, CombatClock.now()),
		eval = EvalBar.new(),
		current = nil,
		buffered = nil,
		blockHeld = false,
		isDummy = player == nil,
		extra = {},
	}, Fighter)
	model:SetAttribute("FighterId", self.id)
	model:SetAttribute("CharacterId", characterId)
	model:SetAttribute("DisplayName", def.DisplayName)
	model:SetAttribute("IsDummy", self.isDummy)
	self:sync()
	return self
end

-- One-way latency of the controlling player (0 for the dummy), capped for lag compensation.
function Fighter.rewind(self: Fighter): number
	if not self.player then
		return 0
	end
	local ok, ping = pcall(function()
		return (self.player :: Player):GetNetworkPing()
	end)
	return LagComp.rewindFor(if ok then ping else 0, Config.LagComp.MaxRewindSeconds)
end

function Fighter.alive(self: Fighter): boolean
	return not self.state.dead and self.model.Parent ~= nil and self.root.Parent ~= nil
end

function Fighter.position(self: Fighter): Vector3
	return self.root.Position
end

-- Where this fighter was `secondsAgo` (combat clock), from the lag-compensation history.
function Fighter.positionAt(self: Fighter, t: number): Vector3
	local v = LagComp.sample(self.history, t, function(a: Vector3, b: Vector3, alpha: number)
		return a:Lerp(b, alpha)
	end)
	return v or self.root.Position
end

function Fighter.look(self: Fighter): Vector3
	local l = self.root.CFrame.LookVector
	local flat = Vector3.new(l.X, 0, l.Z)
	return if flat.Magnitude > 1e-3 then flat.Unit else Vector3.new(0, 0, -1)
end

-- Push the parts clients display into attributes.
function Fighter.sync(self: Fighter, now: number?)
	local m = self.model
	local s = self.state
	m:SetAttribute("HP", s.hp)
	m:SetAttribute("MaxHP", s.maxHp)
	m:SetAttribute("Guard", Guard.fraction(self.guard, Config.Block))
	m:SetAttribute("Blocking", self.guard.blocking)
	if now then
		local stunned = ""
		if FighterState.isRagdolled(s, now) then
			stunned = "Ragdoll"
		elseif FighterState.isGettingUp(s, now) then
			stunned = "GetUp"
		elseif FighterState.isStunned(s, now) then
			stunned = s.stunKind or "Stun"
		end
		m:SetAttribute("Stunned", stunned)
		m:SetAttribute("Locked", FighterState.isLocked(s, now))
		-- Combat systems v2: the Clock, the Eval bar / awakening, Zugzwang, knockdown escapability.
		local C = Config.Clock
		local left = ChessClock.remaining(self.clock, C, now)
		m:SetAttribute("Clock", math.floor(left * 10 + 1e-6) / 10)
		m:SetAttribute("ClockLow", ChessClock.isLow(self.clock, C, now))
		local ragdolled = FighterState.isRagdolled(s, now)
		m:SetAttribute("Unescapable", ragdolled and s.ragdollUnescapable)
		m:SetAttribute(
			"CanEscape",
			(ChessClock.canEscape(
				self.clock,
				C,
				now,
				{ ragdolled = ragdolled, unescapable = s.ragdollUnescapable, since = s.ragdollStart },
				Config.FPS
			))
		)
		local e = self.eval
		m:SetAttribute("Eval", math.floor(e.value * 10 + 1e-6) / 10)
		m:SetAttribute("EvalText", EvalBar.display(e, Config.Eval))
		m:SetAttribute("EvalMate", EvalBar.isMate(e, Config.Eval))
		m:SetAttribute("AwakenedUntil", if e.awakenedUntil > -math.huge then e.awakenedUntil else 0)
		local domainLeft = Config.Awakening.DomainsPerAwakening - e.domainsOpened
		m:SetAttribute("DomainsLeft", if self.def.Awakening and self.def.Awakening.Domain then domainLeft else 0)
		m:SetAttribute("DomainRetryAt", if e.domainRetryAt > -math.huge then e.domainRetryAt else 0)
		m:SetAttribute("ZugzwangUntil", if s.zugzwangUntil > -math.huge then s.zugzwangUntil else 0)
	end
	m:SetAttribute("Action", if self.current then self.current.move.Id else "")
	-- Player characters show HP on the default humanoid health bar too.
	if self.player then
		self.humanoid.MaxHealth = s.maxHp
		self.humanoid.Health = s.hp
	end
end

return Fighter
