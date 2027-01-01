--!strict
-- Settings: everything a player can change, with the value a new player has. Saved with the profile.
-- Read them on the client with client/Modes/Settings. The interface draws this list, in this order.

export type Setting = {
	Id: string,
	Page: string,
	Name: string,
	Default: any,
	Range: { number }?, -- low, high, step
	Choices: { string }?,
	Only: string?, -- "Touch", "Gamepad", "Mouse": shown for this device only
}

local Settings: { Setting } = {
	-- Controls
	{ Id = "ShiftLock", Page = "Controls", Name = "Turn on shift lock when I join", Default = false },
	{
		Id = "LockKey",
		Page = "Controls",
		Name = "Shift lock key",
		Default = "Left Shift",
		Choices = { "Left Shift", "Left Ctrl", "Both" },
		Only = "Mouse",
	},
	{ Id = "LockOnStun", Page = "Controls", Name = "Keep shift lock when I am hit", Default = true },
	{ Id = "Sensitivity", Page = "Controls", Name = "Camera speed", Default = 1, Range = { 0.2, 3, 0.05 } },
	{ Id = "AutoSprint", Page = "Controls", Name = "Sprint automatically", Default = true },
	{ Id = "AutoVault", Page = "Controls", Name = "Climb over things automatically", Default = true },
	{ Id = "HoldM1", Page = "Controls", Name = "Hold the button to keep punching", Default = true },
	{
		Id = "AimHelp",
		Page = "Controls",
		Name = "Aim help",
		Default = "Normal",
		Choices = { "Off", "Light", "Normal" },
	},
	{ Id = "ComboHelp", Page = "Controls", Name = "Teach me my first combo", Default = true },
	{ Id = "Shuffles", Page = "Controls", Name = "Opponents can mix up my skill buttons", Default = true },
	{ Id = "Vibration", Page = "Controls", Name = "Vibration", Default = true },
	{
		Id = "ButtonSize",
		Page = "Controls",
		Name = "Button size",
		Default = 1,
		Range = { 0.8, 1.5, 0.05 },
		Only = "Touch",
	},
	{ Id = "ButtonPlaces", Page = "Controls", Name = "Move the buttons", Default = {}, Only = "Touch" },
	-- Picture
	{
		Id = "Scenes",
		Page = "Picture",
		Name = "Full cutscenes",
		Default = "First time",
		Choices = { "First time", "Always", "Short", "Off" },
	},
	{ Id = "Shake", Page = "Picture", Name = "Camera shake", Default = 1, Range = { 0, 1, 0.1 } },
	{ Id = "Flashes", Page = "Picture", Name = "Bright flashes", Default = true },
	{ Id = "FieldOfView", Page = "Picture", Name = "Field of view", Default = 70, Range = { 60, 100, 1 } },
	{
		Id = "Effects",
		Page = "Picture",
		Name = "Effects",
		Default = "Auto",
		Choices = { "Auto", "Low", "Medium", "High" },
	},
	{ Id = "HeadFollow", Page = "Picture", Name = "Camera follows the head", Default = 0.5, Range = { 0, 1, 0.1 } },
	{ Id = "Subtitles", Page = "Picture", Name = "Subtitles", Default = true },
	{ Id = "Badges", Page = "Picture", Name = "Move badges", Default = "All", Choices = { "All", "Mine", "Off" } },
	{ Id = "ColorBlind", Page = "Picture", Name = "Colours for colour blindness", Default = false },
	{ Id = "OwnFace", Page = "Picture", Name = "Use my own hair and face", Default = false },
	-- Sound
	{ Id = "Volume", Page = "Sound", Name = "Overall volume", Default = 0.8, Range = { 0, 1, 0.05 } },
	{ Id = "Music", Page = "Sound", Name = "Music", Default = 0.6, Range = { 0, 1, 0.05 } },
	{
		Id = "OthersMusic",
		Page = "Sound",
		Name = "Other players' awakening music",
		Default = 0.6,
		Range = { 0, 1, 0.05 },
	},
	{ Id = "Voices", Page = "Sound", Name = "Voices", Default = 0.8, Range = { 0, 1, 0.05 } },
	-- Playing with others
	{
		Id = "DuelRequests",
		Page = "Others",
		Name = "Who can ask me for a duel",
		Default = "Everyone",
		Choices = { "Everyone", "Friends", "Nobody" },
	},
	{ Id = "Streamer", Page = "Others", Name = "Hide player names", Default = false },
}

return Settings
