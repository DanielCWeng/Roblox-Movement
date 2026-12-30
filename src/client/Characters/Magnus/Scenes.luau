--!nonstrict
--[[
	Magnus's scenes: camera, timing and words. What happens in each shot is staged in Stage.luau, following
	docs/v3/scenes/magnus.md. Lengths must match Scenes in
	shared/Characters/Magnus.luau (a test checks). The shape of this table is Types.Scene, by name.
]]
return {
	Domain = {
		Shots = {
			{
				Name = "The king",
				Seconds = 1.25,
				From = { Pos = { 1.6, 6.8, 8.6 }, Look = { 0, 4.5, 0 }, Fov = 44, Roll = -4 },
				To = { Pos = { 0, 5.4, 6.2 }, Look = { 0, 4.5, 0 }, Fov = 36 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
				WindUp = true,
				Caption = "Set the board.",
			},
			{
				Name = "The trades",
				Seconds = 2,
				From = { Pos = { 27, 8, -8 }, Look = { -6, 6, -14 }, Fov = 62 },
				To = { Pos = { 22.5, 6.4, -9 }, Look = { -4, 5, -13 }, Fov = 58 },
				Ease = "Linear",
				Out = "Cut",
			},
			{
				Name = "The tower",
				Seconds = 2.4,
				From = { Pos = { 3, 2.2, -10 }, Look = { 0, 3, 0 }, Fov = 44 },
				Keys = {
					{ At = 1.6, Pos = { 0.6, 0.9, -24 }, Look = { 0, 13.5, 0 }, Fov = 64, Ease = "InOut" },
					{ At = 2.4, Pos = { 0.4, 0.9, -25 }, Look = { 0, 13.8, 0 }, Fov = 64, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 5, 0, -16 }, Yaw = 197 } },
				Out = "Cut",
				Title = "THE ENDGAME",
				TitleAt = 0.9,
				Caption = "Take your time.",
				CaptionAt = 1.2,
			},
			{
				Name = "Traded",
				Seconds = 1.95,
				From = { Pos = { -0.6, 8.4, -21 }, Look = { -1.6, 2, -35 }, Fov = 48, Roll = 4 },
				Keys = {
					{
						At = 1.02,
						Pos = { -1.4, 5.6, -22.6 },
						Look = { -3, 2.6, -34 },
						Fov = 46,
						Roll = 1,
						Ease = "InOut",
					},
					{
						At = 1.14,
						Pos = { -2.4, 3.6, -22.6 },
						Look = { -3.8, 2, -34 },
						Fov = 46,
						Roll = -4,
						Ease = "In",
					},
					{
						At = 1.62,
						Pos = { -2.2, 3.4, -22 },
						Look = { -3.4, 2.2, -34 },
						Fov = 46,
						Roll = -2,
						Ease = "Out",
					},
				},
				Stand = { false, { At = { 0, 0, -36 }, Yaw = 180 } },
				Out = "Blend",
				Caption = "That one's mine.",
				CaptionAt = 1.2,
			},
			{
				Name = "Hand back",
				Seconds = 0.7,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = {
			{ Shot = 1, Seconds = 1.25 },
			{ Shot = 3, Seconds = 1.2 },
			{ Shot = 5, Seconds = 0.4 },
		},
	},
	Awakening = {
		Shots = {
			{
				Name = "Slumped",
				Seconds = 1.35,
				From = { Pos = { 6, 2.2, -13 }, Look = { 0, 3.2, 0 }, Fov = 40, Roll = -5 },
				To = { Pos = { 2.8, 2, -7 }, Look = { 0, 3.2, 0 }, Fov = 38, Roll = -4 },
				Stand = { { At = { 0, 0, 0.4 } } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "Up",
				Seconds = 1.35,
				From = { Pos = { -3, 1.9, -7.4 }, Look = { 0, 3, 0.6 }, Fov = 42, Roll = 4 },
				To = { Pos = { -0.4, 1.5, -6 }, Look = { 0, 4.3, 0.6 }, Fov = 44, Roll = 0 },
				Stand = { { At = { 0, 0, 0.4 } } },
				Ease = "InOut",
				Out = "Cut",
				Caption = "Fine. I'll play.",
				CaptionAt = 0.75,
			},
			{
				Name = "Fine",
				Seconds = 1.7,
				From = { Pos = { 1.4, 1.1, -17 }, Look = { 0, 4, 0 }, Fov = 48, Roll = 2 },
				Keys = {
					{ At = 0.5, Pos = { 0.9, 1.1, -15.6 }, Look = { 0, 4.1, 0 }, Fov = 46, Roll = 1, Ease = "InOut" },
					{ At = 0.6, Pos = { 0.4, 0.9, -14 }, Look = { 0, 4.3, 0 }, Fov = 46, Roll = -2, Ease = "In" },
					{ At = 1.2, Pos = { 0, 1, -12.6 }, Look = { 0, 4.4, 0 }, Fov = 43, Roll = 0, Ease = "Out" },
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
		Short = { { Shot = 2, Seconds = 0.9 }, { Shot = 3, Seconds = 1.35 }, { Shot = 4, Seconds = 0.3 } },
	},
	Finisher = {
		Shots = {
			{
				Name = "The slam",
				Seconds = 1.85,
				From = { Pos = { 5.4, 5, -9 }, Look = { 0.2, 4, 0 }, Fov = 44, Roll = -4 },
				Keys = {
					{
						At = 0.62,
						Pos = { 4.4, 4.6, -7.6 },
						Look = { 0.2, 5.2, 0.6 },
						Fov = 46,
						Roll = -7,
						Ease = "InOut",
					},
					{
						At = 0.7,
						Pos = { 4.2, 5, -7.8 },
						Look = { 0.2, 3, -0.8 },
						Fov = 48,
						Roll = 5,
						Ease = "In",
					},
					{ At = 1.3, Pos = { 5.2, 4.6, -9.6 }, Look = { 0.2, 3.9, 0 }, Fov = 50, Roll = 3, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 1.2 } } },
				Out = "Cut",
			},
			{
				Name = "They hang",
				Seconds = 1.35,
				From = { Pos = { 14.4, 1.6, -9 }, Look = { 0, 4.8, -4 }, Fov = 48, Roll = -5 },
				To = { Pos = { 12.4, 3.6, -3 }, Look = { 0, 4.6, -4.4 }, Fov = 46, Roll = 2 },
				Stand = { { At = { 0, 0, 1.2 } }, { At = { 0, 0.8, -9 }, Yaw = 180 } },
				Ease = "Linear",
				Out = "Cut",
			},
			{
				Name = "The king tips",
				Seconds = 1.45,
				From = { Pos = { 2.8, 1.5, -10 }, Look = { -0.4, 2.5, -3.4 }, Fov = 44, Roll = 2 },
				To = { Pos = { 2.2, 1.1, -8.6 }, Look = { -0.1, 1.9, -3.4 }, Fov = 42, Roll = -4 },
				Stand = { { At = { 2.6, 0, 2.2 }, Yaw = 10 }, { At = { -5, 0, 1.6 }, Yaw = 160 } },
				Ease = "InOut",
				Out = "Cut",
				Caption = "Sorry about the table.",
				CaptionAt = 0.95,
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = {
			{ Shot = 1, Seconds = 1.5 },
			{ Shot = 2, Seconds = 0.8 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Strike = {
		Shots = {
			{
				Name = "Both fists",
				Seconds = 1.35,
				From = { Pos = { 3.4, 0.9, -10 }, Look = { 0, 4.8, 0 }, Fov = 54, Roll = -6 },
				Keys = {
					{ At = 0.4, Pos = { 3, 0.9, -9 }, Look = { 0, 5.6, 0 }, Fov = 50, Roll = -7, Ease = "InOut" },
					{ At = 0.47, Pos = { 4.6, 1.5, -10 }, Look = { -0.6, 2.8, -3 }, Fov = 52, Roll = 5, Ease = "In" },
					{ At = 0.95, Pos = { 5.6, 1.6, -11 }, Look = { -0.6, 3.6, -4 }, Fov = 54, Roll = 3, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { -1.6, 0, -6 }, Yaw = 180 } },
				Out = "Cut",
			},
			{ Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" },
		},
		Short = {},
	},
	Answer = {
		Shots = {
			{
				Name = "Not today",
				Seconds = 1.1,
				From = { Pos = { -6.6, 3, -4.2 }, Look = { 0, 4, -2.2 }, Fov = 43, Roll = 3 },
				Keys = {
					{ At = 0.24, Pos = { -6.2, 3, -4 }, Look = { 0, 4, -2.2 }, Fov = 42, Roll = 3, Ease = "Linear" },
					{ At = 0.34, Pos = { -4.4, 4, -4.6 }, Look = { 0, 4.4, -1.2 }, Fov = 42, Roll = -2, Ease = "In" },
					{
						At = 0.77,
						Pos = { -3.6, 4.2, -4.6 },
						Look = { 0, 4.5, -0.8 },
						Fov = 38,
						Roll = -2,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -4.8 }, Yaw = 180 } },
				Out = "Cut",
			},
			{ Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" },
		},
		Short = {},
	},
	LastHit = {
		Shots = {
			{
				Name = "The last move",
				Seconds = 1.35,
				From = { Pos = { 10.4, 2.2, -3.4 }, Look = { 0, 3.9, -3.7 }, Fov = 42, Roll = -3 },
				Keys = {
					{ At = 0.4, Pos = { 9.4, 2.2, -3.4 }, Look = { 0, 4, -3.6 }, Fov = 42, Roll = -4, Ease = "InOut" },
					{ At = 0.47, Pos = { 8.4, 3.2, -2 }, Look = { 0, 4.1, -3.7 }, Fov = 43, Roll = 4, Ease = "In" },
					{ At = 0.87, Pos = { 9.4, 3.2, -1.8 }, Look = { 0, 4, -4.2 }, Fov = 46, Roll = 3, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, -0.4 } }, { At = { 0, 0, -5.6 }, Yaw = 180 } },
				Out = "Cut",
			},
			{ Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" },
		},
		Short = {},
	},
	Entrance = {
		Shots = {
			{
				Name = "Still sitting",
				Seconds = 1.35,
				From = { Pos = { -3.8, 2, -7.4 }, Look = { 0, 3, 0.4 }, Fov = 42, Roll = 4 },
				Keys = {
					{ At = 0.55, Pos = { -3.2, 2, -6.6 }, Look = { 0, 3, 0.4 }, Fov = 41, Roll = 4, Ease = "Linear" },
					{
						At = 1.35,
						Pos = { -1.6, 2.4, -5.8 },
						Look = { 0, 3.8, 0.6 },
						Fov = 38,
						Roll = -1,
						Ease = "InOut",
					},
				},
				Stand = { { At = { 0, 0, 0.4 } } },
				Out = "Cut",
				Caption = "Fine. I'll play.",
			},
			{ Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" },
		},
		Short = {},
	},
	Victory = {
		Shots = {
			{
				Name = "Stands again",
				Seconds = 1.35,
				From = { Pos = { -4.4, 1.8, -5.6 }, Look = { 0.1, 1.5, -1.6 }, Fov = 36, Roll = 2 },
				To = { Pos = { -4.9, 1.9, -6.6 }, Look = { 0.1, 2.7, -0.8 }, Fov = 42 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
			},
			{ Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" },
		},
		Short = {},
	},
}
