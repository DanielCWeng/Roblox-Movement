local MoveClass = require("../../src/shared/Core/MoveClass")
local SceneRules = require("../../src/shared/Core/SceneRules")
local Shapes = require("../../src/shared/Core/Shapes")

return function(T)
	T.describe("Shapes", function()
		local box = { Kind = "Box", Size = { 6, 6, 6 }, Offset = { 0, 0, -4 } }
		T.it("a box reaches a body's edge, not only its middle", function()
			T.eq(Shapes.touches(box, 0, 0, -7.9, 1, 2.5), true)
			T.eq(Shapes.touches(box, 0, 0, -8.1, 1, 2.5), false)
			T.eq(Shapes.touches(box, 0, 0, 2, 1, 2.5), false)
		end)
		T.it("a line begins at the attacker", function()
			local line = { Kind = "Line", Length = 20, Width = 4, Height = 6 }
			T.eq(Shapes.touches(line, 0, 0, -20.5, 1, 2.5), true)
			T.eq(Shapes.touches(line, 0, 0, 1.5, 1, 2.5), false)
			T.eq(Shapes.touches(line, 3.5, 0, -10, 1, 2.5), false)
		end)
		T.it("a cone widens with distance and always holds who stands in it", function()
			local cone = { Kind = "Cone", Radius = 12, Degrees = 60, Height = 6 }
			T.eq(Shapes.touches(cone, 0, 0, -10, 1, 2.5), true)
			T.eq(Shapes.touches(cone, 9, 0, -5, 1, 2.5), false)
			T.eq(Shapes.touches(cone, 0.5, 0, 0.5, 1, 2.5), true)
		end)
		T.it("a sphere counts the height of the body", function()
			local ball = { Kind = "Sphere", Radius = 5 }
			T.eq(Shapes.touches(ball, 0, 7, 0, 1, 2.5), true)
			T.eq(Shapes.touches(ball, 0, 8, 0, 1, 2.5), false)
		end)
	end)

	T.describe("MoveClass", function()
		T.it("knows punches from skills", function()
			T.eq(MoveClass.of("M1_2:Rook"), "M1")
			T.eq(MoveClass.of("DashStrike"), "M1")
			T.eq(MoveClass.of("RookSlam"), "Skill")
		end)
		T.it("awakening cuts into punches, not into skills", function()
			T.eq(MoveClass.yieldsToAwakening("M1_3"), true)
			T.eq(MoveClass.yieldsToAwakening("DashStrike"), true)
			T.eq(MoveClass.yieldsToAwakening("TheRook"), false)
		end)
		T.it("an air version shares the cooldown of its skill", function()
			local character = { Moves = { Slam = { Air = "SlamAir" }, SlamAir = {} } }
			T.eq(MoveClass.cooldownKey(character, "SlamAir"), "Slam")
			T.eq(MoveClass.cooldownKey(character, "Slam"), "Slam")
		end)
		T.it("a chain opens only after a hit", function()
			local move = { Chain = { From = 10, Into = { "Skill" } } }
			T.eq(MoveClass.chains(move, 12, true, "Skill"), true)
			T.eq(MoveClass.chains(move, 12, false, "Skill"), false)
			T.eq(MoveClass.chains(move, 9, true, "Skill"), false)
			T.eq(MoveClass.chains(move, 12, true, "M1"), false)
		end)
		T.it("Startup lets a move cut in only while the other winds up", function()
			local move = { Params = { CutsInto = { "Startup" } } }
			T.eq(MoveClass.cutsIn(move, { Startup = 12 }, 12, false), true)
			T.eq(MoveClass.cutsIn(move, { Startup = 12 }, 13, true), false)
		end)
	end)

	T.describe("SceneRules", function()
		local limits = { FullAgainAfterSeconds = 90 }
		local function viewer(setting, isNew)
			return { Setting = setting, IsNew = isNew }
		end
		local function full(viewers, changes)
			local s = { Viewers = viewers, SinceFull = math.huge, DecidesDuel = false }
			for name, value in changes or {} do
				s[name] = value
			end
			return SceneRules.isFull(s, limits)
		end
		T.it("the first time is full, after that it is short", function()
			T.eq(full({ viewer("First time", true) }), true)
			T.eq(full({ viewer("First time", false) }), false)
			T.eq(full({ viewer("First time", false), viewer("First time", true) }), true, "new to one of them")
		end)
		T.it("one short setting makes it short for all", function()
			T.eq(full({ viewer("First time", true), viewer("Short", true) }), false)
			T.eq(full({ viewer("Always", true), viewer("Off", true) }), false)
		end)
		T.it("always is always, unless somebody else has seen it", function()
			T.eq(full({ viewer("Always", false) }, { SinceFull = 5 }), true)
			T.eq(full({ viewer("Always", false), viewer("First time", false) }), false)
		end)
		T.it("a stranger every minute doesn't bring the full scene every minute", function()
			local people = { viewer("First time", false), viewer("First time", true) }
			T.eq(full(people, { SinceFull = 20 }), false)
			T.eq(full(people, { SinceFull = 120 }), true)
		end)
		T.it("the finisher that decides a duel is full", function()
			T.eq(full({ viewer("First time", false) }, { DecidesDuel = true }), true)
		end)
	end)
end
