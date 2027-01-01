--!strict
--[[
	ChoosingSystem: the character select, and the protection that menus give. docs/v3/GAME.md, sections 3
	and 11. All of them are free; the only condition is not to be in a fight.
]]

local Asks = require("./Asks")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Duels = require("./Duels")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Health = require("../Fight/Health")
local Place = require("../World/Place")
local Profiles = require("./Profiles")
local Publish = require("./Publish")
local Sessions = require("./Sessions")
local Town = require("./Town")

type Fighter = FightTypes.Fighter
type Session = Sessions.Session

local Game = Config.Game
local BACK_SECONDS = 1.5 -- of protection left when a menu closes

local shieldedAt: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
local shielded: { [Player]: Fighter } = setmetatable({}, { __mode = "k" }) :: any

-- Once in a while, not as a way of standing about: the next one only comes after a pause.
local function raise(session: Session, fighter: Fighter)
	local player, now = session.Player, os.clock()
	local rules = Game.MenuSafe
	if
		now - (shieldedAt[player] or -math.huge) >= rules.AgainAfterSeconds + rules.MaxSeconds
		and Health.secondsOfPeace(fighter) >= rules.AfterCombatSeconds
		and not Town.isBusy(player)
		and Town.isCalm(fighter)
	then
		shieldedAt[player] = now
		shielded[player] = fighter
		Fighters.protect(fighter, rules.MaxSeconds)
	end
end

local function lower(player: Player)
	local fighter = shielded[player]
	shielded[player] = nil
	if fighter and Fighters.get(fighter.Id) == fighter and fighter.Safe then
		Fighters.protect(fighter, BACK_SECONDS)
		shieldedAt[player] = os.clock() - Game.MenuSafe.MaxSeconds -- the pause begins now, however short it was
	end
end

local function open(session: Session)
	local fighter = Fighters.ofPlayer(session.Player)
	if session.Phase == "KnockedOut" then
		Sessions.setPhase(session, "Choosing")
	elseif session.Phase == "Playing" and fighter then
		if Duels.mayChoose(session.Player) then
			Sessions.setPhase(session, "Choosing")
		elseif not Town.isBusy(session.Player) and Town.isFree(fighter) then
			raise(session, fighter)
			Sessions.setPhase(session, "Choosing")
		else
			Publish.refuse(session.Player, "You can't change your character during a fight.")
		end
	end
end

-- Back to where they were: into the body that still stands there, or as somebody new.
local function close(session: Session)
	if session.Phase ~= "Choosing" then
		return
	end
	lower(session.Player)
	local fighter = Fighters.ofPlayer(session.Player)
	if Town.isBusy(session.Player) or (fighter and not fighter.State.dead) then
		Sessions.setPhase(session, "Playing")
	else
		Town.enter(session)
	end
end

local function choose(session: Session, id: string)
	if not Characters.has(id) or not Characters.get(id).Order then
		return
	end
	local player = session.Player
	local duelling = Duels.isDuelling(player)
	if session.Phase ~= "Choosing" and session.Phase ~= "KnockedOut" and not duelling then
		return
	end
	local fighter = Fighters.ofPlayer(player)
	local alive = fighter ~= nil and not fighter.State.dead
	if not duelling and fighter and alive and not Town.isFree(fighter) then
		Publish.refuse(player, "You can't change your character during a fight.")
		return
	end
	Sessions.setCharacter(session, id)
	Profiles.change(player, function(data)
		data.LastCharacter = id
	end)
	if duelling then
		if session.Phase == "Choosing" then
			Sessions.setPhase(session, "Playing")
		end
	elseif fighter and alive then
		if fighter.Character.Id ~= id then
			shielded[player] = nil
			Town.enter(session, Place.freeSpot(Fighters.feet(fighter)))
		else
			close(session)
		end
	else
		Town.enter(session)
	end
end

return {
	Needs = { "JoinSystem" },
	init = function()
		Asks.on("OpenChoosing", "None", open)
		Asks.on("CloseChoosing", "None", close)
		Asks.on("Play", "Text", choose)
		Asks.on("Shield", "Flag", function(session, on)
			local fighter = Fighters.ofPlayer(session.Player)
			if not on then
				lower(session.Player)
			elseif session.Phase == "Playing" and fighter then
				raise(session, fighter)
			end
		end)
	end,
}
