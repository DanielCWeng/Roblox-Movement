--[[
	Nothing that sticks out of a wall catches anybody (docs/v3/MAP.md, section 11): a fighter runs, dashes, jumps, falls and is
	thrown along the walls of every building and every prop, in the streets, on the climbs and on the roofs.
	SNAGS_AT=ClockTower,Park looks at those alone, SNAGS_RUNS=200 makes so many runs at each, SNAGS_SAY=1 tells every snag.
	VIEWER_PROJECT=<folder> walks through the town of another checkout.
]]

local process = require("@lune/process")

local Place = require("../../src/shared/Config/Place")
local Runner = require("./Runner")
local Snags = require("./Snags")

local RUNS = tonumber(process.env.SNAGS_RUNS) or 40
local AT = process.env.SNAGS_AT
local SAY = process.env.SNAGS_SAY ~= nil
local MOST = 0.02 -- of all runs
local MOST_AT_ONE = 0.1 -- of those at one building

return function(T: any)
	local runner = Runner.new({
		ping = 0.08,
		box = true,
		project = process.env.VIEWER_PROJECT,
		set = { "Place.Express.EverySeconds=100000", "Place.Subway.EverySeconds=100000" },
	})
	local snags = Snags.new(runner, Place.Seed)

	T.it("whoever runs, dashes, jumps, falls or is thrown along a wall gets on", function()
		local names, parts = {}, {}
		for _, district in runner.client:service("Workspace").Place:GetChildren() do
			local solid = {}
			for _, item in district:GetDescendants() do
				if item:IsA("BasePart") and item.CanCollide and item.Size.Y > 0.7 then
					table.insert(solid, item)
				end
			end
			if #solid > 0 and (not AT or table.find(string.split(AT, ","), district.Name)) then
				table.insert(names, district.Name)
				parts[district.Name] = solid
			end
		end
		table.sort(names)
		local all, caught, worst = 0, 0, {}
		for _, name in names do
			local started = os.clock()
			local runs, found = snags:walk(parts[name], RUNS)
			all += runs
			caught += #found
			local kinds = {}
			for _, snag in found do
				kinds[snag.Kind] = (kinds[snag.Kind] or 0) + 1
				if SAY then
					print(
						`    {name}: {snag.Act}, {snag.Kind} {snag.Part} at {snag.At}, from {snag.From} towards {snag.Look}`
					)
				end
			end
			local list = {}
			for kind, count in kinds do
				table.insert(list, `{kind} {count}`)
			end
			table.sort(list)
			print(
				`  {name}: {#found} of {runs} runs ({math.round(os.clock() - started)} s){if #list > 0 then ": " else ""}{table.concat(
					list,
					", "
				)}`
			)
			if #found > math.max(1, runs * MOST_AT_ONE) then
				table.insert(worst, `{name} {#found} of {runs}`)
			end
		end
		print(`  {caught} of {all} runs ended in a snag`)
		T.eq(table.concat(worst, ", "), "", "buildings that catch too many")
		T.truthy(AT or caught <= all * MOST, `{caught} of {all} runs ended in a snag`)
	end)

	T.eq(runner.client.errors, 0, "script errors")
end
