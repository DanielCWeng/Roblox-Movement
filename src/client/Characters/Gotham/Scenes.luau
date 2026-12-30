--!nonstrict
--[[
	Gotham's scenes: camera, timing and words. What happens in each shot is staged in Stage.luau, following
	docs/v3/scenes/gotham.md. Lengths must match Scenes in
	shared/Characters/Gotham.luau (a test checks). The shape of this table is Types.Scene, by name.
]]
return {
	Domain = {
		Shots = {
			{
				Name = "The frame",
				Seconds = 1.25,
				From = { Pos = { 3, 2.2, -10.5 }, Look = { 0, 4.3, 0 }, Fov = 42, Roll = 6 },
				Keys = {
					{ At = 0.5, Pos = { 1.6, 3.4, -9.4 }, Look = { 0, 4.8, 0 }, Fov = 38, Roll = 1, Ease = "Out" },
					{ At = 1.25, Pos = { 0.3, 4.7, -7.4 }, Look = { 0, 4.95, 0 }, Fov = 27, Roll = 0, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				WindUp = true,
				Caption = "Set the board.",
			},
			{
				Name = "The lid",
				Seconds = 1.5,
				From = { Pos = { 5.6, 1.3, -26 }, Look = { -0.5, 6, -6 }, Fov = 66, Roll = -4 },
				Keys = {
					{ At = 1.12, Pos = { 4.6, 0.9, -24 }, Look = { 0, 15, -8 }, Fov = 88, Roll = 5, Ease = "InOut" },
					{
						At = 1.5,
						Pos = { 4.5, 0.9, -23.8 },
						Look = { 0, 15.4, -8 },
						Fov = 88,
						Roll = 5,
						Ease = "Linear",
					},
				},
				Out = "Cut",
			},
			{
				Name = "Ring light",
				Seconds = 1.35,
				From = { Pos = { 0, 2, -12.5 }, Look = { 0, 5.2, 0 }, Fov = 46 },
				To = { Pos = { 0, 2.2, -9.4 }, Look = { 0, 5.2, 0 }, Fov = 46 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Through",
				Title = "GUESS THE RATING",
				TitleAt = 0.45,
				Caption = { Parody = "Welcome to the show!", Real = "Ladies and gentlemen..." },
			},
			{
				Name = "The studio",
				Seconds = 2,
				From = { Pos = { 0, 2.2, -9.4 }, Look = { 0, 5.2, 0 }, Fov = 46 },
				Keys = {
					-- Past whoever is in it, who then stands beside him, just as small.
					{ At = 0.55, Pos = { -5, 4.6, -20 }, Look = { -0.4, 7.4, 4 }, Fov = 60, Ease = "In" },
					{ At = 1.3, Pos = { -7, 8, -42 }, Look = { 0.6, 14.6, 10 }, Fov = 76, Ease = "Out" },
					{ At = 2, Pos = { -7, 7.6, -45 }, Look = { 0.6, 15, 10 }, Fov = 77, Ease = "Out" },
				},
				Out = "Cut",
			},
			{
				Name = "Two thousand",
				Seconds = 2.05,
				From = { Pos = { 2.6, 4.2, -7.6 }, Look = { 0, 4.6, -16 }, Fov = 42, Roll = 2 },
				Keys = {
					{ At = 0.72, Pos = { 1.9, 4.2, -8.6 }, Look = { 0, 4.8, -16 }, Fov = 40, Roll = 2, Ease = "InOut" },
					{ At = 0.82, Pos = { 1.5, 2, -6.8 }, Look = { 0, 5.4, -16 }, Fov = 50, Roll = -4, Ease = "In" },
					{ At = 1.7, Pos = { 0.9, 2.2, -6 }, Look = { 0, 5.6, -16 }, Fov = 50, Roll = -2, Ease = "Out" },
				},
				Out = "Blend",
				OnVictim = true,
				Caption = "Every mistake costs you.",
				CaptionAt = 0.95,
			},
			{
				Name = "Hand back",
				Seconds = 0.65,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = {
			{ Shot = 1, Seconds = 1.25 },
			{ Shot = 4, Seconds = 1.1 },
			{ Shot = 6, Seconds = 0.4 },
		},
	},
	Awakening = {
		Shots = {
			{
				Name = "One message",
				Seconds = 1.3,
				From = { Pos = { 3.4, 2, -8 }, Look = { 0.3, 3.6, 0 }, Fov = 42, Roll = 6 },
				To = { Pos = { 2.1, 1.3, -6.6 }, Look = { 0.5, 3.7, 0 }, Fov = 38, Roll = 2 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "Everybody",
				Seconds = 1.5,
				From = { Pos = { -5, 1.4, -10 }, Look = { 0, 4.6, 0 }, Fov = 52, Roll = -7 },
				Keys = {
					{ At = 1.2, Pos = { 5.4, 1.1, -11 }, Look = { 0, 7.4, 0 }, Fov = 58, Roll = 5, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 }, To = { 0, 3.6, 0 } } },
				Out = "Cut",
			},
			{
				Name = "Ladies and gentlemen",
				Seconds = 1.7,
				From = { Pos = { 1.6, 0.9, -11 }, Look = { 0, 6, 0 }, Fov = 54, Roll = 4 },
				Keys = {
					{ At = 0.14, Pos = { 1.4, 0.9, -10.4 }, Look = { 0, 4.8, 0 }, Fov = 54, Roll = -3, Ease = "In" },
					{ At = 1.37, Pos = { 0, 1.5, -8.4 }, Look = { 0, 5.1, 0 }, Fov = 48, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Title = "VERSUS THE WORLD",
				TitleAt = 0.2,
				Caption = { Parody = "Class is in session!", Real = "Ladies and gentlemen..." },
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = { { Shot = 2, Seconds = 0.9 }, { Shot = 3, Seconds = 1.4 }, { Shot = 4, Seconds = 0.3 } },
	},
	Finisher = {
		Shots = {
			{
				Name = "The reveal",
				Seconds = 1.6,
				From = { Pos = { 0, 4.5, -7.2 }, Look = { 0, 3.95, 0 }, Fov = 44 },
				Keys = {
					{ At = 0.86, Pos = { 0, 4.6, -6 }, Look = { 0, 4.05, 0 }, Fov = 40, Ease = "InOut" },
					{ At = 0.98, Pos = { 0.5, 4.4, -5.8 }, Look = { 0, 4.3, 0 }, Fov = 44, Roll = -4, Ease = "Over" },
					{ At = 1.6, Pos = { 0.4, 4.4, -5.4 }, Look = { 0, 4.3, 0 }, Fov = 43, Roll = -5, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "It's THREE HUNDRED?!",
				CaptionAt = 0.9,
			},
			{
				Name = "Look up",
				Seconds = 1.3,
				From = { Pos = { 3, 2.2, -5.4 }, Look = { 0, 5, 0 }, Fov = 50, Roll = 2 },
				Keys = {
					{ At = 0.55, Pos = { 2.8, 1, -6.2 }, Look = { 0, 9, 0 }, Fov = 80, Roll = 6, Ease = "InOut" },
					{ At = 1.3, Pos = { 2.4, 0.7, -5.6 }, Look = { 0, 9.6, 0.4 }, Fov = 92, Roll = 10, Ease = "In" },
				},
				Stand = { false, { At = { 0, 0, 0 } } },
				Out = "Cut",
			},
			{
				Name = "The rook",
				Seconds = 1.7,
				From = { Pos = { 25, 1.5, -29 }, Look = { 3, 13, -6 }, Fov = 64 },
				Keys = {
					{ At = 0.3, Pos = { 24.4, 1.4, -28.4 }, Look = { 3, 12.6, -6 }, Fov = 62, Ease = "Linear" },
					{ At = 0.4, Pos = { 26, 3.4, -31 }, Look = { 3, 13.4, -6 }, Fov = 66, Ease = "Out" },
					{ At = 1.4, Pos = { 27, 3.8, -32.4 }, Look = { 3, 13.6, -6 }, Fov = 65, Ease = "Out" },
				},
				Stand = { { At = { 15.5, 0, -14 }, Yaw = 130 }, { At = { 0, 0, -5 }, Yaw = 150 } },
				Out = "Cut",
				Caption = { Parody = "Go on, get out of here.", Real = "Get outta here." },
				CaptionAt = 0.75,
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = {
			{ Shot = 2, Seconds = 0.8 },
			{ Shot = 3, Seconds = 1.5 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Strike = {
		Shots = {
			{
				Name = "The throw",
				Seconds = 1.35,
				From = { Pos = { -9.6, 1.4, -4.6 }, Look = { 0.2, 4, -3.4 }, Fov = 48, Roll = 5 },
				Keys = {
					{
						At = 0.36,
						Pos = { -8.8, 1.3, -4.6 },
						Look = { 0.2, 4.2, -3 },
						Fov = 46,
						Roll = 7,
						Ease = "InOut",
					},
					{ At = 0.43, Pos = { -9, 2.2, -5.8 }, Look = { 0.3, 2.9, -4 }, Fov = 50, Roll = -5, Ease = "In" },
					{ At = 0.86, Pos = { -9.8, 2.2, -7 }, Look = { 0.3, 3, -5 }, Fov = 50, Roll = -3, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -6 }, Yaw = 180 } },
				Out = "Cut",
			},
			{ Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" },
		},
		Short = {},
	},
	Answer = {
		Shots = {
			{
				Name = "The snap",
				Seconds = 1.3,
				From = { Pos = { -6.8, 2.6, -4.4 }, Look = { 0, 4, -2.2 }, Fov = 44, Roll = 4 },
				Keys = {
					{
						At = 0.22,
						Pos = { -6.4, 2.6, -4.2 },
						Look = { 0, 4, -2.2 },
						Fov = 43,
						Roll = 4,
						Ease = "Linear",
					},
					{ At = 0.32, Pos = { -4, 3.8, -4.2 }, Look = { 0, 4.4, -0.9 }, Fov = 42, Roll = -5, Ease = "In" },
					{
						At = 0.97,
						Pos = { -3.6, 3.8, -4 },
						Look = { 0, 4.5, -0.7 },
						Fov = 38,
						Roll = -6,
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
				From = { Pos = { -11, 1.4, -4 }, Look = { 0, 3.8, -3.2 }, Fov = 42, Roll = 4 },
				Keys = {
					{ At = 0.38, Pos = { -9.4, 1.4, -3.4 }, Look = { 0, 4, -2.6 }, Fov = 38, Roll = 5, Ease = "InOut" },
					{ At = 0.46, Pos = { -8.4, 1.8, -4 }, Look = { 0, 4, -3.4 }, Fov = 42, Roll = -4, Ease = "In" },
					{
						At = 0.86,
						Pos = { -10.2, 1.6, -4.4 },
						Look = { 0, 4.6, -4.8 },
						Fov = 50,
						Roll = -2,
						Ease = "Out",
					},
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
				Name = "Ladies and gentlemen",
				Seconds = 1.35,
				From = { Pos = { 1.6, 1.4, -8.6 }, Look = { 0, 4.8, 0 }, Fov = 50, Roll = 5 },
				To = { Pos = { 0.6, 1.9, -6.6 }, Look = { 0, 5, 0 }, Fov = 44, Roll = 0 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
				Caption = { Parody = "Class is in session!", Real = "Ladies and gentlemen..." },
			},
			{ Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" },
		},
		Short = {},
	},
	Victory = {
		Shots = {
			{
				Name = "And then he sees it",
				Seconds = 1.35,
				From = { Pos = { -2.2, 2, -8 }, Look = { 0, 4.6, 0 }, Fov = 46, Roll = -4 },
				To = { Pos = { -0.8, 3.6, -5.4 }, Look = { 0, 4.5, 0 }, Fov = 40, Roll = 2 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
			},
			{ Name = "Hand back", Seconds = 0.15, Ease = "InOut", Out = "Blend" },
		},
		Short = {},
	},
}
