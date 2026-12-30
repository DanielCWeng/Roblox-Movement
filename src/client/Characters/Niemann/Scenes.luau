--!nonstrict
--[[
	Niemann's scenes: camera, timing and words. What happens in each shot is staged in Stage.luau, following
	docs/v3/scenes/niemann.md. Lengths must match Scenes in
	shared/Characters/Niemann.luau (a test checks). The shape of this table is Types.Scene, by name.
]]
local Scenes = {
	Domain = {
		Shots = {
			{
				Name = "Collar",
				Seconds = 0.5,
				From = { Pos = { -2.2, 3.8, -6 }, Look = { 0, 4.1, 0 }, Fov = 42 },
				To = { Pos = { -1.8, 3.9, -5.4 }, Look = { 0, 4.2, 0 }, Fov = 40 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "Out",
				Out = "Cut",
				WindUp = true,
			},
			{
				Name = "Name plate",
				Seconds = 0.75,
				From = { Pos = { 0, 4, 6.5 }, Look = { 0, 3.1, 0 }, Fov = 42 },
				To = { Pos = { 0, 3.8, 5.6 }, Look = { 0, 3.1, 0 }, Fov = 42 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
				WindUp = true,
				Caption = "Set the board.",
			},
			{
				Name = "Snap",
				Seconds = 0.25,
				From = { Pos = { 0, 5, -9 }, Look = { 0, 5, 0 }, Fov = 60 },
				Ease = "Hold",
				Out = "Through",
			},
			{
				Name = "The show",
				Seconds = 1.55,
				From = { Pos = { 0, 5, -9 }, Look = { 0, 5, 0 }, Fov = 60 },
				To = { Pos = { -24, 11, -44 }, Look = { 3, 13, 14 }, Fov = 72 },
				Ease = "InOut",
				Out = "Cut",
				Title = "ALL THE STARS ALIGNED",
			},
			{
				Name = "The rules",
				Seconds = 0.95,
				From = { Pos = { -3, 6, -13 }, Look = { 0, 9.5, 12 }, Fov = 58 },
				To = { Pos = { 3, 6, -12 }, Look = { 0, 9.5, 12 }, Fov = 54 },
				Stand = {},
				Ease = "InOut",
				Out = "Cut",
				Caption = "Four rounds. Stop him.",
			},
			{
				Name = "In the spotlight",
				Seconds = 0.9,
				From = { Pos = { -7, 3, -7 }, Look = { 0, 4, -16 }, Fov = 50 },
				To = { Pos = { 7, 3, -7 }, Look = { 0, 4, -16 }, Fov = 50 },
				Stand = { false, { At = { 0, 0, -16 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Cut",
			},
			{
				Name = "No comment",
				Seconds = 0.85,
				From = { Pos = { 1.6, 4.2, -7 }, Look = { 0.1, 4.2, 0 }, Fov = 38 },
				To = { Pos = { 1.3, 4.2, -6.2 }, Look = { 0.1, 4.2, 0 }, Fov = 36 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "Out",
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
				Seconds = 0.3,
				From = { Pos = { 0, 4, -13 }, Look = { 0, 4, 0 }, Fov = 46 },
				To = { Pos = { 0, 4, -12 }, Look = { 0, 4, 0 }, Fov = 42 },
				Stand = { { At = { -3, 0, 0 }, Yaw = -60 }, { At = { 3, 0, -1 }, Yaw = 120 } },
				Ease = "Out",
				Out = "Cut",
			},
			{
				Name = "The climb",
				Seconds = 1,
				From = { Pos = { -22, 26, -12 }, Look = { -30, 18, 30 }, Fov = 52 },
				To = { Pos = { -42, 31, -6 }, Look = { -44, 29, 28 }, Fov = 46 },
				Stand = { { At = { -26.6, 24.6, 20.4 }, To = { -44.1, 31.8, 28.7 } } },
				Ease = "Linear",
				Out = "Cut",
			},
			{
				Name = "The board",
				Seconds = 0.55,
				From = { Pos = { 0, 7, -16 }, Look = { 0, 10, 13 }, Fov = 56 },
				To = { Pos = { 0, 7, -13 }, Look = { 0, 10, 13 }, Fov = 52 },
				Stand = {},
				Ease = "In",
				Out = "Cut",
			},
			{
				Name = "Red or green",
				Seconds = 0.75,
				From = { Pos = { 0, 3.4, -12 }, Look = { 0, 6, 0 }, Fov = 50 },
				To = { Pos = { 0, 3.4, -11 }, Look = { 0, 6.4, 0 }, Fov = 48 },
				Stand = { { At = { 0, 0, 0 } } },
				Ease = "Out",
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
				Seconds = 0.6,
				From = { Pos = { 0, 4, -14 }, Look = { 0, 5.6, 0 }, Fov = 50 },
				To = { Pos = { 0, 4, -13 }, Look = { 0, 5.6, 0 }, Fov = 48 },
				Ease = "Out",
				Out = "Cut",
			},
			{
				Name = "Alone",
				Seconds = 0.7,
				From = { Pos = { 5, 1.4, -6 }, Look = { 0, 3.4, 0 }, Fov = 42 },
				To = { Pos = { 4.6, 1.4, -5.6 }, Look = { 0, 3.6, 0 }, Fov = 40 },
				Ease = "Hold",
				Out = "Cut",
			},
			{
				Name = "Recount",
				Seconds = 0.9,
				From = { Pos = { 0, 6, -15 }, Look = { 0, 11, 14 }, Fov = 54 },
				To = { Pos = { 0, 7, -10 }, Look = { 0, 14, 14 }, Fov = 50 },
				Stand = {},
				Ease = "In",
				Out = "Cut",
				Caption = "Three lost. Still leading.",
			},
			{
				Name = "The stars line up",
				Seconds = 0.95,
				From = { Pos = { 0, 2.4, -8 }, Look = { 0, 7, 8 }, Fov = 62 },
				To = { Pos = { 0, 1.4, -13 }, Look = { 0, 27, 40 }, Fov = 88 },
				Stand = { { At = { 0, 0, 0 }, Yaw = 180 } },
				Ease = "InOut",
				Out = "Cut",
				Title = "STILL LEADING",
			},
			{
				Name = "Out",
				Seconds = 0.75,
				From = { Pos = { 2, 2, -22 }, Look = { 0, 5, 0 }, Fov = 56 },
				To = { Pos = { 1.6, 2.2, -20 }, Look = { 0, 5, 0 }, Fov = 54 },
				Stand = { { At = { 0, 0, -2 }, To = { 0, 0, -10 } } },
				Ease = "Out",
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
		Short = { { Shot = 3, Seconds = 0.5 }, { Shot = 4, Seconds = 0.6 }, { Shot = 6, Seconds = 0.4 } },
	},
	Finisher = {
		Shots = {
			{
				Name = "Tap",
				Seconds = 0.35,
				From = { Pos = { 7.5, 4.4, -2 }, Look = { 0, 4.2, -1.8 }, Fov = 40 },
				Stand = { { At = { 0, 0, 0 } }, { At = { 0, 0, -3.6 }, Yaw = 180 } },
				Ease = "Hold",
				Out = "Cut",
			},
			{
				Name = "He goes",
				Seconds = 0.9,
				From = { Pos = { 1.6, 4.2, 11 }, Look = { 0, 4, -3 }, Fov = 46 },
				To = { Pos = { 1.6, 4.2, 12 }, Look = { -0.3, 4, -3 }, Fov = 46 },
				Stand = { { At = { 0.6, 0, 0 }, Yaw = 180, To = { 2, 0, 5 } }, { At = { -2, 0, -6 }, Yaw = 180 } },
				Ease = "Linear",
				Out = "Cut",
			},
			{
				Name = "The mic",
				Seconds = 0.6,
				From = { Pos = { 1.8, 1.4, -5 }, Look = { 0, 2.8, 0 }, Fov = 50 },
				To = { Pos = { 1.8, 1, -5 }, Look = { 0, 1.4, 0 }, Fov = 50 },
				Stand = { { At = { 0, 0, 0.9 } } },
				Ease = "In",
				Out = "Cut",
			},
			{
				Name = "Behind him",
				Seconds = 1.15,
				From = { Pos = { 1.8, 3.8, -6.5 }, Look = { 0, 4.2, 3 }, Fov = 44 },
				To = { Pos = { 1.6, 3.8, -6 }, Look = { 0, 4.2, 3 }, Fov = 42 },
				Stand = { { At = { 0, 0, 3 } }, { At = { -6, 0, 14 }, Yaw = 180, To = { -6, 2.5, 19 } } },
				Ease = "Out",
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
			{ Shot = 1, Seconds = 0.3 },
			{ Shot = 3, Seconds = 0.4 },
			{ Shot = 4, Seconds = 0.6 },
			{ Shot = 5, Seconds = 0.3 },
		},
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
	{ Shot = 2, Seconds = 0.6 },
	{ Shot = 4, Seconds = 0.4 },
}

return Scenes
