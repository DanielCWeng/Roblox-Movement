local Punches = require("../../src/shared/Core/Punches")
local Roster = require("../Roster")
local Shapes = require("../../src/shared/Core/Shapes")

local Fischer = Roster.All.Fischer
local Moves = Fischer.Moves

local function length(move): number
	return move.Startup + move.Active + move.Recovery
end

-- What docs/v3/characters/fischer.md promises and only numbers can break. The rules in play are in tests/live/fischer.live.luau.
return function(T)
	T.describe("Fischer", function()
		T.it("changes two of his four buttons with the piece, never the other two", function()
			local bishop, rook = Fischer.Styles.Bishop, Fischer.Styles.Rook
			for slot = 1, 2 do
				T.truthy(bishop.Slots[slot] ~= rook.Slots[slot], `slot {slot}`)
			end
			for slot = 3, 4 do
				T.eq(bishop.Slots[slot], rook.Slots[slot])
			end
			for slot, id in bishop.Slots do
				T.eq(Fischer.Slots[slot], id, "he starts with the Bishop")
			end
		end)

		T.it(
			"the Rook on its chain is slower, longer and heavier than the blade, and its last punch goes round",
			function()
				local bishop, rook = Fischer.Styles.Bishop.M1, Fischer.Styles.Rook.M1
				T.truthy(rook.StartupAdd > 0)
				T.truthy(rook.Guard > bishop.Guard)
				T.truthy(Shapes.reach(rook.Shape) > Shapes.reach(bishop.Shape) + 0.5)
				T.eq(Punches.get(Fischer, "M1_4:Rook").Hit.Shape.Kind, "Sphere")
				T.eq(Punches.get(Fischer, "M1_4:Bishop").Hit.Shape.Kind, "Box")
				for slot = 1, 2 do
					local light, heavy =
						Moves[Fischer.Styles.Bishop.Slots[slot]], Moves[Fischer.Styles.Rook.Slots[slot]]
					T.truthy(heavy.Startup > light.Startup, `slot {slot}`)
				end
			end
		)

		T.it("Back Rank: they are there before the shoe is, and can't leave in between", function()
			local move = Moves.BackRank
			local catch, kick = move.Hits[1], move.Hits[2]
			T.truthy(move.Params.PullFrames < kick.At)
			T.truthy(catch.Stun > kick.At + 10)
			T.truthy(Shapes.reach(catch.Shape) >= 25, "far")
			T.truthy(kick.Launch.Distance >= 20, "and far away again")
			T.eq(move.Params.MaxTargets, 1)
		end)

		T.it("the change after a hit is short enough to be part of a string", function()
			local swap = Moves.SwapPiece
			T.truthy(swap.Params.QuickStartup + swap.Active + swap.Recovery < Moves.BestByTest.Hit.Stun / 4)
			T.truthy(swap.Params.QuickCooldown < swap.Cooldown)
		end)

		T.it("the back room: the knock comes before him, and nothing can hit him between the doors", function()
			local move = Moves.BackRoom
			local params, free = move.Params, move.IFrames
			T.truthy(params.KnockFramesBefore >= 16, "time to turn round")
			T.truthy(free.From <= move.Startup + 1, "from the first door")
			local there = move.Startup + move.Active - params.KnockFramesBefore
			T.truthy(free.To >= there + 8, "to the second, and a while behind it")
			T.truthy(free.To < length(move), "but he can be caught coming out")
		end)

		T.it(
			"three lunges: every next one can be pressed after the first has struck, and before he stands again",
			function()
				for _, id in { "BestAndBest", "BestAgain" } do
					local move = Moves[id]
					T.truthy(move.Again.From > move.Startup, id)
					T.truthy(move.Again.To <= length(move), id)
					T.eq(Moves[move.Again.Move].Hit.Damage, move.Hit.Damage, "the same lunge")
				end
				T.eq(Moves.BestLast.Again, nil)
				T.truthy(Moves.BestLast.Hit.Launch, "only the last one throws them")
			end
		)

		T.it("what carries him stops at whoever he meets, except the lunges that go through", function()
			for id, through in { BestByTest = false, FortressBreaker = false, BestAndBest = true } do
				local rush = Moves[id].Motion[1]
				T.eq(rush.StopAtTarget ~= true, through, id)
			end
		end)

		T.it("the empty chair never kills, and its warning is as long as that of a domain", function()
			local chair = Moves.EmptyChair
			T.truthy(chair.Hit.NonLethal and chair.Hit.Blockable == false)
			T.eq(chair.Startup, Roster.All.Gotham.Moves.Domain.Startup)
			local scene = Fischer.Scenes.Ultimate
			T.near(scene.WindUp, chair.Startup / 60, 0.001)
		end)

		T.it("has no world of his own", function()
			T.eq(Fischer.Domain, nil)
			T.eq(Fischer.Meter, "Score")
			T.truthy(Fischer.Passive.Params.DomainImmuneSeconds > 0)
		end)
	end)
end
