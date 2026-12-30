--!strict
--[[
	Upkeep: what happens to every fighter in every step, whatever they do: statuses run out, health comes back, the
	awakening ends, the plug-in gets its turn, and the player hears when the buttons have changed. Owner: CORE_KIT.
]]

local Awakenings = require("./Awakenings")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local FightTypes = require("./FightTypes")
local Fighters = require("./Fighters")
local Health = require("./Health")
local Statuses = require("./Statuses")
local Tell = require("./Tell")

type Fighter = FightTypes.Fighter

local RULES = Config.Fight.Health

local Upkeep = {}

local lastTime: { [Fighter]: number } = {}
local lastButtons: { [Fighter]: string } = {}

local function regenerate(fighter: Fighter, passed: number)
	local state = fighter.State
	if
		not state.dead
		and state.hp < state.maxHp
		and string.sub(fighter.Arena, 1, 4) ~= "Duel"
		and Health.secondsOfPeace(fighter) >= RULES.RegenDelaySeconds
	then
		Health.heal(fighter, RULES.RegenPerSecond * passed)
	end
end

-- Whoever writes fighter.Slots, Special or Style doesn't have to think of the player's screen.
local function tellButtons(fighter: Fighter)
	local locked: { [string]: string } = {}
	for _, id in fighter.Slots do
		if Statuses.lockedSlot(fighter, id) then
			locked[id] = "Traded"
		end
	end
	local words = { table.concat(fighter.Slots, ","), fighter.Special, fighter.Style or "" }
	for id in locked do
		table.insert(words, id)
	end
	local now = table.concat(words, "|")
	if lastButtons[fighter] ~= now then
		lastButtons[fighter] = now
		Tell.vitals(fighter, {
			Kind = "Slots",
			Slots = fighter.Slots,
			Special = fighter.Special,
			Style = fighter.Style,
			Locked = locked,
		})
	end
end

local function care(fighter: Fighter)
	local time = Fighters.time(fighter)
	local passed = time - (lastTime[fighter] or time)
	lastTime[fighter] = time
	tellButtons(fighter)
	if passed > 0 then
		regenerate(fighter, passed)
		if fighter.Kit.Step and not fighter.State.dead then
			local ok, problem: any = pcall(fighter.Kit.Step :: any, fighter, passed)
			if not ok then
				warn(`[Upkeep] {fighter.Character.Id}.Step: {problem}`)
			end
		end
	end
end

function Upkeep.step()
	Statuses.step()
	Awakenings.step()
	for _, fighter in table.clone(Fighters.all()) do
		care(fighter)
	end
end

Events.FighterRemoved:Connect(function(fighter)
	lastTime[fighter], lastButtons[fighter] = nil, nil
end)

return Upkeep
