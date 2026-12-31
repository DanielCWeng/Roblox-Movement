--[[
	How much every move hides, as the one who does it, the one it is done to and somebody beside them see it.
	From the repo root:  lune run tests/stress/cover <out.jsonl> <checkout, or .> [what ...]
	what: characters:kinds:deeds, each a list with commas or "all", as in Gotham,Tal:awake:Skill1,Skill2. For pictures as well,
	in a folder beside the numbers: seconds and, if not Ann and Bob, whose eyes: Gotham:awake:Skill1:0.3,0.5:Bob.
	One line of numbers for every deed; tests/stress/cover_table makes the tables of the worst from it.
	Takes some minutes a character.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Deeds = require("../live/Deeds")
local Onlookers = require("../live/Onlookers")
local Roster = require("../Roster")

local out, project = process.args[1] or "build/cover.jsonl", process.args[2]
local wishes = table.move(process.args, 3, #process.args, 1, {})

-- Which parts hide somebody at this moment, the worst first.
local function culprits(moments: { Onlookers.Moment }, of: string, at: number): string
	local names = {}
	for _, moment in moments do
		if moment.T == at then
			for name, share in moment.By[of] or {} do
				table.insert(names, { Name = name, Share = share })
			end
		end
	end
	table.sort(names, function(a, b)
		return a.Share > b.Share
	end)
	local text = {}
	for i = 1, math.min(#names, 4) do
		text[i] = string.format("%s %.2f", names[i].Name, names[i].Share)
	end
	return table.concat(text, ", ")
end

local WIDTH, HEIGHT = 480, 270
local lines: { string } = {}
if fs.isFile(out) then
	table.insert(lines, fs.readFile(out))
end

local fight = Onlookers.new({ ping = 0.05, project = project })

type Pictures = { Times: { number }, Views: { string } }

-- The same deed, with pictures taken on the way, and what writes them down afterwards.
local function pictured(id: string, kind: string, deed: Deeds.Deed, pictures: Pictures): (Deeds.Deed, () -> ())
	local rows = {}
	local watched = table.clone(deed)
	watched.Do = function()
		for i, view in pictures.Views do
			rows[i] = fight.seats[view]:strip(pictures.Times, {
				view = "player",
				label = view,
				quick = true,
				gui = false,
				width = WIDTH,
				height = HEIGHT,
			})
		end
		deed.Do(fight)
	end
	local function show()
		local cells = {}
		for _, row in rows do
			table.move(row, 1, #pictures.Times, #cells + 1, cells)
		end
		local folder = string.gsub(out, "%.jsonl$", "")
		fight.stage:sheet(`{folder}/{id}-{kind}-{deed.Name}.png`, cells, { columns = #pictures.Times })
		fight.stage:draw()
	end
	return watched, show
end

local function measure(id: string, kind: string, what: Deeds.Deed, pictures: Pictures?)
	local deed, show = what, nil
	if pictures then
		deed, show = pictured(id, kind, what, pictures)
	end
	local ok, moments: any = pcall(Deeds.watch, fight, id, kind, deed)
	if not ok then
		print(id, kind, deed.Name, "failed:", moments)
		return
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
		for of, sum in { Self = own, Other = other } do
			if sum.Longest > 0.1 then
				local at = string.format("%.2f", sum.At)
				table.insert(text, `\n    {view} {of} at {at}: {culprits(moments[view], of, sum.At)}\n`)
			end
		end
		for _, moment in moments[view] do
			moment.By = nil
		end
	end
	print(id, kind, deed.Name, table.concat(fight.deed.Started, "+"), table.concat(text, "  "))
	table.insert(lines, serde.encode("json", {
		Character = id,
		Kind = kind,
		Deed = deed.Name,
		Moves = fight.deed.Started,
		Moments = moments,
	}) .. "\n")
	fs.writeFile(out, table.concat(lines))
	if show then
		show()
	end
end

local function all(text: string?, everything: { string }): { string }
	return if text and text ~= "all" then string.split(text, ",") else everything
end
for _, wish in if #wishes > 0 then wishes else { "all" } do
	local parts = string.split(wish, ":")
	local pictures: Pictures? = nil
	if parts[4] then
		local times = {}
		for i, text in string.split(parts[4], ",") do
			times[i] = tonumber(text) :: number
		end
		pictures = { Times = times, Views = string.split(parts[5] or "Ann,Bob", ",") }
	end
	for _, id in all(parts[1], Roster.Ids) do
		for _, kind in all(parts[2], { "normal", "awake", "scenes" }) do
			for _, deed in Deeds.of(id, kind) do
				if table.find(all(parts[3], { deed.Name }), deed.Name) then
					measure(id, kind, deed, pictures)
				end
			end
		end
	end
end
print(fight:problems())
