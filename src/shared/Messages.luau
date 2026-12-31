--!strict
--[[
	Messages: what the server says to clients, by Net channel. Only shapes, no code. Clients' own messages are in Net.
	Every message is a table with Kind. Times (At) are workspace:GetServerTimeNow(). Fighters are sent by their Id.
	docs/v3/ARCHITECTURE.md, section 6, says who sends what and when.
]]

local Types = require("./Types")

-- Channel "Fight": to everybody within Net range of what happened, always including those involved.
export type Fight =
	-- A cast begins. Seq: the button message it answers; only in the copy for the fighter's own player.
	{
		Kind: "Start",
		Fighter: number,
		Cast: number,
		Move: string,
		At: number,
		Air: boolean,
		Look: Vector3,
		Target: number?,
		Seq: number?,
		Startup: number?, -- frames, when this cast is quicker or slower than the data says
	}
	-- Goes on as another move
	| { Kind: "Turn", Fighter: number, Cast: number, Move: string, At: number, Target: number? }
	| { Kind: "End", Fighter: number, Cast: number, Reason: string } -- "Done", "Hit", "Chain", "Dash", "Takeback", "Scene", "Knockout"
	| {
		Kind: "Hit",
		Attacker: number,
		Victim: number,
		Cast: number?,
		Move: string,
		Outcome: string, -- as in FightTypes.Blow
		Damage: number,
		At: Vector3, -- contact point
		Direction: Vector3,
		Stop: number, -- hitstop frames, for both
		Stun: number, -- frames
		Shake: string?,
		Badge: string?,
		Killed: boolean,
		Perfect: boolean?, -- with "Dodged": a perfect dodge
	}
	| { Kind: "Show", Fighter: number, Cast: number, Cue: string, Data: { [string]: any }? }
	| { Kind: "Say", Fighter: number, Line: string } -- a key of Character.Lines, or "Meets/<Id>"
	| { Kind: "Dash", Fighter: number, Dash: string, Direction: Vector3, At: number } -- "Side", "Back", "Front", "Chase"
	| { Kind: "AirJump", Fighter: number, Direction: Vector3 } -- the second jump; flat, zero without a stick
	| { Kind: "Push", Fighter: number, Push: Push } -- so that others draw the same flight
	| { Kind: "Time", Fighters: { number }, Rate: number, Seconds: number, At: number } -- slow motion; 0 = hitstop; 0 seconds: as fast as ever again
	| { Kind: "Ragdoll", Fighter: number, On: boolean, Frames: number }
	| { Kind: "Status", Fighter: number, Id: string, Seconds: number, Info: any? } -- 0 seconds: over
	| {
		Kind: "Shot",
		Shot: number,
		Fighter: number,
		Cast: number,
		Look: string,
		From: CFrame,
		Speed: number,
		Range: number,
		Gravity: number,
		At: number,
	}
	| { Kind: "ShotTurn", Shot: number, Fighter: number, From: CFrame, At: number } -- reflected, bounced or steered
	| { Kind: "ShotEnd", Shot: number, At: CFrame, Victim: number? }
	| {
		Kind: "Minion",
		Minion: number,
		Fighter: number,
		Look: string,
		At: CFrame,
		Radius: number,
		Height: number,
	}
	| { Kind: "MinionSay", Minion: number, Cue: string, Data: { [string]: any }? }
	| { Kind: "MinionEnd", Minion: number, Reason: string }
	| { Kind: "Grab", Fighter: number, Victim: number, Offset: CFrame, Pose: string?, On: boolean }
	| { Kind: "Awaken", Fighter: number, On: boolean, Seconds: number }
	| { Kind: "Knockout", Victim: number, By: number?, Assists: { number }, Move: string }

-- Channel "Fx", unreliable: positions of what moves by itself, 15 times a second.
export type Fx = { Kind: "Minions", Ids: { number }, At: { CFrame } }

export type Push =
	{ Kind: "Launch", Direction: Vector3, Launch: Types.Launch, DownFrames: number, From: Vector3, At: number }
	| { Kind: "Slide", Direction: Vector3, Studs: number, Frames: number, Exit: number?, From: Vector3, At: number }
	| { Kind: "Stop", At: number }

-- Channel "Body": to the player whose body it is. Tell adds Fighter, whose body it is about; so in "Vitals".
export type Body =
	{ Kind: "Push", Push: Push }
	| { Kind: "Ragdoll", On: boolean, Frames: number, Escapable: boolean }
	| { Kind: "Stun", Frames: number, Reason: string } -- "Hit", "GuardBreak", "Stagger", "Freeze": no walking, no turning
	| { Kind: "Pace", Reason: string, Share: number } -- walks this much slower or faster; 1 ends it. server/Body/Pace
	| { Kind: "Held", By: number?, Offset: CFrame? } -- grabbed; nil: free again
	| { Kind: "Place", At: CFrame } -- a teleport; the camera turns with it
	| { Kind: "Correct", At: CFrame, Velocity: Vector3 } -- the movement check disagrees
	| { Kind: "Protected", Seconds: number } -- i-frames without a dash: get-up, spawn

-- Channel "Vitals": to the player whose numbers they are. Only what changed.
export type Vitals =
	-- Locked: reason by move id. Order: which skill lies on which button, while they are shuffled (Core/Shuffle)
	{
		Kind: "Slots",
		Slots: { string },
		Special: string,
		Style: string?,
		Locked: { [string]: string },
		Order: { number }?,
	}
	| { Kind: "Cooldown", Move: string, EndsAt: number, Seconds: number } -- also "Dash" and "FrontDash"; 0 seconds: ready
	| { Kind: "Clock", Seconds: number, At: number, PerSecond: number } -- the chess clock and how it is changing
	| { Kind: "Meter", Eval: number, Score: number }
	| { Kind: "Awake", Awake: boolean, EndsAt: number, Paused: boolean, DomainReady: boolean }
	| { Kind: "Guard", Share: number }
	| { Kind: "Longer", Cast: number, Frames: number } -- this move ends so much later than its data says
	| { Kind: "Again", Move: string, Lit: boolean } -- the button can be pressed again now
	| { Kind: "Passive", Data: { [string]: any } }
	| { Kind: "Confirm", Seq: number } -- a button that starts no cast: block, dash, escape
	| { Kind: "Refuse", Seq: number, Button: string, Reason: string }

-- Channel "Scene": cutscenes to those who are in them or near; domains to those inside or near.
export type Scene =
	{
		Kind: "Play",
		Scene: number,
		Fighter: number?, -- whose body it needs: the one of whoever gets this
		Owner: string, -- character id, or "Shared"
		Name: string,
		Cast: { number },
		Origin: CFrame,
		At: number, -- when it started
		Short: boolean,
		Viewer: string, -- "Caster", "Victim", "Watcher"
		Domain: number?, -- the slot whose world it opens
	}
	| { Kind: "Stop", Scene: number, Reason: string }
	| {
		Kind: "Domain",
		Slot: number,
		Fighter: number,
		Character: string, -- the owner's
		Center: CFrame, -- inside
		Shell: CFrame, -- outside, on the map
		Inside: { number },
		EndsAt: number,
	}
	| { Kind: "DomainShow", Slot: number, Cue: string, Data: { [string]: any }? }
	| { Kind: "DomainLeft", Slot: number } -- to whoever got out of one that still stands
	| { Kind: "DomainEnd", Slot: number, Reason: string }
	| { Kind: "Clash", Slot: number, Fighters: { number }, Seam: number, EndsAt: number } -- seam: studs from the middle

-- Channel "World".
export type World =
	-- One message for all that breaks in one step. Walls: { number, panels, number, panels, ... }, see Core/Panels.write.
	{ Kind: "Break", Blows: { { Things: { string }?, Walls: { any }?, From: Vector3, Power: number } } }
	| { Kind: "Ahead", Walls: { any } } -- to one player: your throw will go through these
	| { Kind: "Creak", Wall: number } -- a roof is about to come down; this is a piece of it
	| { Kind: "Return", Ids: { string } }
	| { Kind: "Wall", At: CFrame, Power: number } -- somebody hit a wall that didn't break
	| { Kind: "Throwable", Id: string, Fighter: number?, At: CFrame? } -- picked up, or lying there again
	| { Kind: "Cue", Name: string, Data: { [string]: any }? } -- bell, tower, secrets

-- Channel "Mode": one field of ClientState, or a toast. docs/v3/GAME.md, section 13.
export type Mode = { Field: string, Value: any } | { Toast: string, Data: { [string]: any } }

return {}
