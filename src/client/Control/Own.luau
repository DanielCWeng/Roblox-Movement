--!strict
--[[
	Own: what this client knows about its own fighter: stunned or not, which cooldowns run, which punch comes next. It is
	kept with the same pure modules the server uses, from the server's messages and from what Predict has already started, so that a press can be judged here and now. The server has the last word on all of it.
]]

local ChessClock = require("@game/ReplicatedStorage/Shared/Core/ChessClock")
local ClientTypes = require("../ClientTypes")
local Clocks = require("./Clocks")
local ComboChain = require("@game/ReplicatedStorage/Shared/Core/ComboChain")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Players = game:GetService("Players")
local Types = require("@game/ReplicatedStorage/Shared/Types")

export type Cast = {
	Id: number, -- minus the number of the press until the server has named it
	Seq: number,
	MoveId: string,
	Move: Types.Move,
	StartedAt: number, -- own time
	Extra: number, -- frames of recovery on top: a blocked punch
	Longer: number, -- frames that the server holds on to it: a grab, a walk
	NextMotion: number,
	Struck: boolean, -- the expected hit has been looked for
	HasHit: boolean, -- the server says it has hit somebody
	Target: ClientTypes.Body?,
	Point: Vector3?, -- where the press was aimed: a cord flies there
	Began: string, -- the move it was before it turned into another one
	CooldownKey: string?, -- started here, before the server has said so
}
export type Dash = { Kind: string, Seq: number, StartedAt: number, Arrived: boolean }

-- A block or dodge the server hasn't answered yet. A hit that arrives meanwhile was dealt before the server knew of it,
-- and will be taken back if the press was in time (server/Body/LateDefence): until the answer it doesn't stun us.
export type Defence = { Seq: number, Until: number, Stun: { Until: number, Kind: any }? } -- Until: own time

local Feel = Config.Feel
local FPS = Feel.FPS
local STUNS: { [string]: any } = { Hit = "Hitstun", GuardBreak = "GuardBreak", Stagger = "Parried", Freeze = "Stun" }

local DEFENCE_SLACK = 0.1 -- seconds on top of the ping
local STYLE_SLACK = 0.35 -- the same, for the server's word on a style

local Own = {
	Body = nil :: ClientTypes.Body?,
	State = FighterState.new(100),
	Chain = ComboChain.new(),
	Cooldowns = Cooldowns.new(),
	Clock = ChessClock.new(Feel.Clock, 0),
	Slots = {} :: { string },
	Special = "",
	Order = nil :: { number }?, -- which skill lies on which button, while they are shuffled (Core/Shuffle)
	Style = nil :: string?,
	Locked = {} :: { [string]: string }, -- moves that can't be used, and why
	Cast = nil :: Cast?,
	Dash = nil :: Dash?,
	AirDashes = 0, -- since the feet left the ground
	AirJumps = 0, -- the same
	Swings = 0, -- likewise, on a cord
	Blocking = false,
	Held = false, -- somebody has grabbed us
	Down = {} :: { [string]: boolean }, -- the buttons that are held just now; written by Predict
	Burst = 0, -- own time until which "Simul" is open
	Paces = {} :: { [string]: number }, -- slower or faster than usual, by reason; the server says so
	Defence = nil :: Defence?,
}

function Own.time(): number
	return if Own.Body then Clocks.time(Own.Body.Id) else 0
end

function Own.rate(): number
	return if Own.Body then Clocks.rate(Own.Body.Id) else 1
end

function Own.canAct(): (boolean, string?)
	if not Own.Body or Own.Held then
		return false, "Locked"
	end
	return FighterState.canAct(Own.State, Own.time())
end

function Own.isDown(): boolean
	return FighterState.isRagdolled(Own.State, Own.time())
end

-- The frame after which the own move is over.
function Own.lastFrame(): number
	local cast = Own.Cast
	return if cast then MovePhase.length(cast.Move) + cast.Extra + cast.Longer else 0
end

function Own.castFrame(): number
	local cast = Own.Cast
	return if cast then math.floor((Own.time() - cast.StartedAt) * FPS + 1e-6) + 1 else 0
end

-- A new body, or none: everything starts over.
function Own.become(body: ClientTypes.Body?)
	Own.Body = body
	Own.State = FighterState.new(100)
	Own.Chain = ComboChain.new()
	Own.Cooldowns = Cooldowns.new()
	Own.Clock = ChessClock.new(Feel.Clock, 0)
	Own.Cast, Own.Dash = nil, nil
	Own.Blocking, Own.Held, Own.Burst = false, false, 0
	Own.AirDashes, Own.AirJumps, Own.Swings = 0, 0, 0
	Own.Defence = nil
	table.clear(Own.Paces)
	if body then
		Own.Slots = body.Character.Slots
		Own.Special = body.Character.Special
		Own.Style = nil
		Own.Locked = {}
		Own.Order = nil
	end
end

local expected: any = nil -- the style we have changed to on our own word, and what was there before

--[[
	A move that changes the style counts on the own screen from the moment it is seen, not a round trip later. If the server
	says nothing about it (the move was interrupted over there), everything is as it was.
]]
function Own.expectStyle(style: string?, slots: { string }, special: string)
	local before = { Slots = Own.Slots, Special = Own.Special, Style = Own.Style, Body = Own.Body }
	expected = before
	Own.Slots, Own.Special, Own.Style = slots, special, style
	task.delay(Players.LocalPlayer:GetNetworkPing() + STYLE_SLACK, function()
		if expected == before and Own.Body == before.Body then
			Own.Slots, Own.Special, Own.Style = before.Slots, before.Special, before.Style
		end
	end)
end

local function fall(message: any)
	local state, now = Own.State, Own.time()
	if message.On then
		FighterState.startRagdoll(
			state,
			now,
			math.max(message.Frames, Feel.Ragdoll.MinFrames) / FPS,
			Feel.Ragdoll.GetUpFrames / FPS,
			Feel.Ragdoll.WakeUpIFrames / FPS,
			true,
			not message.Escapable
		)
	else
		FighterState.escapeRagdoll(state, now)
		state.getUpUntil = now + message.Frames / FPS
	end
end

function Own.defend(seq: number)
	if Own.canAct() then
		local wait = Players.LocalPlayer:GetNetworkPing() + DEFENCE_SLACK
		Own.Defence = { Seq = seq, Until = Own.time() + wait, Stun = nil }
	end
end

-- The server has answered, or should have: a stun that was held back is real after all.
function Own.settle(seq: number?)
	local defence = Own.Defence
	if defence and (seq == defence.Seq or (not seq and Own.time() > defence.Until)) then
		Own.Defence = nil
		local held, now = defence.Stun, Own.time()
		if held and held.Until > now then
			FighterState.applyStun(Own.State, now, held.Until - now, held.Kind)
		end
	end
end

local function stun(message: any)
	local now, defence = Own.time(), Own.Defence
	local kind = STUNS[message.Reason] or "Stun"
	if message.Frames == 0 then
		-- The blow has been taken back.
		FighterState.clearStun(Own.State)
		Own.Defence = nil
	elseif defence and message.Reason == "Hit" then
		defence.Stun = { Until = now + message.Frames / FPS, Kind = kind }
	else
		FighterState.applyStun(Own.State, now, message.Frames / FPS, kind)
	end
end

local onBody: { [string]: (any) -> () } = {
	Stun = stun,
	Ragdoll = fall,
	Pace = function(message)
		Own.Paces[message.Reason] = (if message.Share ~= 1 then message.Share else nil) :: any
	end,
	Held = function(message)
		Own.Held = message.By ~= nil
	end,
}

local onVitals: { [string]: (any) -> () } = {
	Slots = function(message)
		expected = nil
		Own.Slots, Own.Special, Own.Style, Own.Locked = message.Slots, message.Special, message.Style, message.Locked
		Own.Order = message.Order
	end,
	Cooldown = function(message)
		Cooldowns.clear(Own.Cooldowns, message.Move)
		local left = message.EndsAt - workspace:GetServerTimeNow()
		if message.Seconds > 0 and left > 0 then
			Cooldowns.start(Own.Cooldowns, message.Move, Own.time(), left)
		end
	end,
	Longer = function(message)
		if Own.Cast and Own.Cast.Id == message.Cast then
			Own.Cast.Longer = message.Frames
		end
	end,
	Confirm = function(message)
		Own.settle(message.Seq)
	end,
	Refuse = function(message)
		Own.settle(message.Seq)
	end,
	Clock = function(message)
		Own.Clock.time, Own.Clock.at = message.Seconds, Own.time()
	end,
	Passive = function(message)
		local open = message.Data.BurstSeconds
		if open then
			Own.Burst = Own.time() + open
		end
	end,
}

-- Called once, by ControlSystem, before anybody else who listens to these channels.
function Own.listen()
	for channel, handlers in { Body = onBody, Vitals = onVitals } :: { [string]: { [string]: (any) -> () } } do
		Net.listen(channel, function(message: any)
			local handler = handlers[message.Kind]
			if handler then
				handler(message)
			end
		end)
	end
end

return Own
