--[[
	Is the town a place to fight in? What `viewer plan` measures, held against the least it has to be (docs/v3/MAP.md,
	sections 1 and 9): wide ways everywhere, nothing at the feet, no spawn far away.
]]

local Arena = require("./Arena")
local Ground = require("../../tools/viewer/lib/Ground")
local Place = require("../../src/shared/Config/Place")

local TRIES = 1500
local SMALL = 0.02 -- of the ground: things one could stumble over
local CAUGHT = 0.07 -- of all dashes, strings and launches: by something small
local WIDE, WIDELY = 28, 0.85 -- so much of the open ground lies in a way at least so wide
local SEEN = { [25] = 0.85, [45] = 0.72, [80] = 0.55 } -- of all pairs so far apart: a town has corners, but not at arm's length. Chance moves a share by 0.02
local FARTHEST, DETOUR = 115, 1.15 -- from a spawn to the Board

return function(T: any)
	local arena = Arena.new({ map = true, players = {} })
	arena:frames(5)
	local ground = Ground.read(arena.server:service("Workspace").Place, Place.Table.HalfSize)
	local board = Place.Board.Squares * Place.Board.SquareSize / 2 + Place.Board.FrameWidth
	local m = ground:measure(TRIES, Place.Spawns, board)
	print(Ground.describe(m))

	T.it("nothing lies at the feet", function()
		T.truthy(m.Prop <= SMALL, `{m.Prop} of the ground`)
		for _, run in m.Runs do
			T.truthy(run.Prop <= CAUGHT, `{run.Name}: {run.Prop} caught by something small`)
		end
	end)
	T.it("the ways are wide", function()
		for _, way in m.Ways do
			T.truthy(way.Width > WIDE or way.Share >= WIDELY, `{way.Share} in ways of {way.Width}`)
		end
	end)
	T.it("two people see each other", function()
		for _, sight in m.Sight do
			T.truthy(sight.Share >= SEEN[sight.Apart], `{sight.Share} at {sight.Apart} studs`)
		end
	end)
	T.it("from every spawn it is near to the Board, and nothing stands before it", function()
		for i, way in m.ToBoard do
			T.truthy(
				way.Studs <= FARTHEST and way.Detour <= DETOUR,
				`spawn {i}: {way.Studs} studs, detour {way.Detour}`
			)
		end
	end)
end
