--[[
	Twenty people fight in the middle of the hall under the table while the train goes through: what one of them sees stays
	inside the limits for effects (Config.Art.Limits), nothing of the hall is lost for good, and nobody falls out of it.
	docs/v3/MAP.md, section 10.
]]

local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Cast = require("../../tools/viewer/lib/Cast")
local Place = require("../../src/shared/Config/Place")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local PLAN = Place.Subway
local FLOOR = PLAN.Floor
local PEOPLE = 20
local ROUNDS = 14
local MIDDLE = Vector3.new(-20, FLOOR, 27)
local CHARACTERS = { "Gotham", "Fischer", "Hikaru", "Magnus", "Niemann", "Witty" }

return function(T: any)
	T.it("twenty people fight in the middle of the hall, within all limits", function()
		local arena = Arena.new({ map = true, players = { "Watcher" }, ping = 0.05, clientFps = 30, serverFps = 30 })
		arena:frames(40)
		local watcher = arena.stage:player("Watcher")
		local limits = arena:get("Shared.Config").Art.Limits.High
		local pool, paper = arena.stage:module(watcher, "Fx.Pool"), arena.stage:module(watcher, "Fx.Paper")
		local space = arena.server:service("Workspace")
		local underground, walls = arena:get("Core.Underground"), arena:get("World.Walls")
		Cast.find(arena.stage):become(watcher, "Gotham", CFrame.lookAt(MIDDLE + Vector3.new(0, 0, 34), MIDDLE))

		-- The next train comes in the middle of it.
		local now = space:GetServerTimeNow()
		arena.stage.world.epoch += (-PLAN.WarnSeconds - 1 - now) % PLAN.EverySeconds
		arena.floor = FLOOR
		local all = {}
		for i = 1, PEOPLE do
			local angle = i / PEOPLE * math.pi * 2
			local at = MIDDLE + Vector3.new(math.cos(angle) * 17, 0, math.sin(angle) * 14)
			all[i] = arena:fighter(CHARACTERS[i % #CHARACTERS + 1], at.X, at.Z, MIDDLE)
		end
		arena:frames(20)
		local mostParts, mostPaper, mostExtra = 0, 0, 0
		for round = 1, ROUNDS do
			for i, fighter in all do
				arena:run(function()
					fighter.State.hp = fighter.State.maxHp
				end)
				if not fighter.Cast then
					arena:cast(fighter, fighter.Slots[(i + round) % 4 + 1], all[(i + 9) % PEOPLE + 1])
				end
			end
			for _ = 1, 10 do
				arena:frames(4)
				mostParts = math.max(mostParts, pool.used())
				mostPaper = math.max(mostPaper, paper.count())
				mostExtra = math.max(mostExtra, walls.extra())
			end
		end
		print(
			`    most at once: {mostParts} parts for effects, {mostPaper} squares of paper, {mostExtra} pieces of walls`
		)
		T.truthy(mostPaper <= limits.LooseSquares, `{mostPaper} squares`)
		T.truthy(mostParts <= limits.Parts * 2, `{mostParts} parts`)
		T.truthy(mostExtra <= Place.Walls.MostExtraParts, `{mostExtra} parts more than the town has`)
		arena:frames(60)
		for i, fighter in all do
			local at = fighter.Root.Position
			T.truthy(
				fighter.Arena ~= "Town" or underground.at(at, 2) or at.Y > 0,
				`{i} ({fighter.Character}) fell out of the hall: {at}`
			)
		end
		T.eq(table.concat(arena:errors(), "\n"), "")
	end)
end
