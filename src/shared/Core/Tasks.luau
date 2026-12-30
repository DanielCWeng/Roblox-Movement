--!strict
--[[
	Tasks: which three tasks a day has, and counting them. The same for everybody, from the date alone. Numbers and texts:
	Config.Game.Tasks. Owner: MODES. Pure.
]]

export type Task = { Id: string, Text: string, Goal: number }
export type Saved = { Day: number, Progress: { [string]: number }, Paid: { string } }

-- Counted by keys: a K.O. with the same character again is no progress. And the best streak counts, not their sum.
local BY_KEY = { Characters = true }
local BY_BEST = { Streak = true }

local Tasks = {}

-- Days since 1970, UTC.
function Tasks.day(unixSeconds: number): number
	return unixSeconds // 86400
end

--[[
	The list is shuffled anew for every round, and a round goes on until too few are left for another day: so nothing comes
	back before everything else had its turn.
]]
function Tasks.of(day: number, list: { Task }, count: number): { Task }
	local days = #list // count
	local order = table.clone(list)
	local random = (day // days * 7919 + 17) % 233280
	for i = #order, 2, -1 do
		random = (random * 9301 + 49297) % 233280
		local j = random * i // 233280 + 1
		order[i], order[j] = order[j], order[i]
	end
	local first = day % days * count
	return table.move(order, first + 1, first + count, 1, {})
end

-- A new day empties everything.
function Tasks.turn(saved: Saved, day: number)
	if saved.Day ~= day then
		saved.Day = day
		saved.Progress = {}
		saved.Paid = {}
	end
end

function Tasks.progress(saved: Saved, job: Task): number
	if not BY_KEY[job.Id] then
		return math.min(job.Goal, saved.Progress[job.Id] or 0)
	end
	local count = 0
	for key in saved.Progress do
		if string.sub(key, 1, #job.Id + 1) == job.Id .. "/" then
			count += 1
		end
	end
	return math.min(job.Goal, count)
end

-- Something happened. Returns the task if this finished it; it is then marked as paid.
function Tasks.count(saved: Saved, today: { Task }, id: string, amount: number, key: string?): (boolean, Task?)
	for _, job in today do
		if job.Id == id and not table.find(saved.Paid, id) then
			local entry = if BY_KEY[id] then `{id}/{key}` else id
			local before = saved.Progress[entry] or 0
			local after = if BY_KEY[id] then 1 elseif BY_BEST[id] then math.max(before, amount) else before + amount
			if after == before then
				return false, nil
			end
			saved.Progress[entry] = after
			if Tasks.progress(saved, job) >= job.Goal then
				table.insert(saved.Paid, id)
				return true, job
			end
			return true, nil
		end
	end
	return false, nil
end

return Tasks
