local GuessRating = require("../../src/shared/Core/GuessRating")
local Gotham = require("../../src/shared/Characters/Gotham")

local params = (Gotham :: any).Domain.Params

return function(T)
	T.describe("Guess the Rating", function()
		T.it("falls, rises and stays between floor and start", function()
			local card = GuessRating.new(params)
			T.eq(GuessRating.change(card, 40, 0, params), 0, "already at the top")
			T.eq(GuessRating.change(card, -140, 0, params), -140)
			T.eq(card.Rating, params.Start - 140)
			T.eq(GuessRating.change(card, 120, 1, params), 120)
			for i = 1, 40 do
				GuessRating.change(card, -200, i * 2, params)
			end
			T.eq(card.Rating, params.Floor)
		end)
		T.it("never falls faster than allowed", function()
			local card = GuessRating.new(params)
			for _ = 1, 10 do
				GuessRating.change(card, -200, 5, params)
			end
			T.eq(card.Rating, params.Start - params.MaxDropPerSecond)
			GuessRating.change(card, -200, 6.01, params)
			T.eq(card.Rating, params.Start - params.MaxDropPerSecond - 200)
		end)
		T.it("a low number hurts, unless the domain doesn't reach them", function()
			local card = GuessRating.new(params)
			T.eq(GuessRating.damage(card, 1, params), 1)
			card.Rating = 1499
			T.near(GuessRating.damage(card, 1, params), 1.15, 1e-6)
			card.Rating = 300
			T.near(GuessRating.damage(card, 1, params), 1.5, 1e-6)
			T.near(GuessRating.damage(card, 0.5, params), 1.25, 1e-6)
			T.eq(GuessRating.damage(card, 0, params), 1)
		end)
	end)
end
