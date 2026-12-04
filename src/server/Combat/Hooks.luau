--[[
	Hooks: lets character modules (passives, domains) react to core combat events without the core knowing them.

	  Hooks.on(name, fn) registers a handler. Handlers run in registration order.

	Hook names and arguments:
	  "MoveStarting"   (fighter, move, now)              -> return extra startup seconds (number) or nil
	  "MoveEnded"      (fighter, move, inst, now)        -- inst.hitCount == 0 means the attack whiffed
	  "ProjectileEnded"(owner, move, proj, now)          -- proj.hitCount == 0 means it whiffed
	  "ModifyDamage"   (attacker, target, damage, move)  -> return a multiplier or nil
	  "HitApplied"     (attacker, target, move, result, now)
	  "Dodged"         (attacker, target, move, result, now)
	  "Tick"           (now, dt)
	  "ProjectileTick" (proj, now)                       -> return true to consume the projectile
	  "Reset"          ()
]]

local Hooks = {}

local handlers: { [string]: { (...any) -> ...any } } = {}

function Hooks.on(name: string, fn: (...any) -> ...any)
	handlers[name] = handlers[name] or {}
	table.insert(handlers[name], fn)
end

-- Run every handler; return the list of non-nil results.
function Hooks.fire(name: string, ...: any): { any }
	local results = {}
	local list = handlers[name]
	if list then
		for _, fn in list do
			local r = fn(...)
			if r ~= nil then
				table.insert(results, r)
			end
		end
	end
	return results
end

return Hooks
