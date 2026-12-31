--!strict
--[[
	FightTypes: the server-side shapes that characters, bodies, moves, modes and the map share.
	docs/v3/ARCHITECTURE.md, sections 4 and 5, explains how they are used.
]]

local ChessClock = require("@game/ReplicatedStorage/Shared/Core/ChessClock")
local ComboChain = require("@game/ReplicatedStorage/Shared/Core/ComboChain")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Guard = require("@game/ReplicatedStorage/Shared/Core/Guard")
local Types = require("@game/ReplicatedStorage/Shared/Types")

-- A Trove (shared/Vendor/Trove). Its own type is too clever for the type checker, so this is the part we use.
export type Maid = {
	Add: (Maid, thing: any, cleanUpMethod: string?) -> any,
	Connect: (Maid, signal: any, handler: (...any) -> ()) -> any,
	Remove: (Maid, thing: any) -> boolean,
	Clean: (Maid) -> (),
}

-- One body that can fight: a player, a dummy or a sparring partner. Everything the rules know about it is here.
export type Fighter = {
	Id: number, -- unique in this server; the model carries it as the attribute FighterId
	Name: string, -- what the K.O. feed shows
	Player: Player?, -- nil for dummies
	Character: Types.Character,
	Kit: Kit,
	Model: Model,
	Root: BasePart,
	Humanoid: Humanoid,

	Arena: string, -- "Town", "Duel1" to "Duel4", "Domain1" to "Domain4". Fighters in different arenas can't meet
	Team: string?, -- same team can't hurt each other
	Safe: boolean, -- spawn protection, menus, scenes: can't hurt and can't be hurt

	State: FighterState.State, -- health, stuns, i-frames, ragdoll
	Guard: Guard.State,
	Chain: ComboChain.Chain, -- the M1 string
	Clock: ChessClock.Clock,
	Eval: EvalBar.Eval,
	Score: number, -- Fischer's pips; 0 for everyone else
	Cooldowns: Cooldowns.Cooldowns, -- by move id, on this fighter's own time
	Slots: { string }, -- the four skills on 1 to 4 right now
	Special: string,
	Style: string?, -- one of Character.Styles; changes the punches. Written by the plug-in together with Slots
	Cast: Cast?, -- the move being done
	Aim: Aim, -- the latest from this fighter
	Held: { [string]: boolean }, -- buttons that are down right now; written by Body/InputIntake
	Training: { [string]: boolean }, -- NoCooldowns, FullMeter, EndlessAwakening; set by Modes, only in the bays
	Memory: { [string]: any }, -- free for the character plug-in; emptied on a K.O. unless the name starts with "Keep"
	Maid: Maid, -- cleaned on a K.O. or when the fighter is removed
}

export type Aim = {
	Look: Vector3, -- unit, where the camera looks
	Point: Vector3, -- what is in the middle of the screen
	Move: Vector3, -- stick direction in the world, zero when standing
	Locked: boolean, -- shift lock
	Target: Fighter?, -- the fighter this player had in its sights; already checked for range and arena
}

-- One use of one move. A behaviour is a function that gets a Cast and runs through it from top to bottom; the runner
-- stops the thread and cleans the Maid the moment the fighter is interrupted. Every wait follows the fighter's own time.
export type Cast = {
	Id: number, -- shared with the clients, so effects know which cast they belong to
	Fighter: Fighter,
	Began: string, -- the move the button started; MoveId changes when it turns into another one
	MoveId: string,
	Move: Types.Move,
	Params: { [string]: any },
	Aim: Aim, -- as it was when the button was pressed; Fighter.Aim is the live one
	Air: boolean,
	Maid: Maid,
	Landed: { [Fighter]: string }, -- everybody touched so far and the outcome
	SetUp: Fighter?, -- whom the string before it has set up: Config.Fight.SetUp
	Target: Fighter?, -- who the move is about: the one in the sights, later the first one hit. Facing "Target" looks at them
	Instead: Cast?, -- the cast of the same fighter that this one cut short
	Paid: { Health: number, Eval: number }, -- what it cost, for moves that give it back
	Caught: Fighter?, -- an open counter caught this attacker
	CaughtFamily: string?,

	Startup: (Cast) -> (), -- waits until the first active frame
	Wait: (Cast, frames: number) -> (),
	Recover: (Cast) -> (), -- waits for the end of the active frames, then starts the recovery
	-- Hits now, once. Without arguments it uses Move.Hit. Returns who was really hit (not blocked, not dodged).
	Strike: (Cast, hit: Types.Hit?, at: CFrame?) -> { Fighter },
	-- Hits for this many frames; everyone at most once. Yields. from: also whoever stands between there and here, for moves
	-- that go through people: a player's own body has often passed them before the blow opens on the server.
	Sweep: (Cast, frames: number, hit: Types.Hit?, from: Vector3?) -> { Fighter },
	-- Hits one fighter without a shape test: throws, counters, delayed hits.
	Give: (Cast, victim: Fighter, hit: Types.Hit?) -> string,
	Shoot: (Cast, shot: Shot) -> (),
	-- Tells every client nearby to run the function called `cue` in the character's Effects module.
	Show: (Cast, cue: string, data: { [string]: any }?) -> (),
	Say: (Cast, line: string) -> (), -- subtitle, by its name in Character.Lines
	Again: (Cast) -> boolean, -- has the button been pressed again inside Move.Again's window?
	Turn: (Cast, moveId: string) -> (), -- go on as another move, without returning; the cooldown stays the first one's
	Become: (Cast, moveId: string) -> (), -- Turn, then run that move's own behaviour to its end
	Finish: (Cast) -> (), -- end now, without the rest of the recovery
	Stop: (Cast, reason: string) -> (), -- somebody else ends it: "Hit", "Dash", "Takeback", "Scene", "Knockout", "Removed"
	Frame: (Cast) -> number, -- how far it is, from 1
	Here: (Cast) -> CFrame, -- the middle of the body, turned the way the attack goes now
	-- Where a shot leaves the body, looking at what is in the middle of the screen. Default: chest height, 2 studs ahead.
	Muzzle: (Cast, offset: Vector3?) -> CFrame,
	Holding: (Cast) -> boolean, -- is the button of this move still down?
}

export type Shot = {
	From: CFrame,
	Speed: number,
	Range: number,
	Radius: number,
	Hit: Types.Hit?, -- default Move.Hit
	Gravity: number?,
	Bounces: number?,
	SteerDegreesPerSecond: number?, -- follows the owner's camera
	Pierces: boolean?,
	Look: string, -- the cue that draws it on clients; it is flown there too
	Touched: ((victim: Fighter?, at: CFrame, shot: Shot) -> ())?, -- a fighter or, with nil, a wall or the end
}

-- What a hit is about to do. BeforeHit hooks may change Damage, Outcome and the numbers in Hit (it is a copy).
export type Blow = {
	Attacker: Fighter,
	Victim: Fighter,
	Cast: Cast?,
	Move: Types.Move?,
	MoveId: string,
	Family: string, -- "Melee", "Projectile", "Grab", "Area", "Summon", "Domain"
	Hit: Types.Hit,
	Damage: number,
	Outcome: string, -- "Hit", "Blocked", "Parried", "GuardBreak", "Dodged", "Countered", "Armoured", "Clashed"
	FromBehind: boolean,
	Perfect: boolean, -- "Dodged" at the last moment
	Scene: string?, -- a kit asks in BeforeHit for a scene of its own instead of the finisher; the blow needn't be the last
	Killed: boolean, -- only true in AfterHit
}

export type Behaviour = (Cast) -> ()

-- What server/Characters/<Id>/init.luau returns. Everything except Moves is optional.
export type Kit = {
	Moves: { [string]: Behaviour }, -- by Move.Kind
	-- Extra conditions; the text goes to the player. Closed is known to their screen beforehand and dims the button; CanStart
	-- is for what changes from frame to frame.
	Closed: ((Fighter, moveId: string) -> string?)?,
	CanStart: ((Fighter, moveId: string) -> (boolean, string?))?,
	-- Before the first frame: cast.Move is a copy for this cast alone, so its numbers may be changed here.
	Starting: ((Fighter, Cast) -> ())?,
	Spawned: ((Fighter) -> ())?,
	ParryFrames: ((Fighter, attacker: Fighter, moveId: string) -> number?)?, -- a longer parry against this move
	Step: ((Fighter, dt: number) -> ())?, -- 60 per second on the fighter's own time; keep it cheap
	BeforeHit: ((Fighter, Blow) -> ())?, -- called for the attacker, then for the victim
	AfterHit: ((Fighter, Blow) -> ())?, -- the same, once everything has happened
	Knockout: ((Fighter, victim: Fighter) -> ())?,
	Awakened: ((Fighter) -> ())?,
	Calmed: ((Fighter) -> ())?, -- the awakening is over, for whatever reason
	Domain: DomainRules?,
}

export type Domain = {
	Id: string,
	Slot: number,
	Owner: Fighter,
	Inside: { Fighter }, -- without the owner
	Center: CFrame, -- middle of the floor; the owner's mark is at Center * CFrame.new(0, 0, 8)
	EndsAt: number, -- owner's fighter time
	Params: { [string]: any },
	Memory: { [any]: any },
	Maid: Maid,
	Close: (Domain, reason: string) -> (),
	Show: (Domain, cue: string, data: { [string]: any }?) -> (), -- to the character's World module, everyone inside
	LetOut: (Domain, Fighter) -> (), -- one of those inside is back on the map, beside the cover; the others stay
	SetFloor: (Domain, radius: number) -> (), -- the walls follow; whoever is outside is pushed in
	Affects: (Domain, Fighter) -> number, -- 1 full effect, 0 immune (Fischer), 0.5 afterwards
}

export type DomainRules = {
	Opened: ((Domain) -> ())?, -- the mark "Rule": the guaranteed effect. Everybody is still locked in the scene
	Step: ((Domain, dt: number) -> ())?, -- from the moment everybody can move
	Acted: ((Domain, Fighter, what: string) -> ())?, -- "M1", "Dash", "Skill", "Block"
	Hit: ((Domain, Blow) -> ())?, -- before the kits' own BeforeHit
	Closed: ((Domain, reason: string) -> ())?,
}

return {}
