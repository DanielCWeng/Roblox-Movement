--!strict
--[[
	ShowRounds: who wins a round of Wild Card's show. Pure module; what a "stop" is and what a win pays is decided in
	server/Characters/Niemann/Show.

	He wins a round by landing two different show moves. The people inside win it by stopping two, or by the clock.
	The show is over as soon as he has won one, or after the last round.
]]

export type Params = { Rounds: number, RoundSeconds: number, ShowMovesToWin: number, StopsToWin: number }
export type Result = "Won" | "Lost"
export type Show = {
	Params: Params,
	Number: number, -- of the round that runs; 0 before the first
	EndsAt: number,
	Landed: { string }, -- the different show moves of this round
	Stops: number,
	Results: { Result }, -- by round
}

local ShowRounds = {}

function ShowRounds.new(params: Params): Show
	return { Params = params, Number = 0, EndsAt = 0, Landed = {}, Stops = 0, Results = {} }
end

function ShowRounds.isRunning(show: Show): boolean
	return show.Number > 0 and show.Results[show.Number] == nil
end

function ShowRounds.isOver(show: Show): boolean
	return show.Results[#show.Results] == "Won" or #show.Results >= show.Params.Rounds
end

function ShowRounds.begin(show: Show, now: number)
	show.Number = #show.Results + 1
	show.EndsAt = now + show.Params.RoundSeconds
	show.Landed, show.Stops = {}, 0
end

local function decide(show: Show, result: Result): Result
	show.Results[show.Number] = result
	return result
end

-- A show move has landed. Returns the result if that decided the round; the same move again changes nothing.
function ShowRounds.land(show: Show, moveId: string): Result?
	if not ShowRounds.isRunning(show) or table.find(show.Landed, moveId) then
		return nil
	end
	table.insert(show.Landed, moveId)
	return if #show.Landed >= show.Params.ShowMovesToWin then decide(show, "Won") else nil
end

function ShowRounds.stop(show: Show): Result?
	if not ShowRounds.isRunning(show) then
		return nil
	end
	show.Stops += 1
	return if show.Stops >= show.Params.StopsToWin then decide(show, "Lost") else nil
end

-- Nobody is left to stop him: whatever round runs is his.
function ShowRounds.clear(show: Show)
	if ShowRounds.isRunning(show) then
		decide(show, "Won")
	end
end

function ShowRounds.tick(show: Show, now: number): Result?
	return if ShowRounds.isRunning(show) and now >= show.EndsAt then decide(show, "Lost") else nil
end

-- For the lamps: one letter per round. W he won it, L he lost it, R it runs, "-" still to come.
function ShowRounds.lamps(show: Show): string
	local letters = {}
	for i = 1, show.Params.Rounds do
		local result = show.Results[i]
		letters[i] = if result == "Won"
			then "W"
			elseif result == "Lost" then "L"
			elseif i == show.Number then "R"
			else "-"
	end
	return table.concat(letters)
end

return ShowRounds
