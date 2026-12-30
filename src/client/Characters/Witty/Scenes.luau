--!nonstrict
--[[
	Witty's scenes: camera, timing and words. What happens in each shot is staged in Stage, following
	docs/v3/scenes/witty.md. Lengths must match Scenes in
	shared/Characters/Witty.luau (a test checks). The shape of this table is Types.Scene, by name.
]]
local HAND_BACK = { Name = "Hand back", Seconds = 0.15, Stand = {}, Ease = "InOut", Out = "Blend" }

return {
	Domain = {
		Shots = {
			{
				Name = "A gift",
				Seconds = 1.25,
				From = { Pos = { -1.6, 3.6, -8 }, Look = { 0.1, 3.8, 0 }, Fov = 46, Roll = 5 },
				To = { Pos = { -0.7, 4.1, -5.9 }, Look = { 0.1, 4.2, 0 }, Fov = 40 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
				WindUp = true,
				Caption = "Set the board.",
			},
			{
				Name = "It falls up",
				Seconds = 1.35,
				From = { Pos = { 2.6, 3.2, -6.8 }, Look = { 0, 4.4, -1 }, Fov = 50 },
				Keys = {
					{
						At = 0.75,
						Pos = { 2.3, 2.8, -6.2 },
						Look = { 0.1, 4.8, -1 },
						Fov = 48,
						Roll = -2,
						Ease = "InOut",
					},
					{ At = 1.15, Pos = { 2, 1.4, -5.6 }, Look = { 0.3, 17, -2 }, Fov = 72, Roll = 8, Ease = "In" },
					{ At = 1.35, Pos = { 2, 1.4, -5.6 }, Look = { 0.3, 18.6, -2 }, Fov = 73, Roll = 10, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
			},
			{
				Name = "The shadow",
				Seconds = 1.35,
				From = { Pos = { 15, 17, 1 }, Look = { -1, 1, -17 }, Fov = 54, Roll = -5 },
				To = { Pos = { 8.4, 8.6, -5.4 }, Look = { 0, 2.6, -16 }, Fov = 46, Roll = -2 },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "Mothership",
				Seconds = 2.3,
				From = { Pos = { 9, 2.4, 8 }, Look = { -3, 8, -14 }, Fov = 66, Roll = 6 },
				Keys = {
					{ At = 1.4, Pos = { 10, 1.2, 11 }, Look = { -2, 22, -14 }, Fov = 92, Roll = -3, Ease = "InOut" },
					{ At = 2.3, Pos = { 10, 1, 12 }, Look = { -2, 22, -14 }, Fov = 90, Roll = -2, Ease = "Out" },
				},
				Out = "Cut",
				Title = "THE MOTHERSHIP",
				TitleAt = 0.9,
			},
			{
				Name = "Lifted",
				Seconds = 1.75,
				From = { Pos = { 3, 3.4, -9.6 }, Look = { 0, 4.6, -16 }, Fov = 38, Roll = -4 },
				Keys = {
					{
						At = 0.5,
						Pos = { 2.4, 3.5, -10.8 },
						Look = { 0, 4.7, -16 },
						Fov = 35,
						Roll = -5,
						Ease = "InOut",
					},
					{
						At = 0.52,
						Pos = { 6.6, 0.9, -6.6 },
						Look = { 0.2, 6.2, -16 },
						Fov = 58,
						Roll = 6,
						Ease = "Hold",
					},
					{ At = 1.25, Pos = { 5.4, 0.9, -7.4 }, Look = { 0.2, 7, -16 }, Fov = 56, Roll = 3, Ease = "Out" },
				},
				Stand = { false, { At = { 0, 0, -16 }, Yaw = 180 } },
				Out = "Blend",
				Caption = "Come to the middle.",
				CaptionAt = 0.55,
			},
			{
				Name = "Hand back",
				Seconds = 0.65,
				Stand = {}, -- the fighters themselves are there again
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = {
			{ Shot = 1, Seconds = 1.25 },
			{ Shot = 4, Seconds = 1.2 },
			{ Shot = 6, Seconds = 0.4 },
		},
	},
	Awakening = {
		Shots = {
			{
				Name = "No sound",
				Seconds = 1.4,
				From = { Pos = { 1, 3.4, -7.4 }, Look = { 0, 4, 0 }, Fov = 42, Roll = 4 },
				Keys = {
					{ At = 0.6, Pos = { 0.4, 3.8, -4.8 }, Look = { 0, 4.3, 0 }, Fov = 34, Roll = -2, Ease = "In" },
					{ At = 0.72, Pos = { -0.6, 3, -6 }, Look = { 0, 4.6, 0 }, Fov = 50, Roll = -6, Ease = "Out" },
					{ At = 1.4, Pos = { -1.2, 2.4, -7.4 }, Look = { 0, 4.7, 0 }, Fov = 54, Roll = -4, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "THE BIG KING!",
				CaptionAt = 0.66,
			},
			{
				Name = "It rises",
				Seconds = 1.5,
				From = { Pos = { 1.2, 0.8, -11 }, Look = { 0, 6, 4 }, Fov = 56, Roll = -5 },
				Keys = {
					{ At = 1.15, Pos = { 0.4, 0.8, -15 }, Look = { 0, 33, 40 }, Fov = 86, Roll = 2, Ease = "InOut" },
					{ At = 1.5, Pos = { 0.4, 0.8, -15.4 }, Look = { 0, 34, 40 }, Fov = 86, Roll = 2, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
			},
			{
				Name = "Isn't he great",
				Seconds = 1.7,
				From = { Pos = { 3, 1.2, -15 }, Look = { 0, 31, 40 }, Fov = 78, Roll = 6 },
				Keys = {
					{ At = 0.68, Pos = { 2.4, 1.2, -14.2 }, Look = { 0, 35, 40 }, Fov = 74, Roll = 3, Ease = "InOut" },
					{ At = 0.7, Pos = { 0.9, 1.4, -9 }, Look = { 0, 5.4, 0 }, Fov = 60, Roll = -4, Ease = "Hold" },
					{ At = 1.37, Pos = { 0.4, 1.6, -7.2 }, Look = { 0, 5.7, 0 }, Fov = 62, Roll = 1, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 }, Yaw = 180 } },
				Out = "Cut",
				Title = "THE BIG KING",
				TitleAt = 1,
				Caption = "Isn't he great?",
				CaptionAt = 1,
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Stand = {}, -- the fighters themselves are there again
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = { { Shot = 2, Seconds = 0.9 }, { Shot = 3, Seconds = 1.55 }, { Shot = 4, Seconds = 0.3 } },
	},
	Finisher = {
		Shots = {
			{
				Name = "A present",
				Seconds = 1.2,
				From = { Pos = { 7.6, 3.9, -0.6 }, Look = { 0, 3.5, -3.1 }, Fov = 46, Roll = 3 },
				Keys = {
					{ At = 0.62, Pos = { 7, 4, -0.8 }, Look = { 0, 3.6, -3.3 }, Fov = 45, Roll = 3, Ease = "Linear" },
					{
						At = 1.2,
						Pos = { 3.7, 4.4, -2 },
						Look = { -0.2, 4.3, -5.8 },
						Fov = 40,
						Roll = 1,
						Ease = "InOut",
					},
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -6 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Cut",
				Caption = "For you!",
			},
			{
				Name = "Up",
				Seconds = 1.35,
				From = { Pos = { 3.8, 1.6, -0.4 }, Look = { 0, 4, -6 }, Fov = 50, Roll = 4 },
				Keys = {
					{ At = 0.3, Pos = { 3.8, 1.5, -0.4 }, Look = { 0, 4.1, -6 }, Fov = 49, Roll = 4, Ease = "Linear" },
					{ At = 0.55, Pos = { 4.6, 0.8, 0.6 }, Look = { 0, 5.4, -6 }, Fov = 62, Roll = -5, Ease = "Out" },
					{ At = 1.35, Pos = { 4.6, 0.8, 0.8 }, Look = { 0, 14, -6 }, Fov = 64, Roll = -3, Ease = "In" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -6 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "Drop",
				Seconds = 1.95,
				From = { Pos = { 9.6, 1.2, -13 }, Look = { 0.6, 10.4, -5 }, Fov = 66, Roll = 5 },
				Keys = {
					{
						At = 0.45,
						Pos = { 9.4, 1.2, -12.8 },
						Look = { 0.6, 10.8, -5 },
						Fov = 63,
						Roll = 5,
						Ease = "Linear",
					},
					{ At = 0.63, Pos = { 9.8, 1.6, -12.8 }, Look = { 0.6, 3.4, -5 }, Fov = 58, Roll = 3, Ease = "In" },
					{
						At = 0.66,
						Pos = { 9.2, 6.8, -11.8 },
						Look = { 0.9, 1.8, -4.6 },
						Fov = 50,
						Roll = -4,
						Ease = "Hold",
					},
					{ At = 1.4, Pos = { 8.2, 7.2, -11 }, Look = { 1.1, 1.8, -4.4 }, Fov = 47, Roll = -2, Ease = "Out" },
				},
				Stand = { { At = { 3.6, 0, -2 }, Yaw = -35 }, { At = { 0, 14, -6 }, Yaw = 180 } },
				Out = "Cut",
				Caption = { Parody = "My gambit... my rules.", Real = "My gambit... my legacy." },
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Stand = {}, -- the fighters themselves are there again
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = {
			{ Shot = 2, Seconds = 0.8 },
			{ Shot = 3, Seconds = 1.7 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Strike = {
		Shots = {
			{
				Name = "The base",
				Seconds = 1.4,
				From = { Pos = { 3.6, 0.8, 2.6 }, Look = { -1, 9.6, -10 }, Fov = 62, Roll = 6 },
				Keys = {
					{ At = 0.44, Pos = { 3.3, 0.8, 1.6 }, Look = { -1, 6, -10 }, Fov = 60, Roll = 5, Ease = "InOut" },
					{ At = 0.56, Pos = { 4.4, 1.2, 3.4 }, Look = { -1.4, 5, -10 }, Fov = 61, Roll = -4, Ease = "Out" },
					{
						At = 0.98,
						Pos = { 4.6, 1.2, 4.2 },
						Look = { -1.5, 5, -10 },
						Fov = 60,
						Roll = -3,
						Ease = "Linear",
					},
				},
				Stand = { false, { At = { -3, 0, -6 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Answer = {
		Shots = {
			{
				Name = "It bites",
				Seconds = 1.2,
				From = { Pos = { 7, 3.3, -7.4 }, Look = { -0.1, 4, -2.1 }, Fov = 42, Roll = -5 },
				Keys = {
					{
						At = 0.28,
						Pos = { 6.8, 3.3, -7.2 },
						Look = { -0.1, 4, -2.1 },
						Fov = 40,
						Roll = -5,
						Ease = "Linear",
					},
					{ At = 0.42, Pos = { 5.2, 2.7, -7 }, Look = { -0.4, 4.2, -1 }, Fov = 42, Roll = 6, Ease = "In" },
					{
						At = 0.87,
						Pos = { 4, 2.8, -7.2 },
						Look = { -0.4, 4.4, -0.6 },
						Fov = 38,
						Roll = 4,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -4.7 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	LastHit = {
		Shots = {
			{
				Name = "Gambit accepted",
				Seconds = 1.35,
				From = { Pos = { 9.8, 1.4, -5.4 }, Look = { 0, 3.8, -2.8 }, Fov = 42, Roll = -5 },
				Keys = {
					{ At = 0.4, Pos = { 8.6, 1.4, -5 }, Look = { 0, 3.9, -2.8 }, Fov = 39, Roll = -6, Ease = "InOut" },
					{ At = 0.5, Pos = { 7.4, 2.4, -5 }, Look = { 0, 4.1, -3.4 }, Fov = 44, Roll = 5, Ease = "In" },
					{ At = 0.88, Pos = { 9, 2.2, -5.8 }, Look = { 0, 4.6, -5 }, Fov = 50, Roll = 3, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -5.4 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Entrance = {
		Shots = {
			{
				Name = "Bonjour",
				Seconds = 1.35,
				From = { Pos = { 1.3, 0.9, -5.8 }, Look = { 0, 0.8, 0 }, Fov = 40, Roll = 5 },
				Keys = {
					{ At = 0.62, Pos = { 1, 0.9, -5.2 }, Look = { 0, 0.9, 0 }, Fov = 38, Roll = 4, Ease = "Linear" },
					{ At = 0.78, Pos = { 0.5, 1.7, -6.4 }, Look = { 0, 4.4, 0 }, Fov = 52, Roll = -5, Ease = "Over" },
					{ At = 1.35, Pos = { 0.2, 2.6, -5.4 }, Look = { 0, 4.6, 0 }, Fov = 44, Roll = -2, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "Bonjour.",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Victory = {
		Shots = {
			{
				Name = "Lift",
				Seconds = 1.35,
				From = { Pos = { 2.8, 1, -8.8 }, Look = { 0, 4.2, 0 }, Fov = 50, Roll = -5 },
				Keys = {
					{ At = 0.24, Pos = { 2.8, 1, -8.6 }, Look = { 0, 4.3, 0 }, Fov = 49, Roll = -5, Ease = "Linear" },
					{ At = 0.5, Pos = { 3.2, 0.8, -9.4 }, Look = { 0, 5, 0 }, Fov = 56, Roll = 3, Ease = "Out" },
					{ At = 1.35, Pos = { 3, 0.8, -9 }, Look = { 0, 11, 0 }, Fov = 60, Roll = 2, Ease = "In" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "A gift! And you took it!",
			},
			HAND_BACK,
		},
		Short = {},
	},
}
