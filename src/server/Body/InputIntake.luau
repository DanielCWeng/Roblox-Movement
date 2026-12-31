--!strict
--[[
	InputIntake: buttons from clients become moves, dashes, blocks and escapes.
	Holds the one input buffer (Config.Feel.Buffer) and writes fighter.Aim and fighter.Held. Skills go to Fight/Moves.start, G to Awakenings.press.

	A press is tried when it arrives and then in every step until it works, can't work in time, or the buffer runs out. Only
	the last press is kept. The buffer runs on the fighter's own time, so a hitstop never eats a press.
]]

local AirJumps = require("./AirJumps")
local Awakenings = require("../Fight/Awakenings")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Dashes = require("./Dashes")
local Escapes = require("./Escapes")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Ground = require("./Ground")
local Guard = require("@game/ReplicatedStorage/Shared/Core/Guard")
local LateDefence = require("./LateDefence")
local Meaning = require("../Fight/Meaning")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Moves = require("../Fight/Moves")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Ragdoll = require("./Ragdoll")
local Stature = require("@game/ReplicatedStorage/Shared/Core/Stature")
local Statuses = require("../Fight/Statuses")
local Tell = require("../Fight/Tell")
local WallHits = require("./WallHits")

type Fighter = FightTypes.Fighter
type Press = { Button: string, Seq: number?, Until: number, Aim: FightTypes.Aim, Meant: string? }
type Hands = {
	Waiting: Press?,
	LastSeq: number, -- the newest press that has already been dealt with
	BlockedAt: number, -- own time of the last press of the block button
	BlockReleased: number, -- and of the last time it was let go
}

local Feel = Config.Feel
local TARGET_RANGE = 120 -- a client may name somebody this far away as the one in its sights

-- Reasons that waiting can cure. Every other one is the end of a press.
local PASSING: { [string]: boolean } =
	{ Locked = true, Busy = true, Stunned = true, Cooldown = true, Hitstop = true, Airborne = true, TooEarly = true }
local WAIT = (Feel.Buffer.Frames + Feel.Buffer.Slack) / Feel.FPS

local InputIntake = {}

local hands: { [Fighter]: Hands } = setmetatable({}, { __mode = "k" }) :: any

local function handsOf(fighter: Fighter): Hands
	local own = hands[fighter]
	if not own then
		own = { Waiting = nil, LastSeq = 0, BlockedAt = -math.huge, BlockReleased = -math.huge }
		hands[fighter] = own
	end
	return own
end

------------------------------------------------------------------------------------------------
-- What a press does
------------------------------------------------------------------------------------------------

-- By the stick as it was when the button went down: a flick to the side is over before a waiting press gets its turn.
local function dash(fighter: Fighter, press: Press): (boolean, string?)
	local state, now = fighter.State, Fighters.time(fighter)
	local down = FighterState.isRagdolled(state, now)
	if down or (FighterState.isStunned(state, now) and Escapes.canBurst(fighter)) then
		return Escapes.press(fighter, press.Aim, press.Seq)
	end
	return Dashes.press(fighter, press.Aim, press.Seq)
end

local function move(fighter: Fighter, press: Press): (boolean, string?)
	if Moves.press(fighter, press.Button) then
		return true, nil
	elseif Dashes.isDashing(fighter) then
		return false, "Busy"
	end
	local id = Meaning.of(fighter, press.Button, press.Meant)
	if not id then
		return false, "Nothing"
	end
	fighter.Memory.KeepSeq = press.Seq
	local ok, reason = Moves.start(fighter, id, fighter.Aim)
	if ok then
		Guard.endBlock(fighter.Guard, Fighters.time(fighter), Feel.Block)
	end
	return ok, reason
end

local function awaken(fighter: Fighter, seq: number?): (boolean, string?)
	local ok, cast = FighterState.canAct(fighter.State, Fighters.time(fighter)), fighter.Cast
	local mayCut = cast and not Awakenings.isAwake(fighter) and MoveClass.yieldsToAwakening(cast.MoveId)
	if not ok then
		return false, "Stunned"
	elseif cast and not mayCut or Dashes.isDashing(fighter) then
		return false, "Busy"
	elseif Ground.isAirborne(fighter) then
		return false, "Airborne"
	end
	fighter.Memory.KeepSeq = seq
	local done, reason = Awakenings.press(fighter)
	fighter.Memory.KeepSeq = nil
	return done, reason
end

local function try(fighter: Fighter, press: Press): (boolean, string?)
	local button = press.Button
	if button == "Dash" or button == "Escape" then
		return dash(fighter, press)
	elseif button == "Awaken" then
		return awaken(fighter, press.Seq)
	end
	return move(fighter, press)
end

local function refuse(fighter: Fighter, press: Press, reason: string)
	if press.Seq then
		Tell.vitals(fighter, { Kind = "Refuse", Seq = press.Seq, Button = press.Button, Reason = reason })
	end
end

-- Will it still be so when the buffer runs out? Then there is no point in keeping the player waiting for the answer.
local function passesInTime(fighter: Fighter, press: Press, reason: string): boolean
	local now = Fighters.time(fighter)
	return PASSING[reason] == true
		and now < press.Until
		and (reason ~= "Stunned" or now + FighterState.freeIn(fighter.State, now) <= press.Until)
end

-- One attempt. Afterwards the press is either done, refused, or still waiting.
local function attempt(fighter: Fighter, own: Hands, press: Press)
	local ok, reason = try(fighter, press)
	if ok then
		own.Waiting = nil
		if press.Seq then
			own.LastSeq = press.Seq
			Tell.vitals(fighter, { Kind = "Confirm", Seq = press.Seq })
		end
	elseif not passesInTime(fighter, press, reason or "") then
		own.Waiting = nil
		own.LastSeq = press.Seq or own.LastSeq
		refuse(fighter, press, reason or "NotNow")
	end
end

------------------------------------------------------------------------------------------------
-- Blocking: never buffered, it counts while the button is held
------------------------------------------------------------------------------------------------

local function maySwingShield(fighter: Fighter): boolean
	if Stature.of(fighter.Character, fighter.Style).NoBlock then
		return false
	end
	local state, now = fighter.State, Fighters.time(fighter)
	local ok, reason = FighterState.canAct(state, now)
	return (ok or reason == "Blockstun") and fighter.Cast == nil and not Dashes.isDashing(fighter)
end

local function upholdBlock(fighter: Fighter, own: Hands)
	local guard, now = fighter.Guard, Fighters.time(fighter)
	local possible = maySwingShield(fighter)
	if guard.blocking then
		if not (fighter.Held.Block and possible) then
			Guard.endBlock(guard, now, Feel.Block)
		end
	elseif fighter.Held.Block and possible and FighterState.canAct(fighter.State, now) then
		if Statuses.act(fighter, "Block") then
			Fighters.endProtection(fighter)
			FighterState.clearIFrames(fighter.State, "WakeUp")
			-- The parry counts from the press, not from when the arm was free: holding the button is not a parry.
			local mashed = Guard.isMash(own.BlockedAt, own.BlockReleased, Feel.Parry, Feel.FPS)
			Guard.raise(guard, now, own.BlockedAt, not mashed, Feel.Block)
		else
			fighter.Held.Block = false
		end
	end
	if fighter.Model:GetAttribute("Blocking") ~= guard.blocking then
		fighter.Model:SetAttribute("Blocking", guard.blocking)
	end
end

------------------------------------------------------------------------------------------------
-- The door
------------------------------------------------------------------------------------------------

local function take(fighter: Fighter, button: string, down: boolean, seq: number?, meant: string?)
	local own = handsOf(fighter)
	local now = Fighters.time(fighter)
	if button == "AirJump" then
		AirJumps.claim(fighter, fighter.Aim.Move)
		return
	end
	fighter.Held[button] = down
	if button == "Jump" then
		fighter.Memory.JumpHeld = down
	elseif button == "Block" then
		-- The parry window runs on the defender's screen, where every blow is seen half a ping late and every press gets
		-- here another half later: so the press counts from a whole ping ago. LateDefence does the other half of it.
		local pressedAt = now - LateDefence.pingOf(fighter)
		if down then
			own.BlockedAt = pressedAt
			LateDefence.press(fighter, button, function()
				upholdBlock(fighter, own)
			end)
			if seq then
				Tell.vitals(fighter, { Kind = "Confirm", Seq = seq })
			end
		else
			own.BlockReleased = pressedAt
		end
	elseif down and not fighter.State.dead then
		if seq and seq <= own.LastSeq then
			return -- mashing: the client repeats the number of a press it is still waiting for
		end
		local old = own.Waiting
		if old and old.Seq ~= seq then
			refuse(fighter, old, "Replaced")
		end
		local press: Press = {
			Button = button,
			Seq = seq,
			Until = now + WAIT,
			Aim = fighter.Aim,
			Meant = meant,
		}
		own.Waiting = press
		if button == "Dash" then
			LateDefence.press(fighter, button, function()
				attempt(fighter, own, press)
			end)
		else
			attempt(fighter, own, press)
		end
	end
end

-- The sparring brain and tests press buttons through here too, exactly like a player.
function InputIntake.press(fighter: Fighter, button: string, down: boolean, aim: FightTypes.Aim?)
	if aim then
		fighter.Aim = aim
	end
	take(fighter, button, down, nil)
end

function InputIntake.step(_dt: number)
	for _, fighter in Fighters.all() do
		local own = handsOf(fighter)
		if fighter.State.dead then
			own.Waiting = nil
			continue
		end
		local waiting = own.Waiting
		if waiting then
			attempt(fighter, own, waiting)
		end
		upholdBlock(fighter, own)
		LateDefence.note(fighter)
	end
	Dashes.step()
	AirJumps.step()
	Ragdoll.step()
	WallHits.step()
end

local function targetOf(fighter: Fighter, id: number?): Fighter?
	local target = id and Fighters.get(id)
	if target and target ~= fighter and target.Arena == fighter.Arena then
		if (target.Root.Position - fighter.Root.Position).Magnitude <= TARGET_RANGE then
			return target
		end
	end
	return nil
end

-- Called once, by MeleeSystem.
function InputIntake.listen()
	Net.listen("Input", function(player: Player, message: any)
		local fighter = Fighters.ofPlayer(player)
		if not fighter then
			return
		end
		local stick = message.Move or Vector3.zero
		stick = Vector3.new(stick.X, 0, stick.Z)
		fighter.Aim = {
			Look = message.Look.Unit,
			Point = message.Point,
			Move = if stick.Magnitude > 1 then stick.Unit else stick,
			Locked = fighter.Aim.Locked,
			Target = targetOf(fighter, message.Target),
		}
		take(fighter, message.Button, message.Down, message.Seq, message.Meant)
	end)
	Net.listen("Aim", function(player: Player, message: any)
		local fighter = Fighters.ofPlayer(player)
		if fighter then
			fighter.Aim = table.clone(fighter.Aim)
			fighter.Aim.Look = message.Look.Unit
			fighter.Aim.Locked = message.Locked
		end
	end)
	Events.FighterRemoved:Connect(function(fighter)
		hands[fighter] = nil
	end)
end

return InputIntake
