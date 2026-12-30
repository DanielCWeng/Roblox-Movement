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
				Seconds = 1.25,
				From = { Pos = { -5.8, 2.6, -6 }, Look = { 0, 4, 0 }, Fov = 42, Roll = 5 },
				Keys = {
					{ At = 0.97, Pos = { -4.4, 3.4, -4.6 }, Look = { 0, 4.3, 0 }, Fov = 36, Roll = 2, Ease = "InOut" },
					{ At = 1.05, Pos = { -3.9, 3.6, -4.1 }, Look = { 0, 4.4, 0 }, Fov = 34, Roll = -3, Ease = "In" },
					{ At = 1.25, Pos = { -3.9, 3.6, -4 }, Look = { 0, 4.4, 0 }, Fov = 34, Roll = -3, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				WindUp = true,
			},
			{
				Name = "The show",
				Seconds = 2.3,
				From = { Pos = { 0, 1.3, -7.8 }, Look = { 0, 5.2, 0 }, Fov = 58, Roll = -3 },
				Keys = {
					{ At = 0.42, Pos = { 0, 1.4, -8.4 }, Look = { 0, 5.4, 0 }, Fov = 58, Roll = -2, Ease = "Linear" },
					{ At = 1.3, Pos = { -6, 2, -23.6 }, Look = { 4, 13, 14 }, Fov = 82, Roll = 4, Ease = "Out" },
					{ At = 2.3, Pos = { -7.4, 2.8, -26.4 }, Look = { 4, 13, 14 }, Fov = 78, Roll = -1, Ease = "InOut" },
				},
				Out = "Cut",
				Title = "ALL THE STARS ALIGNED",
				TitleAt = 0.7,
			},
			{
				Name = "The rules",
				Seconds = 1.35,
				From = { Pos = { -13, 3, 16 }, Look = { 0, 20, 58 }, Fov = 62, Roll = -7 },
				Keys = {
					{ At = 0.9, Pos = { -7, 6, 17 }, Look = { 0, 21, 58 }, Fov = 54, Roll = -2, Ease = "Out" },
					{ At = 1.35, Pos = { -5, 8, 19 }, Look = { 0, 21, 58 }, Fov = 54, Ease = "InOut" },
				},
				Stand = {},
				Out = "Cut",
				Caption = "Four rounds. Stop him.",
			},
			{
				Name = "In the spotlight",
				Seconds = 2,
				From = { Pos = { -5.8, 1.2, -8 }, Look = { 0, 3.6, -16 }, Fov = 50, Roll = 6 },
				Keys = {
					{ At = 0.85, Pos = { -4.4, 1, -9.4 }, Look = { 0, 4.6, -16 }, Fov = 46, Roll = 3, Ease = "InOut" },
					{ At = 0.95, Pos = { -4.7, 1.4, -8.6 }, Look = { 0, 4.8, -16 }, Fov = 52, Roll = -5, Ease = "Out" },
					{
						At = 1.5,
						Pos = { -4.4, 2.4, -7.6 },
						Look = { 0, 4.8, -16 },
						Fov = 50,
						Roll = -2,
						Ease = "InOut",
					},
				},
				Stand = { false, { At = { 0, 0, -16 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "No comment",
				Seconds = 1.3,
				From = { Pos = { 2.2, 3.6, -7 }, Look = { 0.1, 4.2, 0 }, Fov = 38, Roll = -4 },
				Keys = {
					{
						At = 0.75,
						Pos = { 1.5, 3.9, -5.4 },
						Look = { 0.1, 4.3, 0 },
						Fov = 32,
						Roll = -2,
						Ease = "Linear",
					},
					{ At = 0.95, Pos = { 1.5, 3.9, -6.4 }, Look = { 0.1, 4.1, 0 }, Fov = 40, Roll = 2, Ease = "Out" },
					{ At = 1.3, Pos = { 1.4, 4, -6.8 }, Look = { 0.1, 4.1, 0 }, Fov = 40, Roll = 1, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Blend",
				Caption = "...",
			},
			{
				Name = "Hand back",
				Seconds = 0.5,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = {
			{ Shot = 1, Seconds = 1.25 },
			{ Shot = 2, Seconds = 1.3 },
			{ Shot = 6, Seconds = 0.35 },
		},
	},
	Round = {
		Shots = {
			{
				Name = "The climb",
				Seconds = 1.25,
				From = { Pos = { -36, 43, 30 }, Look = { -58, 45, 55 }, Fov = 50, Roll = 8 },
				Keys = {
					{ At = 0.9, Pos = { -16, 57, 49 }, Look = { -31, 60, 66 }, Fov = 42, Roll = 2, Ease = "Out" },
					{
						At = 1.25,
						Pos = { -17.4, 57.6, 51 },
						Look = { -31, 61, 66 },
						Fov = 38,
						Roll = -2,
						Ease = "InOut",
					},
				},
				Stand = {},
				Out = "Cut",
			},
			{
				Name = "Red or green",
				Seconds = 1.65,
				From = { Pos = { 1.8, 1.5, -9.6 }, Look = { 0, 6, 0 }, Fov = 52, Roll = 5 },
				Keys = {
					{ At = 0.55, Pos = { 1.3, 1.5, -8.2 }, Look = { 0, 6, 0 }, Fov = 48, Roll = 3, Ease = "Linear" },
					{ At = 0.75, Pos = { 0.6, 2.4, -8 }, Look = { 0, 5.4, 0 }, Fov = 54, Roll = -4, Ease = "Over" },
					{ At = 1.41, Pos = { 0.4, 2.6, -7.2 }, Look = { 0, 5.2, 0 }, Fov = 50, Roll = -2, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Blend",
				Caption = "Still leading.",
				CaptionAt = 0.75,
			},
		},
		Short = { { Shot = 1, Seconds = 0.5 }, { Shot = 2, Seconds = 1 } },
	},
	Awakening = {
		Shots = {
			{
				Name = "Last place",
				Seconds = 1.35,
				From = { Pos = { 4.4, 1.6, -11 }, Look = { 0, 9, 16 }, Fov = 58, Roll = -4 },
				To = { Pos = { 2.6, 1.2, -8 }, Look = { 0, 7.4, 16 }, Fov = 56, Roll = -1 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "Recount",
				Seconds = 1.35,
				From = { Pos = { -5.6, 1.2, -13 }, Look = { 0, 14, 40 }, Fov = 54, Roll = 3 },
				To = { Pos = { -3.2, 2.2, -10 }, Look = { 0, 20, 50 }, Fov = 50 },
				Stand = { { At = { 0, 0, 0 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Cut",
				Caption = "Recount.",
			},
			{
				Name = "The stars line up",
				Seconds = 1.85,
				From = { Pos = { 1.6, 1.2, -8 }, Look = { 0, 11, 12 }, Fov = 72, Roll = -4 },
				Keys = {
					{ At = 0.85, Pos = { 0.4, 1, -13.4 }, Look = { 0, 26, 40 }, Fov = 86, Roll = -1, Ease = "InOut" },
					{ At = 1.5, Pos = { 0, 1, -15 }, Look = { 0, 25, 40 }, Fov = 82, Ease = "Out" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Title = "STILL LEADING",
				TitleAt = 1.3,
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = { { Shot = 2, Seconds = 0.75 }, { Shot = 3, Seconds = 1.6 }, { Shot = 4, Seconds = 0.3 } },
	},
	Finisher = {
		Shots = {
			{
				Name = "Tap",
				Seconds = 1.15,
				From = { Pos = { -5.8, 4.5, 2.8 }, Look = { 0.8, 4, -3.2 }, Fov = 42, Roll = 4 },
				Keys = {
					{
						At = 0.42,
						Pos = { -4.6, 4.3, 1.6 },
						Look = { 0.8, 4.1, -3.2 },
						Fov = 39,
						Roll = 1,
						Ease = "InOut",
					},
					{ At = 1.15, Pos = { -4.3, 4.3, 1.2 }, Look = { 0.7, 4.1, -3.2 }, Fov = 37, Ease = "Linear" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -3.6 }, Yaw = 180 } },
				Out = "Cut",
			},
			{
				Name = "He walks",
				Seconds = 1.25,
				From = { Pos = { -0.6, 1.2, 10.8 }, Look = { 0, 4, -3 }, Fov = 46, Roll = -3 },
				To = { Pos = { 0.2, 1.3, 9.8 }, Look = { 0, 4.2, -3 }, Fov = 44, Roll = -1 },
				Stand = { { At = { 0.6, 0, 0 }, Yaw = 180, To = { 2, 0, 5 } }, { At = { -3, 0, -6 }, Yaw = 180 } },
				Ease = "Linear",
				Out = "Cut",
			},
			{
				Name = "Behind him",
				Seconds = 2.2,
				From = { Pos = { 3, 1.7, -6.8 }, Look = { -3, 3.7, 6 }, Fov = 50, Roll = 3 },
				Keys = {
					{
						At = 0.78,
						Pos = { 2.6, 1.5, -5.8 },
						Look = { -3.2, 3.4, 6 },
						Fov = 48,
						Roll = 1,
						Ease = "InOut",
					},
					{ At = 0.95, Pos = { 2.6, 1.4, -7.2 }, Look = { -3.8, 4.6, 6 }, Fov = 54, Roll = -5, Ease = "Out" },
					{
						At = 1.6,
						Pos = { 2.3, 1.8, -6.4 },
						Look = { -3.8, 4.8, 6 },
						Fov = 50,
						Roll = -2,
						Ease = "InOut",
					},
				},
				Stand = { { At = { 0, 0, 3 } }, { At = { -11.5, 0, 11.5 }, Yaw = 180 } },
				Out = "Cut",
				Caption = { Parody = "It speaks. I don't.", Real = "Speaks for itself." },
				CaptionAt = 1.4,
			},
			{
				Name = "Hand back",
				Seconds = 0.4,
				Ease = "InOut",
				Out = "Blend",
			},
		},
		Short = {
			{ Shot = 1, Seconds = 0.6 },
			{ Shot = 3, Seconds = 1.8 },
			{ Shot = 4, Seconds = 0.3 },
		},
	},
	Strike = {
		Shots = {
			{
				Name = "Turn it up",
				Seconds = 1.35,
				From = { Pos = { 0.6, 1.2, 9.2 }, Look = { 0.2, 5.2, -8 }, Fov = 58, Roll = -5 },
				Keys = {
					{
						At = 0.4,
						Pos = { 0.6, 1.2, 8.2 },
						Look = { 0.2, 5.2, -8 },
						Fov = 54,
						Roll = -3,
						Ease = "Linear",
					},
					{ At = 0.52, Pos = { 0.4, 0.9, 10 }, Look = { 0.2, 6, -8 }, Fov = 62, Roll = 4, Ease = "Out" },
					{ At = 0.84, Pos = { 0.6, 1, 8.6 }, Look = { 0.3, 6.4, -8 }, Fov = 58, Roll = 2, Ease = "InOut" },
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
				Seconds = 1.3,
				From = { Pos = { -7.4, 3.9, -4.6 }, Look = { 0, 4.1, -2.3 }, Fov = 42, Roll = 4 },
				Keys = {
					{
						At = 0.4,
						Pos = { -6.8, 3.8, -4.8 },
						Look = { 0, 4.1, -2.3 },
						Fov = 40,
						Roll = 3,
						Ease = "Linear",
					},
					{ At = 0.5, Pos = { -5.8, 3.4, -5.6 }, Look = { 0, 4.2, -1.8 }, Fov = 46, Roll = -4, Ease = "Out" },
					{ At = 0.97, Pos = { -5, 3.7, -6 }, Look = { 0.1, 4.4, -1 }, Fov = 41, Roll = -2, Ease = "Linear" },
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
				Seconds = 1.4,
				From = { Pos = { 6.4, 1.2, -10.4 }, Look = { 0, 3.9, -1.6 }, Fov = 46, Roll = -5 },
				Keys = {
					{
						At = 0.38,
						Pos = { 5.6, 1.2, -9.6 },
						Look = { 0, 3.9, -1.6 },
						Fov = 44,
						Roll = -4,
						Ease = "Linear",
					},
					{ At = 0.5, Pos = { 5.2, 1, -11 }, Look = { 0, 6, -1 }, Fov = 58, Roll = 4, Ease = "Out" },
					{ At = 0.88, Pos = { 4, 1.2, -11 }, Look = { 0, 5.4, 0 }, Fov = 56, Roll = 1, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -4.2 }, Yaw = 180 } },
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
				Seconds = 1.35,
				From = { Pos = { -1.2, 1, -11.4 }, Look = { 0, 4.4, 0 }, Fov = 52, Roll = 5 },
				Keys = {
					{ At = 0.42, Pos = { -0.8, 1, -11 }, Look = { 0, 4.4, 0 }, Fov = 51, Roll = 4, Ease = "Linear" },
					{ At = 0.55, Pos = { 0.6, 1.4, -8 }, Look = { 0, 4.6, 0 }, Fov = 54, Roll = -4, Ease = "Out" },
					{ At = 1.02, Pos = { 0.6, 2, -7 }, Look = { 0, 4.5, 0 }, Fov = 48, Roll = -2, Ease = "InOut" },
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "You can start now.",
			},
			HAND_BACK,
		},
		Short = {},
	},
	Victory = {
		Shots = {
			{
				Name = "Any comment",
				Seconds = 1.35,
				From = { Pos = { -2.6, 3.4, -7.4 }, Look = { 0.1, 4.2, 0 }, Fov = 38, Roll = 4 },
				Keys = {
					{
						At = 0.7,
						Pos = { -1.7, 3.8, -5.9 },
						Look = { 0.1, 4.3, 0 },
						Fov = 33,
						Roll = 2,
						Ease = "Linear",
					},
					{ At = 0.9, Pos = { -1.7, 3.8, -6.8 }, Look = { 0.1, 4.1, 0 }, Fov = 39, Roll = -2, Ease = "Out" },
					{
						At = 1.35,
						Pos = { -1.6, 3.9, -7 },
						Look = { 0.1, 4.1, 0 },
						Fov = 39,
						Roll = -1,
						Ease = "Linear",
					},
				},
				Stand = { { At = { 0, 0, 0 } } },
				Out = "Cut",
				Caption = "...",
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

return Scenes
