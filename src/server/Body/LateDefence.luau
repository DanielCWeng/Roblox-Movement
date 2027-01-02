--!strict
--[[
	LateDefence: a block or dash that was in time on the defender's own screen is in time.

	A blow is decided here half a ping before the defender can see it, and their button takes another half to come back.
	So a press that left before the blow could be seen would always lose at a high ping. Instead the blow is taken back and
	dealt again, now against the defence, and the usual rules decide: parry, block, or dodge.
	Only for plain hits on somebody who was free to act; what has thrown, seized or killed them stays. docs/v3/FEEL.md, section 10.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Dashes = require("./Dashes")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Health = require("../Fight/Health")
local Hits = require("../Fight/Hits")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow
type Suffered = { Blow: Blow, At: number }

local FPS = Config.Feel.FPS
local Network = Config.Feel.Network

local LateDefence = {}

local free: { [Fighter]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local last: { [Fighter]: Suffered } = setmetatable({}, { __mode = "k" }) :: any

-- Every step, for every fighter: could they have defended themselves just now?
function LateDefence.note(fighter: Fighter)
	local state, now = fighter.State, Fighters.time(fighter)
	free[fighter] = not (
		fighter.Cast
		or Dashes.isDashing(fighter)
		or FighterState.isStunned(state, now)
		or FighterState.isLocked(state, now)
	)
end

local function canTakeBack(blow: Blow): boolean
	local hit = blow.Hit
	return blow.Outcome == "Hit"
		and not blow.Killed
		and not (hit.Down or hit.Launch or hit.Push or hit.Status)
		and blow.Family ~= "Grab"
end

local function suffered(blow: Blow)
	local victim = blow.Victim
	if blow.Outcome == "Hit" and victim.Player then
		last[victim] = if free[victim] and canTakeBack(blow) then { Blow = blow, At = os.clock() } else nil :: any
		free[victim] = false
	end
end

-- How long ago the picture was drawn that a press answers.
function LateDefence.pingOf(fighter: Fighter): number
	local player = fighter.Player
	return if player then math.min(player:GetNetworkPing(), Network.MaxLateDefenceSeconds) else 0
end

-- What this press was meant for, and how long before its contact (on the defender's screen) the press was made.
local function meantFor(fighter: Fighter): (Suffered?, number)
	local one = last[fighter]
	if not one or fighter.State.dead or not Fighters.get(one.Blow.Attacker.Id) then
		return nil, 0
	end
	local lead = one.At + LateDefence.pingOf(fighter) - os.clock()
	if lead < -Network.LateDefenceSlackFrames / FPS then
		return nil, 0
	end
	return one, math.max(0, lead)
end

local function protects(fighter: Fighter, button: string, blow: Blow): boolean
	if button == "Block" then
		return blow.Hit.Blockable ~= false and not blow.FromBehind
	end
	local dash = Config.Feel.Dash[Dashes.choose(fighter, fighter.Aim).Kind or ""]
	return dash ~= nil and dash.IFrames ~= nil
end

-- Is the defence up after the press? Then it counts from when it was pressed, as many seconds ago as given.
local function backdate(fighter: Fighter, button: string, ago: number): boolean
	local now = Fighters.time(fighter)
	if button == "Block" then
		local guard = fighter.Guard
		if guard.blocking then
			guard.blockStart = now - ago
		end
		return guard.blocking
	end
	for _, window in fighter.State.iframes do
		if window.IsDodge and window.To > now then
			window.ActionStart = now - ago
			return true
		end
	end
	return false
end

-- act does what the button does. Tries it as if the blow had not landed, if the press was in time for it.
function LateDefence.press(fighter: Fighter, button: string, act: () -> ())
	local one, lead = meantFor(fighter)
	if not one or not protects(fighter, button, one.Blow) then
		local dashing = Dashes.isDashing(fighter)
		act()
		if button == "Dash" and not dashing and Dashes.isDashing(fighter) then
			backdate(fighter, button, LateDefence.pingOf(fighter)) -- for the perfect dodge
		end
		return
	end
	last[fighter] = nil
	local state = fighter.State
	local before = table.clone(state)
	FighterState.clearStun(state)
	act()
	if not backdate(fighter, button, lead) then
		state.stunUntil, state.stunKind = before.stunUntil, before.stunKind
		return
	end
	for _, window in state.iframes do
		if window.IsDodge then
			window.From = math.min(window.From, Fighters.time(fighter))
		end
	end
	local blow = one.Blow
	Health.heal(fighter, blow.Damage)
	Tell.body(fighter, { Kind = "Stun", Frames = 0, Reason = "Hit" })
	Hits.deal(blow.Attacker, fighter, blow.Hit, {
		Cast = blow.Cast,
		MoveId = blow.MoveId,
		Family = blow.Family,
		-- Whoever has teleported behind the block since then still struck from where they stood.
		From = if Fighters.placedAt(blow.Attacker) > one.At then blow.From else nil,
	})
end

-- Called once, by MeleeSystem.
function LateDefence.listen()
	Events.HitLanded:Connect(suffered)
end

return LateDefence
