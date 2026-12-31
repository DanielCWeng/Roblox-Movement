--!strict
--[[
	Statuses: Zugzwang, Pinned, Tilted, Slowed, Misfire, Traded, Shuffled. Numbers: Config.Fight.Statuses.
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
local Pace = require("../Body/Pace")
local Rules = require("./Rules")
local Shuffle = require("@game/ReplicatedStorage/Shared/Core/Shuffle")
local Tell = require("./Tell")

type Fighter = FightTypes.Fighter
type Status = { Until: number, Info: any?, By: Fighter? }

local NUMBERS: { [string]: any } = Config.Fight.Statuses

local Statuses = {}

local random = Random.new()

local of: { [Fighter]: { [string]: Status } } = {}

-- What all statuses together do to the walking speed.
local function setPace(fighter: Fighter)
	local share = 1
	for id in of[fighter] or {} :: { [string]: Status } do
		if Statuses.has(fighter, id) then
			share *= NUMBERS[id].SpeedMultiplier or 1
		end
	end
	Pace.set(fighter, "Status", share)
end

-- A new order of the skills, or none for a player who doesn't want that. Whoever is shuffled already keeps the order they have
-- just learnt.
local function shuffled(fighter: Fighter): ({ number }?, number)
	local numbers = NUMBERS.Shuffled
	if fighter.Player and Rules.MayShuffle and not Rules.MayShuffle(fighter.Player) then
		return nil, numbers.RestSeconds
	end
	local order = Statuses.order(fighter) or Shuffle.order(function()
		return random:NextNumber()
	end)
	return order, numbers.Seconds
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
	if id == "Shuffled" then
		info, lasts = shuffled(fighter)
	end
	own[id] = { Until = Fighters.time(fighter) + lasts, Info = info, By = by }
	Tell.near(fighter, { Kind = "Status", Fighter = fighter.Id, Id = id, Seconds = lasts, Info = info })
	setPace(fighter)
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
		setPace(fighter)
	end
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

-- Which skill lies on which button (Core/Shuffle); nil: each on its own.
function Statuses.order(fighter: Fighter): { number }?
	return if Statuses.has(fighter, "Shuffled") then of[fighter].Shuffled.Info else nil
end

-- Shuffled, but with every skill still in its place: then the four of them rest.
function Statuses.isResting(fighter: Fighter): boolean
	return Statuses.has(fighter, "Shuffled") and of[fighter].Shuffled.Info == nil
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
			setPace(fighter)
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
