--!strict
--[[
	GuessRating: the numbers of Gotham's domain: what a mistake costs, how fast a number may fall, how much more somebody with a
	low one takes. Owner: CORE_KIT. Pure module; the rules around it are in server/Characters/Gotham/GuessTheRating.
]]

export type Tier = { Min: number, Damage: number }
export type Params = {
	Start: number,
	Floor: number,
	MaxDropPerSecond: number,
	Tiers: { Tier },
}
export type Card = { Rating: number, Drops: { { At: number, Points: number } }, Revealed: boolean }

local GuessRating = {}

function GuessRating.new(params: Params): Card
	return { Rating = params.Start, Drops = {}, Revealed = false }
end

-- Changes the number by so many points at a time. Returns by how much it really changed.
function GuessRating.change(card: Card, points: number, now: number, params: Params): number
	local before = card.Rating
	if points < 0 then
		while card.Drops[1] and now - card.Drops[1].At >= 1 do
			table.remove(card.Drops, 1)
		end
		local lately = 0
		for _, drop in card.Drops do
			lately += drop.Points
		end
		points = -math.min(-points, math.max(0, params.MaxDropPerSecond - lately))
	end
	card.Rating = math.clamp(before + points, params.Floor, params.Start)
	local changed = card.Rating - before
	if changed < 0 then
		table.insert(card.Drops, { At = now, Points = -changed })
	end
	return changed
end

-- What damage is multiplied with. affects: 1 the full effect, 0 none.
function GuessRating.damage(card: Card, affects: number, params: Params): number
	for _, tier in params.Tiers do
		if card.Rating >= tier.Min then
			return 1 + (tier.Damage - 1) * affects
		end
	end
	return 1
end

return GuessRating
