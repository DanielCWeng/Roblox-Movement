--!nonstrict
--[[
	The sisters' scenes: camera, timing and words. What happens in each shot is staged in Stage/, following
	docs/v3/scenes/botez.md. Lengths must match Scenes in shared/Characters/Botez.luau (a test checks).
	Whoever is steered stands at the origin and looks to -z; the other one stands to the right of her, at x = 2.6.
	The shape of this table is Types.Scene, by name.
]]
local HAND_BACK = { Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" } -- after a signature cut

return {
	Domain = {
		Shots = {
			{
				Name = "One clap",
				Seconds = 1.25,
				From = { Pos = { -1.6, 2.6, -8.4 }, Look = { 1.3, 3.8, 0 }, Fov = 48, Roll = -3 },
				Keys = {
					{ At = 0.7, Pos = { -0.8, 2.8, -7.4 }, Look = { 1.3, 4, 0 }, Fov = 44, Roll = -2, Ease = "InOut" },
					{ At = 1.25, Pos = { 1.3, 3.9, -4.4 }, Look = { 1.3, 4.3, 0 }, Fov = 40, Roll = 3, Ease = "In" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				WindUp = true,
			},
			{
				Name = "On air",
				Seconds = 1.2,
				From = { Pos = { -1.6, 11.8, -10 }, Look = { 0, 13.4, -20 }, Fov = 42, Roll = -5 },
				To = { Pos = { 0.6, 12.2, -8 }, Look = { 0, 13.4, -20 }, Fov = 50, Roll = 1 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "The set",
				Seconds = 2.2,
				From = { Pos = { -25, 9, 27 }, Look = { 4, 8, -12 }, Fov = 64, Roll = -2 },
				To = { Pos = { -15, 5.4, 25 }, Look = { 3, 9.4, -14 }, Fov = 60, Roll = 0 },
				Stand = { { At = { -1.3, 0, 8 } } },
				Ease = "InOut",
				Out = "Cut",
				Title = "WE ARE LIVE",
			},
			{
				Name = "Hi chat",
				Seconds = 1.7,
				From = { Pos = { -2.4, 2.4, 0.4 }, Look = { 0.1, 4, 8 }, Fov = 48, Roll = 4 },
				To = { Pos = { -1.2, 3, 1.4 }, Look = { 0, 4.2, 8 }, Fov = 44, Roll = 2 },
				Stand = { { At = { -1.3, 0, 8 } } },
				Ease = "Out",
				Out = "Cut",
				Caption = "Hi chat!",
			},
			{
				Name = "Our guest",
				Seconds = 1.5,
				From = { Pos = { 3.4, 2.2, -6.6 }, Look = { -0.4, 5.4, -19 }, Fov = 56, Roll = -4 },
				To = { Pos = { 2.8, 1.8, -5.6 }, Look = { -0.4, 7.4, -20 }, Fov = 60, Roll = -2 },
				Stand = { false, { At = { 0, 0, -10 } } },
				Ease = "InOut",
				Out = "Blend",
				Caption = "Say hi. You're on.",
			},
			{ Name = "Hand back", Seconds = 0.7, Ease = "InOut", Out = "Blend" },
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
				Name = "Me first",
				Seconds = 1.4,
				From = { Pos = { -3, 2.3, -7.4 }, Look = { 0.6, 3.6, 0 }, Fov = 48, Roll = 3 },
				To = { Pos = { -2, 2.6, -7 }, Look = { 1, 3.8, 0 }, Fov = 46, Roll = 1 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "No, me",
				Seconds = 1.3,
				From = { Pos = { 1.3, 3.6, -5.2 }, Look = { 1.3, 4, 0 }, Fov = 46, Roll = -3 },
				To = { Pos = { 1.3, 3.8, -4.6 }, Look = { 1.3, 4.1, 0 }, Fov = 42, Roll = -1 },
				Stand = { { At = { 0.35, 0, 0 }, Yaw = -90 } },
				Ease = "InOut",
				Out = "Cut",
				Caption = "I start! No, I start!",
			},
			{
				Name = "Both of us",
				Seconds = 1.6,
				From = { Pos = { 3, 1.5, -8.4 }, Look = { 1.3, 4, 0 }, Fov = 50, Roll = 5 },
				Keys = {
					{ At = 0.5, Pos = { 2.6, 1.6, -7.8 }, Look = { 1.3, 4, 0 }, Fov = 48, Roll = 5, Ease = "Linear" },
					{ At = 0.75, Pos = { 0.6, 1.2, -9 }, Look = { 1.3, 4.4, 0 }, Fov = 58, Roll = -4, Ease = "InOut" },
					{ At = 1.6, Pos = { 0.2, 1.4, -8.4 }, Look = { 1.3, 4.4, 0 }, Fov = 54, Roll = -2, Ease = "Out" },
				},
				Stand = { { At = { 0.4, 0, 0 } } },
				Out = "Cut",
				Caption = "Both of us, then.",
			},
			{ Name = "Hand back", Seconds = 0.4, Ease = "InOut", Out = "Blend" },
		},
		Short = {
			{ Shot = 1, Seconds = 0.5 },
			{ Shot = 2, Seconds = 0.7 },
			{ Shot = 3, Seconds = 1.2 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Finisher = {
		Shots = {
			{
				Name = "Too high",
				Seconds = 1.3,
				From = { Pos = { -5.4, 1.6, -7 }, Look = { 0.8, 5.4, 0 }, Fov = 54, Roll = 4 },
				Keys = {
					{ At = 0.7, Pos = { -5, 1.5, -6.8 }, Look = { 1, 6.4, 0 }, Fov = 54, Roll = 3, Ease = "Linear" },
					{ At = 1.3, Pos = { -4.6, 1.3, -6.6 }, Look = { 1, 15, -2 }, Fov = 64, Roll = -4, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
			},
			{
				Name = "Whose fault",
				Seconds = 1.6,
				From = { Pos = { 1.3, 3.6, -5.8 }, Look = { 1.3, 4, 0 }, Fov = 50, Roll = -2 },
				To = { Pos = { 1.3, 3.7, -5 }, Look = { 1.3, 4.1, 0 }, Fov = 46, Roll = 2 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
				Caption = "Oh no. Our queen. That was you!",
			},
			{
				Name = "There she is",
				Seconds = 1.7,
				From = { Pos = { 8.4, 1.4, -8.4 }, Look = { 0, 5, -14 }, Fov = 54, Roll = -4 },
				Keys = {
					{
						At = 0.3,
						Pos = { 8.2, 1.4, -8.6 },
						Look = { 0, 4.6, -14 },
						Fov = 52,
						Roll = -4,
						Ease = "Linear",
					},
					{ At = 0.8, Pos = { 7, 2.2, -21.6 }, Look = { 0.8, 3.8, -8 }, Fov = 50, Roll = 3, Ease = "InOut" },
					{
						At = 1.7,
						Pos = { 6.4, 2.3, -21.4 },
						Look = { 0.8, 3.9, -8 },
						Fov = 47,
						Roll = 2,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -14 }, Yaw = 180 } },
				Out = "Cut",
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
	InTurns = {
		Shots = {
			{
				Name = "Mine",
				Seconds = 1.2,
				From = { Pos = { 8.4, 1.6, -3 }, Look = { 0, 4, -3 }, Fov = 50, Roll = -4 },
				Keys = {
					{ At = 0.45, Pos = { 8, 1.6, -3 }, Look = { 0, 4, -3 }, Fov = 48, Roll = -4, Ease = "Linear" },
					{ At = 1.2, Pos = { 9, 6, -4 }, Look = { 0, 12.4, -4 }, Fov = 56, Roll = 5, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -4.6 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "Yours",
				Seconds = 1.1,
				From = { Pos = { 11, 11, -8 }, Look = { 0, 13, -5 }, Fov = 48, Roll = 5 },
				Keys = {
					{ At = 0.45, Pos = { 10.6, 11.4, -8 }, Look = { 0, 13, -5 }, Fov = 46, Roll = 4, Ease = "Linear" },
					{ At = 1.1, Pos = { 13, 12.4, 1 }, Look = { 0, 13, 1 }, Fov = 54, Roll = -5, Ease = "InOut" },
				},
				Stand = {},
				Out = "Cut",
			},
			{
				Name = "Ours",
				Seconds = 1.2,
				From = { Pos = { 11, 16, -11 }, Look = { 0, 17.8, -3 }, Fov = 58, Roll = -6 },
				Keys = {
					{ At = 0.6, Pos = { 10, 16, -10 }, Look = { 0, 17.6, -3 }, Fov = 56, Roll = -4, Ease = "Out" },
					{ At = 0.94, Pos = { 11, 2.4, -12 }, Look = { 0, 3.4, -4 }, Fov = 60, Roll = 4, Ease = "In" },
					{ At = 1.2, Pos = { 11, 2.4, -12 }, Look = { 0, 3.4, -4 }, Fov = 56, Roll = 3, Ease = "Linear" },
				},
				Stand = {},
				Out = "Cut",
			},
			{
				Name = "Perfect",
				Seconds = 1,
				From = { Pos = { 1.6, 2, -7 }, Look = { 0, 3.8, 1 }, Fov = 48, Roll = 4 },
				To = { Pos = { 1.2, 2.2, -6.4 }, Look = { 0, 4, 1 }, Fov = 44, Roll = 2 },
				Stand = { { At = { -1.3, 0, 1 } } },
				Ease = "Out",
				Out = "Cut",
				Caption = "Mine. Yours. Ours.",
			},
			{ Name = "Hand back", Seconds = 0.4, Ease = "InOut", Out = "Blend" },
		},
		Short = {
			{ Shot = 1, Seconds = 0.65 },
			{ Shot = 3, Seconds = 1.2 },
			{ Shot = 4, Seconds = 0.65 },
			{ Shot = 5, Seconds = 0.3 },
		},
	},
	Strike = {
		Shots = {
			{
				Name = "Left and right",
				Seconds = 1.3,
				From = { Pos = { 8.4, 2, -9.4 }, Look = { 0, 4, -4.6 }, Fov = 50, Roll = 4 },
				Keys = {
					{ At = 0.5, Pos = { 7.8, 2, -9 }, Look = { 0, 4, -4.6 }, Fov = 46, Roll = 4, Ease = "Linear" },
					{ At = 0.75, Pos = { 9, 1.7, -4.6 }, Look = { 0, 4.4, -4.6 }, Fov = 52, Roll = -4, Ease = "InOut" },
					{
						At = 1.3,
						Pos = { 8.8, 1.8, -4.2 },
						Look = { 0, 4.6, -4.6 },
						Fov = 49,
						Roll = -4,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -4.6 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Answer = {
		Shots = {
			{
				Name = "Not there",
				Seconds = 1.2,
				From = { Pos = { 6.8, 2.6, -6.6 }, Look = { 0, 4, -2.4 }, Fov = 48, Roll = -4 },
				Keys = {
					{ At = 0.4, Pos = { 6.4, 2.7, -6.4 }, Look = { 0, 4, -2.4 }, Fov = 46, Roll = -4, Ease = "Linear" },
					{ At = 0.6, Pos = { 6.6, 2.6, -10.4 }, Look = { 0, 4, -6.4 }, Fov = 48, Roll = 3, Ease = "InOut" },
					{ At = 1.2, Pos = { 6.2, 2.7, -10.6 }, Look = { 0, 4, -6.6 }, Fov = 44, Roll = 3, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -4.6 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	LastHit = {
		Shots = {
			{
				Name = "One each",
				Seconds = 1.35,
				From = { Pos = { 8.6, 2, -8 }, Look = { 0.6, 4, -3 }, Fov = 48, Roll = -5 },
				Keys = {
					{ At = 0.45, Pos = { 8.2, 2, -7.8 }, Look = { 0.6, 4, -3 }, Fov = 46, Roll = -5, Ease = "Linear" },
					{ At = 0.75, Pos = { 5.6, 1.5, -8.4 }, Look = { 1, 4.2, -2 }, Fov = 50, Roll = 4, Ease = "InOut" },
					{ At = 1.35, Pos = { 5.2, 1.6, -8.4 }, Look = { 1, 4.2, -2 }, Fov = 46, Roll = 4, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -4.8 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Entrance = {
		Shots = {
			{
				Name = "Through one door",
				Seconds = 1.45,
				From = { Pos = { -1.2, 2.2, -9 }, Look = { 1.3, 3.8, 0 }, Fov = 52, Roll = 4 },
				Keys = {
					{ At = 0.6, Pos = { -0.4, 2.3, -8.2 }, Look = { 1.3, 3.9, 0 }, Fov = 48, Roll = 3, Ease = "InOut" },
					{ At = 1.45, Pos = { 0.6, 2.6, -7 }, Look = { 1.3, 4.1, 0 }, Fov = 45, Roll = -2, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "We're here! I'm here first.",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Victory = {
		Shots = {
			{
				Name = "I did that",
				Seconds = 1.45,
				From = { Pos = { 3.4, 2.4, -7.8 }, Look = { 1.2, 3.9, 0 }, Fov = 48, Roll = -4 },
				Keys = {
					{ At = 0.7, Pos = { 2.6, 2.7, -7 }, Look = { 1.3, 4.1, 0 }, Fov = 45, Roll = -2, Ease = "InOut" },
					{ At = 1.45, Pos = { 1.8, 3, -6.4 }, Look = { 1.3, 4.2, 0 }, Fov = 43, Roll = 1, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "I did that. No, I did that.",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Defeat = {
		Shots = {
			{
				Name = "Her idea",
				Seconds = 3,
				From = { Pos = { 1.3, 2.2, -9 }, Look = { 1.3, 2.4, 0 }, Fov = 46, Roll = -2 },
				Keys = {
					{ At = 1, Pos = { 1.3, 2.3, -8.2 }, Look = { 1.3, 2.4, 0 }, Fov = 44, Roll = -1, Ease = "InOut" },
					{ At = 1.9, Pos = { 1.3, 2.5, -7 }, Look = { 1.3, 2.5, 0 }, Fov = 42, Ease = "InOut" },
					{ At = 3, Pos = { 1.3, 2.6, -6.6 }, Look = { 1.3, 2.6, 0 }, Fov = 41, Roll = 1, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "That was her idea.",
				CaptionAt = 1.2,
			},
			HAND_BACK,
		},
		Short = {},
	},
}
