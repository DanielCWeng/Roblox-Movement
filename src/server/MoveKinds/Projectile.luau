--[[
	Projectile: fires a straight-line projectile on the first active frame (the dummy's throw).
	Move.Params: Speed, Range, Radius, Visual.
]]

local Combat = script.Parent.Parent.Combat
local Projectiles = require(Combat.Projectiles)

local Projectile = { Kind = "Projectile" }

function Projectile.onActiveStart(inst: any, _now: number)
	local f = inst.fighter
	local p = inst.move.Params
	local look = f:look()
	if inst.args.Dir then
		look = inst.args.Dir
	end
	Projectiles.spawn({
		owner = f,
		move = inst.move,
		hit = inst.move.Hit,
		origin = f.root.Position + look * 2 + Vector3.new(0, 1, 0),
		direction = look,
		speed = p.Speed,
		range = p.Range,
		radius = p.Radius,
		visual = p.Visual,
		inst = inst,
	})
end

return Projectile
