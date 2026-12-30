--!strict
--[[
	Endgame: the rules inside Magnus's domain. One skill of every guest goes at once, and one more every four seconds; which
	is next is shown before. A finisher, a skill or a parry against him wins the last one back. The floor gets smaller with
	every trade, and whoever has nothing left takes more. Numbers: Domain.Params, Core/TradeOff.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Punches = require("@game/ReplicatedStorage/Shared/Core/Punches")
local Statuses = require("../../Fight/Statuses")
local TradeOff = require("@game/ReplicatedStorage/Shared/Core/TradeOff")
local Trades = require("./Trades")

type Fighter = FightTypes.Fighter
type Domain = FightTypes.Domain
type Guest = {
	Taken: { number }, -- buttons, in the order in which they went
	Next: number?, -- announced
	Share: number, -- how much of a trade reaches them: a half needs two
	Slots: { string }, -- what was on the buttons when they were locked last
}
type Clock = { Started: number?, Trade: number, Warned: boolean }

local ALL = 4

local Endgame = {}

local function guests(domain: Domain): { [Fighter]: Guest }
	domain.Memory.Guests = domain.Memory.Guests or {}
	return domain.Memory.Guests
end

local function guestOf(domain: Domain, fighter: Fighter): Guest
	local all = guests(domain)
	local known: Guest? = all[fighter]
	if known then
		return known
	end
	local guest: Guest = { Taken = {}, Next = nil, Share = 0, Slots = fighter.Slots }
	all[fighter] = guest
	return guest
end

local function clockOf(domain: Domain): Clock
	domain.Memory.Clock = domain.Memory.Clock or { Started = nil, Trade = 1, Warned = false }
	return domain.Memory.Clock
end

local function secondsOf(domain: Domain): number
	return (domain.Owner.Character.Domain :: any).Seconds
end

local function lock(domain: Domain, fighter: Fighter, guest: Guest)
	guest.Slots = fighter.Slots
	-- It ends with the domain, not a moment earlier; Closed takes it off.
	Trades.lock(fighter, guest.Taken, secondsOf(domain) * 2, domain.Owner)
end

-- One skill for good. Returns whether there was one left.
function Endgame.take(domain: Domain, fighter: Fighter, slot: number?): boolean
	local guest = guestOf(domain, fighter)
	local lost = if slot and not table.find(guest.Taken, slot) then slot else Trades.choose(fighter, guest.Taken)
	guest.Next = nil
	if not lost then
		return false
	end
	table.insert(guest.Taken, lost)
	lock(domain, fighter, guest)
	domain:Show("Taken", { Fighter = fighter.Id, Slot = lost, Left = ALL - #guest.Taken })
	if #guest.Taken == ALL then
		Events.Deed:Fire(domain.Owner, "BareBoard", 1)
	end
	return true
end

function Endgame.taken(domain: Domain, fighter: Fighter): { number }
	return guestOf(domain, fighter).Taken
end

local function winBack(domain: Domain, fighter: Fighter)
	local guest = guestOf(domain, fighter)
	local slot = table.remove(guest.Taken)
	if not slot then
		return
	end
	guest.Next = nil
	lock(domain, fighter, guest)
	domain:Show("Back", { Fighter = fighter.Id, Slot = slot, Left = ALL - #guest.Taken })
end

-- A trade is due. Whoever the domain only half reaches loses something every second time.
local function trade(domain: Domain)
	for _, fighter in domain.Inside do
		local guest = guestOf(domain, fighter)
		guest.Share += domain:Affects(fighter)
		if guest.Share >= 1 and not fighter.State.dead then
			guest.Share -= 1
			if Endgame.take(domain, fighter, guest.Next) then
				Hits.hurt(fighter, domain.Params.TradeDamage, "Endgame", false, domain.Owner)
			end
		end
		guest.Next = nil
	end
end

local function warn(domain: Domain)
	for _, fighter in domain.Inside do
		local guest = guestOf(domain, fighter)
		if guest.Share + domain:Affects(fighter) >= 1 then
			guest.Next = Trades.choose(fighter, guest.Taken)
			if guest.Next then
				domain:Show("Next", { Fighter = fighter.Id, Slot = guest.Next, Seconds = domain.Params.WarnSeconds })
			end
		end
	end
end

local function kindOf(blow: FightTypes.Blow): string
	if MoveClass.of(blow.MoveId) == "Skill" then
		return "Skill"
	end
	local move = Punches.get(blow.Attacker.Character, blow.MoveId)
	return if move and move.Hit and move.Hit.Down then "Finisher" else "M1"
end

Endgame.Rules = {
	Opened = function(domain)
		trade(domain)
	end,
	Step = function(domain)
		local params, clock = domain.Params :: any, clockOf(domain)
		local now = Fighters.time(domain.Owner)
		local started = clock.Started or now
		clock.Started = started
		for _, fighter in domain.Inside do
			-- An awakening or another piece in the hand puts other skills on the buttons: the same buttons stay empty.
			local guest = guestOf(domain, fighter)
			if guest.Slots ~= fighter.Slots and #guest.Taken > 0 then
				lock(domain, fighter, guest)
			end
		end
		if clock.Trade > TradeOff.trades(params, secondsOf(domain)) then
			return
		end
		local due = started + TradeOff.at(params, clock.Trade)
		if not clock.Warned and now >= due - params.WarnSeconds then
			clock.Warned = true
			warn(domain)
		end
		if now >= due then
			trade(domain)
			domain:SetFloor(TradeOff.floor(params, secondsOf(domain), clock.Trade))
			clock.Trade += 1
			clock.Warned = false
		end
	end,
	Hit = function(domain, blow)
		local owner, params = domain.Owner, domain.Params
		local connected = blow.Outcome == "Hit" or blow.Outcome == "GuardBreak"
		if blow.Victim == owner then
			if connected and blow.Damage > 0 and table.find(params.WinBackOn, kindOf(blow)) then
				winBack(domain, blow.Attacker)
			end
		elseif blow.Attacker == owner then
			if blow.Outcome == "Parried" and table.find(params.WinBackOn, "Parry") then
				winBack(domain, blow.Victim)
			elseif connected and #guestOf(domain, blow.Victim).Taken >= ALL then
				blow.Damage *= params.EmptyHandDamage
			end
		end
	end,
	Closed = function(domain)
		for fighter in guests(domain) do
			if Fighters.get(fighter.Id) == fighter then
				Statuses.clear(fighter, "Traded")
			end
		end
	end,
} :: FightTypes.DomainRules

return Endgame
