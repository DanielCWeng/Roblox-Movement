--[[
	Keeps the numbers in docs/v3/scenes/*.md equal to the scene data: lengths, marks, short versions, the time and the name of
	every shot. What the viewer sees and hears is written by hand.
	  lune run scripts/scene_pages Gotham Magnus Fischer Shared
	A scene is a heading like "## Finisher: Resign"; what stands before the colon says which one (HEADINGS).
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local Config = require("../src/shared/Config")
local Roster = require("../tests/Roster")
local SharedScenes = require("../src/client/Scenes/SharedScenes")

local HEADINGS = {
	["The other victory"] = "VictoryOther",
	["Break-in"] = "BreakIn",
	["Clash, opening"] = "ClashOpen",
	["Clash, ending"] = "ClashEnd",
	["Double King Walk"] = "DoubleKingWalk",
	["Last hit"] = "LastHit",
}
local MARKS = {
	{ "Swap", "the world changes" },
	{ "Rule", "the guaranteed effect starts" },
	{ "Hit", "the damage lands" },
	{ "Return", "everybody can move" },
}

local function number(value: number): string
	return (string.gsub(string.gsub(string.format("%.2f", value), "0+$", ""), "%.$", ""))
end

local function rewrite(id: string, timings, scenes)
	local path = `docs/v3/scenes/{string.lower(id)}.md`
	local timing, scene, where = nil, nil, ""
	local starts, rows = {}, 0

	local function close()
		if scene and rows ~= #scene.Shots then
			error(`{path}, {where}: {rows} rows for {#scene.Shots} shots`, 0)
		end
	end

	local lines = {}
	for _, line in string.split(fs.readFile(path), "\n") do
		local heading = string.match(line, "^## ([^:]+)")
		if heading then
			close()
			local name = HEADINGS[heading] or heading
			timing, scene, where, rows, starts = timings[name], scenes[name], name, 0, {}
			local at = 0
			for i, shot in if scene then scene.Shots else {} do
				starts[i] = at
				at += shot.Seconds
			end
		elseif scene then
			local index = tonumber(string.match(line, "^| (%d+) |"))
			local rest = string.match(line, "^%*%*[%d%.]+ s[^*]*%*%*(.*)$")
			if rest then
				line = if timing.Cut
					then `**{number(timing.Full)} s.**{rest}`
					else `**{number(timing.Full)} s full, {number(timing.Short)} s short.**{rest}`
			elseif string.find(line, "- **Marks the server keeps", 1, true) then
				local parts = {}
				for _, mark in MARKS do
					local at = timing.Marks[mark[1]]
					if at then
						table.insert(parts, `{mark[2]} {number(at)} / {number(timing.ShortMarks[mark[1]])}`)
					end
				end
				line = `- **Marks the server keeps (full / short):** {table.concat(parts, ", ")}`
			elseif string.find(line, "- **Short version:**", 1, true) then
				local parts = {}
				for _, part in scene.Short do
					table.insert(parts, `shot {part.Shot} ({number(part.Seconds)} s)`)
				end
				line = `- **Short version:** {table.concat(parts, ", ")}`
			elseif index then
				rows += 1
				local shot = scene.Shots[index]
				if not shot then
					error(`{path}, {where}: there is no shot {index}`, 0)
				end
				local cells = string.split(line, "|")
				cells[3] = ` {number(starts[index])} to {number(starts[index] + shot.Seconds)}{if shot.WindUp
					then " (wind-up)"
					else ""} `
				cells[4] = ` {shot.Name} `
				line = table.concat(cells, "|")
			end
		end
		table.insert(lines, line)
	end
	close()
	fs.writeFile(path, table.concat(lines, "\n"))
	print(`{path} written`)
end

for _, id in process.args do
	if id == "Shared" then
		rewrite(id, Config.Fight.Scenes.Shared, SharedScenes)
	else
		rewrite(id, Roster.All[id].Scenes, Roster.Scenes[id])
	end
end
