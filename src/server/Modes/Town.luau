--!strict
--[[
	Town: how players get into the town and back into it. docs/v3/GAME.md, sections 3 and 4.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Figures = require("./Figures")
local Health = require("../Fight/Health")
local Place = require("../World/Place")
local Publish = require("./Publish")
local Rules = require("../Fight/Rules")
local Scenes = require("../Fight/Scenes")
local Sessions = require("./Sessions")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter
type Session = Sessions.Session

local SPAWN = Config.Game.Spawn

local Town = {
	-- What keeps a player out of town's business for now: a duel, the lesson. Set by whoever runs it.
	Busy = {} :: { [string]: (Player) -> boolean },
	-- Reasons why these two can't hurt each other: practice, the lesson. Fighters.canHurt asks them all.
	Forbids = {} :: { [string]: (Fighter, Fighter) -> boolean },
}

Rules.MayFight = function(attacker, victim)
	for _, forbids in Town.Forbids do
		if forbids(attacker, victim) then
			return false
		end
	end
	return true
end

function Town.isBusy(player: Player): boolean
	for _, isBusy in Town.Busy do
		if isBusy(player) then
			return true
		end
	end
	return false
end

-- Away from everybody who could be waiting there. Dummies and whoever practises on them are waiting for nobody.
function Town.spawnPoint(player: Player?): CFrame
	local others = {}
	for _, fighter in Fighters.all() do
		local at = fighter.Root.Position
		if
			fighter.Arena == "Town"
			and not fighter.State.dead
			and (not player or fighter.Player ~= player)
			and Place.districtAt(at) ~= "Training"
		then
			table.insert(others, at)
		end
	end
	return Place.spawnPoint(others)
end

function Town.enter(session: Session, at: CFrame?): Fighter?
	Sessions.setPhase(session, "Playing")
	Publish.set(session.Player, "Knockout", nil)
	return Figures.give(session, {
		At = at or Town.spawnPoint(session.Player),
		SafeSeconds = SPAWN.SafeSeconds,
	})
end

------------------------------------------------------------------------------------------------
-- "Not in a fight"
------------------------------------------------------------------------------------------------

-- The state of the body allows leaving the picture: alive, not in a scene, a domain or a move.
function Town.isCalm(fighter: Fighter): boolean
	return not fighter.State.dead and fighter.Arena == "Town" and not Scenes.isLocked(fighter) and fighter.Cast == nil
end

function Town.isFree(fighter: Fighter): boolean
	return Town.isCalm(fighter) and Health.secondsOfPeace(fighter) >= SPAWN.ChangeOutOfCombatSeconds
end

local telling: { [Fighter]: boolean } = setmetatable({}, { __mode = "k" }) :: any

-- FreeAt is the server time from which menus, changing and watching are possible.
local function tellFree(fighter: Fighter, player: Player)
	local left = math.max(0, SPAWN.ChangeOutOfCombatSeconds - Health.secondsOfPeace(fighter))
	Publish.set(player, "FreeAt", Tell.now() + left)
end

-- Somebody gave or took damage. A string of punches is told once a second, not every time.
function Town.fought(fighter: Fighter)
	local player = fighter.Player
	if player and not telling[fighter] then
		telling[fighter] = true
		tellFree(fighter, player)
		task.delay(1, function()
			telling[fighter] = nil
			if player.Parent and Fighters.get(fighter.Id) == fighter then
				tellFree(fighter, player)
			end
		end)
	end
end

return Town
