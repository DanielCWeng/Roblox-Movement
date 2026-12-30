--!nonstrict
-- The scenes that belong to nobody: the domain clash and the Double King Walk. Staging notes: docs/v3/scenes/shared.md
local Types = require("@game/ReplicatedStorage/Shared/Types")

return Types.scenes({
	ClashOpen = {
		Shots = {
			{
				Name = "Same time",
				Seconds = 0.8,
				From = { Pos = { 0, 3.8, -9.5 }, Look = { 0, 4, 0 }, Fov = 46 },
				To = { Pos = { 0, 3.8, -8.6 }, Look = { 0, 4, 0 }, Fov = 44 },
				Ease = "Out",
				Out = "Cut",
				Caption = "Set the board.",
			},
			{
				Name = "Two lids",
				Seconds = 1,
				From = { Pos = { 24, 2, -8 }, Look = { 0, 9, -8 }, Fov = 84 },
				To = { Pos = { 22, 1.6, -8 }, Look = { 0, 17, -8 }, Fov = 94 },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "The seam",
				Seconds = 1.2,
				From = { Pos = { 15, 4, -8 }, Look = { 0, 4, -8 }, Fov = 60 },
				To = { Pos = { 44, 13, -8 }, Look = { 0, 11, -8 }, Fov = 64 },
				Ease = "InOut",
				Out = "Cut",
				Title = "TWO BOARDS",
			},
			{
				Name = "Line up",
				Seconds = 0.6,
				From = { Pos = { 13, 4.4, -8 }, Look = { 0, 4.4, -8 }, Fov = 62 },
				Ease = "Hold",
				Out = "Cut",
				Caption = "No tricks. Fight for it.",
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = { { Shot = 1, Seconds = 0.4 }, { Shot = 3, Seconds = 0.7 }, { Shot = 5, Seconds = 0.3 } },
	},
	ClashEnd = {
		Shots = {
			{
				Name = "It gives",
				Seconds = 0.45,
				From = { Pos = { 14, 3.4, -9 }, Look = { 0, 3.6, -9 }, Fov = 46 },
				To = { Pos = { 13, 3.4, -9 }, Look = { 0, 3.6, -9 }, Fov = 44 },
				Ease = "Out",
				Out = "Cut",
			},
			{
				Name = "The page turns",
				Seconds = 0.95,
				From = { Pos = { 22, 11, 2 }, Look = { 0, 2, -16 }, Fov = 56 },
				To = { Pos = { 24, 14, 4 }, Look = { 0, 2, -22 }, Fov = 60 },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "Hand back",
				Seconds = 0.3,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = { { Shot = 1, Seconds = 0.45 }, { Shot = 2, Seconds = 0.95 }, { Shot = 3, Seconds = 0.3 } },
	},
	DoubleKingWalk = {
		Shots = {
			{
				Name = "The walk",
				Seconds = 1,
				From = { Pos = { 15, 3, -7 }, Look = { 0, 3.6, -7 }, Fov = 44 },
				To = { Pos = { 12.5, 3, -7 }, Look = { 0, 3.8, -7 }, Fov = 44 },
				Ease = "Linear",
				Out = "Cut",
			},
			{
				Name = "King to king",
				Seconds = 0.8,
				From = { Pos = { 0, 4.4, -7.5 }, Look = { 0, 4.4, 0 }, Fov = 32 },
				To = { Pos = { 0, 4.4, -6.4 }, Look = { 0, 4.4, 0 }, Fov = 30 },
				Ease = "In",
				Out = "Cut",
				Title = "DOUBLE KING WALK",
			},
			{
				Name = "Really?",
				Seconds = 0.5,
				From = { Pos = { 0, 4.4, -6.4 }, Look = { 0, 4.4, 0 }, Fov = 30 },
				Ease = "Hold",
				Out = "Cut",
			},
			{
				Name = "The shuffle",
				Seconds = 1.1,
				From = { Pos = { 0, 11, -13 }, Look = { 0, 2, 0 }, Fov = 44 },
				Ease = "Hold",
				Out = "Cut",
			},
			{
				Name = "He breaks",
				Seconds = 0.8,
				From = { Pos = { -3, 4.2, -8 }, Look = { 0, 3.6, 0 }, Fov = 42 },
				To = { Pos = { -2.6, 4.2, -7.2 }, Look = { 0, 3.6, 0 }, Fov = 40 },
				Ease = "Out",
				Out = "Cut",
			},
			{
				Name = "Draw",
				Seconds = 0.7,
				From = { Pos = { 0, 9, -20 }, Look = { 0, 3, 0 }, Fov = 50 },
				To = { Pos = { 0, 10, -22 }, Look = { 0, 3, 0 }, Fov = 54 },
				Ease = "Out",
				Out = "Cut",
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = { { Shot = 2, Seconds = 0.6 }, { Shot = 6, Seconds = 0.6 }, { Shot = 7, Seconds = 0.4 } },
	},
})
