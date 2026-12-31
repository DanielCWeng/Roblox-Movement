--[[
	Writes the number tables in docs/v3/characters/*.md, and what every button does in docs/v3/CHARACTERS.md, from the character
	data files, so that the two never disagree.
	  lune run scripts/kit_tables          rewrites the tables
	  lune run scripts/kit_tables check    only says whether they are up to date (scripts/check.sh does this)
	A page has the marks <!-- numbers --> and <!-- /numbers -->; everything between them is replaced.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local Config = require("../src/shared/Config")
local Combos = require("../tests/Combos")
local Roster = require("../tests/Roster")

local OPEN, CLOSE = "<!-- numbers -->", "<!-- /numbers -->"

local function number(value: number?): string
	return if value then (string.gsub(string.format("%.2f", value), "%.?0+$", "")) else "-"
end

local function name(text: any): string
	return if type(text) == "string" then text else text.Parody
end

local function damageText(move): string
	local hits = {}
	for _, hit in move.Hits or {} do
		table.insert(hits, number(hit.Damage))
	end
	if #hits > 0 then
		return table.concat(hits, " + ")
	end
	if not move.Hit then
		return "-"
	end
	local params = move.Params or {}
	if move.Every then
		local times = params.Hits or params.Pawns or math.floor(move.Active / move.Every)
		local last = if params.Last then ` + {number(params.Last.Damage)}` else ""
		return `{times} × {number(move.Hit.Damage)}{last}`
	end
	return number(move.Hit.Damage) .. (if move.Whole then ` ({number(move.Whole)} in all)` else "")
end

-- What happens to somebody who is hit, from the last hit of the move.
local function resultText(move): string
	local hit = move.Hit or (move.Hits and move.Hits[#move.Hits])
	if move.Every and move.Params and move.Params.Last then
		hit = move.Params.Last
	end
	if not hit then
		return "-"
	end
	local parts = {}
	if hit.Down then
		table.insert(parts, `down {hit.Down}`)
	elseif hit.Stun and hit.Stun > 0 then
		table.insert(parts, `stun {hit.Stun}`)
	end
	if hit.Launch then
		local height = hit.Launch.Height
		table.insert(parts, if height > 0 then `{hit.Launch.Distance} away, {height} up` else "slammed down")
	elseif hit.Push then
		table.insert(parts, `pushed {hit.Push.Distance}`)
	end
	if hit.Status then
		table.insert(parts, hit.Status.Id)
	end
	return if #parts > 0 then table.concat(parts, ", ") else "-"
end

local function defenceText(move): string
	local hit = move.Hit or (move.Hits and move.Hits[1])
	if not hit then
		return "-"
	end
	if hit.Blockable == false then
		return "can't block"
	end
	local parts = {}
	if hit.BreaksGuard then
		table.insert(parts, "breaks block")
	else
		local guard = 0
		for _, one in move.Hits or { hit } do
			guard += one.Guard or 0
		end
		if move.Every then
			guard *= (move.Params and (move.Params.Hits or move.Params.Pawns)) or math.floor(move.Active / move.Every)
		end
		table.insert(parts, `block, guard {number(guard)}`)
	end
	if hit.Parryable == false or (move.Family == "Projectile" and hit.Parryable ~= true) then
		table.insert(parts, "no parry")
	end
	return table.concat(parts, ", ")
end

local function extras(move): string
	local parts = {}
	if move.IFrames then
		table.insert(parts, `i-frames {move.IFrames.From} to {move.IFrames.To}`)
	end
	if move.Armour then
		table.insert(parts, `armour {move.Armour.From} to {move.Armour.To} ({move.Armour.Hits} hits)`)
	end
	if move.Counter then
		table.insert(parts, `catches {string.lower(table.concat(move.Counter.Catches, ", "))}`)
	end
	for _, motion in move.Motion or {} do
		if motion.Distance and motion.Distance > 0 then
			table.insert(parts, `moves {motion.Distance}`)
		elseif motion.Behind then
			table.insert(parts, "blinks behind")
		end
	end
	if move.Finisher then
		table.insert(parts, "finisher")
	end
	return if #parts > 0 then table.concat(parts, "; ") else "-"
end

local function tables(character): string
	local lines = {}
	local function add(text: string)
		table.insert(lines, text)
	end
	local walk = character.Walk or Config.Feel.Walk.Speed
	local sprint = character.Sprint or Config.Feel.Walk.SprintSpeed
	add(
		`**{character.Health} health, walks {walk}, sprints {sprint}, difficulty {character.Difficulty} of 5.** Frames at 60 per second.`
	)
	add("")
	local punches = {}
	for _, hit in Roster.string(character) do
		table.insert(punches, `{hit.Startup}/{hit.Active}/{hit.Recovery}, {number(hit.Damage)}`)
	end
	add(`M1 string (startup/active/recovery, damage): {table.concat(punches, " · ")}`)
	add("")
	add("| Button | Move | Startup / active / recovery | Damage | On hit | Defence | Cooldown | Also |")
	add("|---|---|---|---|---|---|---|---|")

	local listed: { [string]: boolean } = {}
	local function row(button: string, id: string)
		if listed[id] then
			return
		end
		listed[id] = true
		local move = character.Moves[id]
		local cells = {
			button,
			`**{name(move.Name)}** \`{id}\``,
			`{move.Startup} / {move.Active} / {move.Recovery}`,
			damageText(move),
			resultText(move),
			defenceText(move),
			if move.Cooldown then `{number(move.Cooldown)} s` else "-",
			extras(move),
		}
		add("| " .. table.concat(cells, " | ") .. " |")
	end
	for i, id in character.Slots do
		row(tostring(i), id)
	end
	local styles = {}
	for style in character.Styles or {} do
		table.insert(styles, style)
	end
	table.sort(styles)
	for _, style in styles do
		local plan = character.Styles[style]
		for i, id in plan.Slots do
			if not listed[id] then
				row(`{plan.Name or style} {i}`, id)
			end
		end
	end
	row("R", character.Special)
	for i, id in character.Awakening.Slots do
		row(`awake {i}`, id)
	end
	if character.Awakening.Special then
		row("awake R", character.Awakening.Special)
	end
	if character.Ultimate then
		row("awake G", character.Ultimate)
	end
	local rest = {}
	for id in character.Moves do
		if not listed[id] and id ~= "Domain" then
			table.insert(rest, id)
		end
	end
	table.sort(rest)
	for _, id in rest do
		row("follow-up", id)
	end
	add("")
	add("| Combo | Steps | Damage | Spare frames | Note |")
	add("|---|---|---|---|---|")
	for _, route in Combos.Routes[character.Id] do
		local damage, spare = Combos.walk(character.Id, route)
		add(`| {route.Name} | {Combos.names(character.Id, route)} | {number(damage)} | {spare} | {route.Note} |`)
	end
	return table.concat(lines, "\n")
end

-- What every button of everybody does, in the words of the character select. Two ways of fighting share a cell.
local function buttons(): string
	local characters = {}
	for _, character in Roster.All do
		table.insert(characters, character)
	end
	table.sort(characters, function(a, b)
		return a.Order < b.Order
	end)

	local lines = {}
	local function heading(title: string, plays: string)
		table.insert(lines, `| {title} | {plays}1 | 2 | 3 | 4 | R |`)
		table.insert(lines, "|---|" .. (if plays == "" then "" else "---|") .. "---|---|---|---|---|")
	end
	local function row(character, first: { string }, slots: { { string } }, special: string)
		local cells = table.clone(first)
		for i = 1, 4 do
			local told = {}
			for _, plan in slots do
				local does = character.Moves[plan[i]].Does
				if not table.find(told, does) then
					table.insert(told, does)
				end
			end
			table.insert(cells, table.concat(told, " / "))
		end
		table.insert(cells, character.Moves[special].Does)
		table.insert(lines, "| " .. table.concat(cells, " | ") .. " |")
	end

	heading("", "How it plays | ")
	for _, character in characters do
		local slots = { character.Slots }
		for _, plan in character.Styles or {} do
			if plan.Slots[1] ~= character.Slots[1] then
				table.insert(slots, plan.Slots)
			end
		end
		row(character, { `**{name(character.Name)}**`, character.Plays }, slots, character.Special)
	end
	table.insert(lines, "")
	heading("Awakened", "")
	for _, character in characters do
		local awake = character.Awakening
		row(character, { `**{name(character.Name)}**` }, { awake.Slots }, awake.Special or character.Special)
	end
	return table.concat(lines, "\n")
end

local checking = process.args[1] == "check"
local stale = {}

local function write(path: string, text: string)
	local page = fs.readFile(path)
	local from = string.find(page, OPEN, 1, true)
	local to = string.find(page, CLOSE, 1, true)
	assert(from and to, `{path} has no marks for its table`)
	local fresh = string.sub(page, 1, from + #OPEN - 1) .. "\n" .. text .. "\n" .. string.sub(page, to)
	if fresh ~= page then
		table.insert(stale, path)
		if not checking then
			fs.writeFile(path, fresh)
		end
	end
end

for id, character in Roster.All do
	write(`docs/v3/characters/{string.lower(id)}.md`, tables(character))
end
write("docs/v3/CHARACTERS.md", buttons())
if checking and #stale > 0 then
	print("Out of date: " .. table.concat(stale, ", ") .. "\nRun: lune run scripts/kit_tables")
	process.exit(1)
end
print(if checking then "Kit tables are up to date." else `Wrote {#stale} pages.`)
