--!strict
--[[
	TwoLives: two people, each with a small bar of her own. Whoever is down is got up again by the other one after a while;
	only both at once are beaten. Pure module.
]]

export type Life = { Health: number, UpAt: number? } -- UpAt: nil while she stands
export type Pair = { [string]: Life }

local TwoLives = {}

function TwoLives.new(names: { string }, health: number): Pair
	local pair: Pair = {}
	for _, name in names do
		pair[name] = { Health = health, UpAt = nil }
	end
	return pair
end

function TwoLives.isDown(pair: Pair, who: string): boolean
	return pair[who].UpAt ~= nil
end

-- "Hurt", "Down" when this was too much for her, "Both" if the other one is down as well.
function TwoLives.hurt(pair: Pair, who: string, amount: number, now: number, upAfter: number): string
	local life = pair[who]
	if life.UpAt then
		return "Hurt"
	end
	life.Health = math.max(0, life.Health - amount)
	if life.Health > 0 then
		return "Hurt"
	end
	life.UpAt = now + upAfter
	for _, other in pair do
		if not other.UpAt then
			return "Down"
		end
	end
	return "Both"
end

-- Who is on her feet again in this moment.
function TwoLives.step(pair: Pair, now: number, health: number): { string }
	local up = {}
	for name, life in pair do
		if life.UpAt and now >= life.UpAt then
			life.UpAt, life.Health = nil, health
			table.insert(up, name)
		end
	end
	return up
end

return TwoLives
