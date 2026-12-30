--!nonstrict
--[[
	Niemann's scenes: camera, timing and words. What happens in each shot is staged in Stage, following
	docs/v3/scenes/niemann.md. Lengths must match Scenes in
	shared/Characters/Niemann.luau (a test checks). The shape of this table is Types.Scene, by name.
]]
local HAND_BACK = { Name = "Hand back", Seconds = 0.15, Stand = {}, Ease = "InOut", Out = "Blend" }

local Scenes = {
	Domain = {
		Shots = {
			{
				Name = "Collar",
				Seconds = 0.5,
				From = { Pos = { -2.6, 3, -6.4 }, Look = { 0, 4.1, 0 }, Fov = 40, Roll = 6 },
				Keys = {
					{ At = 0.34, Pos = { -2.3, 3.2, -5.8 }, Look = { 0, 4.2, 0 }, Fov = 37, Roll = 4, Ease = "Linear" },
					{ At = 0.42, Pos = { -1.5, 3.9, -4.6 }, Look = { 0, 4.4, 0 }, Fov = 32, Roll = -4, Ease = "In" },
					{ At = 0.5, Pos = { -1.5, 3.9, -4.5 }, Look = { 0, 4.4, 0 }, Fov = 32, Roll = -4, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				WindUp = true,
			},
			{
				Name = "Name plate",
				Seconds = 0.75,
				From = { Pos = { 2.4, 2.9, 6.4 }, Look = { -0.1, 3.2, 0 }, Fov = 44, Roll = -7 },
				Keys = {
					{ At = 0.5, Pos = { 1.7, 3, 6 }, Look = { 0, 3.1, 0 }, Fov = 42, Roll = -4, Ease = "Linear" },
					{ At = 0.58, Pos = { 0, 3.5, 5 }, Look = { 0, 3.2, 0 }, Fov = 42, Roll = 2, Ease = "In" },
					{ At = 0.75, Pos = { 0, 3.5, 4.8 }, Look = { 0, 3.2, 0 }, Fov = 42, Roll = 2, Ease = "Out" },
				},
				Stand = {},
				Out = "Cut",
				WindUp = true,
				Caption = "Set the board.",
			},
			{
				Name = "Snap",
				Seconds = 0.45,
				From = { Pos = { 0, 1.2, -8.4 }, Look = { 0, 5.4, 0 }, Fov = 60, Roll = -6 },
				Keys = {
					{ At = 0.45, Pos = { 0, 1.4, -7.6 }, Look = { 0, 5.2, 0 }, Fov = 58, Roll = -3, Ease = "Linear" },
				},
				Out = "Through",
			},
			{
				Name = "The show",
				Seconds = 1.65,
				From = { Pos = { 0, 1.4, -7.6 }, Look = { 0, 5.2, 0 }, Fov = 58, Roll = -3 },
				Keys = {
					{ At = 0.32, Pos = { 0, 1.8, -8.6 }, Look = { 0, 5.6, 0 }, Fov = 60, Ease = "InOut" },
					{ At = 0.75, Pos = { -10, 2, -27 }, Look = { 3, 11, 14 }, Fov = 78, Roll = 8, Ease = "Out" },
					{ At = 1.65, Pos = { -17, 7, -34 }, Look = { 4, 13, 14 }, Fov = 72, Roll = -2, Ease = "InOut" },
				},
				Out = "Cut",
				Title = "ALL THE STARS ALIGNED",
			},
			{
				Name = "The rules",
				Seconds = 0.95,
				From = { Pos = { -13, 3, 16 }, Look = { 0, 20, 58 }, Fov = 62, Roll = -9 },
				Keys = {
					{ At = 0.6, Pos = { -7, 6, 17 }, Look = { 0, 21, 58 }, Fov = 54, Roll = -3, Ease = "Out" },
					{ At = 0.72, Pos = { -7, 6, 17.4 }, Look = { 0, 21, 58 }, Fov = 54, Roll = -3, Ease = "Linear" },
					{ At = 0.95, Pos = { -1, 13, 26 }, Look = { 0, 21, 58 }, Fov = 54, Roll = 2, Ease = "In" },
				},
				Stand = {},
				Out = "Cut",
				Caption = "Four rounds. Stop him.",
			},
			{
				Name = "In the spotlight",
				Seconds = 1.2,
				From = { Pos = { -5.4, 1.2, -9 }, Look = { 0, 3.6, -16 }, Fov = 50, Roll = 8 },
				Keys = {
					{ At = 0.34, Pos = { -4.6, 1, -9.4 }, Look = { 0, 4.6, -16 }, Fov = 48, Roll = 5, Ease = "Linear" },
					{ At = 0.55, Pos = { 2.2, 5.4, -9.6 }, Look = { 0, 5.2, -16 }, Fov = 50, Roll = -6, Ease = "Hold" },
					{ At = 1.2, Pos = { 5.2, 5, -10.6 }, Look = { 0, 5.3, -16 }, Fov = 44, Roll = -2, Ease = "Out" },
				},
				Stand = { false, { At = { 0, 0, -16 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "No comment",
				Seconds = 1.15,
				From = { Pos = { 2.2, 3.6, -7 }, Look = { 0.1, 4.2, 0 }, Fov = 38, Roll = -4 },
				Keys = {
					{
						At = 0.62,
						Pos = { 1.5, 3.9, -5.4 },
						Look = { 0.1, 4.3, 0 },
						Fov = 32,
						Roll = -2,
						Ease = "Linear",
					},
					{ At = 0.8, Pos = { 1.5, 3.9, -6.4 }, Look = { 0.1, 4.1, 0 }, Fov = 40, Roll = 4, Ease = "Out" },
					{ At = 1.15, Pos = { 1.4, 4, -6.8 }, Look = { 0.1, 4.1, 0 }, Fov = 40, Roll = 3, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Blend",
				Caption = "...",
			},
			{
				Name = "Hand back",
				Seconds = 0.8,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = {
			{ Shot = 1, Seconds = 0.5 },
			{ Shot = 2, Seconds = 0.75 },
			{ Shot = 4, Seconds = 0.8 },
			{ Shot = 8, Seconds = 0.4 },
		},
	},
	Round = {
		Shots = {
			{
				Name = "Contact",
				Seconds = 0.5,
				From = { Pos = { -1.5, 1.4, -9 }, Look = { 0, 4, 0 }, Fov = 46, Roll = -8 },
				Keys = {
					{ At = 0.5, Pos = { -0.6, 1.6, -7.6 }, Look = { 0, 4.2, 0 }, Fov = 44, Roll = -4, Ease = "Out" },
				},
				Stand = { { At = { -3, 0, 0 }, Yaw = -60 }, { At = { 3, 0, -1 }, Yaw = 120 } },
				Out = "Cut",
			},
			{
				Name = "The climb",
				Seconds = 1,
				From = { Pos = { -36, 43, 30 }, Look = { -58, 45, 55 }, Fov = 50, Roll = 10 },
				Keys = {
					{ At = 0.6, Pos = { -16, 57, 49 }, Look = { -31, 60, 66 }, Fov = 42, Roll = 3, Ease = "Out" },
					{
						At = 1,
						Pos = { -18.6, 58, 53 },
						Look = { -31, 61.4, 66 },
						Fov = 36,
						Roll = -5,
						Ease = "InOut",
					},
				},
				Stand = {},
				Out = "Cut",
			},
			{
				Name = "The board",
				Seconds = 0.55,
				From = { Pos = { 9, 5, 18 }, Look = { 0, 20, 58 }, Fov = 56, Roll = 8 },
				Keys = {
					{ At = 0.55, Pos = { 3, 12, 24 }, Look = { 0, 21, 58 }, Fov = 52, Roll = -3, Ease = "In" },
				},
				Stand = {},
				Out = "Cut",
			},
			{
				Name = "Red or green",
				Seconds = 0.85,
				From = { Pos = { 1.4, 1.5, -9 }, Look = { 0, 6, 0 }, Fov = 52, Roll = 6 },
				Keys = {
					{ At = 0.32, Pos = { 1.2, 1.5, -8.6 }, Look = { 0, 6, 0 }, Fov = 50, Roll = 5, Ease = "Linear" },
					{ At = 0.5, Pos = { 0.6, 2.6, -7.4 }, Look = { 0, 5.2, 0 }, Fov = 52, Roll = -4, Ease = "Over" },
					{ At = 0.85, Pos = { 0.5, 2.7, -7 }, Look = { 0, 5.2, 0 }, Fov = 50, Roll = -3, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Blend",
				Caption = "Still leading.",
			},
		},
		Short = { { Shot = 2, Seconds = 0.5 }, { Shot = 4, Seconds = 0.7 } },
	},
	Awakening = {
		Shots = {
			{
				Name = "Last lamp",
				Seconds = 0.7,
				From = { Pos = { 1.5, 1.4, -11 }, Look = { 0, 5.4, 0 }, Fov = 54, Roll = 5 },
				Keys = {
					{ At = 0.16, Pos = { 1.4, 1.4, -10.8 }, Look = { 0, 5.4, 0 }, Fov = 53, Roll = 5, Ease = "Linear" },
					{ At = 0.7, Pos = { 0.6, 2.4, -8.4 }, Look = { 0, 4.4, 0 }, Fov = 50, Roll = -2, Ease = "Out" },
				},
				Out = "Cut",
			},
			{
				Name = "Alone",
				Seconds = 0.8,
				From = { Pos = { 4.6, 1.5, -5.6 }, Look = { 0, 3.6, 0 }, Fov = 40, Roll = -5 },
				Keys = {
					{ At = 0.8, Pos = { 3.4, 1.8, -4.8 }, Look = { 0, 3.7, 0 }, Fov = 36, Roll = -2, Ease = "Linear" },
				},
				Out = "Cut",
			},
			{
				Name = "Recount",
				Seconds = 0.9,
				From = { Pos = { -10, 2.6, 22 }, Look = { 0, 16, 58 }, Fov = 52, Roll = -8 },
				Keys = {
					{ At = 0.5, Pos = { -5, 9, 20 }, Look = { 0, 20, 58 }, Fov = 54, Roll = -3, Ease = "Linear" },
					{ At = 0.76, Pos = { 0, 15, 25 }, Look = { 0, 24, 58 }, Fov = 54, Roll = 3, Ease = "In" },
					{ At = 0.9, Pos = { 0, 15, 24 }, Look = { 0, 24, 58 }, Fov = 56, Roll = 2, Ease = "Out" },
				},
				Stand = {},
				Out = "Cut",
				Caption = "Three lost. Still leading.",
			},
			{
				Name = "The stars line up",
				Seconds = 1.15,
				From = { Pos = { 1.4, 1.2, -6.4 }, Look = { 0, 6.5, 8 }, Fov = 60, Roll = -6 },
				Keys = {
					{ At = 0.3, Pos = { 1.2, 1.1, -7.2 }, Look = { 0, 8, 8 }, Fov = 62, Roll = -5, Ease = "Linear" },
					{ At = 0.85, Pos = { 0, 1.1, -13 }, Look = { 0, 27, 40 }, Fov = 88, Roll = 2, Ease = "InOut" },
					{ At = 1.15, Pos = { 0, 1.1, -14 }, Look = { 0, 27, 40 }, Fov = 84, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 }, Yaw = 180 } },
				Out = "Cut",
				Title = "STILL LEADING",
			},
			{
				Name = "Out",
				Seconds = 0.85,
				From = { Pos = { 3.4, 0.9, -20 }, Look = { 0, 6, 0 }, Fov = 58, Roll = 6 },
				Keys = {
					{ At = 0.45, Pos = { 2.6, 1, -19 }, Look = { 0, 6, 0 }, Fov = 55, Roll = 2, Ease = "Linear" },
					{
						At = 0.85,
						Pos = { 1.6, 2.6, -16.4 },
						Look = { 0, 4.8, -6 },
						Fov = 46,
						Roll = -3,
						Ease = "InOut",
					},
				},
				Stand = { { At = { 0, 0, -2 }, To = { 0, 0, -10 } } },
				Out = "Blend",
				Caption = { Parody = "It speaks. I don't.", Real = "Speaks for itself." },
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = { { Shot = 3, Seconds = 0.5 }, { Shot = 4, Seconds = 0.7 }, { Shot = 6, Seconds = 0.3 } },
	},
	Finisher = {
		Shots = {
			{
				Name = "Tap",
				Seconds = 0.5,
				From = { Pos = { -8.4, 3.2, -3 }, Look = { 0, 4, -1.8 }, Fov = 40, Roll = 5 },
				Keys = {
					{ At = 0.11, Pos = { -8.2, 3.2, -3 }, Look = { 0, 4, -1.8 }, Fov = 39, Roll = 5, Ease = "Linear" },
					{ At = 0.26, Pos = { -6, 4, -3.6 }, Look = { 0, 4.1, -1.9 }, Fov = 36, Roll = -3, Ease = "Out" },
					{
						At = 0.5,
						Pos = { -5.8, 4, -3.6 },
						Look = { 0, 4.1, -1.9 },
						Fov = 35,
						Roll = -3,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -3.6 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "He goes",
				Seconds = 0.9,
				From = { Pos = { -0.4, 1, 10.4 }, Look = { 0.4, 4, -3 }, Fov = 48, Roll = -5 },
				Keys = {
					{
						At = 0.52,
						Pos = { 0.4, 1.1, 10 },
						Look = { 0.7, 4.2, -3 },
						Fov = 46,
						Roll = -3,
						Ease = "Linear",
					},
					{
						At = 0.53,
						Pos = { -3.2, 3.5, -1.6 },
						Look = { -4.3, 4.1, -7 },
						Fov = 42,
						Roll = 6,
						Ease = "Hold",
					},
					{
						At = 0.9,
						Pos = { -3.3, 3.6, -2.2 },
						Look = { -4.3, 4.2, -7 },
						Fov = 38,
						Roll = 3,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0.6, 0, 0 }, Yaw = 180, To = { 2, 0, 5 } }, { At = { -4.4, 0, -7 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "The mic",
				Seconds = 0.7,
				From = { Pos = { 2.6, 1.2, -3.6 }, Look = { 1.5, 4.3, 0.8 }, Fov = 56, Roll = 8 },
				Keys = {
					{
						At = 0.16,
						Pos = { 2.6, 1.2, -3.6 },
						Look = { 1.5, 4.3, 0.8 },
						Fov = 55,
						Roll = 8,
						Ease = "Linear",
					},
					{ At = 0.7, Pos = { 2.8, 0.5, -3.4 }, Look = { 1.7, 2.6, 0.8 }, Fov = 62, Roll = -4, Ease = "In" },
				},
				Stand = { { At = { 0, 0, 0.9 } } },
				Out = "Cut",
			},
			{
				Name = "Behind him",
				Seconds = 1.45,
				From = { Pos = { 2.2, 3.6, -5.2 }, Look = { -1.4, 4.1, 5 }, Fov = 44, Roll = 5 },
				Keys = {
					{
						At = 0.35,
						Pos = { 2.1, 3.6, -4.8 },
						Look = { -1.4, 4.1, 5 },
						Fov = 42,
						Roll = 4,
						Ease = "Linear",
					},
					{ At = 0.7, Pos = { 2, 3, -6.2 }, Look = { -1.6, 4.6, 5 }, Fov = 50, Roll = -6, Ease = "Out" },
					{ At = 1.45, Pos = { 1.8, 3.2, -5.2 }, Look = { -1, 4.4, 5 }, Fov = 44, Roll = -2, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 3 } }, { At = { -9, 0, 14 }, Yaw = 180 } },
				Out = "Cut",
				Caption = { Parody = "It speaks. I don't.", Real = "Speaks for itself." },
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = {
			{ Shot = 1, Seconds = 0.35 },
			{ Shot = 3, Seconds = 0.4 },
			{ Shot = 4, Seconds = 0.9 },
			{ Shot = 5, Seconds = 0.3 },
		},
	},
	Strike = {
		Shots = {
			{
				Name = "Testing",
				Seconds = 0.45,
				From = { Pos = { -7, 4, -3.8 }, Look = { 0, 4.1, -1.9 }, Fov = 35, Roll = -6 },
				Keys = {
					{
						At = 0.45,
						Pos = { -6.2, 4, -3.6 },
						Look = { 0, 4.1, -1.9 },
						Fov = 31,
						Roll = -3,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -3.8 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "Turn it up",
				Seconds = 1.2,
				From = { Pos = { 0.6, 1.2, 9 }, Look = { 0.2, 5.2, -8 }, Fov = 58, Roll = -6 },
				Keys = {
					{
						At = 0.36,
						Pos = { 0.6, 1.2, 8.4 },
						Look = { 0.2, 5.2, -8 },
						Fov = 55,
						Roll = -5,
						Ease = "Linear",
					},
					{ At = 0.56, Pos = { 0.4, 0.9, 10 }, Look = { 0.2, 5.8, -8 }, Fov = 62, Roll = 5, Ease = "Out" },
					{ At = 0.8, Pos = { 0.8, 1.2, 3.6 }, Look = { 0.3, 6.2, -8 }, Fov = 50, Roll = -3, Ease = "InOut" },
					{
						At = 1.2,
						Pos = { 0.8, 1.3, 2.4 },
						Look = { 0.3, 6.6, -8 },
						Fov = 46,
						Roll = -5,
						Ease = "Linear",
					},
				},
				Stand = { { At = { -4.4, 0, 1 }, Yaw = 160 }, { At = { 0.4, 0, -8 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Answer = {
		Shots = {
			{
				Name = "Next question",
				Seconds = 1.15,
				From = { Pos = { -7.2, 3.9, -4.6 }, Look = { 0, 4.1, -2.3 }, Fov = 42, Roll = 4 },
				Keys = {
					{
						At = 0.28,
						Pos = { -7, 3.9, -4.6 },
						Look = { 0, 4.1, -2.3 },
						Fov = 41,
						Roll = 4,
						Ease = "Linear",
					},
					{ At = 0.42, Pos = { -5.6, 3.3, -5.6 }, Look = { 0, 4.2, -1.8 }, Fov = 46, Roll = -6, Ease = "In" },
					{
						At = 1.15,
						Pos = { -4.4, 3.7, -6 },
						Look = { 0.1, 4.5, -0.8 },
						Fov = 39,
						Roll = -4,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -4.7 }, Yaw = 180 } },
				Out = "Cut",
				Caption = "Next question.",
			},
			HAND_BACK,
		},
		Short = {},
	},
	LastHit = {
		Shots = {
			{
				Name = "Last act",
				Seconds = 0.95,
				From = { Pos = { 9.4, 1.2, -4 }, Look = { 0, 3.7, -2.4 }, Fov = 42, Roll = -5 },
				Keys = {
					{ At = 0.32, Pos = { 9, 1.2, -4 }, Look = { 0, 3.7, -2.4 }, Fov = 40, Roll = -5, Ease = "Linear" },
					{ At = 0.48, Pos = { 7.6, 1, -5 }, Look = { 0, 4.6, -3 }, Fov = 52, Roll = 6, Ease = "In" },
					{ At = 0.95, Pos = { 8, 0.9, -5.4 }, Look = { 0, 8, -3.6 }, Fov = 56, Roll = 4, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -4.2 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "Curtain",
				Seconds = 1.05,
				From = { Pos = { -2.4, 1, -10.4 }, Look = { 0, 5, 2 }, Fov = 56, Roll = -6 },
				Keys = {
					{ At = 0.3, Pos = { -2.2, 1, -10 }, Look = { 0, 5, 2 }, Fov = 55, Roll = -5, Ease = "Linear" },
					{ At = 0.5, Pos = { -1.2, 1.4, -8.4 }, Look = { 0, 4, 0 }, Fov = 52, Roll = 3, Ease = "Out" },
					{ At = 1.05, Pos = { -1, 1.5, -7.8 }, Look = { 0, 3.8, 0 }, Fov = 50, Roll = 2, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 3, 0, 9 }, Yaw = 180 } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Entrance = {
		Shots = {
			{
				Name = "In person",
				Seconds = 1.25,
				From = { Pos = { -3, 1, -11 }, Look = { 1, 4.4, 0 }, Fov = 52, Roll = 7 },
				Keys = {
					{ At = 0.41, Pos = { -2.6, 1, -10.4 }, Look = { 1, 4.4, 0 }, Fov = 51, Roll = 6, Ease = "Linear" },
					{ At = 0.42, Pos = { 1.6, 1.2, -8 }, Look = { 0, 4.6, 0 }, Fov = 54, Roll = -6, Ease = "Hold" },
					{ At = 1.25, Pos = { 0.9, 2.4, -5.8 }, Look = { 0, 4.5, 0 }, Fov = 42, Roll = -2, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "You can start now.",
			},
			{
				Name = "The other one",
				Seconds = 0.85,
				From = { Pos = { -9, 3, 4 }, Look = { 14, 5, -8 }, Fov = 50 },
				Keys = {
					{ At = 0.2, Pos = { -2.9, 4.4, 4.4 }, Look = { 0.6, 4.5, -16 }, Fov = 42, Ease = "Out" },
					{ At = 0.85, Pos = { -2.6, 4.3, 4 }, Look = { 0.6, 4.5, -16 }, Fov = 37, Ease = "Linear" },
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
				Name = "Any comment",
				Seconds = 1.05,
				From = { Pos = { -2.4, 3.4, -7 }, Look = { 0.1, 4.2, 0 }, Fov = 38, Roll = 5 },
				Keys = {
					{
						At = 1.05,
						Pos = { -1.6, 3.8, -5.6 },
						Look = { 0.1, 4.3, 0 },
						Fov = 32,
						Roll = 2,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "...",
			},
			{
				Name = "That is all",
				Seconds = 1.2,
				From = { Pos = { 1.2, 0.8, -7.6 }, Look = { 0, 4.8, 1 }, Fov = 58, Roll = -7 },
				Keys = {
					{ At = 0.15, Pos = { 1.2, 0.8, -7.6 }, Look = { 0, 4.8, 1 }, Fov = 58, Roll = -7, Ease = "Linear" },
					{ At = 0.5, Pos = { 0.8, 1.4, -8.4 }, Look = { 0, 4.8, 0 }, Fov = 54, Roll = 4, Ease = "Out" },
					{ At = 1.2, Pos = { 0.6, 1.8, -8 }, Look = { 0, 4.6, -1 }, Fov = 50, Roll = 2, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
			},
			HAND_BACK,
		},
		Short = {},
	},
}

-- The same scene with other words: `captions` by the name of the shot.
local function reworded(scene, captions)
	local copy = table.clone(scene)
	copy.Shots = table.clone(scene.Shots)
	for i, shot in copy.Shots do
		if captions[shot.Name] then
			copy.Shots[i] = table.clone(shot)
			copy.Shots[i].Caption = captions[shot.Name]
		end
	end
	return copy
end

Scenes.RoundLost = reworded(Scenes.Round, { ["Red or green"] = "Warm-up." })

-- He has won a round, so nothing looks lost: straight to the board.
Scenes.AwakeningEarly = reworded(Scenes.Awakening, { Recount = "One is enough." })
table.remove(Scenes.AwakeningEarly.Shots, 2)
table.remove(Scenes.AwakeningEarly.Shots, 1)
Scenes.AwakeningEarly.Short = {
	{ Shot = 1, Seconds = 0.5 },
	{ Shot = 2, Seconds = 0.7 },
	{ Shot = 4, Seconds = 0.3 },
}

return Scenes
