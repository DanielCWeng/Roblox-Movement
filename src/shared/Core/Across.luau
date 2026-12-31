--!strict
--[[
	Across: where the second of two fighters waits: on the far side of whoever the first one is fighting, so that changing
	places comes from behind; at her side when there is nobody. Points on the floor, {x, z}. Pure module.
]]

local Across = {}

export type Flat = { number }
export type Rules = { Across: number, Beside: number, Behind: number }

-- look: the way the first one faces, any length but zero. enemy: nil if there is nobody near.
function Across.spot(own: Flat, look: Flat, enemy: Flat?, rules: Rules): Flat
	if enemy then
		local x, z = enemy[1] - own[1], enemy[2] - own[2]
		local long = math.sqrt(x * x + z * z)
		if long > 0.1 then
			return { enemy[1] + x / long * rules.Across, enemy[2] + z / long * rules.Across }
		end
	end
	local long = math.max(0.001, math.sqrt(look[1] * look[1] + look[2] * look[2]))
	local x, z = look[1] / long, look[2] / long
	-- Right of a look (x, z) is (-z, x).
	return { own[1] - z * rules.Beside - x * rules.Behind, own[2] + x * rules.Beside - z * rules.Behind }
end

-- One step of the way there, at most `studs` long. Whoever has fallen too far behind is simply there.
function Across.step(at: Flat, to: Flat, studs: number, leash: number): Flat
	local x, z = to[1] - at[1], to[2] - at[2]
	local long = math.sqrt(x * x + z * z)
	if long <= studs or long > leash then
		return { to[1], to[2] }
	end
	return { at[1] + x / long * studs, at[2] + z / long * studs }
end

return Across
