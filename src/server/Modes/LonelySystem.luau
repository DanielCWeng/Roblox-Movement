--!strict
--[[
	LonelySystem: hardly anybody here: partners made of clockwork come and walk about the Board, until enough people have
	come. docs/v3/GAME.md, section 4. The owner of a private server can ask for a number of them.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Ladder = require("./Ladder")
local Place = require("../World/Place")
local Private = require("./Private")
local Sessions = require("./Sessions")
local Sparring = require("../Sparring/Sparring")

type Fighter = FightTypes.Fighter

local RULES = Config.Game.LonelyServer
local LOOK_SECONDS = 1
local CALM_SECONDS = 4 -- nobody disappears while somebody is fighting them; they themselves never stop

local partners: { { Fighter: Fighter, Name: string } } = {}
local hurtAt: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any

local function bring(index: number)
	local plan = RULES.Partners[(index - 1) % #RULES.Partners + 1]
	local turn = (index - 1) // #RULES.Partners -- more than the list has: the same again, a little farther out
	local at = Vector3.new(plan.At[1], 0, plan.At[2] + turn * 14)
	local fighter = Sparring.addPartner({
		Character = plan.Character,
		Difficulty = Ladder.first(),
		DifficultyFor = Ladder.difficultyFor,
		Roams = true,
		At = Place.freeSpot(CFrame.lookAt(at, Vector3.zero)),
		Name = plan.Name,
	})
	if fighter then
		table.insert(partners, { Fighter = fighter, Name = plan.Name })
	end
end

local function sendAway(): boolean
	local last = partners[#partners]
	if last and not last.Fighter.Cast and os.clock() - (hurtAt[last.Fighter] or 0) >= CALM_SECONDS then
		table.remove(partners)
		Sparring.removePartner(last.Fighter)
		return true
	end
	return false
end

return {
	Needs = { "JoinSystem", "SparringSystem" },
	init = function()
		Events.KnockedOut:Connect(function(victim, winner)
			for _, partner in partners do
				if winner and (partner.Fighter == winner or partner.Fighter == victim) then
					Ladder.settle(winner, victim)
				end
			end
		end)
	end,
	start = function()
		if Config.Place.Empty then
			return -- an empty table is for trying out the fight, and nobody should walk into that
		end
		Events.Hurt:Connect(function(victim)
			if not victim.Player then
				hurtAt[victim] = os.clock()
			end
		end)
		-- A partner that was knocked out comes back as somebody new with the same name.
		Events.FighterSpawned:Connect(function(fighter)
			for _, partner in partners do
				if not fighter.Player and fighter.Name == partner.Name and fighter.Arena == "Town" then
					if partner.Fighter.State.dead then
						partner.Fighter = fighter
						return
					end
				end
			end
		end)
		local since: number? = nil
		while true do
			task.wait(LOOK_SECONDS)
			local people = Sessions.count()
			local wished = Private.Values.Bots
			local wanted = #partners
			if Private.isPrivate() and wished > 0 then
				wanted = wished
			elseif people == 0 or people >= RULES.LeaveAt then
				wanted, since = 0, nil
			elseif people < RULES.FewerThan then
				since = since or os.clock()
				if os.clock() - (since :: number) >= RULES.AfterSeconds then
					wanted = #RULES.Partners
				end
			else
				since = nil
			end
			if #partners < wanted then
				bring(#partners + 1)
			elseif #partners > wanted then
				sendAway()
			end
		end
	end,
}
