--[[
	The table of the worst: which moves hide a fighter longest, before and after.
	From the repo root:  lune run tests/stress/cover_table <rows> <before.jsonl[,more]> [<after.jsonl[,more]>]
	A row is one deed seen by one of the three; it counts by the time a fighter is more than a third hidden without a break.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Onlookers = require("../live/Onlookers")
local Roster = require("../Roster")

local LIMIT = 1 / 3
local VIEWS = { Ann = "who does it", Bob = "the opponent", Cid = "somebody beside them" }
local WHOM = {
	Ann = { Self = "themselves", Other = "the opponent" },
	Bob = { Self = "themselves", Other = "who does it" },
	Cid = { Self = "who does it", Other = "the opponent" },
}

type Row = { Key: string, Title: string, Sum: Onlookers.Sum }

local function read(paths: string): { [string]: Row }
	local rows = {}
	for _, path in string.split(paths, ",") do
		for line in string.gmatch(fs.readFile(path), "[^\n]+") do
			local run = serde.decode("json", line)
			local character = Roster.All[run.Character]
			local names = {}
			for _, id in run.Moves do
				local move = character.Moves[id]
				table.insert(names, if move then move.Name else id)
			end
			local name = if #names > 0 and run.Deed ~= "M1" then table.concat(names, ", ") else run.Deed
			for view, moments in run.Moments do
				for _, of in { "Self", "Other" } do
					local key = `{run.Character}/{run.Kind}/{run.Deed}/{view}/{of}`
					rows[key] = {
						Key = key,
						Title = `{character.Name.Parody}: {name}{if run.Kind == "awake" then " (awakened)" else ""} | {VIEWS[view]} | {WHOM[view][of]}`,
						Sum = Onlookers.sum(moments, of, LIMIT),
					}
				end
			end
		end
	end
	return rows
end

local function text(sum: Onlookers.Sum): string
	return string.format("%d %% | %.2f s", math.round(sum.Peak * 100), sum.Longest)
end

local count, before, after = tonumber(process.args[1]) or 20, read(process.args[2]), nil
if process.args[3] then
	after = read(process.args[3])
end
local order = {}
local over = { Before = 0, After = 0 }
for key, row in before do
	table.insert(order, row)
	over.Before += if row.Sum.Longest > 0.101 then 1 else 0
end
for _, row in after or {} do
	over.After += if row.Sum.Longest > 0.101 then 1 else 0
end
table.sort(order, function(a, b)
	if a.Sum.Longest ~= b.Sum.Longest then
		return a.Sum.Longest > b.Sum.Longest
	end
	return a.Sum.Peak > b.Sum.Peak
end)
print("| | Move | Seen by | Hides | Most | In a row |" .. if after then " Most now | In a row now |" else "")
print("|---|---|---|---|---|---|" .. if after then "---|---|" else "")
for i = 1, math.min(count, #order) do
	local row = order[i]
	local now = after and after[row.Key]
	print(
		`| {i} | {row.Title} | {text(row.Sum)} |{if after
			then (if now then ` {text(now.Sum)} |` else " - | - |")
			else ""}`
	)
end
print(
	`\nViews in which somebody is more than a third hidden for longer than a tenth of a second: {over.Before} of {#order}{if after
		then `, now {over.After}`
		else ""}`
)
