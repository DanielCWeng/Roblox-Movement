--!strict
--[[
	BulletClock: the clocks of One Plus Zero, Hikaru's domain. A running clock means it is your turn. Acting stops yours, gives
	a little time back and starts the others'. Dawdling on your turn is noticed, an empty clock is the flag.
	Owner: HIKARU. Pure module; what happens to the bodies is in server/Characters/Hikaru/OnePlusZero.
]]

export type Params = { ClockStart: number, ClockSpeed: number, IdleSeconds: number, ActionGives: number }
export type Clock = { Left: number, Runs: boolean, Idle: number, Flagged: boolean }
export type News = "Idle" | "Flag"

local BulletClock = {}

function BulletClock.new(params: Params, runs: boolean): Clock
	return { Left = params.ClockStart, Runs = runs, Idle = 0, Flagged = false }
end

-- Somebody did something: their turn is over, the turn of the others begins.
function BulletClock.press(mine: Clock, others: { Clock }, params: Params)
	mine.Idle = 0
	if mine.Flagged then
		return -- their game is over; pressing the button of a fallen flag changes nothing
	end
	mine.Runs = false
	mine.Left = math.min(params.ClockStart, mine.Left + params.ActionGives)
	for _, other in others do
		if not other.Flagged then
			other.Runs = true
		end
	end
end

-- share: 1 the full effect, 0 none (Fischer). busy: walking, or not able to do anything anyway.
function BulletClock.step(clock: Clock, dt: number, share: number, busy: boolean, params: Params): News?
	if not clock.Runs or clock.Flagged or share <= 0 then
		clock.Idle = 0
		return nil
	end
	clock.Left = math.max(0, clock.Left - dt * params.ClockSpeed * share)
	if clock.Left <= 0 then
		clock.Runs, clock.Flagged = false, true
		return "Flag"
	end
	clock.Idle = if busy then 0 else clock.Idle + dt
	if clock.Idle >= params.IdleSeconds then
		clock.Idle = 0
		return "Idle"
	end
	return nil
end

-- "1:00", "0:07". Rounded up, so that 0:00 is only shown when it is over.
function BulletClock.text(left: number): string
	local seconds = math.ceil(left)
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

return BulletClock
