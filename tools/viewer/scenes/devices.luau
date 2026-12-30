--[[
	Screens a player might have. Sizes are in Roblox's own GUI pixels (after the device's pixel ratio).
	safe = the notch and home-bar margins; topInset = height of Roblox's top bar.
]]
return {
	desktop = { width = 1920, height = 1080, topInset = 58, keyboard = true, mouse = true },
	laptop = { width = 1280, height = 720, topInset = 58, keyboard = true, mouse = true },
	tablet = {
		width = 1180,
		height = 820,
		topInset = 58,
		touch = true,
		safe = { left = 0, right = 0, top = 0, bottom = 20 },
	},
	phone = {
		width = 844,
		height = 390,
		topInset = 58,
		touch = true,
		safe = { left = 47, right = 47, top = 0, bottom = 21 },
	},
	small = { width = 667, height = 375, topInset = 58, touch = true },
	portrait = {
		width = 390,
		height = 844,
		topInset = 58,
		touch = true,
		safe = { left = 0, right = 0, top = 47, bottom = 34 },
	},
	tv = { width = 1920, height = 1080, topInset = 58, gamepad = true, tv = true },
}
