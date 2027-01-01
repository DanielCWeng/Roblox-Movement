--!strict
--[[
	Types: the shapes every part of the game agrees on. docs/v3/ARCHITECTURE.md explains them.

	Data files hold positions as { x, y, z } so that tests can load them without Roblox. Offsets are in the
	fighter's own space: x right, y up, negative z in front.
	Frames are 60 per second and count from 1.
]]

export type Vec = { number }

export type Window = { From: number, To: number }

-- Text that names a real person has two versions; shared/Names picks one. Everything else is a plain string.
export type Text = string | { Parody: string, Real: string }

------------------------------------------------------------------------------------------------
-- Moves
------------------------------------------------------------------------------------------------

export type Shape =
	{ Kind: "Box", Size: Vec, Offset: Vec }
	| { Kind: "Sphere", Radius: number, Offset: Vec? }
	| { Kind: "Cone", Radius: number, Degrees: number, Height: number }
	| { Kind: "Line", Length: number, Width: number, Height: number }

export type Launch = { Distance: number, Height: number } -- Height below 0 slams down

export type Hit = {
	Damage: number,
	At: number?, -- in a list of hits: frames after the first active frame. Later hits only reach who the first one reached
	Stun: number?, -- frames after hitstop; 0 or nil with Down set
	Stop: number?, -- hitstop frames
	Guard: number?, -- how much a block of this fills the guard meter
	Launch: Launch?,
	Push: { Distance: number, Frames: number }?, -- slides, no knockdown
	Down: number?, -- ragdoll frames
	Shape: Shape?,
	Blockable: boolean?, -- default true
	Parryable: boolean?, -- default true for melee, false for projectiles
	BreaksGuard: boolean?,
	Unescapable: boolean?, -- the chess clock can't get you out of this knockdown
	Grounded: boolean?, -- also hits fighters on the floor
	NonLethal: boolean?,
	Status: { Id: string, Seconds: number? }?,
	Shake: string?, -- Tiny, Light, Medium, Heavy
	Badge: string?, -- the badge the attacker gets, see Config.Badges
}

-- Who decides which way the body points during a phase. Rules in docs/v3/FEEL.md.
export type FacingRule = "Camera" | "Locked" | "Target" | "Travel" | "Free"

-- How a move carries its owner. Times are frames from the start of the move.
-- Beside: a leap with a target goes only as far as the target is, and lands next to it.
export type Motion =
	{ Kind: "Step", At: number, Frames: number, Distance: number }
	| { Kind: "Rush", At: number, Frames: number, Distance: number, Exit: number?, Steer: number?, StopAtTarget: boolean? }
	| {
		Kind: "Leap",
		At: number,
		Frames: number,
		Distance: number,
		Height: number,
		Side: number?,
		Beside: boolean?,
		StopAtTarget: boolean?,
	}
	| { Kind: "Blink", At: number, Distance: number?, Behind: boolean? }
	| { Kind: "Dive", At: number, Speed: number, Forward: number }
	| { Kind: "Walk", At: number, Frames: number, Speed: number }
	-- Straight through the air to the target, or to the point in the sights: at most Distance studs, ending Short of it.
	-- Level: without a target it goes straight ahead instead.
	| { Kind: "Zip", At: number, Speed: number, Distance: number, Short: number, Exit: number?, Level: boolean? }
	-- On a cord from the point in the sights (Core/Rope, numbers in Params.Rope), until something ends the move.
	| { Kind: "Swing", At: number }

export type Phases<T> = { Startup: T?, Active: T?, Recovery: T? }

export type Move = {
	Name: Text, -- on the button and in the move list
	Tag: string?, -- instead of the name on the button, where that would be too long to read
	Does: string?, -- what the button is for, in three or four words. Every skill and R has it; follow-ups don't
	Hint: string, -- one line for the move list, written to the player
	Kind: string, -- which behaviour runs it: a shared one (Strike, Projectile, ...) or the character's own
	Startup: number,
	Active: number,
	Recovery: number,
	Cooldown: number?, -- seconds, starts when the move starts
	Hit: Hit?,
	Hits: { Hit }?, -- several different hits, in order
	Every: number?, -- barrage: the hit repeats every this many frames while active
	Facing: Phases<FacingRule>?, -- default Camera, Locked, Locked
	Speed: Phases<number>?, -- share of walking speed; default Config.Feel.SpeedDuring
	Motion: { Motion }?,
	Armour: { From: number, To: number, Hits: number, Damage: number? }?, -- Damage = share still taken
	IFrames: Window?,
	Evasive: boolean?, -- its i-frames can earn a perfect dodge
	Air: string?, -- the move used instead when you are off the ground
	AirJump: boolean?, -- its recovery may be left for the second jump; otherwise that waits until the move is over
	Again: { Move: string, From: number, To: number }?, -- the same button pressed again inside this window
	Hold: string?, -- its button still down when the wind-up ends: the move it may turn into (Core/HookChoice)
	Loose: boolean?, -- any other button, jump and dash included, ends it at once
	With: { [string]: string }?, -- another button pressed during startup turns it into this move
	Chain: { From: number, Into: { string } }?, -- on hit, may be cancelled into "M1", "Dash", "Skill" from here
	Cost: { Eval: number? }?,
	Labels: { string }?, -- shown on the button; see Labels in docs/v3/CHARACTERS.md
	Whole: number?, -- damage of all of it together, where that isn't the sum of its hits: shown in lists and tables
	Finisher: boolean?, -- a K.O. by this move plays the character's finisher scene
	Cut: boolean?, -- when it lands, the signature cut Strike may play first (server/Fight/Cuts)
	Counter: { Catches: { string }, Into: string }?, -- active frames catch these attack families
	Family: string?, -- "Melee", "Projectile", "Grab", "Area", "Summon"; default Melee
	Params: { [string]: any }?, -- anything only this move's own behaviour reads
}

------------------------------------------------------------------------------------------------
-- Characters
------------------------------------------------------------------------------------------------

export type SceneTiming = {
	Full: number,
	Short: number,
	WindUp: number?, -- the part before anybody is locked
	Seen: number?, -- studs from which people outside it are told; nil: Config.Fight.Scenes.BystanderRadius
	Cut: boolean?, -- a signature cut: has no short version
	Skit: boolean?, -- a cut before or after a duel that tells a small story: up to four seconds and three shots
	Marks: { [string]: number }, -- seconds into the full scene: Swap, Rule, Hit, Return
	ShortMarks: { [string]: number },
}

-- How the lesson teaches one move (Core/LessonPlan). Everything but Say is only for moves whose numbers don't tell it.
export type LessonMove = {
	Say: string, -- what it does, or when to use it, in whole sentences. {press} and {key}: see Screens/Shared/LessonText
	King: string?, -- what he does meanwhile: "Stand", "Block", "Strike", "Away", "Run", "Busy"
	Studs: number?, -- how far away he stands
	Counts: string?, -- "Hit" or "Use", see Core/LessonPlan
	Times: number?, -- how often: twice for what is there and back
	Back: string?, -- the move this button has meanwhile, if the way back is one of its own
	Again: number?, -- press again so many seconds later; where the move has a window of its own (Again), that one counts
	Needs: string?, -- the follow-up that has to land, for a second press with the right timing
	First: { Move: string, Seconds: number }?, -- another skill before it, and how long before
	Hold: number?, -- seconds
	Wait: number?, -- seconds until one sees what comes of it, for what strikes later
	Hurt: boolean?, -- it heals: the learner begins with less health
}

export type Character = {
	Id: string,
	Order: number?, -- place in the character select; nil: nobody can choose it
	Name: Text,
	Role: string,
	Tagline: string,
	Plays: string, -- how they play, in one short line: the first thing the character select says about them
	Difficulty: number, -- 1 to 5
	Health: number,
	Walk: number?, -- default Config.Feel.Walk.Speed
	Sprint: number?,
	Scale: number?, -- body size, 1 = standard
	Colors: { Main: Vec, Accent: Vec, Ink: Vec }, -- 0 to 255
	Meter: "Eval" | "Score",
	Passive: { Name: string, Hint: string, Params: { [string]: any } },
	SecondJump: { Name: string, Hint: string }?, -- what their jump in the air is called; the rules are the same for all
	M1: { Hits: { [number]: { [string]: any } }?, Shape: Shape?, Hint: string }?, -- changes to Config.Feel.M1
	Styles: { [string]: { Name: string?, Slots: { string }, M1: { [string]: any }, Stature: { [string]: any }? } }?, -- ways to fight a character switches between
	Beside: string?, -- the style of somebody who stands next to them on the shelf of the character select
	Slots: { string }, -- skills 1 to 4
	Special: string, -- R
	Awakening: {
		Name: string,
		Hint: string,
		Slots: { string },
		Special: string?,
		Seconds: number?,
		Params: { [string]: any }?,
	},
	Lesson: { Awakened: string, Moves: { [string]: LessonMove } }?, -- Awakened: the one skill of the second kit it shows
	Domain: { Id: string, Name: string, Hint: string, Seconds: number, Params: { [string]: any } }?,
	Ultimate: string?, -- a move that replaces the domain (Fischer)
	Moves: { [string]: Move },
	Scenes: { [string]: SceneTiming },
	Lines: { [string]: Text }, -- subtitles by moment
	Meets: { [string]: Text }?, -- first words to another character, by id
	Outfits: { [string]: { [string]: string } }?, -- by the Outfit of a costume: other words for what he says otherwise
	Emotes: { { Id: string, Name: string, Hint: string } },
	-- Goal counts what Events.Deed reports. The character's plug-in reports it; those marked Duel are counted by server/Modes.
	Titles: { { Id: string, Name: string, Task: string, Goal: number, Duel: boolean? } },
	Sparring: {
		Range: number,
		Openers: { string },
		Punishes: { string },
		Finishers: { string },
		Avoids: { string }?,
		Reach: { [string]: number }?,
	},
}

------------------------------------------------------------------------------------------------
-- Scenes (client/Characters/<Id>/Scenes.luau)
------------------------------------------------------------------------------------------------

export type CameraKey = { Pos: Vec, Look: Vec, Fov: number, Roll: number? }
export type Ease = "In" | "Out" | "InOut" | "Linear" | "Hold" | "Over"
-- A stop on the camera's way: At seconds into the shot it is here. Ease is how it gets here from the stop before; Hold: a jump.
export type CameraStop = CameraKey & { At: number, Ease: Ease? }

-- Feet, and the turn in degrees: 0 faces negative z, 180 faces back, 90 faces negative x. Goes to To and ToYaw evenly over the shot.
export type StandKey = { At: Vec, Yaw: number?, To: Vec?, ToYaw: number? }

export type Shot = {
	Name: string,
	Seconds: number,
	From: CameraKey?, -- nil in the last shot: it blends to the player's own camera
	To: CameraKey?,
	Keys: { CameraStop }?, -- instead of To: whip pans, crash zooms and pushes have more than one speed
	-- Where each of the cast stands, in the order of the cast. false or left out: not in the picture.
	-- No Stand at all: everybody on their mark, see Scene.
	Stand: { StandKey | false }?,
	Ease: Ease,
	Out: "Cut" | "Through" | "Blend", -- how it leaves: hard cut, same camera goes on, blend to the live camera
	WindUp: boolean?, -- plays only for the caster
	OnVictim: boolean?, -- about whoever is watching: with several victims each one sees themselves in this shot
	Title: string?,
	TitleAt: number?, -- seconds into the shot, for a title that lets the impact frames go first
	Caption: Text?,
	CaptionAt: number?, -- the same for the line: said when there is something to say it about
	By: string?, -- who speaks, when it isn't the caster
}

-- 0, 0, 0 is the floor under the first fighter of the cast, who faces negative z. The second has its mark at 0, 0, -16.
-- What the audience of a scene sees are doubles, placed by each shot's Stand: docs/v3/ARCHITECTURE.md, section 7.
export type Scene = {
	Shots: { Shot },
	Short: { { Shot: number, Seconds: number } },
}

------------------------------------------------------------------------------------------------
-- Character files are too deeply nested for the type checker, so they go through this and are checked by
-- tests/specs/characters.spec.luau instead, which gives better messages anyway.
------------------------------------------------------------------------------------------------

local Types = {}

function Types.character(data: any): Character
	return data
end

return Types
