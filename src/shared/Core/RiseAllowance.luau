--!strict
--[[
	RiseAllowance: how high somebody may have come since their feet left the floor: one jump, a second one if they have said so,
	and what the server has thrown or lifted them. The other half of the movement check beside MoveAllowance. Pure module.

	What a player's button says and where their body is arrive separately, late, and now and then not at all. So too high is
	only a debt at first: it is paid if the word for it comes within GraceSeconds. A landing does not wipe it out.
]]

export type Rules = {
	First: number, -- studs of a jump from the floor
	Second: number, -- and of the one in the air
	Climb: number, -- pulling oneself up beside a wall, instead of a jump
	Slack: number,
	GraceSeconds: number,
	MemorySeconds: number, -- a floor seen this soon after a second jump is the one from before it
	LiftSeconds: number, -- how long a permission of the server waits for the body to follow it
}

export type State = {
	Rules: Rules,
	Risen: number,
	SecondAt: number?, -- it has been used
	Lift: number,
	LiftUntil: number,
	Debt: number,
	DebtSince: number?,
}

-- Watching: too high so far, and it may still turn out to be right.
export type Verdict = "Fine" | "Watching" | "TooHigh"

local RiseAllowance = {}

function RiseAllowance.new(rules: Rules): State
	return { Rules = rules, Risen = 0, SecondAt = nil, Lift = 0, LiftUntil = 0, Debt = 0, DebtSince = nil }
end

-- A second jump. False: there has been one already since the last floor.
function RiseAllowance.again(state: State, now: number): boolean
	if state.SecondAt then
		return false
	end
	state.SecondAt = now
	state.Debt -= state.Rules.Second
	if state.Debt <= 0 then
		state.Debt, state.DebtSince = 0, nil
	end
	return true
end

-- The server itself sends them up by so many studs.
function RiseAllowance.lift(state: State, now: number, studs: number)
	if studs > 0 then
		state.Lift += studs
		state.LiftUntil = now + state.Rules.LiftSeconds
	end
end

local function land(state: State, now: number)
	state.Risen = 0
	if state.SecondAt and now - state.SecondAt > state.Rules.MemorySeconds then
		state.SecondAt = nil
	end
	if now > state.LiftUntil then
		state.Lift = 0
	end
end

-- rise: studs upwards since the last step. hasWall: is there anything beside them that they may be climbing?
function RiseAllowance.step(state: State, now: number, rise: number, onFloor: boolean, hasWall: () -> boolean): Verdict
	local rules = state.Rules
	if onFloor then
		land(state, now)
	else
		state.Risen += math.max(0, rise)
		local over = state.Risen - rules.First - rules.Slack - state.Lift - (if state.SecondAt then rules.Second else 0)
		if over > 0 and rise > 0 then
			local climbs = state.SecondAt == nil and state.Risen <= rules.Climb + rules.Slack and hasWall()
			if not climbs then
				state.Debt = math.max(state.Debt, over)
				state.DebtSince = state.DebtSince or now
			end
		end
	end
	local since = state.DebtSince
	if not since then
		return "Fine"
	elseif now - since > rules.GraceSeconds then
		return "TooHigh"
	end
	return "Watching"
end

return RiseAllowance
