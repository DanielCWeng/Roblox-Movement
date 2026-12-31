local SceneFrame = require("../../src/shared/Core/SceneFrame")

local WIDE, OLD, UPRIGHT = 16 / 9, 4 / 3, 390 / 844

-- Is somebody in the picture, from shoulder to shoulder, once the lens and the camera are what SceneFrame says?
local function isIn(one: any, fov: number, aspect: number, all: { any }): boolean
	local lens, back = SceneFrame.lens(fov, SceneFrame.wider(all, fov, aspect), one.Depth)
	return math.abs(one.X) + one.Half <= (one.Depth + back) * math.tan(math.rad(lens / 2)) * aspect + 1e-6
end

return function(T)
	T.describe("the picture of a scene on a narrow screen", function()
		local two = { { X = -1.45, Depth = 5, Half = 1.4 }, { X = 1.45, Depth = 5, Half = 1.4 } }

		T.it("stays what it is on the screen it was made for, and on a wider one", function()
			T.eq(SceneFrame.wider(two, 44, WIDE), 1)
			T.eq(SceneFrame.wider(two, 44, 21 / 9), 1)
			T.eq(select(2, SceneFrame.lens(44, 1, 5)), 0)
		end)

		T.it("has both of two people in it on every other one", function()
			for _, aspect in { 1.6, OLD, 1, UPRIGHT } do
				for _, one in two do
					T.truthy(isIn(one, 44, aspect, two), `cut off at {aspect}`)
				end
			end
		end)

		T.it("stays close to one face in the middle", function()
			T.eq(SceneFrame.wider({ { X = 0, Depth = 5, Half = 1.4 } }, 44, OLD), 1)
		end)

		T.it("doesn't look for people who weren't in it anyway", function()
			local far = { { X = 9, Depth = 5, Half = 1.4 }, { X = 1, Depth = -3, Half = 1.4 } }
			T.eq(SceneFrame.wider(far, 44, OLD), 1)
		end)

		T.it("is never wider than a lens can be: then the camera steps back", function()
			local lens, back = SceneFrame.lens(44, 4, 5)
			T.truthy(lens <= 100.001)
			T.truthy(back > 0)
		end)
	end)
end
