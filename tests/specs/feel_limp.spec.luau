local Limp = require("../../src/shared/Core/Limp")

local FRAME = 1 / 60

-- A standing body with its feet at height 0, as LimpBody measures it.
local function standing(): any
	local v = vector.create
	return {
		HipL = v(-0.5, 2, 0),
		HipR = v(0.5, 2, 0),
		ShoulderL = v(-1, 3.6, 0),
		ShoulderR = v(1, 3.6, 0),
		Head = v(0, 4.6, 0),
		ElbowL = v(-1.3, 2.9, 0),
		ElbowR = v(1.3, 2.9, 0),
		HandL = v(-1.4, 2, -0.2),
		HandR = v(1.4, 2, -0.2),
		KneeL = v(-0.5, 1.1, 0),
		KneeR = v(0.5, 1.1, 0),
		FootL = v(-0.5, 0.2, 0),
		FootR = v(0.5, 0.2, 0),
	}
end

local function sane(T: any, limp: any)
	for name, point in limp.At do
		T.truthy(point.x == point.x and vector.magnitude(point) < 200, `{name} has flown away`)
		T.truthy(point.y > 0.2, `{name} is in the floor: {point.y}`)
	end
end

return function(T)
	T.describe("a limp body", function()
		T.it("falls over, lies on the floor and comes to rest", function()
			local limp = Limp.new(standing(), vector.zero)
			Limp.kick(limp, vector.create(0, 2, 14))
			local middle = vector.create(0, 3, 0)
			for _ = 1, 90 do
				Limp.step(limp, FRAME, middle, false, 0)
				sane(T, limp)
			end
			T.truthy(limp.Lying, "still up")
			local before = Limp.middle(limp)
			for _ = 1, 30 do
				Limp.step(limp, FRAME, middle, false, 0)
			end
			T.truthy(vector.magnitude(Limp.middle(limp) - before) < 0.1, "never comes to rest")
		end)
		T.it("is carried along by the box in the air", function()
			local limp = Limp.new(standing(), vector.zero)
			local at = vector.create(0, 3, 0)
			for f = 1, 30 do
				at = vector.create(0, 3 + f * 0.15, -f * 0.6)
				Limp.step(limp, FRAME, at, true, 0)
				sane(T, limp)
			end
			T.truthy(vector.magnitude(Limp.middle(limp) - at) < 1.5, `{Limp.middle(limp)}, not {at}`)
		end)
		T.it("keeps the length of its limbs", function()
			local start = standing()
			local limp = Limp.new(start, vector.zero)
			Limp.kick(limp, vector.create(20, 10, 14))
			for _ = 1, 60 do
				Limp.step(limp, FRAME, vector.create(0, 3, 0), false, 0)
			end
			for _, bone in { { "HipL", "KneeL" }, { "ShoulderR", "ElbowR" }, { "HipL", "ShoulderL" } } do
				local was = vector.magnitude(start[bone[1]] - start[bone[2]])
				local is = vector.magnitude(limp.At[bone[1]] - limp.At[bone[2]])
				T.near(is, was, was * 0.15, `{bone[1]} to {bone[2]}`)
			end
		end)
		T.it("doesn't put its limbs through a wall", function()
			local limp = Limp.new(standing(), vector.create(0, 0, -30))
			local wall = { Normal = vector.create(0, 0, 1), Offset = -4 }
			for f = 1, 90 do
				Limp.step(limp, FRAME, vector.create(0, 3, math.max(-3, -f * 0.5)), f < 10, 0, { wall })
				sane(T, limp)
				for name, point in limp.At do
					T.truthy(point.z > -4, `{name} is {-4 - point.z} studs inside`)
				end
			end
		end)
		T.it("survives a hitch", function()
			local limp = Limp.new(standing(), vector.create(0, 0, -30))
			Limp.step(limp, 2, vector.create(0, 3, -30), true, 0)
			Limp.step(limp, FRAME, vector.create(0, 3, -30), false, 0)
			sane(T, limp)
		end)
	end)
end
