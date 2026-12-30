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
				Name = "He's laughing",
				Seconds = 0.7,
				From = { Pos = { 1.6, 1.2, -6.2 }, Look = { 0, 3, -1 }, Fov = 46, Roll = -8 },
				Keys = {
					{
						At = 0.36,
						Pos = { 1.4, 1.4, -5.8 },
						Look = { 0, 3.3, -0.9 },
						Fov = 44,
						Roll = -5,
						Ease = "Linear",
					},
					{ At = 0.5, Pos = { 0.5, 3.7, -5 }, Look = { 0, 4.2, -0.5 }, Fov = 24, Roll = 5, Ease = "In" },
					{
						At = 0.7,
						Pos = { 0.5, 3.7, -4.9 },
						Look = { 0, 4.25, -0.5 },
						Fov = 23,
						Roll = 6,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				WindUp = true,
			},
			{
				Name = "A gift",
				Seconds = 0.55,
				From = { Pos = { -0.9, 4.1, -6.6 }, Look = { 0.1, 4, 0 }, Fov = 44, Roll = 3 },
				To = { Pos = { -0.8, 4.2, -5.9 }, Look = { 0.1, 4.2, 0 }, Fov = 40 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "Out",
				Out = "Cut",
				WindUp = true,
				Caption = "Set the board.",
			},
			{
				Name = "It falls up",
				Seconds = 0.7,
				From = { Pos = { 2.4, 3, -6.5 }, Look = { 0, 4.4, -1 }, Fov = 50 },
				Keys = {
					{
						At = 0.28,
						Pos = { 2.3, 2.8, -6.3 },
						Look = { 0.1, 4.8, -1 },
						Fov = 50,
						Roll = -3,
						Ease = "Linear",
					},
					{ At = 0.62, Pos = { 2, 1.4, -5.6 }, Look = { 0.3, 17, -2 }, Fov = 72, Roll = 9, Ease = "In" },
					{ At = 0.7, Pos = { 2, 1.4, -5.6 }, Look = { 0.3, 18, -2 }, Fov = 72, Roll = 10, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
			},
			{
				Name = "The shadow",
				Seconds = 1,
				From = { Pos = { 20, 15, 12 }, Look = { -1, 2, -10 }, Fov = 52 },
				Keys = {
					{ At = 0.46, Pos = { 19, 14, 11 }, Look = { -1, 2.6, -10 }, Fov = 50, Ease = "Linear" },
					{
						At = 0.47,
						Pos = { 1.9, 2.2, -10.4 },
						Look = { 0.2, 4.8, -16 },
						Fov = 44,
						Roll = -7,
						Ease = "Hold",
					},
					{ At = 1, Pos = { 1.5, 1.7, -11.2 }, Look = { 0.2, 5, -16 }, Fov = 40, Roll = -4, Ease = "Out" },
				},
				Out = "Cut",
			},
			{
				Name = "Mothership",
				Seconds = 1.65,
				From = { Pos = { 9, 2.4, 8 }, Look = { -3, 8, -14 }, Fov = 66, Roll = 6 },
				Keys = {
					{ At = 0.35, Pos = { 9.2, 2.2, 8.4 }, Look = { -3, 10, -14 }, Fov = 70, Roll = 4, Ease = "Linear" },
					{ At = 1.1, Pos = { 10, 1.2, 11 }, Look = { -2, 23, -14 }, Fov = 94, Roll = -4, Ease = "InOut" },
					{ At = 1.65, Pos = { 10, 1, 12 }, Look = { -2, 22, -14 }, Fov = 88, Roll = -3, Ease = "Out" },
				},
				Out = "Cut",
				Title = "THE MOTHERSHIP",
			},
			{
				Name = "Crop circle",
				Seconds = 1,
				From = { Pos = { 0, 12, -7.9 }, Look = { 0, 0, -8 }, Fov = 70, Roll = -30 },
				Keys = {
					{ At = 0.35, Pos = { 0, 34, -7.9 }, Look = { 0, 0, -8 }, Fov = 80, Roll = -8, Ease = "Out" },
					{ At = 1, Pos = { 0, 47, -7.9 }, Look = { 0, 0, -8 }, Fov = 84, Roll = 6, Ease = "Linear" },
				},
				Out = "Cut",
			},
			{
				Name = "Lifted",
				Seconds = 1.3,
				From = { Pos = { 2.6, 3.4, -10.6 }, Look = { 0, 4.6, -16 }, Fov = 36, Roll = -5 },
				Keys = {
					{
						At = 0.12,
						Pos = { 2.5, 3.4, -10.8 },
						Look = { 0, 4.6, -16 },
						Fov = 35,
						Roll = -5,
						Ease = "Linear",
					},
					{ At = 0.3, Pos = { 6.4, 0.9, -7 }, Look = { 0.2, 6.4, -16 }, Fov = 58, Roll = 7, Ease = "Hold" },
					{ At = 1.3, Pos = { 5.2, 0.9, -7.6 }, Look = { 0.2, 7, -16 }, Fov = 55, Roll = 3, Ease = "Out" },
				},
				Stand = { false, { At = { 0, 1, -16 }, Yaw = 180, To = { 0, 3.2, -16 } } },
				Out = "Cut",
				Caption = "Come to the middle.",
			},
			{
				Name = "Perfect",
				Seconds = 0.8,
				From = { Pos = { -8.6, 1, -4.6 }, Look = { 0, 5.2, 0.4 }, Fov = 58, Roll = -9 },
				Keys = {
					{ At = 0.3, Pos = { -8.4, 1.6, -4.6 }, Look = { 0, 7.4, 0.4 }, Fov = 54, Roll = -4, Ease = "Out" },
					{ At = 0.8, Pos = { -7.4, 3.4, -4.8 }, Look = { 0, 8.2, 0.4 }, Fov = 44, Roll = 2, Ease = "InOut" },
				},
				Stand = { { At = { 0, 4.2, 1.6 } } },
				Out = "Blend",
				Caption = "A full piece down. Perfect!",
			},
			{
				Name = "Hand back",
				Seconds = 0.8,
				Stand = {}, -- the fighters themselves are there again
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = {
			{ Shot = 1, Seconds = 0.7 },
			{ Shot = 2, Seconds = 0.55 },
			{ Shot = 3, Seconds = 0.4 },
			{ Shot = 5, Seconds = 0.8 },
			{ Shot = 9, Seconds = 0.4 },
		},
	},
	Awakening = {
		Shots = {
			{
				Name = "Breath in",
				Seconds = 0.5,
				From = { Pos = { 0.8, 3.6, -6.2 }, Look = { 0, 4, 0 }, Fov = 42, Roll = 4 },
				Keys = {
					{ At = 0.5, Pos = { 0.4, 3.8, -4.6 }, Look = { 0, 4.3, 0 }, Fov = 32, Roll = -3, Ease = "In" },
				},
				Out = "Cut",
			},
			{
				Name = "No sound",
				Seconds = 0.8,
				From = { Pos = { 0.3, 3.9, -4.4 }, Look = { 0, 4.5, 0 }, Fov = 34, Roll = -3 },
				Keys = {
					{ At = 0.13, Pos = { 0.3, 3.9, -4.4 }, Look = { 0, 4.5, 0 }, Fov = 34, Roll = -3, Ease = "Linear" },
					{ At = 0.34, Pos = { -1.2, 2.4, -6.6 }, Look = { 0, 4.6, 0 }, Fov = 56, Roll = -9, Ease = "Hold" },
					{ At = 0.8, Pos = { -1.4, 2.2, -7.4 }, Look = { 0, 4.8, 0 }, Fov = 58, Roll = -6, Ease = "Out" },
				},
				Out = "Cut",
				Caption = "THE BIG KING!",
			},
			{
				Name = "It rises",
				Seconds = 1,
				From = { Pos = { 1.2, 0.8, -10.5 }, Look = { 0, 5, 0 }, Fov = 54, Roll = -6 },
				Keys = {
					{ At = 0.25, Pos = { 1.1, 0.8, -11 }, Look = { 0, 8, 8 }, Fov = 60, Roll = -4, Ease = "In" },
					{ At = 0.8, Pos = { 0.4, 0.8, -15 }, Look = { 0, 33, 40 }, Fov = 86, Roll = 3, Ease = "Out" },
					{ At = 1, Pos = { 0.4, 0.8, -15.4 }, Look = { 0, 34, 40 }, Fov = 86, Roll = 3, Ease = "Linear" },
				},
				Out = "Cut",
			},
			{
				Name = "The sheet",
				Seconds = 0.95,
				From = { Pos = { 3, 1.2, -15 }, Look = { 0, 30, 40 }, Fov = 78, Roll = 7 },
				Keys = {
					{ At = 0.55, Pos = { 2.6, 1.2, -14.6 }, Look = { 0, 34, 40 }, Fov = 80, Roll = 4, Ease = "Linear" },
					{ At = 0.95, Pos = { 1.4, 1.1, -13.4 }, Look = { 0, 38, 40 }, Fov = 62, Roll = -3, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "Isn't he great",
				Seconds = 0.6,
				From = { Pos = { 0.9, 1.2, -9.4 }, Look = { 0, 5.2, 0 }, Fov = 50, Roll = -8 },
				Keys = {
					{ At = 0.16, Pos = { 0.6, 1.7, -7.6 }, Look = { 0, 5.4, 0 }, Fov = 62, Roll = 3, Ease = "Over" },
					{ At = 0.6, Pos = { 0.4, 1.6, -7 }, Look = { 0, 5.7, 0 }, Fov = 62, Roll = 2, Ease = "Linear" },
				},
				Out = "Cut",
				Title = "THE BIG KING",
				Caption = "Isn't he great?",
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Stand = {}, -- the fighters themselves are there again
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = { { Shot = 3, Seconds = 0.8 }, { Shot = 5, Seconds = 0.7 }, { Shot = 6, Seconds = 0.3 } },
	},
	Finisher = {
		Shots = {
			{
				Name = "A present",
				Seconds = 0.6,
				From = { Pos = { 8, 3.4, -3 }, Look = { 0, 3.8, -3 }, Fov = 42, Roll = -4 },
				Keys = {
					{ At = 0.33, Pos = { 7.6, 3.5, -3 }, Look = { 0, 3.8, -3 }, Fov = 39, Roll = -3, Ease = "Linear" },
					{ At = 0.34, Pos = { 1.6, 4, -1.7 }, Look = { -0.1, 4.5, -6 }, Fov = 38, Roll = 6, Ease = "Hold" },
					{ At = 0.6, Pos = { 1.4, 4, -2.1 }, Look = { -0.1, 4.6, -6 }, Fov = 34, Roll = 4, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -6 }, Yaw = 180 } },
				Out = "Cut",
				Caption = "For you!",
			},
			{
				Name = "Up",
				Seconds = 0.95,
				From = { Pos = { 3.6, 1.6, -0.6 }, Look = { 0, 4, -6 }, Fov = 50, Roll = 5 },
				Keys = {
					{ At = 0.1, Pos = { 3.6, 1.6, -0.6 }, Look = { 0, 4, -6 }, Fov = 50, Roll = 5, Ease = "Linear" },
					{ At = 0.32, Pos = { 4.4, 0.8, 0.4 }, Look = { 0, 5, -6 }, Fov = 60, Roll = -6, Ease = "Out" },
					{ At = 0.95, Pos = { 4.4, 0.8, 0.6 }, Look = { 0, 14, -6 }, Fov = 62, Roll = -3, Ease = "In" },
				},
				Stand = { false, { At = { 0, 0, -6 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "Up there",
				Seconds = 0.9,
				From = { Pos = { -1.8, 27.6, 3.6 }, Look = { 1.7, 31, -6 }, Fov = 58, Roll = 5 },
				Keys = {
					{ At = 0.5, Pos = { -1.6, 32, 3 }, Look = { 1.6, 35.4, -6 }, Fov = 56, Roll = -2, Ease = "Linear" },
					{
						At = 0.64,
						Pos = { -1.2, 33.2, 0.2 },
						Look = { 1.9, 36.8, -6 },
						Fov = 42,
						Roll = -6,
						Ease = "InOut",
					},
					{ At = 0.9, Pos = { -1.2, 35.4, 0 }, Look = { 1.9, 39, -6 }, Fov = 40, Roll = -5, Ease = "Linear" },
				},
				Stand = {
					{ At = { 3.4, 27, -6 }, Yaw = 180, To = { 3.4, 35, -6 } },
					{ At = { 0, 26, -6 }, Yaw = 180, To = { 0, 34, -6 } },
				},
				Out = "Cut",
				Caption = { Parody = "My gambit... my rules.", Real = "My gambit... my legacy." },
			},
			{
				Name = "Drop",
				Seconds = 1.25,
				From = { Pos = { 11, 1.4, -13 }, Look = { 0.6, 6.4, -5 }, Fov = 58, Roll = 8 },
				Keys = {
					{ At = 0.16, Pos = { 10.6, 1.6, -12.6 }, Look = { 0.6, 3.2, -5 }, Fov = 56, Roll = 6, Ease = "In" },
					{ At = 0.45, Pos = { 9.6, 5, -12 }, Look = { 0.6, 1.8, -5 }, Fov = 50, Roll = -5, Ease = "Hold" },
					{ At = 1.25, Pos = { 9, 5.6, -11.6 }, Look = { 1, 1.9, -4.6 }, Fov = 47, Roll = -2, Ease = "Out" },
				},
				Stand = { { At = { 3.6, 0, -2 }, Yaw = -35 }, { At = { 0, 14, -6 }, Yaw = 180, To = { 0, 0, -6 } } },
				Out = "Cut",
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
			{ Shot = 1, Seconds = 0.4 },
			{ Shot = 2, Seconds = 0.5 },
			{ Shot = 4, Seconds = 0.9 },
			{ Shot = 5, Seconds = 0.3 },
		},
	},
	Strike = {
		Shots = {
			{
				Name = "Him! Him!",
				Seconds = 0.6,
				From = { Pos = { 1.8, 0.9, -7.4 }, Look = { -0.4, 5.6, 0 }, Fov = 58, Roll = -7 },
				Keys = {
					{
						At = 0.28,
						Pos = { 1.7, 0.9, -7.2 },
						Look = { -0.4, 5.8, 0 },
						Fov = 56,
						Roll = -6,
						Ease = "Linear",
					},
					{ At = 0.42, Pos = { 1.1, 1.2, -6.4 }, Look = { -0.3, 7.4, 0 }, Fov = 64, Roll = 5, Ease = "In" },
					{ At = 0.6, Pos = { 1.1, 1.2, -6.4 }, Look = { -0.3, 9, 0 }, Fov = 64, Roll = 7, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
			},
			{
				Name = "The base",
				Seconds = 1.15,
				From = { Pos = { 3.4, 0.8, 1.8 }, Look = { -1, 9, -10 }, Fov = 62, Roll = 7 },
				Keys = {
					{ At = 0.36, Pos = { 3.3, 0.8, 1.6 }, Look = { -1, 5.6, -10 }, Fov = 60, Roll = 5, Ease = "In" },
					{
						At = 0.75,
						Pos = { 4.4, 1.2, 3.6 },
						Look = { -1.4, 4.8, -10 },
						Fov = 60,
						Roll = -5,
						Ease = "Out",
					},
					{
						At = 1.15,
						Pos = { 4.5, 1.2, 4 },
						Look = { -1.5, 4.8, -10 },
						Fov = 59,
						Roll = -4,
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
				Seconds = 1.15,
				From = { Pos = { 4, 3.2, -9.8 }, Look = { -0.3, 4, -1.9 }, Fov = 44, Roll = -5 },
				Keys = {
					{
						At = 0.28,
						Pos = { 3.9, 3.2, -9.5 },
						Look = { -0.3, 4, -1.9 },
						Fov = 42,
						Roll = -5,
						Ease = "Linear",
					},
					{
						At = 0.42,
						Pos = { 3.5, 2.7, -8.6 },
						Look = { -0.5, 4.2, -1.2 },
						Fov = 42,
						Roll = 6,
						Ease = "In",
					},
					{
						At = 1.15,
						Pos = { 3, 2.9, -7.6 },
						Look = { -0.4, 4.4, -0.4 },
						Fov = 36,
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
				Seconds = 1,
				From = { Pos = { 8.8, 1.4, -5 }, Look = { 0, 3.8, -2.8 }, Fov = 42, Roll = -5 },
				Keys = {
					{
						At = 0.36,
						Pos = { 8.4, 1.4, -5 },
						Look = { 0, 3.8, -2.8 },
						Fov = 40,
						Roll = -5,
						Ease = "Linear",
					},
					{ At = 0.5, Pos = { 7.2, 2.6, -5 }, Look = { 0, 4, -3 }, Fov = 44, Roll = 6, Ease = "In" },
					{ At = 1, Pos = { 7.8, 2.7, -5.6 }, Look = { 0, 3.9, -4 }, Fov = 48, Roll = 4, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -5.4 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "Bye-bye",
				Seconds = 0.95,
				From = { Pos = { -7.2, 1.2, -4.4 }, Look = { 0, 4.4, -3.7 }, Fov = 54, Roll = -6 },
				Keys = {
					{
						At = 0.95,
						Pos = { -7.8, 0.9, -4.2 },
						Look = { 0, 7.4, -3.8 },
						Fov = 64,
						Roll = 3,
						Ease = "InOut",
					},
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -7.5 }, Yaw = 180 } },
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
				Seconds = 1.25,
				From = { Pos = { 1.3, 0.9, -5.6 }, Look = { 0, 0.8, 0 }, Fov = 40, Roll = 6 },
				Keys = {
					{ At = 0.48, Pos = { 1, 0.9, -5.2 }, Look = { 0, 0.9, 0 }, Fov = 38, Roll = 5, Ease = "Linear" },
					{ At = 0.62, Pos = { 0.5, 1.7, -6.4 }, Look = { 0, 4.4, 0 }, Fov = 52, Roll = -6, Ease = "Over" },
					{ At = 1.25, Pos = { 0.2, 2.6, -5.4 }, Look = { 0, 4.6, 0 }, Fov = 42, Roll = -2, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "Bonjour.",
			},
			{
				Name = "A friend",
				Seconds = 0.85,
				From = { Pos = { 9, 3, 4 }, Look = { -14, 5, -8 }, Fov = 50 },
				Keys = {
					{ At = 0.2, Pos = { 2.9, 4.4, 4.4 }, Look = { -0.6, 4.5, -16 }, Fov = 42, Ease = "Out" },
					{ At = 0.85, Pos = { 2.6, 4.3, 4 }, Look = { -0.6, 4.5, -16 }, Fov = 37, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -16 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Victory = {
		Shots = {
			{
				Name = "Good boy",
				Seconds = 0.8,
				From = { Pos = { 0.9, 3, -6.4 }, Look = { -0.1, 4.1, 0 }, Fov = 42, Roll = 5 },
				Keys = {
					{
						At = 0.8,
						Pos = { 0.4, 3.2, -5.4 },
						Look = { -0.1, 4.3, 0 },
						Fov = 38,
						Roll = 2,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
			},
			{
				Name = "Lift",
				Seconds = 1.2,
				From = { Pos = { 2.8, 1, -8.6 }, Look = { 0, 4.2, 0 }, Fov = 50, Roll = -6 },
				Keys = {
					{ At = 0.12, Pos = { 2.8, 1, -8.6 }, Look = { 0, 4.2, 0 }, Fov = 50, Roll = -6, Ease = "Linear" },
					{ At = 0.4, Pos = { 3.2, 0.8, -9.4 }, Look = { 0, 5, 0 }, Fov = 56, Roll = 4, Ease = "Out" },
					{ At = 1.2, Pos = { 3, 0.8, -9 }, Look = { 0, 11, 0 }, Fov = 58, Roll = 2, Ease = "In" },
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
