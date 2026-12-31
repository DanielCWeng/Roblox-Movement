-- Gukesh's own pure rules: the lamps of "Fights On" and the turns of the four arms on the First Board.
local FourArms = require("../../src/shared/Core/FourArms")
local Gukesh = require("../../src/shared/Characters/Gukesh")
local Lamps = require("../../src/shared/Core/Lamps")

local PASSIVE = Gukesh.Passive.Params
local BOARD = Gukesh.Domain.Params
local HALF = BOARD.Squares * BOARD.SquareStuds / 2

return function(T)
	T.describe("Gukesh: his lamps", function()
		T.it("none while he is ahead, one more for each step behind", function()
			T.eq(Lamps.lit(PASSIVE, -30, false), 0)
			T.eq(Lamps.lit(PASSIVE, 0, false), 0)
			for i, from in PASSIVE.LampsAt do
				T.eq(Lamps.lit(PASSIVE, from - 1, false), i - 1)
				T.eq(Lamps.lit(PASSIVE, from, false), i)
			end
		end)
		T.it("all of them awakened, whatever the score", function()
			T.eq(Lamps.lit(PASSIVE, -90, true), 3)
		end)
		T.it("help a little and not more", function()
			T.eq(Lamps.parry(PASSIVE, 9, 0), 9)
			T.truthy(Lamps.parry(PASSIVE, 9, 3) <= 12, "a parry stays something one has to time")
			T.truthy(Lamps.count(PASSIVE, 15, 3) >= 12, "the count stays something one can see")
			T.eq(Lamps.count(PASSIVE, 2, 3), 1)
		end)
	end)

	T.describe("Gukesh: the four arms", function()
		T.it("always act in the same order", function()
			local names = {}
			for n = 1, 8 do
				table.insert(names, FourArms.Names[FourArms.arm(n)])
			end
			T.eq(table.concat(names, " "), "Foot Horse Elephant Chariot Foot Horse Elephant Chariot")
		end)
		T.it("have data for each of them", function()
			for i, name in FourArms.Names do
				T.eq(BOARD.Arms[i].Id, name)
				T.truthy(BOARD.Arms[i].WarnSeconds >= 1, `{name} gives a second to walk away`)
			end
		end)
		T.it("strike whoever stands on the square they were laid for, and stay on the board", function()
			for n = 1, 4 do
				for file = 1, BOARD.Squares do
					for rank = 1, BOARD.Squares do
						for _, turned in { false, true } do
							local turn = FourArms.plan(BOARD, n, file, rank, turned)
							for _, area in FourArms.rects(BOARD, turn) do
								local inside = math.abs(area.X) + area.Width / 2 <= HALF + 1e-6
									and math.abs(area.Z) + area.Depth / 2 <= HALF + 1e-6
								T.truthy(inside, `{FourArms.Names[n]} at {file}, {rank} leaves the board`)
							end
							-- The horse is moved in from the edge; everybody else covers every square.
							if n ~= 2 then
								local x, z = FourArms.middle(BOARD, file, rank)
								T.truthy(
									FourArms.strikes(BOARD, turn, x, z, 0),
									`{FourArms.Names[n]} misses {file}, {rank}`
								)
							end
						end
					end
				end
			end
		end)
		T.it("the way off is never longer than one can walk in the time", function()
			for n = 1, 4 do
				local turn = FourArms.plan(BOARD, n, 4, 4, false)
				local shortest = math.huge
				for _, area in FourArms.rects(BOARD, turn) do
					shortest = math.min(shortest, area.Width / 2, area.Depth / 2)
				end
				local seconds = (shortest + 1.3) / 15.5 -- the slowest walk there is
				T.truthy(seconds < BOARD.Arms[n].WarnSeconds, `{FourArms.Names[n]}: {seconds} s`)
			end
		end)
		T.it("a square and its middle belong together", function()
			for file = 1, BOARD.Squares do
				local x, z = FourArms.middle(BOARD, file, file)
				local back, rank = FourArms.square(BOARD, x, z)
				T.eq(back, file)
				T.eq(rank, file)
			end
			T.eq((FourArms.square(BOARD, -500, 0)), 1)
		end)
	end)
end
