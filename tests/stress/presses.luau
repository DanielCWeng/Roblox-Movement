--[[
	Every button of every character, normal and awakened, in every moment of tests/live/PressCases, on four connections: what the
	player's screen began against what the server did. Prints each press that went wrong and tables of how often.
	From the repo root:
	  lune run tests/stress/presses [character=Gotham,Magnus] [ping=0,200] [case=words] [button=Skill1] [share=3] [file=path]
	Everything on every connection takes hours. share=3: every third press, the connections by turns; everybody's turn
	comes, only not with everything. With a file each press is written into it, and
	  lune run tests/stress/presses table <files ...>
	judges and adds up what earlier runs have written. like=path[,path]: the very presses of an earlier run, for a before and after.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Cases = require("../live/PressCases")
local Judge = require("../live/PressJudge")
local Presses = require("../live/Presses")

local CHARACTERS = { "Gotham", "Hikaru", "Magnus", "Witty", "Fischer", "Niemann", "Polgar", "Gukesh" }

local options: { [string]: string } = {}
for _, text in process.args do
	local name, value = string.match(text, "^(%w+)=(.+)$")
	if name then
		options[name] = value
	end
end

local function listed(text: string?, all: { string }): { string }
	return if text then string.split(text, ",") else all
end

local function add(sums: any, row: string, kind: string)
	sums[row] = sums[row] or {}
	sums[row][kind] = (sums[row][kind] or 0) + 1
end

-- One table with a line for each value of `field`, and a column for each kind that ever came up.
local function show(presses: { any }, field: (any) -> string)
	local sums, rows, kinds = {}, {}, {}
	for _, press in presses do
		local row = field(press)
		if not sums[row] then
			table.insert(rows, row)
		end
		add(sums, row, "presses")
		local seen = {}
		for _, wrong in press.wrong do
			if not seen[wrong.Kind] then
				seen[wrong.Kind] = true
				add(sums, row, wrong.Kind)
			end
		end
		if #press.wrong > 0 then
			add(sums, row, "wrong")
		end
	end
	for _, kind in Judge.Kinds do
		for _, row in rows do
			if sums[row][kind] then
				table.insert(kinds, kind)
				break
			end
		end
	end
	print(`\n| | presses | wrong | {table.concat(kinds, " | ")} |`)
	print(`|---|{string.rep("---|", #kinds + 2)}`)
	for _, row in rows do
		local cells = { tostring(sums[row].presses), tostring(sums[row].wrong or 0) }
		for _, kind in kinds do
			table.insert(cells, tostring(sums[row][kind] or ""))
		end
		print(`| {row} | {table.concat(cells, " | ")} |`)
	end
end

local function report(presses: { any })
	local cases = {}
	for _, case in Cases do
		cases[case.Name] = case
	end
	for _, press in presses do
		press.wrong = Judge.judge(press.trial, cases[press.case])
	end
	show(presses, function()
		return "all"
	end)
	show(presses, function(press)
		return press.case
	end)
	show(presses, function(press)
		return `{press.character}, {press.move}`
	end)
	show(presses, function(press)
		return `{press.connection} ms`
	end)
end

local function read(paths: { string }): { any }
	local all = {}
	for _, path in paths do
		for _, line in string.split(fs.readFile(path), "\n") do
			if line ~= "" then
				table.insert(all, serde.decode("json", line))
			end
		end
	end
	return all
end

if process.args[1] == "table" then
	report(read({ table.unpack(process.args, 2) }))
	return
end

local connections = listed(options.ping, { "0", "60", "120", "200" })
local share = tonumber(options.share) or 1
local presses, lines = {}, {}

local function moveOf(bench: any, button: string): string
	local index = tonumber(string.match(button, "^Skill(%d)$"))
	return if index then bench.me.Slots[index] elseif button == "Special" then bench.me.Special else button
end

local function run(bench: any, connection: string, case: any, kit: string, button: string)
	bench:line(Presses.Connections[connection])
	local trial = bench:try(case, kit, button)
	if not trial then
		return
	end
	local press = {
		character = bench.character,
		connection = connection,
		case = case.Name,
		kit = kit,
		button = button,
		move = moveOf(bench, button),
		trial = trial,
	}
	table.insert(presses, press)
	table.insert(lines, serde.encode("json", press))
	for _, one in Judge.judge(trial, case) do
		print(`{bench.character} {connection} ms, {case.Name}, {kit} {button}: {one.Kind}. {one.Note}`)
	end
end

-- Which presses, in which order. The same ones every time, so that two runs can be compared.
local function chosen(offset: number): { any }
	local list, count = {}, offset
	for _, case in Cases do
		for _, kit in case.Kits or { "Normal" } do
			for _, button in case.Buttons or Presses.Buttons do
				count += 1
				if
					(options.case and not string.find(case.Name, options.case, 1, true))
					or (options.button and options.button ~= button)
				then
					continue
				elseif share > 1 then
					if count % share == 0 then
						local connection = connections[(count // share) % #connections + 1]
						table.insert(list, { connection, case, kit, button })
					end
				else
					for _, connection in connections do
						table.insert(list, { connection, case, kit, button })
					end
				end
			end
		end
	end
	return list
end

-- Those an earlier run has written down.
local function again(character: string): { any }
	local list = {}
	for _, press in read(listed(options.like, {})) do
		if press.character == character then
			for _, case in Cases do
				if case.Name == press.case then
					table.insert(list, { press.connection, case, press.kit, press.button })
				end
			end
		end
	end
	return list
end

for i, character in CHARACTERS do
	if not table.find(listed(options.character, CHARACTERS), character) then
		continue
	end
	local list = if options.like then again(character) else chosen(i)
	if #list == 0 then
		continue
	end
	local began = os.clock()
	local bench = Presses.new({ character = character })
	for _, one in list do
		run(bench, table.unpack(one))
		if options.file then
			fs.writeFile(options.file, table.concat(lines, "\n") .. "\n")
		end
	end
	print(`-- {character}: {math.round(bench.stage:now())} s of play in {math.round(os.clock() - began)} s`)
end
report(presses)
