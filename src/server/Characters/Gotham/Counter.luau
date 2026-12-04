--[[
	Counter-Gambit (Gotham move 4, counter slot). Combat systems v2: "counters hit back".
	  Press 4: Gotham opens an inviting guard. For the window (Characters.Gotham.Counter.WindowFrames, ~0.6 s) a
	  melee attack that lands on him is countered (HitResolver -> "Countered"): he takes nothing, both fighters
	  are locked for a short cutscene (no camera move) and Gotham hits back: knockdown, unescapable.
	  Landing the counter resets its cooldown. Nothing came: the whiff recovery is punishable and shows "Miss".
	  Projectiles aren't countered (En Passant is the answer to those).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cooldowns = require(Shared.Core.Cooldowns)
local CounterRules = require(Shared.Core.CounterRules)
local CombatClock = require(Shared.CombatClock)
local Vec = require(Shared.Util.Vec)

local Combat = script.Parent.Parent.Parent.Combat
local Broadcast = require(Combat.Broadcast)
local HitService = require(Combat.HitService)
local CutsceneService = require(Combat.CutsceneService)
local MoveRunner = require(Combat.MoveRunner)
local Hooks = require(Combat.Hooks)

local Counter = { Kind = "Counter" }

function Counter.onStart(inst: any, _now: number)
	Broadcast.sound("CounterReady", inst.fighter.model)
end

-- The window closed without a counter.
function Counter.onEnd(inst: any, _now: number)
	if not inst.data.countered then
		Broadcast.annotate(inst.fighter.model, "Miss")
	end
end

local function hitBack(g: any, enemy: any, counterMove: any)
	if enemy.current then
		MoveRunner.cancel(enemy, "Countered") -- their attack is gone (counts as a whiff in Guess the Elo)
	end
	Broadcast.annotate(g.model, "Great")
	Broadcast.annotate(enemy.model, "Mistake")
	Broadcast.sound("CounterHit", g.model)
	local ok, _start, duration = CutsceneService.play("CounterStrike", { g, enemy }, {
		data = { Caster = g.model, Enemy = enemy.model },
	})
	if not ok then
		return
	end
	local strikeAt = CutsceneService.shotStart("CounterStrike", "Strike")
	CombatClock.delay(strikeAt, function()
		if not enemy:alive() or not g:alive() then
			return
		end
		local result = HitService.apply(g, enemy, counterMove, counterMove.Hit, {
			force = true,
			noCancel = true,
			origin = g.root.Position,
			direction = Vec.flat(enemy.root.Position - g.root.Position, g:look()),
			knockbackDelay = math.max(0, duration - strikeAt),
			extraEvent = { Counter = true },
		})
		if result and result.outcome == "Hit" then
			-- Landing the counter resets its cooldown.
			CounterRules.onLanded(Cooldowns, g.cooldowns, counterMove.CooldownKey)
			MoveRunner.sendCooldowns(g)
		end
	end)
end

function Counter.init(_Services: any)
	-- HitService reports a countered attack here: `defender` is the one in the counter stance.
	Hooks.on("Countered", function(attacker, defender, _move, _now)
		local inst = defender.current
		if not inst or inst.move.Kind ~= "Counter" or inst.data.countered then
			return
		end
		inst.data.countered = true
		inst.hitCount = math.max(inst.hitCount, 1) -- not a whiff
		local counterMove = inst.move
		-- The cutscene cancels both fighters' moves (the stance included) and locks them.
		hitBack(defender, attacker, counterMove)
	end)
end

return Counter
