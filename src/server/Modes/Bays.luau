--!strict
--[[
	Bays: who is practising, and in which of the four bays. Inside, players can hurt each other only when both
	have asked for it. Running in there from a fight doesn't help: it counts once one has had peace from others.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Place = require("../World/Place")
local Town = require("./Town")

type Fighter = FightTypes.Fighter

local PLAN = Config.Place.Training
local PRACTICE = Config.Game.Practice
local PEACE_SECONDS = Config.Game.Spawn.ChangeOutOfCombatSeconds

local AWAY = "Domain" -- how the arenas of domains begin

export type Plan = { Dummy: string, Difficulty: string, Character: string }

local Bays = {
	Plans = {} :: { [number]: Plan }, -- what stands in each bay now: a mode of the dummy, or "Sparring"
	Moved = nil :: ((Fighter, bay: number?, before: number?) -> ())?, -- somebody has come into a bay or left it
}

local bayOf: { [Fighter]: number } = {}
local cameAt: { [Fighter]: number } = {} -- into this bay
local practising: { [Fighter]: boolean } = {}
local foughtAt: { [Fighter]: number } = {} -- another player, last
local awayUntil: { [Fighter]: number } = {} -- in a domain, or just back
local wants: { [Player]: Player } = {} -- would like to practise with

local function bayAt(at: Vector3): number?
	for bay, plan in PLAN.Bays do
		if
			math.abs(at.X - plan.At[1]) <= PLAN.BaySize[1] / 2
			and math.abs(at.Z - plan.At[2]) <= PLAN.BaySize[2] / 2
		then
			return bay
		end
	end
	return nil
end

function Bays.of(fighter: Fighter): number?
	return bayOf[fighter]
end

-- Whoever has been in a bay the longest decides what stands there.
function Bays.isFirst(fighter: Fighter): boolean
	local bay, came = bayOf[fighter], cameAt[fighter]
	for other, at in bayOf do
		if at == bay and other ~= fighter and other.Player and cameAt[other] < came then
			return false
		end
	end
	return bay ~= nil
end

function Bays.isEmpty(bay: number): boolean
	for fighter, at in bayOf do
		if at == bay and fighter.Player then
			return false
		end
	end
	return true
end

-- Whom the partner in this player's bay plays.
function Bays.characterFor(player: Player): string
	local fighter = Fighters.ofPlayer(player)
	local bay = fighter and bayOf[fighter]
	return if bay then Bays.Plans[bay].Character else Config.Game.Spawn.FirstCharacter
end

-- Nothing that happens to them there counts.
function Bays.isPractice(fighter: Fighter): boolean
	return practising[fighter] == true or (not fighter.Player and fighter.Character.Id == "Dummy")
end

-- Both have said that they want to practise together.
local function together(a: Player, b: Player): boolean
	return wants[a] == b and wants[b] == a
end

function Bays.wants(player: Player): Player?
	return wants[player]
end

Town.Forbids.Practice = function(attacker, victim)
	if not practising[attacker] and not practising[victim] then
		return false
	end
	local a, b = attacker.Player, victim.Player
	return a ~= nil and b ~= nil and not together(a, b)
end

-- Says yes to whoever else is in the bay, or takes it back. Returns the other one, and whether both want it now.
function Bays.practiseTogether(player: Player): (Player?, boolean)
	local own = Fighters.ofPlayer(player)
	local bay = own and bayOf[own]
	if not own or not bay then
		return nil, false
	end
	if wants[player] then
		wants[player] = nil
		return nil, false
	end
	local best: Player?, nearest = nil, math.huge
	for fighter, at in bayOf do
		local distance = (fighter.Root.Position - own.Root.Position).Magnitude
		if at == bay and fighter ~= own and fighter.Player and distance < nearest then
			best, nearest = fighter.Player, distance
		end
	end
	if best then
		wants[player] = best
		return best, together(player, best)
	end
	return nil, false
end

-- Several times a second, by TrainingSystem.
function Bays.look()
	local now = os.clock()
	for _, fighter in table.clone(Fighters.all()) do
		if string.sub(fighter.Arena, 1, #AWAY) == AWAY then
			awayUntil[fighter] = now + PRACTICE.BackSeconds
		end
		if now < (awayUntil[fighter] or 0) then
			continue -- a domain has taken them away and brings them back; till then they are where they were
		end
		local at = fighter.Root.Position
		local inside = fighter.Arena == "Town" and not fighter.State.dead and Place.districtAt(at) == "Training"
		local bay = if inside then bayAt(at) else nil
		if not inside then
			practising[fighter] = nil
		elseif now - (foughtAt[fighter] or -math.huge) >= PEACE_SECONDS then
			practising[fighter] = true
		end
		local before = bayOf[fighter]
		if bay ~= before then
			bayOf[fighter] = bay :: any
			cameAt[fighter] = now
			if fighter.Player then
				Bays.forget(fighter.Player)
			end
			if Bays.Moved then
				Bays.Moved(fighter, bay, before)
			end
		end
	end
end

-- Called once, by TrainingSystem.
function Bays.watch()
	Events.HitLanded:Connect(function(blow)
		if blow.Attacker.Player and blow.Victim.Player and not practising[blow.Attacker] then
			local now = os.clock()
			foughtAt[blow.Attacker], foughtAt[blow.Victim] = now, now
		end
	end)
	Events.FighterRemoved:Connect(function(fighter)
		if bayOf[fighter] and Bays.Moved then
			Bays.Moved(fighter, nil, bayOf[fighter])
		end
		task.defer(function() -- a K.O. at the moment of leaving still has to know
			for _, list in { bayOf, cameAt, practising, foughtAt, awayUntil } :: { { [Fighter]: any } } do
				list[fighter] = nil
			end
		end)
	end)
end

function Bays.forget(player: Player)
	wants[player] = nil
	for other, wanted in wants do
		if wanted == player then
			wants[other] = nil
		end
	end
end

return Bays
