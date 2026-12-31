--!nonstrict
--[[
	Hikaru's scenes: camera, timing and words. What happens in each shot is staged in Stage.luau, following
	docs/v3/scenes/hikaru.md. Lengths must match Scenes in
	shared/Characters/Hikaru.luau (a test checks). The shape of this table is Types.Scene, by name.
]]
local HAND_BACK = { Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" } -- after a signature cut

return {
	Domain = {
		Shots = {
			{
				Name = "Headphones off",
				Seconds = 1.25,
				From = { Pos = { -3.4, 4.7, -2.4 }, Look = { 0, 4.6, -0.1 }, Fov = 30, Roll = 4 },
				Keys = {
					{
						At = 0.75,
						Pos = { -1.9, 4.3, -4.6 },
						Look = { 0.1, 4.5, -0.2 },
						Fov = 34,
						Roll = -3,
						Ease = "InOut",
					},
					{
						At = 1.25,
						Pos = { -1.3, 4.2, -4 },
						Look = { 0.05, 4.55, -0.2 },
						Fov = 28,
						Roll = -4,
						Ease = "InOut",
					},
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				WindUp = true,
				Caption = "Set the board.",
			},
			{
				Name = "The slap",
				Seconds = 1.2,
				From = { Pos = { -2.6, 2, -9.2 }, Look = { -0.7, 4.8, -3.2 }, Fov = 48, Roll = -7 },
				Keys = {
					{
						At = 0.68,
						Pos = { -2.1, 2.2, -8 },
						Look = { -0.6, 4.7, -3.2 },
						Fov = 43,
						Roll = -6,
						Ease = "InOut",
					},
					{ At = 0.78, Pos = { -1.3, 3.7, -8.1 }, Look = { 0.1, 4, -3.2 }, Fov = 38, Ease = "In" },
					{
						At = 0.87,
						Pos = { 1.4, 2.6, -7.4 },
						Look = { 0.2, 4.1, -3.2 },
						Fov = 34,
						Roll = 9,
						Ease = "Hold",
					},
					{
						At = 0.96,
						Pos = { -0.6, 6.4, -9.4 },
						Look = { 0.2, 3.8, -3.2 },
						Fov = 46,
						Roll = -8,
						Ease = "Hold",
					},
					{
						At = 1.2,
						Pos = { -0.6, 6.3, -9 },
						Look = { 0.2, 3.8, -3.2 },
						Fov = 44,
						Roll = -7,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
			},
			{
				Name = "Every line",
				Seconds = 1.3,
				From = { Pos = { 0, 4.6, 4 }, Look = { 0, 4.6, -40 }, Fov = 74, Roll = -10 },
				To = { Pos = { 0, 4.6, 1 }, Look = { 0, 4.6, -60 }, Fov = 92, Roll = 26 },
				Stand = {},
				Ease = "In",
				Out = "Cut",
			},
			{
				Name = "The hall of moves",
				Seconds = 2.2,
				From = { Pos = { 1.5, 0.8, -11.6 }, Look = { -0.4, 9, -60 }, Fov = 58, Roll = 6 },
				Keys = {
					{
						At = 0.45,
						Pos = { 1.3, 0.8, -11 },
						Look = { -0.4, 9.6, -60 },
						Fov = 60,
						Roll = 5,
						Ease = "Linear",
					},
					{ At = 1.35, Pos = { 0, 5, 7 }, Look = { 0, 30, -120 }, Fov = 74, Ease = "InOut" },
					{ At = 2.2, Pos = { 0, 5.8, 9.4 }, Look = { 0, 31, -120 }, Fov = 73, Ease = "Out" },
				},
				Stand = { false, { At = { 0, 0, -16 } } },
				Out = "Cut",
				Title = "ONE PLUS ZERO",
				TitleAt = 0.9,
			},
			{
				Name = "Your move",
				Seconds = 1.95,
				From = { Pos = { -5.8, 2, -7.6 }, Look = { 0.8, 5, -16 }, Fov = 54, Roll = 5 },
				Keys = {
					{ At = 0.94, Pos = { -4.9, 2, -8.4 }, Look = { 1, 5.3, -16 }, Fov = 51, Roll = 4, Ease = "InOut" },
					{ At = 1.06, Pos = { -3.2, 4, -9.4 }, Look = { 1.1, 5.8, -16 }, Fov = 45, Roll = -3, Ease = "In" },
					{ At = 1.95, Pos = { -3.8, 4.3, -8.6 }, Look = { 1, 5.7, -16 }, Fov = 49, Roll = -1, Ease = "Out" },
				},
				Stand = { { At = { 4.4, 0, -14.6 }, Yaw = 126 }, { At = { 0, 0, -16 }, Yaw = 180 } },
				Out = "Blend",
				Caption = "You only get one. Your move.",
				CaptionAt = 1,
			},
			{
				Name = "Hand back",
				Seconds = 0.6,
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
				Name = "No-show",
				Seconds = 1.15,
				From = { Pos = { -4, 3.7, -5.4 }, Look = { -1.4, 3.5, 0 }, Fov = 42, Roll = 3 },
				To = { Pos = { -3.6, 3.6, -4.7 }, Look = { -1.6, 3.5, -0.8 }, Fov = 38, Roll = 2 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "Here he comes",
				Seconds = 1.3,
				From = { Pos = { 1.6, 0.6, 1.6 }, Look = { 0, 3.8, 15 }, Fov = 42, Roll = -4 },
				To = { Pos = { 1.3, 0.8, -1.6 }, Look = { 0, 4.5, 6 }, Fov = 40, Roll = -2 },
				Stand = { { At = { 0, 0, 17 }, To = { 0, 0, 4.6 } } },
				Ease = "Linear",
				Out = "Cut",
			},
			{
				Name = "Just winning",
				Seconds = 1.8,
				From = { Pos = { 1.3, 4.8, -5.8 }, Look = { 0, 4.6, 0 }, Fov = 36, Roll = 3 },
				Keys = {
					{ At = 0.52, Pos = { 0.8, 4.7, -4.4 }, Look = { 0, 4.6, 0 }, Fov = 31, Roll = 2, Ease = "InOut" },
					{ At = 0.68, Pos = { -1.9, 1.3, -6.4 }, Look = { 0, 4.8, 0 }, Fov = 50, Roll = -8, Ease = "Out" },
					{ At = 1.2, Pos = { -1.7, 1.2, -5.8 }, Look = { 0, 4.8, 0 }, Fov = 46, Roll = -6, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = { Parody = "I still have time.", Real = "And that's just winning." },
				CaptionAt = 0.55,
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = { { Shot = 2, Seconds = 0.8 }, { Shot = 3, Seconds = 1.6 }, { Shot = 4, Seconds = 0.3 } },
	},
	Finisher = {
		Shots = {
			{
				Name = "He takes it",
				Seconds = 1.25,
				From = { Pos = { 2.2, 3.2, -4 }, Look = { -0.2, 3.35, -0.2 }, Fov = 40, Roll = 3 },
				Keys = {
					{
						At = 0.62,
						Pos = { 1.6, 3.2, -3.2 },
						Look = { -0.2, 3.5, -0.2 },
						Fov = 36,
						Roll = 1,
						Ease = "InOut",
					},
					{
						At = 1.25,
						Pos = { 1.6, 3, -3.6 },
						Look = { -0.2, 4.4, 0.1 },
						Fov = 46,
						Roll = -4,
						Ease = "InOut",
					},
				},
				Stand = {},
				Out = "Cut",
			},
			{
				Name = "Over his shoulder",
				Seconds = 1.05,
				From = { Pos = { 1.9, 1.5, -5.6 }, Look = { 0.2, 4.2, 0 }, Fov = 46, Roll = -5 },
				Keys = {
					{ At = 0.4, Pos = { 1.7, 1.4, -5.2 }, Look = { 0.2, 4.4, 0 }, Fov = 44, Roll = -5, Ease = "InOut" },
					{
						At = 0.62,
						Pos = { 1.5, 1.3, -5.6 },
						Look = { 0.7, 10.6, 1.4 },
						Fov = 50,
						Roll = 8,
						Ease = "InOut",
					},
					{ At = 1.05, Pos = { 1.4, 1.2, -5.4 }, Look = { 0.6, 14, 3.6 }, Fov = 40, Roll = 11, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "Thanks for the points.",
			},
			{
				Name = "Into the crowd",
				Seconds = 2.2,
				From = { Pos = { 3.4, 1.6, 12 }, Look = { 0.4, 5.6, -20 }, Fov = 40, Roll = -3 },
				Keys = {
					{
						At = 0.92,
						Pos = { 3.1, 1.5, 11.4 },
						Look = { 0.4, 5.8, -20 },
						Fov = 36,
						Roll = -3,
						Ease = "InOut",
					},
					{ At = 1.04, Pos = { 3.4, 2.6, 12 }, Look = { 1.6, 4.8, -22 }, Fov = 34, Roll = 2, Ease = "Out" },
					{
						At = 1.78,
						Pos = { 3.6, 2.8, 12.6 },
						Look = { 1.2, 4.6, -22 },
						Fov = 34,
						Roll = 1,
						Ease = "Linear",
					},
				},
				Stand = {
					{ At = { -1.6, 0, -4 }, To = { -1.1, 0, 2.6 }, Yaw = 180 },
					{ At = { 5, 0, -11 }, Yaw = 150 },
				},
				Out = "Cut",
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = {
			{ Shot = 2, Seconds = 0.85 },
			{ Shot = 3, Seconds = 1.45 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Strike = {
		Shots = {
			{
				Name = "It lands",
				Seconds = 1.35,
				From = { Pos = { 8.8, 1, 1 }, Look = { -0.4, 7.4, -9 }, Fov = 58, Roll = 6 },
				Keys = {
					{ At = 0.4, Pos = { 8, 1, 0 }, Look = { -0.6, 6, -9 }, Fov = 56, Roll = 5, Ease = "InOut" },
					{ At = 0.5, Pos = { 9.2, 1.4, 1.6 }, Look = { -0.6, 5.2, -9 }, Fov = 58, Roll = -4, Ease = "Out" },
					{
						At = 0.93,
						Pos = { 9.7, 1.6, 2.4 },
						Look = { -0.6, 5.2, -9 },
						Fov = 58,
						Roll = -3,
						Ease = "Linear",
					},
				},
				Stand = { false, { At = { -2.2, 0, -6.5 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Answer = {
		Shots = {
			{
				Name = "Not looking",
				Seconds = 1.15,
				From = { Pos = { 6.6, 5.2, -4.6 }, Look = { 0, 4.1, -2 }, Fov = 40, Roll = 4 },
				Keys = {
					{ At = 0.26, Pos = { 6.4, 5.3, -4.6 }, Look = { 0, 4.1, -2 }, Fov = 39, Roll = 4, Ease = "Linear" },
					{ At = 0.36, Pos = { 4.8, 6.2, -5 }, Look = { 0, 4.3, -1.4 }, Fov = 44, Roll = -5, Ease = "In" },
					{
						At = 0.82,
						Pos = { 3.6, 6.1, -5 },
						Look = { -0.1, 4.5, -0.5 },
						Fov = 39,
						Roll = -5,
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
				Name = "The last second",
				Seconds = 1.35,
				From = { Pos = { 10.4, 1.4, -6.4 }, Look = { 0, 3.8, -3.4 }, Fov = 42, Roll = 5 },
				Keys = {
					{ At = 0.4, Pos = { 9.2, 1.4, -6 }, Look = { 0, 3.9, -3.4 }, Fov = 39, Roll = 6, Ease = "InOut" },
					{ At = 0.48, Pos = { 7.8, 2.6, -5.4 }, Look = { 0, 4.1, -3.6 }, Fov = 43, Roll = -5, Ease = "In" },
					{ At = 0.79, Pos = { 9.2, 2.4, -6.2 }, Look = { 0, 4.2, -5 }, Fov = 47, Roll = -3, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, -0.2 } }, { At = { 0, 0, -5 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Entrance = {
		Shots = {
			{
				Name = "Already here",
				Seconds = 1.35,
				From = { Pos = { -2.6, 0.7, -7.6 }, Look = { 0.6, 3.6, 0 }, Fov = 56, Roll = 5 },
				Keys = {
					{
						At = 0.44,
						Pos = { -2.4, 0.7, -7.2 },
						Look = { 0.6, 3.8, 0 },
						Fov = 55,
						Roll = 5,
						Ease = "Linear",
					},
					{ At = 0.58, Pos = { -1.7, 1.3, -6.2 }, Look = { 0, 4.5, 0 }, Fov = 46, Roll = -4, Ease = "Over" },
					{ At = 1.35, Pos = { -1.3, 1.4, -5.6 }, Look = { 0, 4.6, 0 }, Fov = 43, Roll = -2, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "I still have time.",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Defeat = {
		Shots = {
			{
				Name = "I don't even care",
				Seconds = 2.7,
				From = { Pos = { 1.6, 3.9, -7 }, Look = { 0, 3.9, 0 }, Fov = 40 },
				Keys = {
					{ At = 1.2, Pos = { 1.4, 4, -6.6 }, Look = { 0, 4, 0 }, Fov = 39, Ease = "Linear" },
					{ At = 1.8, Pos = { 1, 4.2, -5.4 }, Look = { 0, 4.2, 0 }, Fov = 36, Ease = "InOut" }, -- for the look he takes
					{ At = 2.7, Pos = { 0.9, 4.2, -5.2 }, Look = { 0, 4.2, 0 }, Fov = 35, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "I don't even care.",
				CaptionAt = 0.35,
			},
			HAND_BACK,
		},
		Short = {},
	},
	Victory = {
		Shots = {
			{
				Name = "No look",
				Seconds = 1.35,
				From = { Pos = { 1.9, 1.5, -6.8 }, Look = { 0.4, 6.2, 0 }, Fov = 56, Roll = -5 },
				Keys = {
					{ At = 0.5, Pos = { 0.6, 1.7, -6.2 }, Look = { 0.4, 5.4, 0 }, Fov = 51, Roll = -5, Ease = "InOut" },
					{ At = 0.66, Pos = { -0.5, 3.4, -5.6 }, Look = { 0.3, 4.4, 0 }, Fov = 45, Roll = 2, Ease = "Out" },
					{ At = 1.35, Pos = { -1.2, 3.9, -5 }, Look = { 0.3, 4.4, 0 }, Fov = 41, Roll = 3, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "Chat, that was thirty seconds.",
			},
			HAND_BACK,
		},
		Short = {},
	},
}
