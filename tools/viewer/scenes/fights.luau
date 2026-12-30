--[[
	Scripted fights for `viewer fight <name>`: what each player presses. Both keep their camera on the other.
	distance = studs between them at the start.
]]
return {
	trade = {
		about = "A walks in and lands a full M1 string; B dashes out of the ragdoll and answers with THE ROOOOK!",
		distance = 14,
		length = 4.4,
		a = "0 W:0.55, 0.6 M1:1.3",
		b = "2.2 Q+D, 3.0 One",
	},
	block = {
		about = "A swings into B's raised guard, then front-dashes back in",
		distance = 5,
		length = 3,
		a = "0.2 M1:1.2, 2.0 Q+W",
		b = "0 F:1.6",
	},
	dash = {
		about = "A front-dashes across the gap at B, who dashes sideways at the last moment",
		distance = 18,
		length = 2,
		a = "0.2 Q+W",
		b = "0.45 Q+A",
	},
	clash = {
		about = "Both swing at the same moment",
		distance = 5,
		length = 2.5,
		a = "0.2 M1:1",
		b = "0.2 M1:1",
	},
	knight = {
		about = "A opens with the Knight Fork from range and follows with M1s",
		distance = 16,
		length = 3.5,
		a = "0.2 Three, 1.2 M1:1.2",
		b = "0 S:0.4",
	},
}
