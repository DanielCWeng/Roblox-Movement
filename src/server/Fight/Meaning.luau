--!strict
--[[
	Meaning: which move a player's press means. Usually what the button means here and now (Moves.onButton). But the
	player pressed what their own screen offered half a ping ago: the kit may have changed since, or the feet may have left
	the floor on one side only. If the move they have begun could be meant, it is that one, not its neighbour.
]]

local Buttons = require("@game/ReplicatedStorage/Shared/Core/Buttons")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("./FightTypes")
local Fighters = require("./Fighters")
local Ground = require("../Body/Ground")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Moves = require("./Moves")
local Punches = require("@game/ReplicatedStorage/Shared/Core/Punches")
local Statuses = require("./Statuses")

type Fighter = FightTypes.Fighter
-- Until: own time from which on it no longer counts. Order: Core/Shuffle.
type Kit = { Slots: { string }, Special: string, Order: { number }?, Until: number }

local RULES = Config.Feel.Network
local LAST = `M1_{#Config.Feel.M1.Hits}`
local LAST_PUNCHES = { [LAST] = true, M1_Uppercut = true, M1_Downslam = true }

local Meaning = {}

local kits: { [Fighter]: { Now: Kit, Before: Kit? } } = setmetatable({}, { __mode = "k" }) :: any

local function same(kit: Kit, fighter: Fighter): boolean
	return kit.Special == fighter.Special
		and kit.Order == Statuses.order(fighter)
		and table.concat(kit.Slots, ",") == table.concat(fighter.Slots, ",")
end

-- Looks whether the kit is still the one it knows. Upkeep calls it in every step, and a press may come sooner.
function Meaning.look(fighter: Fighter)
	local known = kits[fighter]
	local old = known and known.Now
	if old and same(old, fighter) then
		return
	elseif old then
		old.Until = Fighters.time(fighter) + RULES.OldKitSeconds
	end
	kits[fighter] = {
		Now = {
			Slots = table.clone(fighter.Slots),
			Special = fighter.Special,
			Order = Statuses.order(fighter),
			Until = math.huge,
		},
		Before = old,
	}
end

local function inOldKit(fighter: Fighter, button: string, meant: string): boolean
	Meaning.look(fighter)
	local known = kits[fighter]
	local old = known and known.Before
	if not old or Fighters.time(fighter) >= old.Until then
		return false
	end
	local situation = { Slots = old.Slots, Special = old.Special, Order = old.Order, Airborne = false }
	local id = Buttons.slotMove(situation, button)
	return id ~= nil and MoveClass.cooldownKey(fighter.Character, meant) == id
end

-- The ground and the air version of one move.
local function isTwin(fighter: Fighter, meant: string, id: string): boolean
	local one, other = Punches.plain(meant), Punches.plain(id)
	if MoveClass.of(id) == "M1" then
		return LAST_PUNCHES[one] and LAST_PUNCHES[other] and #meant - #one == #id - #other
	end
	return MoveClass.cooldownKey(fighter.Character, meant) == MoveClass.cooldownKey(fighter.Character, id)
end

function Meaning.of(fighter: Fighter, button: string, meant: string?): string?
	local id = Moves.onButton(fighter, button)
	if not (id and meant) or id == meant then
		return id
	elseif button ~= "M1" and inOldKit(fighter, button, meant) then
		return meant
	elseif isTwin(fighter, meant, id) and Ground.height(fighter) <= RULES.EitherWayStuds then
		return meant
	end
	return id
end

return Meaning
