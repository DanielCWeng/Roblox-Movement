--[[
	How much every move hides, as the one who does it, the one it is done to and somebody beside them see it.
	From the repo root:  lune run tests/stress/cover <out.jsonl> [characters, or all] [normal,awake] [deeds] [another checkout]
	One line of numbers for every deed; scripts/cover_table.luau makes the table of the worst from it.
	Takes about ten minutes a character.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Deeds = require("../live/Deeds")
local Onlookers = require("../live/Onlookers")
local Roster = require("../Roster")

local out = process.args[1] or "out/cover.jsonl"
local function list(index: number, all: { string }): { string }
	local text = process.args[index]
	return if text and text ~= "all" then string.split(text, ",") else all
end
local ids, kinds = list(2, Roster.Ids), list(3, { "normal", "awake" })
local wanted = list(4, {})
local project = process.args[5]

local lines: { string } = {}
if fs.isFile(out) then
	table.insert(lines, fs.readFile(out))
end

for _, id in ids do
	local fight = Onlookers.new({ ping = 0.05, project = project })
	for _, kind in kinds do
		for _, deed in Deeds.of(id, kind) do
			if #wanted > 0 and not table.find(wanted, deed.Name) then
				continue
			end
			local ok, moments: any = pcall(Deeds.watch, fight, id, kind, deed)
			if not ok then
				print(id, kind, deed.Name, "failed:", moments)
				continue
			end
			local text = {}
			for _, view in { "Ann", "Bob", "Cid" } do
				local own = Onlookers.sum(moments[view], "Self", 1 / 3)
				local other = Onlookers.sum(moments[view], "Other", 1 / 3)
				table.insert(
					text,
					string.format(
						"%s %3.0f%% %.2fs | %3.0f%% %.2fs",
						view,
						own.Peak * 100,
						own.Longest,
						other.Peak * 100,
						other.Longest
					)
				)
				for _, moment in moments[view] do
					moment.By = nil
				end
			end
			print(
				id,
				kind,
				deed.Name,
				table.concat(fight.deed.Started, "+"),
				table.concat(fight.deed.Refused, "+"),
				table.concat(text, "  ")
			)
			table.insert(lines, serde.encode("json", {
				Character = id,
				Kind = kind,
				Deed = deed.Name,
				Moves = fight.deed.Started,
				Moments = moments,
			}) .. "\n")
			fs.writeFile(out, table.concat(lines))
		end
	end
	local problems = fight:problems()
	if problems ~= "" then
		print(problems)
	end
end
