--!nonstrict
--[[
	Gukesh's scenes: camera, timing and words. What happens in each shot is staged in Stage/, following
	docs/v3/scenes/gukesh.md. Lengths must match Scenes in shared/Characters/Gukesh.luau (a test checks).
	The shape of this table is Types.Scene, by name.
]]
local HAND_BACK = { Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" } -- after a signature cut

return {
	Domain = {
		Shots = {
			{
				Name = "Eyes closed",
				Seconds = 1.25,
				From = { Pos = { 1.5, 3.9, -6.6 }, Look = { 0, 4.3, 0 }, Fov = 44, Roll = 2 },
				To = { Pos = { 0.9, 4.1, -4.9 }, Look = { 0, 4.5, 0 }, Fov = 38, Roll = 0 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
				WindUp = true,
			},
			{
				Name = "Down the steps",
				Seconds = 1.1,
				From = { Pos = { 6, 58, 8 }, Look = { 0, 0, -1 }, Fov = 66, Roll = 34 },
				To = { Pos = { 1, 15, 2 }, Look = { 0, 0, -0.5 }, Fov = 74, Roll = 4 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "The court",
				Seconds = 2.3,
				From = { Pos = { -34, 3.4, 40 }, Look = { 6, 12, -40 }, Fov = 66, Roll = 0 },
				To = { Pos = { -28, 6.4, 41 }, Look = { 5, 13, -40 }, Fov = 64, Roll = 0 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
				Title = "THE FIRST BOARD",
			},
			{
				Name = "The four arms",
				Seconds = 1.6,
				From = { Pos = { -9, 3.2, -2 }, Look = { -12, 12, -46 }, Fov = 58, Roll = -3 },
				To = { Pos = { 7, 3.6, 2 }, Look = { 7, 11, -46 }, Fov = 62, Roll = 1 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
				Caption = "This is where the game began.",
			},
			{
				Name = "Your square",
				Seconds = 1.6,
				From = { Pos = { 4.6, 1.5, -5.4 }, Look = { -0.6, 6.2, -18 }, Fov = 60, Roll = -4 },
				To = { Pos = { 3.6, 1.3, -4.4 }, Look = { -0.4, 9.4, -20 }, Fov = 64, Roll = -2 },
				Stand = { false, { At = { 0, 0, -16 } } },
				Ease = "InOut",
				Out = "Blend",
				Caption = "Foot, horse, elephant, chariot. Always in this order.",
			},
			{ Name = "Hand back", Seconds = 0.75, Ease = "InOut", Out = "Blend" },
		},
		Short = {
			{ Shot = 1, Seconds = 1.25 },
			{ Shot = 2, Seconds = 0.4 },
			{ Shot = 3, Seconds = 0.8 },
			{ Shot = 6, Seconds = 0.4 },
		},
	},
	Awakening = {
		Shots = {
			{
				Name = "The last row",
				Seconds = 1.5,
				From = { Pos = { 1.6, 2.2, 7.4 }, Look = { 0, 3, -14 }, Fov = 46, Roll = 0 },
				To = { Pos = { 1.1, 2.1, 5.8 }, Look = { 0, 2.9, -14 }, Fov = 43, Roll = 0 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "The same shadow",
				Seconds = 1.3,
				From = { Pos = { -8.6, 1.1, 6.2 }, Look = { 0.4, 2.6, -4 }, Fov = 50, Roll = -3 },
				To = { Pos = { -7.4, 1.3, 7.4 }, Look = { 0.2, 3.4, -2 }, Fov = 50, Roll = -2 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "Eyes open",
				Seconds = 1.6,
				From = { Pos = { 0.5, 4.3, -4.7 }, Look = { 0, 4.5, 0 }, Fov = 36, Roll = 0 },
				Keys = {
					{ At = 0.55, Pos = { 0.4, 4.3, -4.4 }, Look = { 0, 4.5, 0 }, Fov = 34, Roll = 0, Ease = "Linear" },
					{ At = 0.8, Pos = { 1.6, 2.6, -7.8 }, Look = { 0, 3.7, 0 }, Fov = 50, Roll = 3, Ease = "Out" },
					{ At = 1.6, Pos = { 1.4, 2.5, -7.3 }, Look = { 0, 3.8, 0 }, Fov = 48, Roll = 2, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "I said I'd bring it back.",
			},
			{ Name = "Hand back", Seconds = 0.4, Ease = "InOut", Out = "Blend" },
		},
		Short = {
			{ Shot = 1, Seconds = 0.6 },
			{ Shot = 2, Seconds = 0.7 },
			{ Shot = 3, Seconds = 1.1 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Finisher = {
		Shots = {
			{
				Name = "Every line",
				Seconds = 1.7,
				From = { Pos = { 8.4, 3.2, 5.4 }, Look = { -0.8, 3.8, -8 }, Fov = 54, Roll = 3 },
				To = { Pos = { 6.8, 3, 4.6 }, Look = { -0.8, 3.8, -8 }, Fov = 50, Roll = 1 },
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -14 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "One quiet move",
				Seconds = 1.3,
				From = { Pos = { 1.9, 4.1, -4.4 }, Look = { 0.2, 2.8, -1.6 }, Fov = 40, Roll = -2 },
				To = { Pos = { 1.6, 3.7, -4 }, Look = { 0.2, 2.7, -1.6 }, Fov = 37, Roll = -1 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
				Caption = "One quiet move.",
			},
			{
				Name = "And back on its square",
				Seconds = 1.4,
				From = { Pos = { -7.4, 2.2, 5.6 }, Look = { 0.4, 3.6, -8 }, Fov = 54, Roll = -3 },
				Keys = {
					{
						At = 0.25,
						Pos = { -7.3, 2.2, 5.5 },
						Look = { 0.4, 3.6, -8 },
						Fov = 54,
						Roll = -3,
						Ease = "Linear",
					},
					{ At = 0.5, Pos = { -7.8, 2.4, 6 }, Look = { 0.3, 4.6, -9 }, Fov = 58, Roll = 1, Ease = "Out" },
					{ At = 1.4, Pos = { -6.6, 2.6, 5 }, Look = { 0.2, 3.8, -6 }, Fov = 52, Roll = 0, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -14 }, Yaw = 180 } },
				Out = "Cut",
			},
			{ Name = "Hand back", Seconds = 0.4, Ease = "InOut", Out = "Blend" },
		},
		Short = {
			{ Shot = 1, Seconds = 0.7 },
			{ Shot = 2, Seconds = 0.7 },
			{ Shot = 3, Seconds = 1 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Strike = {
		Shots = {
			{
				Name = "The seventh move",
				Seconds = 1.3,
				From = { Pos = { 8.6, 3, -1.2 }, Look = { 0, 4, -2.8 }, Fov = 44, Roll = 3 },
				Keys = {
					{ At = 0.6, Pos = { 7.8, 3, -1 }, Look = { 0, 4.1, -2.8 }, Fov = 41, Roll = 2, Ease = "InOut" },
					{ At = 0.8, Pos = { 9.4, 2.2, -0.6 }, Look = { 0, 4, -4.6 }, Fov = 54, Roll = -4, Ease = "Out" },
					{ At = 1.3, Pos = { 9.6, 2.3, -0.4 }, Look = { 0, 4, -5.2 }, Fov = 52, Roll = -3, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -5 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Answer = {
		Shots = {
			{
				Name = "Already there",
				Seconds = 1.25,
				From = { Pos = { -7.2, 3.7, -4.4 }, Look = { 0, 4.1, -2 }, Fov = 44, Roll = -3 },
				Keys = {
					{
						At = 0.45,
						Pos = { -6.8, 3.7, -4.2 },
						Look = { 0, 4.2, -1.9 },
						Fov = 42,
						Roll = -3,
						Ease = "Linear",
					},
					{ At = 0.62, Pos = { -3.4, 4.1, -5 }, Look = { 0, 4.5, 0 }, Fov = 38, Roll = 2, Ease = "InOut" },
					{ At = 1.25, Pos = { -3.1, 4.2, -4.8 }, Look = { 0, 4.5, 0 }, Fov = 36, Roll = 2, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -4.8 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	LastHit = {
		Shots = {
			{
				Name = "The king lies down",
				Seconds = 1.35,
				From = { Pos = { -7.6, 1.6, -4 }, Look = { 0, 3.6, -3.4 }, Fov = 48, Roll = 3 },
				Keys = {
					{ At = 0.55, Pos = { -7, 1.6, -4 }, Look = { 0, 3.7, -3.4 }, Fov = 46, Roll = 3, Ease = "Linear" },
					{
						At = 0.8,
						Pos = { -4.6, 3.6, -5.2 },
						Look = { 0.1, 3.3, -1.3 },
						Fov = 46,
						Roll = -2,
						Ease = "InOut",
					},
					{
						At = 1.35,
						Pos = { -3.9, 3.7, -4.9 },
						Look = { 0.2, 3.1, -1.4 },
						Fov = 42,
						Roll = -2,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -5 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Entrance = {
		Shots = {
			{
				Name = "He was here already",
				Seconds = 1.35,
				From = { Pos = { 3.4, 4.4, -7.6 }, Look = { 0, 3.1, 0 }, Fov = 44, Roll = 3 },
				Keys = {
					{ At = 0.7, Pos = { 2.4, 4.3, -6.2 }, Look = { 0, 3.3, 0 }, Fov = 42, Roll = 2, Ease = "InOut" },
					{ At = 1.35, Pos = { 1.5, 4.1, -5.2 }, Look = { 0, 4.4, 0 }, Fov = 40, Roll = 0, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "I'm ready. Take your time.",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Victory = {
		Shots = {
			{
				Name = "The last knight",
				Seconds = 1.45,
				From = { Pos = { -2.6, 4.1, -5.6 }, Look = { 0, 4.1, 0 }, Fov = 42, Roll = 2 },
				Keys = {
					{ At = 0.5, Pos = { -2.5, 4.1, -5.4 }, Look = { 0, 4.1, 0 }, Fov = 41, Roll = 2, Ease = "Linear" },
					{
						At = 0.75,
						Pos = { -2.6, 4.3, -5.2 },
						Look = { 0, 3.3, -1.3 },
						Fov = 44,
						Roll = -1,
						Ease = "InOut",
					},
					{
						At = 1.45,
						Pos = { -2.2, 4.2, -4.8 },
						Look = { 0, 3.2, -1.4 },
						Fov = 41,
						Roll = -1,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "Every piece back on its square.",
			},
			HAND_BACK,
		},
		Short = {},
	},
}
