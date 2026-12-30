--!strict
-- TokenBucket: allows a steady rate with short bursts. Pure module.

export type Bucket = { tokens: number, at: number }

local TokenBucket = {}

function TokenBucket.new(burst: number, now: number): Bucket
	return { tokens = burst, at = now }
end

-- Takes one token; false when there are none left.
function TokenBucket.take(bucket: Bucket, now: number, perSecond: number, burst: number): boolean
	bucket.tokens = math.min(burst, bucket.tokens + (now - bucket.at) * perSecond)
	bucket.at = now
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

return TokenBucket
