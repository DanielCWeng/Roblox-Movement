local Config = require("../../src/shared/Config")

return function(T)
	local R = Config.Rook
	local S = R.Shape

	T.describe("Rook model shape", function()
		T.it("follows the Staunton silhouette from the spec", function()
			T.truthy(S.BasePlate.D > S.Flare.DBottom, "base plate is the widest part")
			T.truthy(S.Flare.DBottom > S.Flare.DTop, "flare tapers inwards")
			T.truthy(S.Body.DBottom < S.Body.DTop, "body is narrower at the bottom")
			T.truthy(S.Collar.D > S.Body.DBottom and S.Neck.D > S.Body.DTop, "rings stand proud of the body")
			T.truthy(S.Crown.D > S.Neck.D, "crown overhangs the neck")
			T.eq(S.Merlons.Count, 6)
		end)
		T.it("tapers are fine enough not to look stepped", function()
			for _, t in { S.Flare, S.Body } do
				local radialStep = math.abs(t.DBottom - t.DTop) / 2 / t.Slices
				T.truthy(radialStep <= 0.05, "radial step per slice <= 0.05 studs")
			end
		end)
		T.it("merlons leave clear gaps between them", function()
			local r = S.Crown.D / 2 - S.Merlons.Depth / 2
			local slot = 2 * math.pi * r / S.Merlons.Count
			T.truthy(slot - S.Merlons.Width >= 0.3, "gap of at least 0.3 studs")
		end)
		T.it("the crown has a shallow hollow inside the rim", function()
			T.truthy(S.Crown.RecessDepth > 0 and S.Crown.RecessDepth < S.Crown.H)
			T.truthy(S.Crown.D - 2 * S.Crown.RimThickness > 1, "hollow is visibly wide")
		end)
		T.it("uses a brighter, warmer gold than the arena trim", function()
			local g, a = R.Color, Config.Arena.Gold
			T.truthy(g[1] + g[2] + g[3] > a[1] + a[2] + a[3], "brighter")
			T.truthy(g[1] - g[3] >= a[1] - a[3] - 10, "at least as warm")
		end)
	end)
end
