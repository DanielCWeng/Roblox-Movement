--!nonstrict
-- The scenes that belong to nobody: the domain clash and the Double King Walk. Staging notes: docs/v3/scenes/shared.md
-- The shape of this table is Types.Scene, by name.
return {
	ClashOpen = {
		Shots = {
			{
				Name = "Same time",
				Seconds = 1.25,
				From = { Pos = { 0, 3.8, -10 }, Look = { 0, 4, 0 }, Fov = 46 },
				To = { Pos = { 0, 3.8, -8.4 }, Look = { 0, 4, 0 }, Fov = 43 },
				Stand = { { At = { -2.3, 0, 0 } }, { At = { 2.3, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
				Caption = "Set the board.",
			},
			{
				Name = "Two lids",
				Seconds = 2.1,
				From = { Pos = { 26, 2.4, -11 }, Look = { 0, 8, -8 }, Fov = 78, Roll = -4 },
				Keys = {
					{ At = 1.12, Pos = { 22, 1.4, -8 }, Look = { 0, 18, -8 }, Fov = 92, Roll = 0, Ease = "InOut" },
					{ At = 1.65, Pos = { 23, 1.4, -8 }, Look = { 0, 17, -8 }, Fov = 90, Ease = "Out" },
				},
				Out = "Cut",
			},
			{
				Name = "The seam",
				Seconds = 1.75,
				From = { Pos = { 47, 14, -8 }, Look = { 0, 11, -8 }, Fov = 64 },
				Keys = {
					{ At = 0.8, Pos = { 43, 12.4, -8 }, Look = { 0, 10.4, -8 }, Fov = 63, Ease = "Linear" },
					{ At = 1.5, Pos = { 15, 2.6, -8 }, Look = { 0, 4.8, -8 }, Fov = 60, Roll = 2, Ease = "InOut" },
					{ At = 1.75, Pos = { 14.4, 2.4, -8 }, Look = { 0, 4.8, -8 }, Fov = 60, Roll = 2, Ease = "Linear" },
				},
				Out = "Cut",
				Title = "TWO BOARDS",
				Caption = "No tricks. Fight for it.",
				CaptionAt = 1.05,
			},
			{
				Name = "Hand back",
				Seconds = 0.45,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = { { Shot = 1, Seconds = 0.8 }, { Shot = 3, Seconds = 1.5 }, { Shot = 4, Seconds = 0.3 } },
	},
	ClashEnd = {
		Shots = {
			{
				Name = "It gives",
				Seconds = 1.4,
				From = { Pos = { 13, 2, -10.6 }, Look = { 0, 3.8, -11 }, Fov = 46, Roll = -5 },
				Keys = {
					{
						At = 0.4,
						Pos = { 11.4, 1.8, -11 },
						Look = { 0, 3.8, -11.4 },
						Fov = 44,
						Roll = -4,
						Ease = "InOut",
					},
					{ At = 0.52, Pos = { 13, 1.8, -12 }, Look = { 0, 3.6, -13 }, Fov = 52, Roll = 4, Ease = "Out" },
					{ At = 0.95, Pos = { 13, 2.4, -13 }, Look = { 0, 3.2, -14 }, Fov = 50, Roll = 1, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, -9.4 } }, { At = { 0, 0, -13.6 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "The page turns",
				Seconds = 1.35,
				From = { Pos = { 22, 11, 2 }, Look = { 0, 2, -16 }, Fov = 56 },
				To = { Pos = { 25, 15, 5 }, Look = { 0, 2, -24 }, Fov = 60 },
				Stand = { { At = { 0, 0, -3 } }, { At = { 0, 0, -14 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "Hand back",
				Seconds = 0.35,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = { { Shot = 1, Seconds = 1.1 }, { Shot = 2, Seconds = 1.15 }, { Shot = 3, Seconds = 0.3 } },
	},
	-- Two awakened fighters hit each other in the same moment.
	Collide = {
		Shots = {
			{
				Name = "Both strike",
				Seconds = 1.4,
				From = { Pos = { 10.4, 1.3, -2.6 }, Look = { 0, 3.6, -3.2 }, Fov = 48, Roll = -5 },
				Keys = {
					{
						At = 0.36,
						Pos = { 9, 1.3, -2.9 },
						Look = { 0, 3.8, -3.2 },
						Fov = 45,
						Roll = -4,
						Ease = "Linear",
					},
					{ At = 0.62, Pos = { 8, 1.4, -3.2 }, Look = { 0, 4.1, -3.2 }, Fov = 43, Roll = 3, Ease = "InOut" },
					{ At = 0.98, Pos = { 13, 1.6, -3.2 }, Look = { 0, 3.4, -3.2 }, Fov = 60, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 2.2 } }, { At = { 0, 0, -8.6 }, Yaw = 180 } },
				Out = "Cut",
			},
			{ Name = "Hand back", Seconds = 0.1, Ease = "InOut", Out = "Blend" },
		},
		Short = {},
	},
	DoubleKingWalk = {
		Shots = {
			{
				Name = "The walk",
				Seconds = 1.3,
				From = { Pos = { 15, 1.2, -7.6 }, Look = { 0, 4, -7 }, Fov = 44, Roll = -3 },
				To = { Pos = { 12, 1.2, -7 }, Look = { 0, 4, -7 }, Fov = 44, Roll = 0 },
				Stand = {
					{ At = { 0, 0, 3 }, To = { 0, 0, -2 } },
					{ At = { 0, 0, -17 }, Yaw = 180, To = { 0, 0, -12 } },
				},
				Ease = "Linear",
				Out = "Cut",
			},
			{
				Name = "King to king",
				Seconds = 1.9,
				From = { Pos = { 0, 4.4, -8 }, Look = { 0, 4.4, 0 }, Fov = 33 },
				To = { Pos = { 0, 4.4, -6.4 }, Look = { 0, 4.4, 0 }, Fov = 30 },
				Stand = { { At = { -1.65, 0, 0 }, Yaw = -90 }, { At = { 1.65, 0, 0 }, Yaw = 90 } },
				Ease = "InOut",
				Out = "Cut",
				Title = "DOUBLE KING WALK",
			},
			{
				Name = "The shuffle",
				Seconds = 1.35,
				From = { Pos = { 0, 11, -13 }, Look = { 0, 2, 0 }, Fov = 44 },
				Stand = {
					{ At = { -5.4, 0, 0 }, Yaw = -90 },
					{ At = { 5.4, 0, 0 }, Yaw = 90 },
				},
				Ease = "Hold",
				Out = "Cut",
			},
			{
				Name = "Draw",
				Seconds = 1.9,
				From = { Pos = { 0, 4.6, -15 }, Look = { 0, 4.2, 0 }, Fov = 48 },
				Keys = {
					{ At = 0.3, Pos = { 0, 4.4, -13.6 }, Look = { 0, 4.2, 0 }, Fov = 46, Ease = "InOut" },
					{ At = 0.5, Pos = { 0, 5, -17 }, Look = { 0, 4.6, 0 }, Fov = 52, Ease = "Out" },
					{ At = 1.48, Pos = { 0, 5.2, -18 }, Look = { 0, 4.8, 0 }, Fov = 52, Ease = "Linear" },
				},
				Stand = { { At = { -5, 0, 0 }, Yaw = -90 }, { At = { 5, 0, 0 }, Yaw = 90 } },
				Out = "Cut",
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = { { Shot = 2, Seconds = 1.1 }, { Shot = 4, Seconds = 1.5 }, { Shot = 5, Seconds = 0.3 } },
	},
}
