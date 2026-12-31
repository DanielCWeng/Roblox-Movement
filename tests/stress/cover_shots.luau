--[[
	Pictures of one deed as the three onlookers see it, for putting two versions of the game side by side.
	From the repo root:  lune run tests/stress/cover_shots <out.png> <character> <normal|awake|shared> <deed> <times> [another checkout] [views]
	times: seconds, with commas. views: Ann,Bob,Cid.
]]

local process = require("@lune/process")

local Deeds = require("../live/Deeds")
local Onlookers = require("../live/Onlookers")

local out, id, kind, name, times, project, views = table.unpack(process.args)
local at = {}
for _, text in string.split(times, ",") do
	table.insert(at, tonumber(text))
end

local fight = Onlookers.new({ ping = 0.05, project = if project and project ~= "." then project else nil })
for _, deed in Deeds.of(id, kind) do
	if deed.Name == name then
		local cells = {}
		local watch = table.clone(deed)
		watch.Do = function(watched)
			for _, view in string.split(views or "Ann,Bob", ",") do
				local options = { view = "player", label = view, quick = true, gui = false, width = 480, height = 270 }
				cells[view] = watched.seats[view]:strip(at, options)
			end
			deed.Do(watched)
		end
		Deeds.watch(fight, id, kind, watch)
		local all = {}
		for _, view in string.split(views or "Ann,Bob", ",") do
			for i = 1, #at do
				table.insert(all, cells[view][i])
			end
		end
		fight.stage:sheet(out, all, { columns = #at })
		fight.stage:draw()
	end
end
