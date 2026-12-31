--!nonstrict
--[[
	Pigeon's scenes: camera, timing and words. What happens in each shot is staged in Stage/, following
	docs/v3/scenes/pigeon.md. Lengths must match Scenes in shared/Characters/Pigeon.luau (a test checks).
	The shape of this table is Types.Scene, by name.
]]
local HAND_BACK = { Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" } -- after a signature cut

return {
	Domain = {
		Shots = {
			{
				Name = "One crumb",
				Seconds = 1.25,
				From = { Pos = { -4.6, 1, -6.6 }, Look = { 0, 2.6, -1 }, Fov = 46, Roll = -3 },
				Keys = {
					{ At = 0.6, Pos = { -4.2, 1, -6 }, Look = { 0, 2.6, -1 }, Fov = 42, Roll = -2, Ease = "Linear" },
					{ At = 0.8, Pos = { -4.2, 1.2, -6.4 }, Look = { 0, 4.3, 0 }, Fov = 50, Roll = 4, Ease = "InOut" },
					{ At = 1.25, Pos = { -4.4, 1.1, -6.8 }, Look = { 0, 4.6, 0 }, Fov = 50, Roll = 5, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				WindUp = true,
			},
			{
				Name = "It was a small one",
				Seconds = 1,
				From = { Pos = { 1.6, 0.8, 7.4 }, Look = { 0, 14, -12 }, Fov = 72, Roll = 3 },
				To = { Pos = { 1.4, 0.8, 8.4 }, Look = { 0, 9, -12 }, Fov = 66, Roll = -2 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "The park",
				Seconds = 2.3,
				From = { Pos = { -11, 1.6, 30 }, Look = { 4, 15, -40 }, Fov = 64, Roll = 0 },
				To = { Pos = { -9, 7, 30 }, Look = { 4, 24, -40 }, Fov = 66, Roll = 0 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
				Title = "THE PARK",
			},
			{
				Name = "Two hundred eyes",
				Seconds = 1.6,
				From = { Pos = { 3.4, 3, -12.6 }, Look = { -0.4, 3.8, 0 }, Fov = 50, Roll = -3 },
				Keys = {
					{
						At = 0.7,
						Pos = { 2.8, 3.2, -10.6 },
						Look = { -0.3, 4, 0 },
						Fov = 46,
						Roll = -3,
						Ease = "Linear",
					},
					{ At = 1, Pos = { 1.9, 3.8, -6.8 }, Look = { -0.2, 4.4, 0 }, Fov = 40, Roll = 2, Ease = "InOut" },
					{
						At = 1.6,
						Pos = { 1.8, 3.9, -6.4 },
						Look = { -0.2, 4.4, 0 },
						Fov = 38,
						Roll = 2,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "Coo. (Welcome to my office.)",
			},
			{
				Name = "You have the bread",
				Seconds = 1.5,
				From = { Pos = { 2.8, 1.6, -9 }, Look = { -0.3, 4, -16 }, Fov = 56, Roll = -4 },
				To = { Pos = { 3.6, 2.2, -7 }, Look = { -0.4, 4.6, -18 }, Fov = 60, Roll = -2 },
				Stand = { false, { At = { 0, 0, -16 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Blend",
				OnVictim = true,
				Caption = "Somebody has the bread. Everybody knows who.",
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
				Name = "One coo",
				Seconds = 1.4,
				From = { Pos = { 4.6, 4, -4.8 }, Look = { 0, 4.1, -0.2 }, Fov = 42, Roll = 3 },
				To = { Pos = { 3.7, 4.3, -3.9 }, Look = { 0, 4.3, -0.2 }, Fov = 38, Roll = 1 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "On the wire",
				Seconds = 1.5,
				From = { Pos = { -11, 13.6, -9 }, Look = { -5, 15.6, -26 }, Fov = 50, Roll = -2 },
				Keys = {
					{ At = 0.9, Pos = { 2, 13.6, -9 }, Look = { 4, 15.6, -26 }, Fov = 50, Roll = -1, Ease = "InOut" },
					{ At = 1.5, Pos = { 3, 13, -10 }, Look = { 4, 17, -26 }, Fov = 56, Roll = 4, Ease = "Out" },
				},
				Stand = {},
				Out = "Cut",
			},
			{
				Name = "The flock",
				Seconds = 1.1,
				From = { Pos = { -2, 1.2, -9.4 }, Look = { 0.3, 5.2, 0 }, Fov = 54, Roll = -5 },
				To = { Pos = { -1.6, 1.4, -8.2 }, Look = { 0.3, 5.4, 0 }, Fov = 50, Roll = -4 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "Out",
				Out = "Cut",
				Caption = "Coo. (Brothers. Sisters. There is bread.)",
			},
			{ Name = "Hand back", Seconds = 0.4, Ease = "InOut", Out = "Blend" },
		},
		Short = {
			{ Shot = 1, Seconds = 0.5 },
			{ Shot = 2, Seconds = 0.9 },
			{ Shot = 3, Seconds = 1 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Finisher = {
		Shots = {
			{
				Name = "There is a crumb",
				Seconds = 1.1,
				From = { Pos = { 13, 4.9, -7 }, Look = { 0, 2.5, -8.6 }, Fov = 52, Roll = 3 },
				To = { Pos = { 12.2, 4.4, -6.6 }, Look = { 0, 2.4, -8.2 }, Fov = 50, Roll = 2 },
				Stand = { { At = { 0, 0, -1.2 } }, { At = { 0, 0, -16.4 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "The only move it knows",
				Seconds = 1.5,
				From = { Pos = { 2.5, 2.1, -15.6 }, Look = { 0.6, 1.9, -4 }, Fov = 46, Roll = -3 },
				Keys = {
					{
						At = 0.3,
						Pos = { 2.4, 2, -15.5 },
						Look = { 0.6, 1.8, -4 },
						Fov = 45,
						Roll = -3,
						Ease = "Linear",
					},
					{
						At = 0.75,
						Pos = { 1.9, 2.8, -18.4 },
						Look = { 1.7, 1.6, -12 },
						Fov = 46,
						Roll = 2,
						Ease = "InOut",
					},
					{
						At = 1.5,
						Pos = { 1.9, 2.7, -18 },
						Look = { 1.8, 1.6, -12 },
						Fov = 43,
						Roll = 2,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, -1.2 } } },
				Out = "Cut",
			},
			{
				Name = "It looks at you",
				Seconds = 1.8,
				From = { Pos = { -0.6, 4.7, -5.5 }, Look = { 0.35, 4.85, -1.4 }, Fov = 43, Roll = 0 },
				Keys = {
					{
						At = 0.75,
						Pos = { -0.5, 4.7, -5.2 },
						Look = { 0.35, 4.85, -1.4 },
						Fov = 39,
						Roll = 0,
						Ease = "Linear",
					},
					{ At = 0.76, Pos = { -7.6, 2, 7.4 }, Look = { 0.4, 3.8, -8 }, Fov = 52, Roll = -4, Ease = "Hold" },
					{ At = 1.8, Pos = { -6.8, 2, 8.6 }, Look = { 0.2, 3.8, -5 }, Fov = 50, Roll = -2, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, -1.2 } }, { At = { 0, 0, -16.4 }, Yaw = 180 } },
				Out = "Cut",
				Caption = "Coo.",
			},
			{ Name = "Hand back", Seconds = 0.4, Ease = "InOut", Out = "Blend" },
		},
		Short = {
			{ Shot = 1, Seconds = 0.5 },
			{ Shot = 2, Seconds = 0.8 },
			{ Shot = 3, Seconds = 1.3 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Strike = {
		Shots = {
			{
				Name = "All thirty-two",
				Seconds = 1.3,
				From = { Pos = { 7.6, 1.7, -16.4 }, Look = { 0, 4, -4 }, Fov = 50, Roll = -4 },
				Keys = {
					{ At = 0.5, Pos = { 7.2, 1.7, -16 }, Look = { 0, 4, -4 }, Fov = 47, Roll = -4, Ease = "Linear" },
					{ At = 0.8, Pos = { 8.8, 2, -18.6 }, Look = { 0, 4.2, -7 }, Fov = 54, Roll = 4, Ease = "Out" },
					{ At = 1.3, Pos = { 9, 2.1, -19 }, Look = { 0, 4.2, -7.6 }, Fov = 51, Roll = 3, Ease = "Linear" },
				},
				Stand = {},
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Answer = {
		Shots = {
			{
				Name = "Chest out",
				Seconds = 1.15,
				From = { Pos = { 6.4, 2.6, -5 }, Look = { 0, 4, -2.4 }, Fov = 46, Roll = 4 },
				Keys = {
					{ At = 0.4, Pos = { 6.1, 2.7, -4.8 }, Look = { 0, 4, -2.2 }, Fov = 44, Roll = 4, Ease = "Linear" },
					{ At = 0.55, Pos = { 5.2, 3.5, -4.4 }, Look = { 0, 4.2, -1 }, Fov = 42, Roll = -3, Ease = "InOut" },
					{
						At = 1.15,
						Pos = { 4.8, 3.7, -4.2 },
						Look = { 0, 4.3, -0.8 },
						Fov = 39,
						Roll = -3,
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
				Name = "Everything it weighs",
				Seconds = 1.35,
				From = { Pos = { 11, 1.4, -8.4 }, Look = { 0, 5.4, -3.6 }, Fov = 56, Roll = -4 },
				Keys = {
					{
						At = 0.5,
						Pos = { 10.6, 1.4, -8.2 },
						Look = { 0, 5.6, -3.6 },
						Fov = 54,
						Roll = -4,
						Ease = "Linear",
					},
					{ At = 0.72, Pos = { 9, 1.8, -8 }, Look = { -0.6, 2.7, -4 }, Fov = 48, Roll = 4, Ease = "In" },
					{
						At = 1.35,
						Pos = { 8.4, 2, -7.8 },
						Look = { -0.6, 2.8, -4 },
						Fov = 45,
						Roll = 3,
						Ease = "Linear",
					},
				},
				Stand = {},
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Entrance = {
		Shots = {
			{
				Name = "Somebody was standing there",
				Seconds = 1.35,
				From = { Pos = { -3.4, 1, -9 }, Look = { 0.3, 6, 0 }, Fov = 54, Roll = 5 },
				Keys = {
					{ At = 0.4, Pos = { -3.1, 1.1, -8.4 }, Look = { 0.3, 3.4, 0 }, Fov = 52, Roll = 3, Ease = "In" },
					{ At = 0.75, Pos = { -2.4, 2.4, -7.2 }, Look = { 0.2, 4, 0 }, Fov = 46, Roll = -2, Ease = "InOut" },
					{
						At = 1.35,
						Pos = { -2.2, 2.7, -6.8 },
						Look = { 0.2, 4.1, 0 },
						Fov = 43,
						Roll = -2,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "Coo. (Good morning. I have won.)",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Victory = {
		Shots = {
			{
				Name = "Let the record show",
				Seconds = 1.35,
				From = { Pos = { 3.4, 1.8, -8.4 }, Look = { -0.2, 4.2, 0 }, Fov = 50, Roll = -4 },
				Keys = {
					{
						At = 0.6,
						Pos = { 2.9, 2.3, -7.4 },
						Look = { -0.1, 4.2, 0 },
						Fov = 47,
						Roll = -3,
						Ease = "InOut",
					},
					{
						At = 1.35,
						Pos = { 2.5, 2.6, -6.9 },
						Look = { -0.1, 4.3, 0 },
						Fov = 44,
						Roll = -2,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "Coo. (As I said at the beginning.)",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Defeat = {
		Shots = {
			{
				Name = "A historic victory",
				Seconds = 3.45,
				From = { Pos = { 1.4, 3, -9.6 }, Look = { 0.6, 3.6, 0 }, Fov = 44 },
				Keys = {
					{ At = 1.1, Pos = { 1.2, 3.2, -9 }, Look = { 0.6, 3.7, 0 }, Fov = 43, Ease = "Linear" },
					{ At = 1.7, Pos = { 0.4, 3.6, -7.8 }, Look = { 0.3, 4, 0 }, Fov = 42, Ease = "InOut" },
					{ At = 3.45, Pos = { 0.2, 3.7, -7.4 }, Look = { 0.2, 4, 0 }, Fov = 40, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "Coo. (A clear victory, and frankly a historic one.)",
				CaptionAt = 1.5,
			},
			HAND_BACK,
		},
		Short = {},
	},
}
