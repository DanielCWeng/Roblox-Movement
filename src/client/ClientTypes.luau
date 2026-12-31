--!strict
--[[
	ClientTypes: the client-side shapes that characters, controls, moves, screens, modes and the map share.
	docs/v3/ARCHITECTURE.md, sections 4 and 5, explains how they are used.
]]

local KeyframeSampler = require("@game/ReplicatedStorage/Shared/Core/KeyframeSampler")
local Types = require("@game/ReplicatedStorage/Shared/Types")

-- A Trove (shared/Vendor/Trove). Its own type is too clever for the type checker, so this is the part we use.
export type Maid = {
	Add: (Maid, thing: any, cleanUpMethod: string?) -> any,
	Connect: (Maid, signal: any, handler: (...any) -> ()) -> any,
	Remove: (Maid, thing: any) -> boolean,
	Clean: (Maid) -> (),
}

-- A fighter as this client sees it. Slow things (health, eval, title) come from attributes on the model.
export type Body = {
	Id: number,
	Model: Model,
	Root: BasePart,
	Humanoid: Humanoid,
	Character: Types.Character,
	Player: Player?,
	IsLocal: boolean,
	Costume: { [string]: Instance }, -- named pieces a plug-in may move, hide or throw
	Maid: Maid,
}

-- What an effect gets when it is called. `Wait` follows the fighter's own time, so hitstop and slow motion hold it too.
export type Cue = {
	Body: Body, -- who does it
	Victim: Body?,
	CastId: number,
	Move: Types.Move?,
	At: CFrame, -- where it happens
	Data: { [string]: any }, -- what the server sent along
	Mine: boolean, -- the local player did it or got it: full shake, full sound
	Detail: number, -- 0.25 to 1: how much to draw, from distance, crowd and device
	Maid: Maid, -- cleaned when the cast ends or its fighter disappears
	Wait: (Cue, frames: number) -> (),
}

export type Effect = (Cue) -> ()

-- The character's Main, Accent and Ink, or the ones the player bought.
export type CostumeColors = { Main: Color3, Accent: Color3, Ink: Color3, Outfit: string? } -- Outfit: Model/Outfits

-- client/Characters/<Id>/Costume.luau
export type Costume = {
	Skin: Types.Vec,
	Piece: string?, -- the chess piece this character turns into when knocked out; default Pawn
	-- Adds parts to a standard R15 body. Weld them, Massless, no collision. Return the pieces others need by name.
	Dress: (model: Model, maid: Maid, colors: CostumeColors) -> { [string]: Instance },
	Awaken: ((body: Body) -> ())?,
	Calm: ((body: Body) -> ())?,
	Double: ((double: Body) -> ())?, -- a copy for a scene has just been made
}

-- client/Characters/<Id>/Poses.luau. The names Idle, Walk, Sprint, M1_1 to M1_4, M1_Uppercut, M1_Downslam, DashFront, DashStrike,
-- DashBack, DashSide, Block, Win and Portrait replace the shared pose; every other name is free.
export type Poses = { [string]: KeyframeSampler.Anim }

-- A sheet in front of the lens, see Scenes/Canvas for the coordinates and layers. turn in degrees; clear: transparency.
export type Canvas = {
	Fill: (Canvas, color: Color3, clear: number?) -> (),
	Block: (
		Canvas,
		layer: number,
		x: number,
		y: number,
		wide: number,
		high: number,
		turn: number,
		color: Color3,
		clear: number?
	) -> (),
	Disc: (Canvas, layer: number, x: number, y: number, radius: number, color: Color3) -> (),
	Spike: (Canvas, layer: number, x: number, y: number, turn: number, long: number, wide: number, color: Color3) -> (),
}

-- What is drawn on a sheet. x, y: the point it is about, on the sheet. u: 0 to 1, how far its time has run.
export type Drawing = (canvas: Canvas, x: number, y: number, random: Random, u: number) -> ()

-- A place in a scene: a spot in its own coordinates, or a part of somebody.
export type Spot = Vector3 | { Of: number, Part: string }

-- One impact frame: a drawn picture that covers the screen for a moment while everything stands still.
export type Picture = {
	Seconds: number?, -- default: see Scenes/Pictures
	Paper: Color3,
	Ink: Color3, -- the figures
	Edge: Color3?, -- a line around them
	EdgeWidth: number?, -- studs, default 0.12
	Eyes: Color3?, -- eyes and mouth in the silhouette; nil: the colour of the paper
	Cast: { number }?, -- who is in it; default: whoever the shot shows
	Point: Spot?, -- of contact: what the drawing is about; default: the middle of the picture
	Draw: Drawing?, -- see Scenes/Marks
	-- A camera of its own, for close-ups: this far from that part; Side 0 is in front of the body, 90 on its right, Up above
	-- Only what lies within Around (1.2) studs of the part is drawn, so that no hand hides a face
	Close: {
		Of: number,
		Part: string,
		Studs: number,
		Fov: number,
		Side: number?,
		Up: number?,
		Roll: number?,
		Around: number?,
	}?,
	Roll: number?,
	Zoom: number?, -- 1.2: a fifth closer than the shot
}

-- What a scene's stage gets, once per shot. Everything put in Maid disappears when the shot ends; SceneMaid lasts longer.
export type Stage = {
	-- Doubles of the cast, made for this scene and already where the shot's Stand puts them: move, pose or undress them freely.
	-- nil if that player left. Never assume somebody is there. For whoever only watches: the real bodies, that stay put
	Cast: { Body? },
	Origin: CFrame, -- shot positions are relative to this
	Folder: Folder, -- put scenery here
	Seconds: number, -- length of this shot
	Short: boolean,
	Viewer: "Caster" | "Victim" | "Watcher",
	-- The scene has the camera. false: somebody watches from outside, or has cutscenes switched off. Then draw only what belongs
	-- in the open: no hands in front of the lens, no backdrops
	Close: boolean,
	Maid: Maid,
	SceneMaid: Maid,
	Memory: { [string]: any }, -- shared by the shots of one playing
	-- Runs every frame of this shot with the time in seconds. Must draw the same picture for the same time.
	Each: (Stage, (t: number) -> ()) -> (),
	-- The same, once everybody is placed and posed and the camera stands: for what hangs on a hand or hangs before the lens
	After: (Stage, (t: number, lens: CFrame, fov: number) -> ()) -> (),
	Once: (Stage, at: number, () -> ()) -> (), -- for effects that run by themselves (Fx); not for who joins later than that
	Pose: (Stage, index: number, pose: string, options: PoseOptions?) -> (),
	Face: (Stage, index: number, face: string, at: number?) -> (),
	Place: (Stage, index: number, feet: CFrame) -> (), -- in scene coordinates; only for paths that Stand can't describe
	Lens: (Stage, t: number) -> CFrame, -- where the camera is at this time of the shot, for things that hang in front of it
	World: (Stage, name: string?) -> (), -- for this shot: a set of this character's World module, or "Void", all black
	Sound: (Stage, name: string, at: number?) -> (),
	-- Beats that come faster, louder and higher from `from` on. At `hush` everything stops: the silence before a blow
	Swell: (Stage, from: number, hush: number) -> (),
	Blow: (Stage, name: string, at: number) -> (), -- the sound of the blow, and what still rolls after it

	-- Time. Everything above counts in the shot's own time: that stands still during a Hold and an Impact and creeps in a Slow.
	Hold: (Stage, at: number, seconds: number) -> (), -- hitstop: say it before anything that comes later in the shot
	-- For so many seconds of the clock the shot's time runs at this rate (0.1: a tenth). To see what a blow has done
	Slow: (Stage, at: number, seconds: number, rate: number) -> (),
	Impact: (Stage, at: number, pictures: { Picture }) -> (), -- impact frames; a Hold as long as they are
	-- An attack whose contact pose falls on `at`. Put the Impact there, or a frame later
	Strike: (Stage, index: number, pose: string, at: number, options: PoseOptions?) -> (),
	Twos: (Stage, from: number, to: number, perSecond: number?) -> (), -- poses change 12 times a second only, for a wind-up

	-- Camera and air. See docs/v3/CUTSCENES.md, section 10.
	Shake: (Stage, at: number, way: Vector3, seconds: number, turn: number?) -> (), -- way: studs to the right, up, back
	Whip: (Stage, at: number, seconds: number, turn: number?) -> (), -- blur and streaks of a fast camera
	Draw: (Stage, at: number, seconds: number, drawing: Drawing, point: Spot?) -> (), -- over the running picture
	Rim: (
		Stage,
		index: number,
		color: Color3,
		options: { Side: number?, Width: number?, At: number?, To: number? }?
	) -> (),
	Smear: (Stage, index: number, part: string, at: number, seconds: number, color: Color3, wide: number?) -> (),
	Grade: (Stage, properties: { [string]: any }) -> (), -- colours of this shot: Brightness, Contrast, Saturation, TintColor
	Focus: (Stage, studs: number, radius: number, far: number?, near: number?) -> (), -- depth of field; blur 0 to 1
}

-- At: seconds into the shot, default 0. Several poses in one shot follow each other.
export type PoseOptions = { At: number?, Speed: number?, Fade: number?, Mirror: boolean?, From: number? }

-- client/Characters/<Id>/Stage.luau: by scene, then by the Name of the shot. A shot without an entry just plays its camera.
-- `Ahead` in it isn't a scene: what is made before a scene begins, by scene (Scenes/Shelf).
export type Stages = { [string]: { [string]: (Stage) -> () } }

-- Makes something with many parts, outside the world, and calls rest(parts) after every few of them. What has to go
-- again goes into maid.
export type AheadMaker = (maid: Maid, rest: (parts: number) -> ()) -> any
export type Ahead = { Things: { [string]: AheadMaker }, Sets: { string } }

-- client/Characters/<Id>/World.luau: a domain interior.
export type World = {
	-- Builds a few parts per frame while the wind-up runs. Origin is the middle of the floor, y = 0 its top.
	Build: (folder: Folder, origin: CFrame, maid: Maid) -> (),
	Lighting: { [string]: any }, -- Lighting properties, plus tables ColorCorrection, Atmosphere, Bloom, Sky; false: none
	Cues: { [string]: (origin: CFrame, folder: Folder, data: { [string]: any }) -> () }, -- Domain.Show on the server
	-- What people outside see. May return a function that is told how whole it still is (1 to 0) when somebody strikes it.
	Shell: (folder: Folder, at: CFrame, radius: number, maid: Maid) -> ((share: number) -> ())?,
	Break: ((folder: Folder) -> ())?, -- 0.6 s
	-- Half of it, for a clash: the half behind +z for side 1, behind -z for side -1. May return a function that is told
	-- where the seam is (studs from the middle, along z), whenever it moves.
	Side: ((folder: Folder, origin: CFrame, side: number, maid: Maid) -> ((seam: number) -> ())?)?,
	Sets: { [string]: { Build: (folder: Folder, origin: CFrame, maid: Maid) -> (), Lighting: { [string]: any } } }?, -- for Stage.World
}

-- client/Characters/<Id>/Emotes.luau, by the emote's Id
-- FacesCamera: the player's own body first turns round to them. For emotes with a wall behind them.
export type Emote = { Pose: string, Loop: boolean?, FacesCamera: boolean?, Effect: Effect?, Sound: string? }
export type Emotes = { [string]: Emote }

-- client/Characters/<Id>/Sounds.luau: a name to one sound or a layered list, see Sound/Library
export type Sounds = { [string]: any }

return {}
