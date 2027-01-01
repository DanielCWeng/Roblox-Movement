--!strict
--[[
	Look: every measure of the interface, in design pixels. Design sizes are 1280 x 720 and, for phones, 844 x 390;
	Kit/Shape turns them into real ones. Colours and fonts are in Config.Art, what it should look like in docs/v3/ART.md, 7.
]]

return {
	-- Lines and shadows
	Line = 3,
	ThinLine = 2,
	Shadow = 4,
	ShadowOpacity = 0.28,
	RuleGap = 30, -- between the ruled lines of a scoresheet

	-- Writing
	Tiny = 14,
	Small = 16,
	Body = 18,
	Big = 23,
	Title = 30,
	Huge = 54,
	TitleOutline = 2, -- around writing over the world

	-- Tiles
	Rise = 2, -- pointed at
	Sink = 3, -- pressed
	TileHeight = 48,
	MainHeight = 56,
	Gap = 8,
	Pad = 14,

	-- Panels
	Margin = 20, -- to the edge of the screen
	MarginCompact = 8,
	PanelWidth = 640,
	PanelShare = 0.6, -- of the width at most: the rest shows the fight
	PanelShareCompact = 0.66,
	CardCompact = 420, -- the K.O. card on a phone held sideways
	Header = 56,
	TopBar = 58, -- real pixels that belong to Roblox

	-- Scale
	DesignShort = 720,
	DesignShortCompact = 390,
	CompactUnder = 540, -- real pixels of the shorter side
	LeastScale = 0.7,
	MostScale = 1.5,
	TvEdge = 0.05,

	-- Movement
	Slide = { Damping = 0.8, Frequency = 5 },
	Quick = { Damping = 1, Frequency = 9 },
	SlideFrom = 60, -- how far away a panel starts
	FadeSeconds = 0.1,

	-- The shelf with the figures, in studs
	Booth = { Between = 5.5, Forward = 4, Fov = 32, Above = 0.08, OtherPortraitShare = 0.34 },

	-- The case with everybody in it, for the first choice. High and Wide: studs every figure needs, with what they wear;
	-- Nearer: share of the way to the eye that the chosen one comes forward; Beside: of two sisters, from the middle
	Cabinet = { Fov = 20, High = 6.5, Wide = 5.2, Nearer = 0.17, Beside = 1.5, Lamp = 4 },

	-- Answers of the server
	AnswerSeconds = 3,

	-- Order of the layers. Fx/Screen draws its speed lines at 5 and its flash at 90.
	Layers = {
		World = 1,
		Hud = 10,
		Touch = 12,
		Strips = 14,
		Page = 30,
		Cards = 40,
		Toasts = 45,
		Bars = 60, -- letterbox and subtitles
		Curtain = 80,
	},
}
