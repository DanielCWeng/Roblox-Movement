--[[
	The tables of the worst, before and after: which moves hide a fighter longest, and which shake or colour the picture most.
	From the repo root:  lune run tests/stress/cover_table <rows> <before.jsonl[,more]> [<after.jsonl[,more]>]
	A move counts by the one of three people who sees least: for whom somebody is more than a third hidden longest in a row.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Onlookers = require("../live/Onlookers")
local Roster = require("../Roster")

local LIMIT = 1 / 3
local ALLOWED = 0.137 -- seconds: a tenth, and the one picture more that thirty a second may show of it
local VIEWS = { Ann = "who does it", Bob = "the opponent", Cid = "beside them" }
local WHOM = {
	Ann = { Self = "themselves", Other = "the opponent" },
	Bob = { Self = "themselves", Other = "who does it" },
	Cid = { Self = "who does it", Other = "the opponent" },
}
local SCREEN = { "Shake", "Fov", "Flash", "Tint", "Lines" }

type Screen = { [string]: number }
type Move = {
	Title: string,
	Worst: string, -- who sees whom
	Sum: Onlookers.Sum,
	Air: number, -- the most of a picture that is covered at once
	Over: number, -- of the six: each of the three looks at two
	Screen: { [string]: Screen }, -- by view
}

local function titleOf(run: any): string
	local character = Roster.All[run.Character]
	local names = {}
	for _, id in run.Moves do
		local move = character.Moves[id]
		if move and not table.find(names, move.Name) then
			table.insert(names, move.Name)
		end
	end
	local what = if run.Deed == "M1" then "the string" elseif #names > 0 then table.concat(names, ", ") else run.Deed
	local kind = if run.Kind == "awake" then " (awakened)" elseif run.Kind ~= "normal" then ` ({run.Deed})` else ""
	return `{character.Name.Parody}: {what}{kind}`
end

-- By the move and not by the button: between two versions of a kit it may have gone to another one.
local function keyOf(run: any): string
	local plain = run.Deed ~= "M1" and run.Kind ~= "shared" and run.Kind ~= "scenes"
	local again = if string.find(run.Deed, "+", 1, true) then "+" else ""
	return `{run.Character}/{run.Kind}/{if plain and run.Moves[1] then run.Moves[1] .. again else run.Deed}`
end

local function read(paths: string): { [string]: Move }
	local moves = {}
	for _, path in string.split(paths, ",") do
		for line in string.gmatch(fs.readFile(path), "[^\n]+") do
			local run = serde.decode("json", line)
			local move: Move = { Title = titleOf(run), Worst = "", Sum = nil :: any, Air = 0, Over = 0, Screen = {} }
			for view, moments in run.Moments do
				local screen: Screen = {}
				for _, moment in moments do
					move.Air = math.max(move.Air, if moment.Scene then 0 else moment.Air)
					for _, of in SCREEN do
						screen[of] = math.max(screen[of] or 0, if moment.Scene then 0 else math.abs(moment[of]))
					end
				end
				move.Screen[view] = screen
				for _, of in { "Self", "Other" } do
					local sum = Onlookers.sum(moments, of, LIMIT)
					move.Over += if sum.Longest > ALLOWED then 1 else 0
					if
						not move.Sum
						or sum.Longest > move.Sum.Longest
						or (sum.Longest == move.Sum.Longest and sum.Peak > move.Sum.Peak)
					then
						move.Sum, move.Worst = sum, `{VIEWS[view]} / {WHOM[view][of]}`
					end
				end
			end
			moves[keyOf(run)] = move
		end
	end
	return moves
end

local function sorted(moves: { [string]: Move }, before: (Move, Move) -> boolean): { string }
	local keys = {}
	for key in moves do
		table.insert(keys, key)
	end
	table.sort(keys, function(a, b)
		return before(moves[a], moves[b])
	end)
	return keys
end

local count = tonumber(process.args[1]) or 20
local before = read(process.args[2])
local after = if process.args[3] then read(process.args[3]) else nil

local function hidden(move: Move?): string
	return if move
		then string.format("%.2f s, %d %% (%s)", move.Sum.Longest, math.round(move.Sum.Peak * 100), move.Worst)
		else "-"
end
print(`| | Move | Longest in a row, most (seen by / hidden) |{if after then " Now |" else ""}`)
print(`|---|---|---|{if after then "---|" else ""}`)
for i, key in
	sorted(before, function(a, b)
		return a.Sum.Longest > b.Sum.Longest or (a.Sum.Longest == b.Sum.Longest and a.Sum.Peak > b.Sum.Peak)
	end)
do
	if i <= count then
		print(`| {i} | {before[key].Title} | {hidden(before[key])} |{if after then ` {hidden(after[key])} |` else ""}`)
	end
end

local function views(moves: { [string]: Move }): string
	local over, all = 0, 0
	for _, move in moves do
		over += move.Over
		all += 6
	end
	return `{over} of {all}`
end
print(
	`\nViews in which somebody is more than a third hidden for longer than a tenth of a second: {views(before)}{if after
		then `, now {views(after)}`
		else ""}`
)

-- The whole picture: for the one who does it, the opponent and somebody beside them.
local function screen(move: Move?, of: string): string
	if not move then
		return "-"
	end
	local texts = {}
	for _, view in { "Ann", "Bob", "Cid" } do
		table.insert(texts, string.format("%.2f", move.Screen[view][of]))
	end
	return table.concat(texts, " / ")
end
for _, of in SCREEN do
	local function most(move: Move): number
		return math.max(move.Screen.Ann[of], move.Screen.Bob[of], move.Screen.Cid[of])
	end
	print(`\n| {of} | who does it / the opponent / beside them |{if after then " Now |" else ""}`)
	print(`|---|---|{if after then "---|" else ""}`)
	for i, key in
		sorted(before, function(a, b)
			return most(a) > most(b)
		end)
	do
		if i <= math.ceil(count / 4) and most(before[key]) > 0.01 then
			print(
				`| {before[key].Title} | {screen(before[key], of)} |{if after then ` {screen(after[key], of)} |` else ""}`
			)
		end
	end
end
