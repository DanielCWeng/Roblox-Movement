-- The parts of the scene kit that can be tested without a picture: camera stops, and how often the screen may turn bright.

local Flicker = require("../../src/shared/Core/Flicker")
local ShotList = require("../../src/shared/Core/ShotList")
local ShotTime = require("../../src/shared/Core/ShotTime")

local function vec(x: number, y: number, z: number)
	return { x, y, z }
end

local shot: any = {
	Name = "Stops",
	Seconds = 1,
	From = { Pos = vec(0, 0, 0), Look = vec(0, 0, -10), Fov = 40 },
	Keys = {
		{ At = 0.4, Pos = vec(4, 0, 0), Look = vec(0, 0, -10), Fov = 40, Ease = "Linear" },
		{ At = 0.6, Pos = vec(8, 0, 0), Look = vec(0, 0, -10), Fov = 20, Roll = 10, Ease = "Hold" },
	},
	Out = "Cut",
}

return function(T)
	T.describe("camera stops", function()
		local entry: any = { Shot = shot, Index = 1, At = 0, Seconds = 1 }
		local function x(t: number): number
			return (ShotList.view(entry, t) :: any).Pos[1]
		end
		T.it("pass every stop at its time", function()
			T.near(x(0), 0, 1e-6)
			T.near(x(0.2), 2, 1e-6)
			T.near(x(0.4), 4, 1e-6)
		end)
		T.it("jump with Hold and stay at the last one", function()
			T.near(x(0.59), 4, 1e-6)
			T.near(x(0.6), 8, 1e-6)
			T.near(x(5), 8, 1e-6)
			T.near((ShotList.view(entry, 0.9) :: any).Roll, 10, 1e-6)
		end)
	end)

	T.describe("the two times of a shot", function()
		-- Creeps before the blow, then the pictures stop everything.
		local parts = {}
		ShotTime.add(parts, { At = 1, Seconds = 0.5, Rate = 0 })
		ShotTime.add(parts, { At = 0.9, Seconds = 0.4, Rate = 0.25 })
		T.it("run together until somebody slows one of them", function()
			T.near(ShotTime.own(parts, 0.6), 0.6, 1e-6)
			T.near(ShotTime.own(parts, 0.9), 0.9, 1e-6)
			T.near(ShotTime.own(parts, 1.1), 0.95, 1e-6)
			T.near(ShotTime.own(parts, 1.3), 1, 1e-6)
			T.near(ShotTime.own(parts, 1.6), 1, 1e-6)
			T.near(ShotTime.own(parts, 2), 1.2, 1e-6)
		end)
		T.it("can be turned into each other", function()
			for _, own in { 0, 0.5, 0.9, 0.95, 1, 1.2, 3 } do
				T.near(ShotTime.own(parts, ShotTime.clock(parts, own)), own, 1e-6)
			end
			T.near(ShotTime.clock(parts, 1), 1.3, 1e-6, "a sound at the blow comes with its first picture")
		end)
		T.it("say which part is on", function()
			local _, part, since = ShotTime.own(parts, 1.5)
			T.eq(part and part.Rate, 0)
			T.near(since, 0.2, 1e-6)
		end)
	end)

	T.describe("bright pictures", function()
		T.it("come at most so often in any second", function()
			local flicker = Flicker.new(2)
			T.eq(flicker:allows(10), true)
			T.eq(flicker:allows(10.3), true)
			T.eq(flicker:allows(10.6), false)
			T.eq(flicker:allows(10.99), false)
			T.eq(flicker:allows(11.05), true) -- the first one is more than a second ago
			T.eq(flicker:allows(11.1), false)
		end)
		T.it("white is bright, ink isn't", function()
			T.truthy(Flicker.brightness(0.97, 0.94, 0.86) > 0.7)
			T.truthy(Flicker.brightness(0.1, 0.07, 0.19) < 0.05)
		end)
	end)
end
