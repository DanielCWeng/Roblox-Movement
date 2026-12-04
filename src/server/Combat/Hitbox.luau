--[[
	Hitbox: lag-compensated hit queries against fighters' hurtboxes.

	Each target is tested where it was `rewind` seconds ago (the attacker's latency, capped at ~100 ms) and,
	optionally, where it is now. Hurtboxes are boxes around the HumanoidRootPart (Config.Fighter.HurtboxHalfSize).
	When the debug hitbox view is on, every query is drawn on clients.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Vec = require(Shared.Util.Vec)

local Registry = require(script.Parent.Registry)
local Broadcast = require(script.Parent.Broadcast)

local Hitbox = {}

Hitbox.debugEnabled = Config.Debug.ShowHitboxesOnStart

local HURT = Vec.v3(Config.Fighter.HurtboxHalfSize)

local function candidates(attacker: any, now: number, rewind: number): { { f: any, positions: { Vector3 } } }
	local out = {}
	for _, f in Registry.all() do
		if f ~= attacker and f:alive() then
			local positions = { f:positionAt(now - rewind) }
			if Config.LagComp.AlsoCheckCurrentPosition or rewind <= 0 then
				table.insert(positions, f.root.Position)
			end
			table.insert(out, { f = f, positions = positions })
		end
	end
	return out
end

-- Draws only when `seconds` is given (so a query repeated every tick is drawn once).
local function draw(kind: string, cf: CFrame, size: Vector3, seconds: number?)
	if Hitbox.debugEnabled and seconds then
		Broadcast.all({
			Type = "HitboxDebug",
			Shape = kind,
			CFrame = cf,
			Size = size,
			Seconds = math.max(seconds, Config.Debug.HitboxShowSeconds),
		})
	end
end

-- Box in front of the attacker. `box` = { Size = {x,y,z}, Offset = {x,y,z} } relative to the root.
function Hitbox.box(attacker: any, box: any, now: number, drawSeconds: number?): { any }
	local size = Vec.v3(box.Size)
	local cf = attacker.root.CFrame * CFrame.new(Vec.v3(box.Offset))
	draw("Box", cf, size, drawSeconds)
	local half = size / 2 + HURT
	local hits = {}
	for _, c in candidates(attacker, now, attacker:rewind()) do
		for _, p in c.positions do
			local l = cf:PointToObjectSpace(p)
			if math.abs(l.X) <= half.X and math.abs(l.Y) <= half.Y and math.abs(l.Z) <= half.Z then
				table.insert(hits, c.f)
				break
			end
		end
	end
	return hits
end

-- Sphere (AoE), nearest first.
function Hitbox.sphere(attacker: any, center: Vector3, radius: number, now: number): { any }
	draw("Sphere", CFrame.new(center), Vector3.one * radius * 2, Config.Debug.HitboxShowSeconds)
	local hits = {}
	local hurtR = math.max(HURT.X, HURT.Z)
	for _, c in candidates(attacker, now, attacker:rewind()) do
		local best = math.huge
		for _, p in c.positions do
			best = math.min(best, (p - center).Magnitude)
		end
		if best <= radius + hurtR then
			table.insert(hits, { f = c.f, d = best })
		end
	end
	table.sort(hits, function(a, b)
		return a.d < b.d
	end)
	local out = {}
	for _, h in hits do
		table.insert(out, h.f)
	end
	return out
end

-- Swept sphere from a to b (projectiles). Uses current positions: both players see the projectile live.
function Hitbox.segment(owner: any, a: Vector3, b: Vector3, radius: number, ignore: { [any]: boolean }?): { any }
	local hits = {}
	local ab = b - a
	local len2 = ab:Dot(ab)
	for _, f in Registry.all() do
		if f ~= owner and f:alive() and not (ignore and ignore[f]) then
			local p = f.root.Position
			local t = if len2 > 0 then math.clamp((p - a):Dot(ab) / len2, 0, 1) else 0
			local closest = a + ab * t
			local d = p - closest
			-- Treat the hurtbox as an ellipsoid-ish volume: compare per axis.
			if math.abs(d.Y) <= HURT.Y + radius and Vector3.new(d.X, 0, d.Z).Magnitude <= math.max(HURT.X, HURT.Z) + radius then
				table.insert(hits, { f = f, t = t })
			end
		end
	end
	table.sort(hits, function(x, y)
		return x.t < y.t
	end)
	local out = {}
	for _, h in hits do
		table.insert(out, h.f)
	end
	return out
end

return Hitbox
