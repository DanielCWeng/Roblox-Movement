-- Knight Visitor's rules that need no body: his passive and the thick hide of the Big King.
local PieceDown = require("../../src/shared/Core/PieceDown")
local ThickHide = require("../../src/server/Characters/Witty/ThickHide")
local Witty = require("../../src/shared/Characters/Witty")

local PASSIVE = Witty.Passive.Params
local KING = Witty.Awakening.Params

return function(T)
	T.describe("Knight Visitor", function()
		T.it("A Piece Down: nothing at full health, a quarter more from a fifth of it on", function()
			T.near(PieceDown.damage(95, 95, PASSIVE), 1, 1e-6)
			T.near(PieceDown.damage(57, 95, PASSIVE), 1.125, 1e-6)
			T.near(PieceDown.damage(19, 95, PASSIVE), 1.25, 1e-6)
			T.near(PieceDown.damage(1, 95, PASSIVE), 1.25, 1e-6)
		end)
		T.it("never less than nothing, whatever the numbers are", function()
			T.near(PieceDown.damage(200, 95, PASSIVE), 1, 1e-6)
			T.near(PieceDown.damage(0, 0, PASSIVE), 1.25, 1e-6)
		end)
		T.it("the Big King gets used to a move, down to forty per cent", function()
			local known = {}
			local shares = {}
			for i = 1, 5 do
				shares[i] = ThickHide.hit(known, "M1_1", KING)
			end
			T.near(shares[1], 1, 1e-6)
			T.near(shares[2], 0.75, 1e-6)
			T.near(shares[3], 0.5, 1e-6)
			T.near(shares[4], 0.4, 1e-6)
			T.near(shares[5], 0.4, 1e-6)
		end)
		T.it("and forgets it while he is hit with other things", function()
			local known = {}
			ThickHide.hit(known, "KnightFork", KING)
			ThickHide.hit(known, "M1_1", KING)
			ThickHide.hit(known, "M1_2", KING)
			T.near(ThickHide.hit(known, "KnightFork", KING), 1, 1e-6)
		end)
		T.it("a full string of different punches always gets through", function()
			local known = {}
			for _, moveId in { "M1_1", "M1_2", "M1_3", "M1_4", "M1_1", "M1_2", "M1_3", "M1_4" } do
				T.truthy(ThickHide.hit(known, moveId, KING) >= 0.75, moveId)
			end
		end)
		T.it("the summons fit into one owner's share of the server", function()
			local limits = require("../../src/shared/Config").Fight.Minions
			T.truthy(Witty.Moves.PawnStorm.Params.Pawns + 2 <= limits.PerOwner, "pawns, the knight and the king")
			T.truthy(
				Witty.Moves.PawnStorm.Cooldown * 0.75 > Witty.Moves.PawnStorm.Params.LiveSeconds,
				"never two storms at once"
			)
		end)
		T.it("the second press comes while the knight is still in the air and he still in the throw", function()
			local move = Witty.Moves.AlienGambit
			T.truthy(move.Again.From > move.Startup, "after the throw")
			T.truthy(move.Again.To <= move.Startup + move.Active + move.Recovery, "before he may do something else")
		end)
	end)
end
