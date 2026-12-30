--!strict
--[[
	MoveAllowance: the arithmetic of the movement check: a bucket of studs. Owner: CORE_FEEL. Pure module.
	Every permitted movement pours studs in, real movement takes them out. Below zero the body was too fast; the check acts only
	far below, because a burst after a pause in the connection looks the same for a moment. Whoever goes on being too fast
	gets there anyway, so there is no need to look at how long it lasts.
]]

export type Rules = { Slack: number, CapStuds: number, DebtStuds: number }
export type Bucket = { Studs: number, Extra: number, Rules: Rules }

local MoveAllowance = {}

function MoveAllowance.new(rules: Rules): Bucket
	return { Studs = rules.CapStuds, Extra = 0, Rules = rules }
end

-- Extra is what dashes and pushes were allowed. It isn't capped like the walk, so two of them in a row both count.
function MoveAllowance.allow(bucket: Bucket, studs: number)
	bucket.Extra += studs
end

function MoveAllowance.refill(bucket: Bucket)
	bucket.Studs = bucket.Rules.CapStuds
end

-- speed: the fastest this body may walk. moved: studs since the last step.
function MoveAllowance.step(bucket: Bucket, dt: number, speed: number, moved: number): "Fine" | "Watching" | "TooFar"
	local rules = bucket.Rules
	bucket.Studs = math.min(rules.CapStuds, bucket.Studs + speed * rules.Slack * dt) - moved
	if bucket.Studs < 0 and bucket.Extra > 0 then
		local used = math.min(bucket.Extra, -bucket.Studs)
		bucket.Extra -= used
		bucket.Studs += used
	elseif moved < 0.01 then
		-- Standing still: old permissions run out, or somebody could save them up.
		bucket.Extra = math.max(0, bucket.Extra - rules.CapStuds * dt)
	end
	if bucket.Studs >= 0 then
		return "Fine"
	elseif bucket.Studs < -rules.DebtStuds then
		MoveAllowance.refill(bucket)
		return "TooFar"
	end
	return "Watching"
end

return MoveAllowance
