--!strict
--[[
	Escapes: the two ways out when you can't act: the chess clock pays for getting up early, and "Simul" lets you burst out
	when two different enemies hit you at once. Owner: CORE_FEEL. Both are the dash button. Rules: FEEL.md, section 5.
]]

local ChessClock = require("@game/ReplicatedStorage/Shared/Core/ChessClock")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Dashes = require("./Dashes")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Hits = require("../Fight/Hits")
local Moves = require("../Fight/Moves")
local Push = require("./Push")
local Ragdoll = require("./Ragdoll")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter
type Trouble = { By: { [Fighter]: number }, OpenUntil: number, ReadyAt: number }

local Feel = Config.Feel

local Escapes = {}

local troubles: { [Fighter]: Trouble } = setmetatable({}, { __mode = "k" }) :: any

local function tellClock(fighter: Fighter)
	local seconds = ChessClock.settle(fighter.Clock, Feel.Clock, Fighters.time(fighter))
	Tell.vitals(fighter, {
		Kind = "Clock",
		Seconds = seconds,
		At = Tell.now(),
		PerSecond = Feel.Clock.RefillPerSecond,
	})
end

local function dashAway(fighter: Fighter, aim: FightTypes.Aim, seq: number?)
	local away = if aim.Move.Magnitude > 0.1 then aim.Move else -fighter.Root.CFrame.LookVector
	Dashes.start(fighter, "Side", Vector3.new(away.X, 0, away.Z).Unit, seq)
	local now = Fighters.time(fighter)
	FighterState.addIFrames(fighter.State, now, now + Feel.Clock.EscapeIFrames / Feel.FPS, "Escape", false)
end

-- Somebody was hit. Two different enemies within a moment open the burst.
function Escapes.noteHit(victim: Fighter, attacker: Fighter)
	local now = Fighters.time(victim)
	local trouble = troubles[victim]
	if not trouble then
		trouble = { By = {}, OpenUntil = 0, ReadyAt = 0 }
		troubles[victim] = trouble
	end
	trouble.By[attacker] = now
	local count = 0
	for by, at in trouble.By do
		if now - at > Feel.Simul.WindowSeconds then
			trouble.By[by] = nil :: any
		else
			count += 1
		end
	end
	if count >= 2 and now >= trouble.ReadyAt then
		trouble.OpenUntil = now + Feel.Simul.OpenSeconds
		Tell.vitals(victim, { Kind = "Passive", Data = { BurstSeconds = Feel.Simul.OpenSeconds } })
	end
end

function Escapes.canBurst(fighter: Fighter): boolean
	local trouble = troubles[fighter]
	return trouble ~= nil and Fighters.time(fighter) < trouble.OpenUntil
end

local function burst(fighter: Fighter, aim: FightTypes.Aim, seq: number?)
	local trouble = troubles[fighter]
	local now = Fighters.time(fighter)
	trouble.OpenUntil, trouble.ReadyAt = 0, now + Feel.Simul.CooldownSeconds
	Moves.interrupt(fighter, "Dash")
	if Feel.Simul.RefillClock then
		ChessClock.reset(fighter.Clock, Feel.Clock, now)
		tellClock(fighter)
	end
	Hits.heal(fighter, Feel.Simul.Heal)
	Ragdoll.stop(fighter)
	FighterState.clearStun(fighter.State)
	for _, near in Fighters.near(fighter.Arena, fighter.Root.Position, Feel.Simul.Radius) do
		if near ~= fighter and Fighters.canHurt(fighter, near) then
			Push.slide(near, near.Root.Position - fighter.Root.Position, Feel.Simul.PushStuds, 14)
		end
	end
	dashAway(fighter, aim, seq)
end

-- The dash button while down or stunned. Second result: why not. "TooEarly" is worth another try.
function Escapes.press(fighter: Fighter, aim: FightTypes.Aim, seq: number?): (boolean, string?)
	local state, now = fighter.State, Fighters.time(fighter)
	if state.dead or FighterState.isLocked(state, now) then
		return false, "Locked"
	end
	if Escapes.canBurst(fighter) then
		burst(fighter, aim, seq)
		return true, nil
	end
	local ok, reason = ChessClock.escape(fighter.Clock, Feel.Clock, now, {
		ragdolled = FighterState.isRagdolled(state, now),
		unescapable = state.ragdollUnescapable,
		since = state.ragdollStart,
	}, Feel.FPS)
	if not ok then
		return false, reason
	end
	Push.stop(fighter)
	Ragdoll.stop(fighter)
	tellClock(fighter)
	dashAway(fighter, aim, seq)
	return true, nil
end

return Escapes
