--!nonstrict
--[[
	Tal's scenes: camera, timing and words. What happens in each shot is staged in Stage/, following
	docs/v3/scenes/tal.md. Lengths must match Scenes in shared/Characters/Tal.luau (a test checks).
	The shape of this table is Types.Scene, by name.
]]
local HAND_BACK = { Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" } -- after a signature cut

return {
	Domain = {
		Shots = {
			{
				Name = "What's in the cape",
				Seconds = 1.25,
				From = { Pos = { 1.3, 3.4, -8.6 }, Look = { 0, 3.3, 0 }, Fov = 46, Roll = 2 },
				To = { Pos = { 0.4, 3.5, -7.2 }, Look = { 0, 3.4, 0 }, Fov = 43, Roll = 0 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
				WindUp = true,
			},
			{
				Name = "Lights out",
				Seconds = 1.5,
				From = { Pos = { 2.6, 1.5, -8.4 }, Look = { 0.6, 5.2, 0 }, Fov = 54, Roll = -3 },
				To = { Pos = { 2.2, 1.4, -7.8 }, Look = { 0.7, 5.8, 0 }, Fov = 56, Roll = 0 },
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -16 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "Two and two",
				Seconds = 2.7,
				From = { Pos = { -7, 2, 13 }, Look = { 1, 10, -30 }, Fov = 58, Roll = 0 },
				To = { Pos = { -13, 2.8, 27 }, Look = { 1, 15, -30 }, Fov = 68, Roll = 0 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
				Title = "THE DEEP DARK FOREST",
				TitleAt = 0.6,
			},
			{
				Name = "Count again",
				Seconds = 2.35,
				From = { Pos = { 3.4, 3.4, -7.8 }, Look = { -0.2, 4.9, -16 }, Fov = 54, Roll = -3 },
				To = { Pos = { 2.6, 3.2, -8.8 }, Look = { -0.1, 4.9, -16 }, Fov = 52, Roll = -1 },
				Stand = { false, { At = { 0, 0, -16 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Blend",
				OnVictim = true,
				Caption = "Mind the trees. Two and two are five in here.",
			},
			{ Name = "Hand back", Seconds = 0.8, Ease = "InOut", Out = "Blend" },
		},
		Short = {
			{ Shot = 1, Seconds = 1.25 },
			{ Shot = 2, Seconds = 0.35 },
			{ Shot = 3, Seconds = 0.85 },
			{ Shot = 5, Seconds = 0.4 },
		},
	},
	Awakening = {
		Shots = {
			{
				Name = "One piece left",
				Seconds = 1.5,
				From = { Pos = { 1.9, 2.4, 6.6 }, Look = { 0, 1.7, -4 }, Fov = 44, Roll = 0 },
				To = { Pos = { 1.4, 1.9, 4.9 }, Look = { 0, 1.7, -4 }, Fov = 42, Roll = 0 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "He laughs",
				Seconds = 1.2,
				From = { Pos = { 0.6, 5.7, -5.4 }, Look = { 0, 4.1, 0 }, Fov = 40, Roll = -2 },
				To = { Pos = { 0.4, 5.6, -4.7 }, Look = { 0, 4.1, 0 }, Fov = 38, Roll = 0 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "One bright year",
				Seconds = 1.5,
				From = { Pos = { 1.2, 2.2, -5.4 }, Look = { 0, 3.8, 0 }, Fov = 44, Roll = 3 },
				Keys = {
					{ At = 0.5, Pos = { 2.3, 1.5, -9.4 }, Look = { 0, 4.1, 0 }, Fov = 54, Roll = -2, Ease = "Out" },
					{ At = 1.5, Pos = { 2.1, 1.6, -8.9 }, Look = { 0, 4.1, 0 }, Fov = 52, Roll = -1, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "One bright year. Watch closely.",
			},
			{ Name = "Hand back", Seconds = 0.4, Ease = "InOut", Out = "Blend" },
		},
		Short = {
			{ Shot = 1, Seconds = 0.8 },
			{ Shot = 3, Seconds = 1.6 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Finisher = {
		Shots = {
			{
				Name = "Please, take it",
				Seconds = 1.6,
				From = { Pos = { 7.4, 3.4, -1.6 }, Look = { 0, 3.5, -3 }, Fov = 46, Roll = 2 },
				To = { Pos = { 6.5, 3.4, -1.9 }, Look = { 0, 3.6, -3 }, Fov = 43, Roll = 1 },
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -6 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "They came along",
				Seconds = 1.6,
				From = { Pos = { -1.6, 2.6, -1.2 }, Look = { 0.2, 4, -6 }, Fov = 48, Roll = 0 },
				To = { Pos = { -2, 1.8, 0.8 }, Look = { 0.3, 6.6, -8 }, Fov = 58, Roll = 0 },
				Stand = { false, { At = { 0, 0, -6 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "Taken",
				Seconds = 1.3,
				From = { Pos = { 6.2, 1.9, 6.6 }, Look = { -0.4, 5, -5 }, Fov = 56, Roll = -2 },
				Keys = {
					{
						At = 0.35,
						Pos = { 6.2, 1.9, 6.6 },
						Look = { -0.4, 5, -5 },
						Fov = 56,
						Roll = -2,
						Ease = "Linear",
					},
					{ At = 0.55, Pos = { 6.8, 1.8, 7.4 }, Look = { -0.4, 4.4, -4 }, Fov = 60, Roll = 2, Ease = "Out" },
					{ At = 1.3, Pos = { 5.8, 2, 6.6 }, Look = { -0.2, 3.8, -2 }, Fov = 52, Roll = 0, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 }, Yaw = 180 }, { At = { 0, 0, -6 }, Yaw = 180 } },
				Out = "Cut",
				Caption = "You took everything. Thank you.",
				CaptionAt = 0.5,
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
	Strike = {
		Shots = {
			{
				Name = "After you, madam",
				Seconds = 1.3,
				From = { Pos = { 8.2, 2.6, 0.6 }, Look = { 0, 3.6, -2 }, Fov = 46, Roll = 3 },
				Keys = {
					{ At = 0.55, Pos = { 7.6, 2.6, 0.2 }, Look = { 0, 3.7, -2 }, Fov = 43, Roll = 2, Ease = "InOut" },
					{ At = 0.75, Pos = { 9, 2, -1.4 }, Look = { 0, 4, -4.4 }, Fov = 56, Roll = -4, Ease = "Out" },
					{ At = 1.3, Pos = { 9.2, 2.1, -1.8 }, Look = { 0, 4.1, -5 }, Fov = 54, Roll = -3, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -6 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Answer = {
		Shots = {
			{
				Name = "Nobody in it",
				Seconds = 1.2,
				From = { Pos = { -7, 3.4, -4.4 }, Look = { 0, 3.8, -2.2 }, Fov = 46, Roll = -3 },
				Keys = {
					{
						At = 0.4,
						Pos = { -6.7, 3.4, -4.2 },
						Look = { 0, 3.8, -2.2 },
						Fov = 44,
						Roll = -3,
						Ease = "Linear",
					},
					{
						At = 0.65,
						Pos = { -5.2, 3.8, -6.4 },
						Look = { 0.4, 4.1, 0 },
						Fov = 44,
						Roll = 2,
						Ease = "InOut",
					},
					{
						At = 1.2,
						Pos = { -4.8, 3.9, -6.2 },
						Look = { 0.4, 4.2, 0 },
						Fov = 42,
						Roll = 2,
						Ease = "Linear",
					},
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
				Name = "The last one comes home",
				Seconds = 1.35,
				From = { Pos = { -2.2, 4, -6.6 }, Look = { 0.3, 4.4, 0 }, Fov = 44, Roll = 2 },
				Keys = {
					{ At = 0.6, Pos = { -2, 4.1, -6.3 }, Look = { 0.3, 4.4, 0 }, Fov = 42, Roll = 2, Ease = "Linear" },
					{ At = 0.85, Pos = { 4.6, 2.2, 5.8 }, Look = { 0, 3.6, -3 }, Fov = 52, Roll = -2, Ease = "Hold" },
					{ At = 1.35, Pos = { 4.3, 2.2, 5.4 }, Look = { 0, 3.5, -3 }, Fov = 50, Roll = -2, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -6 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Entrance = {
		Shots = {
			{
				Name = "Good evening",
				Seconds = 1.45,
				From = { Pos = { -3.6, 2.6, -8 }, Look = { 0, 3, 0 }, Fov = 46, Roll = -3 },
				Keys = {
					{ At = 0.6, Pos = { -2.6, 2.8, -7 }, Look = { 0, 3.2, 0 }, Fov = 44, Roll = -2, Ease = "InOut" },
					{ At = 1.45, Pos = { -1.6, 3.7, -5.8 }, Look = { 0, 4, 0 }, Fov = 42, Roll = 0, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "Good evening. Would you like a rook?",
				CaptionAt = 0.45,
			},
			HAND_BACK,
		},
		Short = {},
	},
	Victory = {
		Shots = {
			{
				Name = "It doesn't come down",
				Seconds = 1.45,
				From = { Pos = { 3, 2.4, -6.8 }, Look = { 0, 3.4, 0 }, Fov = 46, Roll = 2 },
				Keys = {
					{ At = 0.55, Pos = { 2.7, 2.3, -6.4 }, Look = { 0, 5, 0 }, Fov = 48, Roll = 1, Ease = "InOut" },
					{ At = 1.45, Pos = { 2.1, 2.5, -5.9 }, Look = { 0, 4, 0 }, Fov = 44, Roll = 0, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "It wasn't correct. It was only beautiful.",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Defeat = {
		Shots = {
			{
				Name = "One year with it",
				Seconds = 1.7,
				From = { Pos = { -3.9, 5.7, -5.3 }, Look = { 0, 4.1, -0.4 }, Fov = 42, Roll = -2 },
				To = { Pos = { -3.5, 5.7, -4.9 }, Look = { 0, 4.2, -0.4 }, Fov = 40, Roll = -1 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "The youngest former one",
				Seconds = 1.55,
				From = { Pos = { 1.4, 4, -5 }, Look = { 0, 4.4, 0 }, Fov = 40, Roll = 1 },
				To = { Pos = { 1, 4.1, -4.6 }, Look = { 0, 4.5, 0 }, Fov = 38, Roll = 0 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
				Caption = "The youngest former champion there has ever been!",
			},
			HAND_BACK,
		},
		Short = {},
	},
}
