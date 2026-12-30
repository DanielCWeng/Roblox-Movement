--!strict
--[[
	ClientTypes: the client-side shapes that character plug-ins, FEEL, KIT, INTERFACE, MODES and MAP share.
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
export type CostumeColors = { Main: Color3, Accent: Color3, Ink: Color3 }

-- client/Characters/<Id>/Costume.luau
export type Costume = {
	Skin: Types.Vec,
	Piece: string?, -- the chess piece this character turns into when knocked out; default Pawn
	-- Adds parts to a standard R15 body. Weld them, Massless, no collision. Return the pieces others need by name.
	Dress: (model: Model, maid: Maid, colors: CostumeColors) -> { [string]: Instance },
	Awaken: ((body: Body) -> ())?,
	Calm: ((body: Body) -> ())?,
}

-- client/Characters/<Id>/Poses.luau. The names Idle, Walk, Sprint, M1_1 to M1_4, M1_Uppercut, M1_Downslam, DashFront, DashStrike,
-- DashBack, DashSide, Block, Win and Portrait replace the shared pose; every other name is free.
export type Poses = { [string]: KeyframeSampler.Anim }

-- What a scene's stage gets, once per shot. Everything put in Maid disappears when the shot ends; SceneMaid lasts longer.
export type Stage = {
	-- Doubles of the cast, made for this scene and already where the shot's Stand puts them: move, pose or undress them freely.
	-- nil if that player left. Never assume somebody is there
	Cast: { Body? },
	Origin: CFrame, -- shot positions are relative to this
	Folder: Folder, -- put scenery here
	Seconds: number, -- length of this shot
	Short: boolean,
	Viewer: "Caster" | "Victim" | "Watcher",
	Maid: Maid,
	SceneMaid: Maid,
	Memory: { [string]: any }, -- shared by the shots of one playing
	-- Runs every frame of this shot with the time in seconds. Must draw the same picture for the same time.
	Each: (Stage, (t: number) -> ()) -> (),
	Pose: (Stage, index: number, pose: string) -> (),
	Place: (Stage, index: number, feet: CFrame) -> (), -- in scene coordinates; only for paths that Stand can't describe
	World: (Stage, name: string?) -> (), -- swaps to a world of this character, nil: back to the map
	Sound: (Stage, name: string, at: number?) -> (),
}

-- client/Characters/<Id>/Stage.luau: by scene, then by the Name of the shot. A shot without an entry just plays its camera.
export type Stages = { [string]: { [string]: (Stage) -> () } }

-- client/Characters/<Id>/World.luau: a domain interior.
export type World = {
	-- Builds a few parts per frame while the wind-up runs. Origin is the middle of the floor, y = 0 its top.
	Build: (folder: Folder, origin: CFrame, maid: Maid) -> (),
	Lighting: { [string]: any }, -- Lighting properties, plus ColorCorrection = {...}, Atmosphere = {...}, Sky = {...}
	Cues: { [string]: (origin: CFrame, folder: Folder, data: { [string]: any }) -> () }, -- Domain.Show on the server
	Shell: (folder: Folder, at: CFrame, radius: number, maid: Maid) -> (), -- what people outside see
	Break: ((folder: Folder) -> ())?, -- 0.6 s
	Side: ((folder: Folder, origin: CFrame, side: number, maid: Maid) -> ())?, -- half of it, for a clash
}

-- client/Characters/<Id>/Emotes.luau, by the emote's Id
export type Emotes = { [string]: { Pose: string, Loop: boolean?, Effect: Effect?, Sound: string? } }

-- client/Characters/<Id>/Sounds.luau: a name to one sound or a layered list, see Sound/Library
export type Sounds = { [string]: any }

return {}
