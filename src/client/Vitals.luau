--!strict
--[[
	Vitals: the local fighter's numbers, for the HUD. Owner: CORE_KIT. Read them every frame; nothing here yields.
]]

export type Slot = {
	Move: string, -- what a press would start now, by Core/Buttons: air version, second press and all
	Name: string,
	Labels: { string },
	ReadyIn: number, -- seconds; 0 = ready
	Cooldown: number, -- the whole cooldown, for the sweep
	Locked: string?, -- "Traded", "Meter", "NoTarget": greyed out, with this reason
	Lit: boolean, -- can be pressed again right now
}

export type Vitals = {
	Alive: boolean,
	Character: string,
	Health: number,
	MaxHealth: number,
	Meter: "Eval" | "Score",
	Eval: number, -- 0 to 100
	EvalText: string, -- "+3.2" or "M1"
	Score: number, -- 0 to 6
	ClockSeconds: number,
	ClockText: string,
	CanEscape: boolean,
	CanBurst: boolean,
	Slots: { Slot }, -- 1 to 4
	Special: Slot?,
	Awaken: { Ready: boolean, Awake: boolean, SecondsLeft: number, DomainReady: boolean },
	DashReadyIn: number,
	FrontDashReadyIn: number,
	Guard: number, -- 0 to 1, 1 = about to break
	Statuses: { { Id: string, SecondsLeft: number } },
	Combo: { Hits: number, Damage: number },
	Passive: { [string]: any }, -- whatever the character's passive wants shown, e.g. { Card = "Encore" }
}

local Vitals = {}

local EMPTY: Vitals = {
	Alive = false,
	Character = "Gotham",
	Health = 0,
	MaxHealth = 100,
	Meter = "Eval",
	Eval = 0,
	EvalText = "0.0",
	Score = 0,
	ClockSeconds = 10,
	ClockText = "0:10.0",
	CanEscape = false,
	CanBurst = false,
	Slots = {},
	Special = nil,
	Awaken = { Ready = false, Awake = false, SecondsLeft = 0, DomainReady = false },
	DashReadyIn = 0,
	FrontDashReadyIn = 0,
	Guard = 0,
	Statuses = {},
	Combo = { Hits = 0, Damage = 0 },
	Passive = {},
}

function Vitals.read(): Vitals
	return EMPTY
end

return Vitals
