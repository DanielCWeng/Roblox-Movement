--!strict
-- Daily: today's three tasks. Owner: MODES. Which ones, and how they are counted: Core/Tasks; what they pay: Config.Game.

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Private = require("./Private")
local Profiles = require("./Profiles")
local Publish = require("./Publish")
local Tasks = require("@game/ReplicatedStorage/Shared/Core/Tasks")

local Game = Config.Game

local Daily = {}

local function today(): (number, { Tasks.Task })
	local day = Tasks.day(DateTime.now().UnixTimestamp)
	return day, Tasks.of(day, Game.Tasks, Game.TasksPerDay)
end

local function show(player: Player, data: Profiles.Data, jobs: { Tasks.Task })
	local rows = {}
	for _, job in jobs do
		table.insert(rows, {
			Id = job.Id,
			Text = job.Text,
			Goal = job.Goal,
			Progress = if table.find(data.Tasks.Paid, job.Id) then job.Goal else Tasks.progress(data.Tasks, job),
			Paid = table.find(data.Tasks.Paid, job.Id) ~= nil,
		})
	end
	Publish.set(player, "Tasks", rows)
end

-- After loading, and at midnight.
function Daily.turn(player: Player)
	Profiles.change(player, function(data)
		local day, jobs = today()
		Tasks.turn(data.Tasks, day)
		show(player, data, jobs)
	end)
end

function Daily.count(player: Player, id: string, amount: number, key: string?)
	if not Private.counts() then
		return
	end
	Profiles.change(player, function(data)
		local day, jobs = today()
		Tasks.turn(data.Tasks, day)
		local moved, done = Tasks.count(data.Tasks, jobs, id, amount, key)
		if moved then
			show(player, data, jobs)
		end
		if done then
			Profiles.give(player, { Pawns = Game.Pawns.Task, Xp = Game.Xp.Task, Reason = "Task" })
		end
	end)
end

return Daily
