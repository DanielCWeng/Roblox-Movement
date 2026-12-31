-- Tal's own pure rules: the row of pieces he gives away.
local GiftRow = require("../../src/shared/Core/GiftRow")
local Tal = require("../../src/shared/Characters/Tal")
local WrongNumbers = require("../../src/shared/Core/WrongNumbers")

local RULES = Tal.Passive.Params

return function(T)
	T.describe("Tal: the numbers in his forest", function()
		T.it("are never true, never below nothing and never far off", function()
			for number = 0, 160 do
				for round = 0, 24 do
					local says = WrongNumbers.of(number, round * WrongNumbers.Seconds + 0.01)
					T.truthy(says ~= number, `{number} said the truth`)
					T.truthy(
						says >= 0 and math.abs(says - number) <= math.max(1, number * 0.35 + 0.5),
						`{number} said {says}`
					)
				end
			end
		end)
		T.it("change now and then, not in every frame", function()
			local seen, changes = nil, 0
			for tick = 0, 540 do
				local says = WrongNumbers.of(70, tick / 60)
				changes += if seen and seen ~= says then 1 else 0
				seen = says
			end
			T.truthy(changes >= 6 and changes <= 10, `{changes} changes in 9 s`)
		end)
	end)
	T.describe("Tal: his row", function()
		T.it("goes from left to right, and what is away counts", function()
			local row = GiftRow.new(RULES.Row)
			T.eq(GiftRow.text(row), "0000")
			for i, kind in RULES.Row do
				local piece, again = GiftRow.give(row, i)
				T.eq(piece.Kind, kind)
				T.eq(again, false)
				T.eq(GiftRow.given(row), i)
			end
			T.eq(GiftRow.isEmpty(row), true)
			T.eq(GiftRow.text(row), "1111")
		end)
		T.it("empty, the one that has been away for longest is given again", function()
			local row = GiftRow.new(RULES.Row)
			local first
			for i = 1, 4 do
				local piece = GiftRow.give(row, i)
				first = first or piece
				GiftRow.lie(piece, i, 0, 0, if i == 1 then 9 else i, 16)
			end
			local piece, again = GiftRow.give(row, 10)
			T.eq(again, true)
			T.eq(piece.Kind, "Knight")
			T.eq(GiftRow.has(row, piece), true)
			T.eq(GiftRow.has(row, first), true)
			T.eq(GiftRow.given(row), 4)
		end)
		T.it("one that has been given again doesn't bring the new one home", function()
			local row = GiftRow.new({ "Pawn" })
			local old = GiftRow.give(row, 1)
			local new = GiftRow.give(row, 2)
			GiftRow.home(row, old)
			T.eq(GiftRow.has(row, new), true)
			GiftRow.home(row, new)
			T.eq(GiftRow.given(row), 0)
		end)
		T.it("taken ones still count, and come home later", function()
			local row = GiftRow.new(RULES.Row)
			local piece = GiftRow.give(row, 0)
			GiftRow.lie(piece, 0, 0, 0, 1, 16)
			GiftRow.take(piece, 5, 12)
			T.eq(GiftRow.text(row), "2000")
			T.eq(#GiftRow.lying(row), 0)
			T.eq(GiftRow.given(row), 1)
			T.eq(#GiftRow.late(row, 16.9), 0)
			T.eq(GiftRow.late(row, 17)[1], piece)
		end)
		T.it("he finds the one he looks at", function()
			local row = GiftRow.new(RULES.Row)
			local places = { { 0, -20 }, { 10, -20 }, { 0, 20 }, { 0, -80 } }
			local pieces = {}
			for i, at in places do
				pieces[i] = GiftRow.give(row, i)
				GiftRow.lie(pieces[i], at[1], 0, at[2], i, 16)
			end
			T.eq(GiftRow.aimed(row, 0, 0, 0, -1, 46, 30), pieces[1])
			T.eq(GiftRow.aimed(row, 0, 0, 0.5, -0.86, 46, 30), pieces[2])
			T.eq(GiftRow.aimed(row, 0, 0, 0, 1, 46, 30), pieces[3])
			T.eq(GiftRow.aimed(row, 0, 0, 1, 0, 46, 30), nil)
		end)
		T.it("makes him stronger, and not too strong", function()
			local most = 1 + #RULES.Row * RULES.PerPiece
			T.truthy(most > 1.1 and most < 1.2, `{most}`)
			for name, move in Tal.Moves do
				if move.Hit then
					T.truthy(move.Hit.Damage * most <= 34, name)
				end
			end
		end)
	end)
end
