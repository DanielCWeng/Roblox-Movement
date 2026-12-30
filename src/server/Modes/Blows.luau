--!strict
--[[
	Blows: remembers what was done to every fighter in the last seconds. Owner: MODES. For the K.O. card and its advice, for
	the task with the Express, and for people who leave in the middle of a fight. Rules: Core/Blame and Core/Tips.
]]

local Awakenings = require("../Fight/Awakenings")
local Blame = require("@game/ReplicatedStorage/Shared/Core/Blame")
local ChessClock = require("@game/ReplicatedStorage/Shared/Core/ChessClock")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Tips = require("@game/ReplicatedStorage/Shared/Core/Tips")
local Town = require("./Town")

type Fighter = FightTypes.Fighter

type Notes = {
	Ledger: Blame.Ledger<Fighter>,
	GuardBrokenAt: number,
	BehindAt: number,
	CantBlock: { Move: string, At: number }?,
	Skill: { Name: string, At: number, Cast: FightTypes.Cast }?, -- the last big move they tried
}

local CARD = Config.Game.KnockoutCard
local KEEP_SECONDS = Config.Fight.Knockout.CreditSeconds
local PUNCH = "^M1_"
local BIG_COOLDOWN = 6 -- a move with at least this much is one people wait for
local SAME_MOMENT = 0.05
local TOGETHER_SECONDS = 5 -- two people inside this time are two at once

local Blows = {}

local notes: { [Fighter]: Notes } = {}

local function notesOf(fighter: Fighter): Notes
	local own = notes[fighter]
	if not own then
		own = { Ledger = {}, GuardBrokenAt = -math.huge, BehindAt = -math.huge }
		notes[fighter] = own
	end
	return own
end

-- The words for the K.O. card. Punches are one line, whichever of the four it was.
local function nameOf(by: Fighter, move: string): string
	if string.find(move, PUNCH) then
		return CARD.Punches
	end
	local data = by.Character.Moves[move]
	return if data then Names.text(data.Name) else CARD.Sources[move] or CARD.Sources.Other
end

local function landed(blow: FightTypes.Blow)
	Town.fought(blow.Attacker)
	Town.fought(blow.Victim)
	local victim, now = blow.Victim, os.clock()
	local own = notesOf(victim)
	if blow.Outcome == "Dodged" or blow.Outcome == "Parried" or blow.Outcome == "Countered" then
		return
	end
	if blow.Damage > 0 then
		local move = if string.find(blow.MoveId, PUNCH) then "M1_" else blow.MoveId
		Blame.note(own.Ledger, blow.Attacker, move, blow.Damage, now, KEEP_SECONDS)
	end
	if blow.Outcome == "GuardBreak" then
		own.GuardBrokenAt = now
	elseif blow.FromBehind and victim.Held.Block then
		own.BehindAt = now
	end
	if blow.Hit.Blockable == false and (blow.Killed or victim.Held.Block) then
		own.CantBlock = { Move = nameOf(blow.Attacker, blow.MoveId), At = now }
	end
end

function Blows.people(victim: Fighter, seconds: number): { { By: Fighter, Amount: number, Last: number } }
	return Blame.people(notesOf(victim).Ledger, os.clock(), seconds)
end

-- Whoever touched them last, if that was within the time.
function Blows.lastBy(victim: Fighter, seconds: number): Fighter?
	local ledger = notesOf(victim).Ledger
	local last = ledger[#ledger]
	return if last and os.clock() - last.At <= seconds then last.By else nil
end

-- Was somebody's own blow the last thing that happened to them, just now?
function Blows.isFresh(victim: Fighter): boolean
	local ledger = notesOf(victim).Ledger
	local last = ledger[#ledger]
	return last ~= nil and os.clock() - last.At < SAME_MOMENT
end

-- The lines of the K.O. card: what hurt most, and how much it was all together.
function Blows.lines(victim: Fighter, by: Fighter?): ({ { Name: string, Damage: number } }, number)
	local lines, sum = {}, 0
	for _, line in Blame.moves(notesOf(victim).Ledger, by, os.clock(), KEEP_SECONDS) do
		sum += line.Amount
		if #lines < CARD.Lines then
			table.insert(lines, { Name = nameOf(line.By, line.Move), Damage = math.round(line.Amount) })
		end
	end
	return lines, math.round(sum)
end

-- What it was in the end. Damage that is no blow (the Express, a wall) isn't in the ledger, so the place says it.
function Blows.last(victim: Fighter): string
	local ledger = notesOf(victim).Ledger
	local last = ledger[#ledger]
	if Blows.isFresh(victim) then
		return nameOf(last.By, last.Move)
	end
	return if Blows.onTracks(victim) then CARD.Sources.RookExpress else CARD.Sources.Other
end

function Blows.onTracks(fighter: Fighter): boolean
	local plan, at = Config.Place.Express, fighter.Root.Position
	return fighter.Arena == "Town" and math.abs(at.X - plan.X) <= plan.HalfWidth + CARD.TracksMargin
end

-- One useful sentence, or nil. last: the rule that was used the time before.
function Blows.advice(victim: Fighter, last: string?): (string?, string?)
	local own, now, time = notesOf(victim), os.clock(), Fighters.time(victim)
	local state = victim.State
	local clock = ChessClock.remaining(victim.Clock, Config.Feel.Clock, time)
	local wasDown = time - state.ragdollStart < CARD.GuardBreakSeconds and not state.ragdollUnescapable
	local skill = own.Skill
	return Tips.pick({
		GuardBroken = now - own.GuardBrokenAt < CARD.GuardBreakSeconds,
		FromBehind = now - own.BehindAt < CARD.GuardBreakSeconds,
		CantBlock = if own.CantBlock and now - own.CantBlock.At < CARD.WhiffSeconds then own.CantBlock.Move else nil,
		Escape = if wasDown and clock >= CARD.EscapeClock then clock else nil,
		AwakeningReady = not Awakenings.isAwake(victim) and EvalBar.isMate(victim.Eval, Config.Fight.Eval),
		Whiff = if skill
				and now - skill.At < CARD.WhiffSeconds
				and next(skill.Cast.Landed) == nil
			then skill.Name
			else nil,
		Attackers = #Blows.people(victim, TOGETHER_SECONDS),
	}, last, CARD.Tips)
end

-- Called once, by KnockoutSystem.
function Blows.watch()
	Events.HitLanded:Connect(landed)
	Events.MoveStarted:Connect(function(cast)
		if (cast.Move.Cooldown or 0) >= BIG_COOLDOWN and cast.Fighter.Player and cast.Move.Hit then
			notesOf(cast.Fighter).Skill = { Name = Names.text(cast.Move.Name), At = os.clock(), Cast = cast }
		end
	end)
	Events.FighterRemoved:Connect(function(fighter)
		task.defer(function() -- whoever asks about a leaver does so in the same moment
			notes[fighter] = nil
		end)
	end)
end

return Blows
