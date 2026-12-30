local ShotList = require("../../src/shared/Core/ShotList")

local function vec(x: number, y: number, z: number)
	return { x, y, z }
end

local scene: any = {
	Shots = {
		{
			Name = "One",
			Seconds = 1,
			From = { Pos = vec(0, 0, 0), Look = vec(0, 0, -10), Fov = 40 },
			To = { Pos = vec(10, 0, 0), Look = vec(0, 0, -10), Fov = 60, Roll = 10 },
			Stand = { { At = vec(0, 0, 0), To = vec(4, 0, 0), Yaw = 0, ToYaw = 90 }, true, false },
			Ease = "Linear",
			Out = "Cut",
		},
		{
			Name = "Two",
			Seconds = 2,
			From = { Pos = vec(1, 1, 1), Look = vec(0, 0, 0), Fov = 50 },
			Ease = "Hold",
			Out = "Cut",
		},
		{ Name = "Hand back", Seconds = 0.5, Ease = "InOut", Out = "Blend" },
	},
	Short = { { Shot = 2, Seconds = 0.4 }, { Shot = 3, Seconds = 0.3 } },
}

return function(T)
	T.describe("ShotList", function()
		T.it("lines the shots up, full and short", function()
			T.near(ShotList.length(ShotList.of(scene, false)), 3.5, 1e-6)
			local short = ShotList.of(scene, true)
			T.near(ShotList.length(short), 0.7, 1e-6)
			T.eq(short[1].Shot.Name, "Two")
			T.eq(short[1].Index, 2)
		end)
		T.it("finds the shot of any moment, also before and after the scene", function()
			local list = ShotList.of(scene, false)
			local index, t = ShotList.at(list, -1)
			T.eq(index, 1)
			T.eq(t, 0)
			index, t = ShotList.at(list, 1.5)
			T.eq(index, 2)
			T.near(t, 0.5, 1e-6)
			index, t = ShotList.at(list, 99)
			T.eq(index, 3)
			T.near(t, 0.5, 1e-6)
		end)
		T.it("moves camera and figures along their path", function()
			local list = ShotList.of(scene, false)
			local view = ShotList.view(list[1], 0.5) :: any
			T.near(view.Pos[1], 5, 1e-6)
			T.near(view.Fov, 50, 1e-6)
			T.near(view.Roll, 5, 1e-6)
			local at, yaw = ShotList.stand(list[1], 1, 0.5)
			T.near((at :: any)[1], 2, 1e-6)
			T.near(yaw, 45, 1e-6)
		end)
		T.it("knows who is on their mark, who is out of the picture and that a hand-back has no camera", function()
			local list = ShotList.of(scene, false)
			T.eq((ShotList.stand(list[1], 2, 0)), "Mark")
			T.eq((ShotList.stand(list[1], 3, 0)), nil)
			T.eq((ShotList.stand(list[2], 1, 0)), "Mark")
			T.eq(ShotList.view(list[3], 0.1), nil)
		end)
	end)
end
