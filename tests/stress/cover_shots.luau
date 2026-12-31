--[[
	Pictures of moves as the onlookers see them, for putting two versions of the game side by side.
	From the repo root:  lune run tests/stress/cover_shots <folder> <checkout, or .> <what> ...
	what: Character:normal:Skill2:0.3,0.45,0.6[:Ann,Bob,Cid]. One row for each of the views, one file for each move.
]]

local process = require("@lune/process")

local Deeds = require("../live/Deeds")
local Onlookers = require("../live/Onlookers")

local WIDTH, HEIGHT = 480, 270

local folder, project = process.args[1], process.args[2]
local fights: { [string]: any } = {}

local function shoot(what: string)
	local id, kind, name, seconds, seen = table.unpack(string.split(what, ":"))
	local views, times = string.split(seen or "Ann,Bob", ","), {}
	for _, text in string.split(seconds, ",") do
		table.insert(times, tonumber(text))
	end
	local fight = fights[id] or Onlookers.new({ ping = 0.05, project = project })
	fights = { [id] = fight } -- one at a time: each takes some 300 MB
	for _, deed in Deeds.of(id, kind) do
		if deed.Name ~= name then
			continue
		end
		local cells = {}
		local watched = table.clone(deed)
		watched.Do = function()
			for _, view in views do
				cells[view] = fight.seats[view]:strip(times, {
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
		Deeds.watch(fight, id, kind, watched)
		local all = {}
		for _, view in views do
			for i = 1, #times do
				table.insert(all, cells[view][i])
			end
		end
		fight.stage:sheet(`{folder}/{id}-{kind}-{name}.png`, all, { columns = #times })
		fight.stage:draw()
	end
end

for i = 3, #process.args do
	shoot(process.args[i])
end
