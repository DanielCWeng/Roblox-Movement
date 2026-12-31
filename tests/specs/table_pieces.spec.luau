-- What a slammed table does to its pieces, and which of a character's own emotes have to be earned.

local OwnEmotes = require("../../src/shared/Core/OwnEmotes")
local PieceFall = require("../../src/shared/Core/PieceFall")

local PAWN: PieceFall.Fall = {
	Tall = 1,
	Rise = 1.2,
	Out = { 0.4, -0.3 },
	Drop = 0,
	Heading = 0.7,
	Turns = 1,
	Rolls = 0.5,
	Arc = 1.1,
}

return function(T)
	T.describe("A piece on a slammed table", function()
		T.it("stands where it stood until the blow", function()
			local state = PieceFall.at(PAWN, 0)
			T.near(state.X, 0, 0.001)
			T.near(state.Z, 0, 0.001)
			T.near(state.Y, PieceFall.Middle * PAWN.Tall, 0.001)
			T.near(state.Tilt, 0, 0.001)
		end)
		T.it("jumps as high as it should", function()
			local top = 0
			for step = 0, 100 do
				top = math.max(top, PieceFall.at(PAWN, step / 100).Y)
			end
			T.near(top, PieceFall.Middle * PAWN.Tall + PAWN.Rise, 0.02)
		end)
		T.it("ends lying on its side and then moves no more", function()
			local still = PieceFall.still(PAWN)
			local state, later = PieceFall.at(PAWN, still), PieceFall.at(PAWN, still + 5)
			T.truthy(state.Down)
			T.near(math.cos(state.Tilt), 0, 0.001)
			T.near(state.X, later.X, 0.001)
			T.near(state.Y, later.Y, 0.001)
			T.near(state.Z, later.Z, 0.001)
		end)
		T.it("never sinks into the table on the way", function()
			for step = 0, 200 do
				T.truthy(PieceFall.at(PAWN, step / 100).Y > 0, `at {step / 100} s`)
			end
		end)
		T.it("is put back without a jump, exactly where it stood", function()
			local lies, first = PieceFall.at(PAWN, PieceFall.still(PAWN)), PieceFall.putBack(PAWN, 0)
			T.near(first.X, lies.X, 0.001)
			T.near(first.Y, lies.Y, 0.001)
			local last = PieceFall.putBack(PAWN, 1)
			T.near(last.X, 0, 0.001)
			T.near(last.Z, 0, 0.001)
			T.near(last.Tilt, 0, 0.001)
			T.near(last.Y, PieceFall.Middle * PAWN.Tall, 0.001)
		end)
	end)
	T.describe("A character's own emotes", function()
		T.it("are free but for the last ones", function()
			local locks = { 10, 25 }
			local asked = {}
			for i = 1, 5 do
				asked[i] = OwnEmotes.knockouts(i, 5, locks)
			end
			T.eq(table.concat(asked, " "), "0 0 0 10 25")
			T.eq(OwnEmotes.knockouts(3, 4, locks), 10)
		end)
		T.it("lie on the squares of the wheel that nobody has filled", function()
			local function shown(wheel: { string }, own: { string }): string
				return table.concat(OwnEmotes.fill(wheel, own, 6), " ")
			end
			T.eq(shown({ "Wave", "Bow" }, { "Slam", "Late" }), "Wave Bow Slam Late  ")
			T.eq(shown({ "Late", "", "Bow", "" }, { "Slam", "Late", "Nod" }), "Late Slam Bow Nod  ")
		end)
	end)
end
