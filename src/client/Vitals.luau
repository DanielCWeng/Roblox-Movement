--!strict
--[[
	Vitals: the local fighter's numbers, for the HUD. Read them every frame; nothing here yields.
	Stuns, cooldowns, clock and buttons come from Control/Own, which prediction lives on; the rest from the server's
	Vitals messages (VitalsSystem passes them in). What runs down by itself runs down here.
]]

local Buttons = require("@game/ReplicatedStorage/Shared/Core/Buttons")
local ChessClock = require("@game/ReplicatedStorage/Shared/Core/ChessClock")
local ComboMeter = require("@game/ReplicatedStorage/Shared/Core/ComboMeter")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Movement = require("./Control/Movement")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Own = require("./Control/Own")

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
	Order: { number }?, -- while they are shuffled: which skill lies on which button
	Special: Slot?,
	Awaken: { Ready: boolean, Awake: boolean, SecondsLeft: number, DomainReady: boolean },
	DashReadyIn: number,
	FrontDashReadyIn: number,
	Guard: number, -- 0 to 1, 1 = about to break
	Statuses: { { Id: string, SecondsLeft: number } },
	Combo: { Hits: number, Damage: number },
	Passive: { [string]: any }, -- whatever the character's passive wants shown, e.g. { Card = "Encore" }
}

local EVAL = Config.Fight.Eval
local COMBO_SECONDS = 1.6 -- after the last hit the counter disappears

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
	Order = nil,
	Special = nil,
	Awaken = { Ready = false, Awake = false, SecondsLeft = 0, DomainReady = false },
	DashReadyIn = 0,
	FrontDashReadyIn = 0,
	Guard = 0,
	Statuses = {},
	Combo = { Hits = 0, Damage = 0 },
	Passive = {},
}

local eval = EvalBar.new()
local score = 0
local awake = { Awake = false, EndsAt = 0, Paused = false, Left = 0, DomainReady = false }
local guard = { Share = 0, At = 0 }
local passive: { [string]: any } = {}
local statuses: { [string]: number } = {} -- until, on the body's own time
local combo = ComboMeter.new()
local shown = EMPTY

local on: { [string]: (any) -> () } = {
	Meter = function(message)
		eval.value, score = message.Eval, message.Score
	end,
	Awake = function(message)
		awake.Awake, awake.EndsAt, awake.Paused = message.Awake, message.EndsAt, message.Paused
		awake.Left = math.max(0, message.EndsAt - workspace:GetServerTimeNow())
		awake.DomainReady = message.DomainReady
	end,
	Guard = function(message)
		guard.Share, guard.At = message.Share, Own.time()
	end,
	Passive = function(message)
		for name, value in message.Data do
			passive[name] = value
		end
	end,
}

function Vitals.heard(message: any)
	local handler = on[message.Kind]
	if handler then
		handler(message)
	end
end

function Vitals.status(id: string, seconds: number)
	statuses[id] = (if seconds > 0 then Own.time() + seconds else nil) :: any
end

function Vitals.has(id: string): boolean
	return (statuses[id] or 0) > Own.time()
end

function Vitals.landed(damage: number)
	ComboMeter.record(combo, os.clock(), damage, COMBO_SECONDS)
end

-- A new body: nothing of the old one counts any more. What the server says about the new one comes after this (OwnMail).
function Vitals.reset()
	EvalBar.reset(eval)
	ComboMeter.reset(combo)
	score, guard.Share = 0, 0
	awake.Awake, awake.DomainReady, awake.Left = false, false, 0
	table.clear(passive)
	table.clear(statuses)
end

local function slot(button: string): Slot?
	local body = Own.Body
	if not body then
		return nil
	end
	local cast = Own.Cast
	local meaning = Buttons.meaning(body.Character, {
		Slots = Own.Slots,
		Special = Own.Special,
		Order = Own.Order,
		Airborne = Movement.isAirborne(),
		Casting = if cast then cast.MoveId else nil,
		Frame = Own.castFrame(),
	}, button)
	local move = meaning and body.Character.Moves[meaning.Move]
	if not (meaning and move) then
		return nil
	end
	local key = MoveClass.cooldownKey(body.Character, meaning.Move)
	local whole = body.Character.Moves[key]
	return {
		Move = meaning.Move,
		Name = move.Tag or Names.text(move.Name),
		Labels = move.Labels or {},
		ReadyIn = Cooldowns.remaining(Own.Cooldowns, key, Own.time()),
		Cooldown = (whole and whole.Cooldown) or move.Cooldown or 0,
		Locked = Own.Locked[key] or Own.Locked[meaning.Move],
		Lit = meaning.How ~= "Start",
	}
end

local function guardNow(): number
	local block = Config.Feel.Block
	local rested = Own.time() - guard.At - block.GuardRegenDelaySeconds
	return math.max(0, guard.Share - math.max(0, rested) * block.GuardRegenPerSecond / block.GuardMeterMax)
end

local function statusList(): { { Id: string, SecondsLeft: number } }
	local list = {}
	local now = Own.time()
	for id, untilTime in statuses do
		if untilTime > now then
			table.insert(list, { Id = id, SecondsLeft = untilTime - now })
		else
			statuses[id] = nil
		end
	end
	table.sort(list, function(a, b)
		return a.Id < b.Id
	end)
	return list
end

local function build(): Vitals
	local body = Own.Body
	if not body then
		return EMPTY
	end
	local now = Own.time()
	local model = body.Model
	local slots: { Slot } = {}
	for i = 1, 4 do
		local one = slot(`Skill{i}`)
		if one then
			table.insert(slots, one)
		end
	end
	local seconds = ChessClock.remaining(Own.Clock, Config.Feel.Clock, now)
	local isScore = body.Character.Meter == "Score"
	local needed = body.Character.Passive.Params.PointsToAwaken or math.huge
	local left = if awake.Paused then awake.Left else math.max(0, awake.EndsAt - workspace:GetServerTimeNow())
	local health = (model:GetAttribute("Health") :: number?) or 0
	local running = ComboMeter.currentCount(combo, os.clock(), COMBO_SECONDS)
	return {
		Alive = health > 0,
		Character = body.Character.Id,
		Health = health,
		MaxHealth = (model:GetAttribute("MaxHealth") :: number?) or body.Character.Health,
		Meter = body.Character.Meter,
		Eval = eval.value,
		EvalText = EvalBar.display(eval, EVAL),
		Score = score,
		ClockSeconds = seconds,
		ClockText = ChessClock.format(seconds),
		CanEscape = Own.isDown() and seconds >= Config.Feel.Clock.EscapeCostSeconds,
		CanBurst = Own.Burst > now,
		Slots = slots,
		Order = Own.Order,
		Special = slot("Special"),
		Awaken = {
			Ready = not awake.Awake and (if isScore then score >= needed else EvalBar.isMate(eval, EVAL)),
			Awake = awake.Awake,
			SecondsLeft = if awake.Awake then left else 0,
			DomainReady = awake.DomainReady,
		},
		DashReadyIn = Cooldowns.remaining(Own.Cooldowns, "Dash", now),
		FrontDashReadyIn = Cooldowns.remaining(Own.Cooldowns, "FrontDash", now),
		Guard = guardNow(),
		Statuses = statusList(),
		Combo = { Hits = running, Damage = if running > 0 then combo.comboDamage else 0 },
		Passive = passive,
	}
end

-- Once a frame, by VitalsSystem; everybody who reads in the same frame gets the same table.
function Vitals.step()
	shown = build()
end

function Vitals.read(): Vitals
	return shown
end

return Vitals
