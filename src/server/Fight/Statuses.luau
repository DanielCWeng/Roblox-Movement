--!strict
--[[
	Statuses: Zugzwang, Pinned, Tilted, Slowed, Misfire, Traded. Owner: CORE_KIT. Numbers: Config.Fight.Statuses.
	Time runs on the fighter's own clock. Everybody near is told, because everybody near sees the small drawing.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local Events = require("../Events")
local FightTypes = require("./FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("./Fighters")
local Health = require("./Health")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Tell = require("./Tell")

type Fighter = FightTypes.Fighter
type Status = { Until: number, Info: any?, By: Fighter? }

local NUMBERS: { [string]: any } = Config.Fight.Statuses

local Statuses = {}

local of: { [Fighter]: { [string]: Status } } = {}

local function tellSpeed(fighter: Fighter)
	Tell.body(fighter, { Kind = "Slow", Reason = "Status", Share = Statuses.speed(fighter) })
end

-- A second one of the same kind only refreshes the time. info says which slot a Traded status locks.
function Statuses.give(fighter: Fighter, id: string, seconds: number?, info: any?, by: Fighter?)
	local numbers = NUMBERS[id]
	assert(numbers, `there is no status called {id}`)
	if fighter.State.dead then
		return
	end
	local own = of[fighter]
	if not own then
		own = {}
		of[fighter] = own
	end
	local lasts = seconds or numbers.Seconds
	own[id] = { Until = Fighters.time(fighter) + lasts, Info = info, By = by }
	Tell.near(fighter, { Kind = "Status", Fighter = fighter.Id, Id = id, Seconds = lasts, Info = info })
	tellSpeed(fighter)
end

function Statuses.has(fighter: Fighter, id: string): boolean
	local own = of[fighter]
	return own ~= nil and own[id] ~= nil and Fighters.time(fighter) < own[id].Until
end

function Statuses.clear(fighter: Fighter, id: string?)
	local own = of[fighter]
	for name in own or {} :: { [string]: Status } do
		if id == nil or name == id then
			own[name] = nil
			Tell.near(fighter, { Kind = "Status", Fighter = fighter.Id, Id = name, Seconds = 0 })
		end
	end
	if own then
		tellSpeed(fighter)
	end
end

-- What all statuses together do to the walking speed. Body/ sends it to the owner.
function Statuses.speed(fighter: Fighter): number
	local share = 1
	for id in of[fighter] or {} :: { [string]: Status } do
		if Statuses.has(fighter, id) then
			share *= NUMBERS[id].SpeedMultiplier or 1
		end
	end
	return share
end

-- What they do to the damage somebody deals.
function Statuses.damage(fighter: Fighter): number
	return if Statuses.has(fighter, "Tilted") then NUMBERS.Tilted.DamageMultiplier else 1
end

-- Is this skill's slot traded off? Info is the move id, or a list of them.
function Statuses.lockedSlot(fighter: Fighter, moveId: string): boolean
	if not Statuses.has(fighter, "Traded") then
		return false
	end
	local info = of[fighter].Traded.Info
	return info == moveId or (type(info) == "table" and table.find(info, moveId) ~= nil)
end

--[[
	Asked right before a fighter does something. what: "M1", "Skill", "Dash", "Block", "Escape". False: it doesn't happen,
	and the second result says why. Escaping is always allowed: it is how one gets out.
]]
function Statuses.act(fighter: Fighter, what: string, moveId: string?): (boolean, string?)
	local now = Fighters.time(fighter)
	if what == "Dash" and Statuses.has(fighter, "Pinned") then
		return false, "Pinned"
	end
	if what == "Skill" and moveId and Statuses.has(fighter, "Misfire") then
		Statuses.clear(fighter, "Misfire")
		local key = MoveClass.cooldownKey(fighter.Character, moveId)
		local seconds = NUMBERS.Misfire.CooldownSeconds
		Cooldowns.start(fighter.Cooldowns, key, now, seconds)
		Tell.vitals(fighter, { Kind = "Cooldown", Move = key, EndsAt = Tell.now() + seconds, Seconds = seconds })
		return false, "Misfire"
	end
	if what ~= "Escape" and Statuses.has(fighter, "Zugzwang") then
		local by = of[fighter].Zugzwang.By
		local frames = NUMBERS.Zugzwang.StaggerFrames
		Statuses.clear(fighter, "Zugzwang")
		FighterState.applyStun(fighter.State, now, frames / Config.Feel.FPS, "Stun")
		Tell.body(fighter, { Kind = "Stun", Frames = frames, Reason = "Stagger" })
		local _, killed = Health.take(fighter, NUMBERS.Zugzwang.Damage, "Zugzwang", true, by)
		if killed then
			Health.fall(fighter, by, "Zugzwang")
		end
		return false, "Zugzwang"
	end
	Events.Acted:Fire(fighter, what)
	return true, nil
end

function Statuses.step()
	for fighter, own in of do
		local now, over = Fighters.time(fighter), false
		for id, status in own do
			if now >= status.Until then
				own[id] = nil
				over = true
				Tell.near(fighter, { Kind = "Status", Fighter = fighter.Id, Id = id, Seconds = 0 })
			end
		end
		if over then
			tellSpeed(fighter)
		end
	end
end

Events.KnockedOut:Connect(function(victim)
	Statuses.clear(victim)
end)
Events.FighterRemoved:Connect(function(fighter)
	of[fighter] = nil
end)

return Statuses
