--!nonstrict
--[[
	Anna's scenes: camera, timing and words. What happens in each shot is staged in Stage/, following docs/v3/scenes/anna.md.
	Lengths must match Scenes in shared/Characters/Anna.luau (a test checks). In the saddle her head is seven studs up.
	The shape of this table is Types.Scene, by name.
]]
local HAND_BACK = { Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" } -- after a signature cut

return {
	Domain = {
		Shots = {
			{
				Name = "She calls",
				Seconds = 1.25,
				From = { Pos = { -5.6, 2.2, -11 }, Look = { 0, 5, 0 }, Fov = 50, Roll = -4 },
				Keys = {
					{ At = 0.62, Pos = { -3.8, 3.4, -9.4 }, Look = { 0, 6, 0 }, Fov = 46, Roll = -3, Ease = "InOut" },
					{ At = 1.25, Pos = { 2.6, 6, -7 }, Look = { 0.1, 7, 0 }, Fov = 42, Roll = 2, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				WindUp = true,
			},
			{
				Name = "Mown",
				Seconds = 1.2,
				From = { Pos = { -4, 3.4, 47 }, Look = { 6, 4, -40 }, Fov = 58, Roll = -3 },
				To = { Pos = { -2, 6.4, 45 }, Look = { 8, 3, -40 }, Fov = 54, Roll = 0 },
				Stand = {},
				Ease = "Out",
				Out = "Cut",
			},
			{
				Name = "Midnight",
				Seconds = 2.2,
				From = { Pos = { -12, 5, 58 }, Look = { 3, 12, -40 }, Fov = 38, Roll = -2 },
				To = { Pos = { -5.5, 3.4, 60 }, Look = { 3, 11.5, -40 }, Fov = 32, Roll = 0 },
				Stand = { { At = { 0, 0, 8 } } },
				Ease = "InOut",
				Out = "Cut",
				Title = "THE MEADOW",
			},
			{
				Name = "We are up",
				Seconds = 1.7,
				From = { Pos = { -8.4, 7.4, -3.4 }, Look = { 0.4, 6.9, 7.4 }, Fov = 46, Roll = 4 },
				To = { Pos = { -6.6, 7.8, -2.4 }, Look = { 0.2, 7.1, 7.2 }, Fov = 42, Roll = 2 },
				Stand = { { At = { 0, 0, 8 } } },
				Ease = "Out",
				Out = "Cut",
				Caption = "It doesn't get dark here. So nobody has to go home!",
			},
			{
				Name = "Your lane",
				Seconds = 1.25,
				From = { Pos = { 4, 1.7, -2.6 }, Look = { -0.4, 3.4, -20 }, Fov = 54, Roll = -4 },
				To = { Pos = { 3.4, 1.5, -3.4 }, Look = { -0.2, 3.4, -20 }, Fov = 50, Roll = -2 },
				Stand = { false, { At = { 0, 0, -10 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Blend",
				Caption = "Mind the cows.",
			},
			{ Name = "Hand back", Seconds = 0.7, Ease = "InOut", Out = "Blend" },
		},
		Short = {
			{ Shot = 1, Seconds = 1.25 },
			{ Shot = 2, Seconds = 0.7 },
			{ Shot = 3, Seconds = 0.5 },
			{ Shot = 6, Seconds = 0.4 },
		},
	},
	Awakening = {
		Shots = {
			{
				Name = "Her move",
				Seconds = 1.35,
				From = { Pos = { -4.4, 6.2, -8.6 }, Look = { 0.5, 3.9, 0 }, Fov = 40, Roll = 3 },
				To = { Pos = { -3.6, 5.9, -7.8 }, Look = { 0.6, 4.2, 0 }, Fov = 37, Roll = 1 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
				Caption = "Have you looked at this one?",
				CaptionAt = 0.5,
			},
			{
				Name = "A better move",
				Seconds = 1.15,
				From = { Pos = { -1.7, 6.3, -0.6 }, Look = { 0.5, 3.1, -2.7 }, Fov = 44, Roll = -5 },
				To = { Pos = { -0.9, 5.6, -0.6 }, Look = { 0.7, 3.2, -2.5 }, Fov = 38, Roll = -2 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "Full herd",
				Seconds = 1.9,
				From = { Pos = { 4.6, 1.3, -10.6 }, Look = { 0, 6, 0 }, Fov = 54, Roll = 5 },
				Keys = {
					{ At = 0.6, Pos = { 3.8, 1.4, -10 }, Look = { 0, 6.4, 0 }, Fov = 52, Roll = 4, Ease = "Linear" },
					{
						At = 0.85,
						Pos = { 4.4, 1.1, -12.2 },
						Look = { 0.4, 6.2, 1 },
						Fov = 58,
						Roll = -3,
						Ease = "InOut",
					},
					{ At = 1.9, Pos = { 4, 1.4, -11.6 }, Look = { 0.4, 6.1, 1 }, Fov = 54, Roll = -1, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "Oh! That's much better. Thanks, Mum!",
			},
			{ Name = "Hand back", Seconds = 0.4, Ease = "InOut", Out = "Blend" },
		},
		Short = {
			{ Shot = 1, Seconds = 0.5 },
			{ Shot = 2, Seconds = 0.8 },
			{ Shot = 3, Seconds = 1.1 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Finisher = {
		Shots = {
			{
				Name = "Good game",
				Seconds = 1.5,
				From = { Pos = { 6.8, 3, -4.6 }, Look = { 0, 3.8, -1.5 }, Fov = 44, Roll = -3 },
				To = { Pos = { 6, 3.3, -3.8 }, Look = { 0, 3.9, -1.5 }, Fov = 42, Roll = 0 },
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -3.1 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Cut",
				Caption = "Good game!",
			},
			{
				Name = "Behind you",
				Seconds = 1.3,
				From = { Pos = { -4.4, 5.4, 4.6 }, Look = { 0.7, 4.3, -5 }, Fov = 40, Roll = 3 },
				To = { Pos = { -4.6, 4.2, 3.8 }, Look = { 0.4, 4.9, -5 }, Fov = 44, Roll = -3 },
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -3.1 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Cut",
				Caption = "She'd like to say it, too.",
			},
			{
				Name = "She sits",
				Seconds = 1.8,
				From = { Pos = { 9.4, 1.6, -7.4 }, Look = { 0, 4.4, -4.6 }, Fov = 54, Roll = -4 },
				Keys = {
					{
						At = 0.3,
						Pos = { 9.2, 1.5, -7.2 },
						Look = { 0, 3.8, -4.6 },
						Fov = 52,
						Roll = -4,
						Ease = "Linear",
					},
					{ At = 0.8, Pos = { 8.4, 2.6, -6 }, Look = { 0, 3.2, -4 }, Fov = 50, Roll = 2, Ease = "InOut" },
					{
						At = 1.8,
						Pos = { 7.8, 2.7, -5.6 },
						Look = { 0, 3.3, -3.9 },
						Fov = 48,
						Roll = 1,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -3.1 }, Yaw = 180 } },
				Out = "Cut",
				Caption = "Oh. Rosa, no.",
				CaptionAt = 0.7,
			},
			{ Name = "Hand back", Seconds = 0.4, Ease = "InOut", Out = "Blend" },
		},
		Short = {
			{ Shot = 1, Seconds = 0.5 },
			{ Shot = 2, Seconds = 0.6 },
			{ Shot = 3, Seconds = 1.3 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Strike = {
		Shots = {
			{
				Name = "Excuse us",
				Seconds = 1.3,
				From = { Pos = { 9.4, 2.4, -8.6 }, Look = { 0, 4, -2.4 }, Fov = 50, Roll = 4 },
				Keys = {
					{ At = 0.6, Pos = { 8.8, 2.4, -8 }, Look = { 0, 4, -2.4 }, Fov = 47, Roll = 4, Ease = "Linear" },
					{ At = 0.8, Pos = { 9.6, 2, -12 }, Look = { 0, 4, -12 }, Fov = 54, Roll = -4, Ease = "InOut" },
					{ At = 1.3, Pos = { 9.4, 2.4, -14 }, Look = { 0, 3.4, -36 }, Fov = 50, Roll = -3, Ease = "Out" },
				},
				Stand = { { At = { -1.6, 0, 0.6 } }, { At = { 0, 0, -4.6 }, Yaw = 180 } },
				Out = "Cut",
				Caption = "Excuse us!",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Answer = {
		Shots = {
			{
				Name = "Wrong head",
				Seconds = 1.2,
				From = { Pos = { -7.6, 3, -5.4 }, Look = { 0.4, 4, -2.2 }, Fov = 48, Roll = -4 },
				Keys = {
					{
						At = 0.7,
						Pos = { -7, 3.2, -4.9 },
						Look = { 0.4, 4.1, -2.2 },
						Fov = 45,
						Roll = -3,
						Ease = "Linear",
					},
					{
						At = 0.95,
						Pos = { -7.8, 2.8, -4 },
						Look = { 0.2, 3.8, -4.4 },
						Fov = 52,
						Roll = 4,
						Ease = "InOut",
					},
					{
						At = 1.2,
						Pos = { -7.6, 2.9, -4 },
						Look = { 0.2, 3.8, -4.6 },
						Fov = 50,
						Roll = 3,
						Ease = "Linear",
					},
				},
				Stand = { { At = { -0.4, 0, 1.2 } }, { At = { 0, 0, -4.6 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	LastHit = {
		Shots = {
			{
				Name = "Ringing",
				Seconds = 1.35,
				From = { Pos = { 8, 1.8, -8.6 }, Look = { 0, 3.8, -3 }, Fov = 48, Roll = -5 },
				Keys = {
					{
						At = 0.44,
						Pos = { 7.6, 1.8, -8.2 },
						Look = { 0, 3.8, -3 },
						Fov = 46,
						Roll = -5,
						Ease = "Linear",
					},
					{ At = 0.8, Pos = { 4.6, 1.4, -8.6 }, Look = { -0.8, 4.9, 0 }, Fov = 52, Roll = 4, Ease = "InOut" },
					{ At = 1.35, Pos = { 4.2, 1.5, -8.4 }, Look = { -0.8, 5, 0 }, Fov = 49, Roll = 4, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, -1.4 } }, { At = { 0, 0, -4.6 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Entrance = {
		Shots = {
			{
				Name = "Hi",
				Seconds = 1.45,
				From = { Pos = { -0.6, 3, -9 }, Look = { 0.2, 3.9, 0 }, Fov = 50, Roll = 3 },
				Keys = {
					{ At = 0.7, Pos = { -0.3, 3.4, -8.4 }, Look = { 0.2, 4.1, 0 }, Fov = 46, Roll = 1, Ease = "InOut" },
					{
						At = 1.45,
						Pos = { -0.6, 3.6, -9 },
						Look = { 0.4, 4.1, 0 },
						Fov = 48,
						Roll = -3,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "Hi! She wants to say hi, too.",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Victory = {
		Shots = {
			{
				Name = "Good game",
				Seconds = 1.45,
				From = { Pos = { 1.6, 2.2, -9.4 }, Look = { -1, 4, 0 }, Fov = 50, Roll = -4 },
				Keys = {
					{ At = 0.6, Pos = { 0.8, 2.7, -8.6 }, Look = { -1, 4.4, 0 }, Fov = 47, Roll = -2, Ease = "InOut" },
					{ At = 1.45, Pos = { 0.2, 3, -8 }, Look = { -1.1, 4.5, 0 }, Fov = 45, Roll = 1, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "That was so much fun. Again?",
			},
			HAND_BACK,
		},
		Short = {},
	},
}
