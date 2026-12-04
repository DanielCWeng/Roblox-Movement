--!strict
--[[
	EloRating: Guess the Elo's rating maths (docs/mvp.md section 4).
	  - Every trapped enemy starts at StartRating (2000).
	  - Each hit taken drops it by the move's EloDrop (50-150); each whiffed attack drops it by WhiffDrop (75).
	  - Cap: at most MaxDropPerSecond (250) in any CapWindowSeconds (1s) window, so it can't collapse in one combo.
	    Drops beyond the cap are lost, not queued.
	  - It never goes below FinisherAt (300); reaching it triggers the finisher.
	  - Gotham's damage on the enemy scales with the rating tier.
	Pure module.
]]

local EloRating = {}

export type Rating = {
	rating: number,
	drops: { { t: number, amount: number } },
	finished: boolean,
}

export type DomainConfig = {
	StartRating: number,
	WhiffDrop: number,
	MaxDropPerSecond: number,
	CapWindowSeconds: number,
	FinisherAt: number,
	Tiers: { { Min: number, Multiplier: number } },
}

function EloRating.new(cfg: DomainConfig): Rating
	return { rating = cfg.StartRating, drops = {}, finished = false }
end

-- How much more can drop right now without breaking the per-second cap?
function EloRating.capRemaining(r: Rating, now: number, cfg: DomainConfig): number
	local recent = 0
	for i = #r.drops, 1, -1 do
		local d = r.drops[i]
		if now - d.t >= cfg.CapWindowSeconds then
			table.remove(r.drops, i)
		else
			recent += d.amount
		end
	end
	local cap = cfg.MaxDropPerSecond * cfg.CapWindowSeconds
	return math.max(0, cap - recent)
end

-- Apply a drop. Returns (amountApplied, reachedFinisher).
function EloRating.drop(r: Rating, amount: number, now: number, cfg: DomainConfig): (number, boolean)
	if amount <= 0 or r.rating <= cfg.FinisherAt then
		return 0, r.rating <= cfg.FinisherAt
	end
	local allowed = math.min(amount, EloRating.capRemaining(r, now, cfg))
	allowed = math.min(allowed, r.rating - cfg.FinisherAt)
	if allowed <= 0 then
		return 0, false
	end
	r.rating -= allowed
	table.insert(r.drops, { t = now, amount = allowed })
	return allowed, r.rating <= cfg.FinisherAt
end

-- Gotham's damage multiplier against this rating.
function EloRating.multiplier(rating: number, cfg: DomainConfig): number
	for _, tier in cfg.Tiers do
		if rating >= tier.Min then
			return tier.Multiplier
		end
	end
	return 1
end

function EloRating.atFinisher(r: Rating, cfg: DomainConfig): boolean
	return r.rating <= cfg.FinisherAt
end

return EloRating
