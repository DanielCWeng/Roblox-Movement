--[[
	Projectiles: server-simulated projectiles. The server owns the hit checks; every client draws its own copy
	from the spawn event (origin, direction, speed, start time on the combat clock), so movement is smooth.

	Projectiles pass through fighters who dodge them (i-frames) and stop on anything else they touch.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatClock = require(Shared.CombatClock)

local Hooks = require(script.Parent.Hooks)
local Broadcast = require(script.Parent.Broadcast)
local Hitbox = require(script.Parent.Hitbox)
local HitService = require(script.Parent.HitService)

local Projectiles = {}

local active: { any } = {}
local counter = 0

export type Spec = {
	owner: any,
	move: any,
	hit: any,
	origin: Vector3,
	direction: Vector3,
	speed: number,
	range: number,
	radius: number,
	visual: string,
	inst: any?,
	onHit: ((proj: any, target: any, result: any) -> ())?,
	onEnd: ((proj: any, reason: string, position: Vector3) -> ())?,
}

function Projectiles.spawn(spec: Spec): any
	counter += 1
	local now = CombatClock.now()
	local dir = spec.direction.Unit
	local proj = {
		id = counter,
		owner = spec.owner,
		move = spec.move,
		hit = spec.hit,
		origin = spec.origin,
		direction = dir,
		speed = spec.speed,
		range = spec.range,
		radius = spec.radius,
		visual = spec.visual,
		inst = spec.inst,
		onHit = spec.onHit,
		onEnd = spec.onEnd,
		start = now,
		position = spec.origin,
		ignore = {},
		hitCount = 0,
		dodgedBy = {},
		ended = false,
	}
	if proj.inst then
		proj.inst.pendingProjectiles += 1
	end
	table.insert(active, proj)
	Broadcast.all({
		Type = "ProjectileSpawn",
		Id = proj.id,
		Owner = spec.owner.model,
		MoveId = spec.move.Id,
		Visual = spec.visual,
		Origin = spec.origin,
		Direction = dir,
		Speed = spec.speed,
		Range = spec.range,
		Start = now,
	})
	return proj
end

-- End a projectile. reason: "Hit" | "Blocked" | "Expired" | "Captured" | "Parried"
function Projectiles.finish(proj: any, reason: string)
	if proj.ended then
		return
	end
	proj.ended = true
	local i = table.find(active, proj)
	if i then
		table.remove(active, i)
	end
	if proj.inst then
		proj.inst.pendingProjectiles -= 1
	end
	if proj.onEnd then
		proj.onEnd(proj, reason, proj.position)
	end
	Hooks.fire("ProjectileEnded", proj.owner, proj.move, proj, CombatClock.now())
	Broadcast.all({ Type = "ProjectileEnd", Id = proj.id, Reason = reason, Position = proj.position })
end

function Projectiles.all(): { any }
	return active
end

function Projectiles.tick()
	local now = CombatClock.now()
	for i = #active, 1, -1 do
		local proj = active[i]
		if proj and not proj.ended then
			local traveled = math.min(proj.range, proj.speed * math.max(0, now - proj.start))
			local newPos = proj.origin + proj.direction * traveled
			local oldPos = proj.position
			proj.position = newPos
			-- Hooks first (En Passant can capture a projectile flying past).
			local consumed = false
			for _, r in Hooks.fire("ProjectileTick", proj, now) do
				if r == true then
					consumed = true
				end
			end
			if consumed then
				Projectiles.finish(proj, "Captured")
			else
				for _, target in Hitbox.segment(proj.owner, oldPos, newPos, proj.radius, proj.ignore) do
					local result = HitService.apply(proj.owner, target, proj.move, proj.hit, {
						origin = proj.position,
						direction = proj.direction,
						inst = proj.inst,
						projectile = true,
					})
					if result == nil or result.outcome == "Dodged" then
						proj.ignore[target] = true
						if result then
							proj.dodgedBy[target] = true
						end
					else
						proj.hitCount += 1
						if proj.onHit then
							proj.onHit(proj, target, result)
						end
						Projectiles.finish(proj, if result.outcome == "Hit" then "Hit" else "Blocked")
						break
					end
				end
				if not proj.ended and traveled >= proj.range then
					Projectiles.finish(proj, "Expired")
				end
			end
		end
	end
end

function Projectiles.clear()
	for i = #active, 1, -1 do
		Projectiles.finish(active[i], "Expired")
	end
end

return Projectiles
