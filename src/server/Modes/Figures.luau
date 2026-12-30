--!strict
--[[
	Figures: gives players their bodies and takes them away. Owner: MODES. Every body of a player, in town, on a duel board or
	anywhere else, is made here, so that nothing is forgotten: looks, and the Eval that a K.O. doesn't take away.
]]

local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Look = require("./Look")
local Sessions = require("./Sessions")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter
type Session = Sessions.Session

export type Where = {
	At: CFrame, -- the feet
	Arena: string?,
	SafeSeconds: number?,
	NoMeter: boolean?, -- starts with an empty Eval bar
}

local KEEP = "Keep" -- plug-ins name what outlives a K.O. like this, see FightTypes

local Figures = {
	-- Somebody lost their body in the middle of town and it wasn't us: they have left the game.
	Lost = nil :: ((Fighter) -> ())?,
}

local taking: { [Fighter]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function remember(session: Session, fighter: Fighter)
	local keep = {}
	for key, value in fighter.Memory do
		if string.sub(key, 1, #KEEP) == KEEP then
			keep[key] = value
		end
	end
	session.Meter = { Character = fighter.Character.Id, Eval = fighter.Eval.value, Keep = keep }
end

local function restore(session: Session, fighter: Fighter)
	local meter = session.Meter
	session.Meter = nil
	if not meter or meter.Character ~= fighter.Character.Id then
		return
	end
	for key, value in meter.Keep do
		fighter.Memory[key] = value
	end
	fighter.Eval.value = meter.Eval
	fighter.Model:SetAttribute("Eval", meter.Eval)
	Tell.vitals(fighter, { Kind = "Meter", Eval = meter.Eval, Score = fighter.Score })
end

-- Takes the body away. What it had in its Eval bar comes back with the next one, if it is the same character.
function Figures.take(session: Session)
	local fighter = Fighters.ofPlayer(session.Player)
	if fighter then
		remember(session, fighter)
		taking[fighter] = true
		Fighters.remove(fighter)
	end
end

function Figures.give(session: Session, where: Where): Fighter?
	if not session.Player.Parent then
		return nil
	end
	Figures.take(session)
	if where.NoMeter then
		session.Meter = nil
	end
	local fighter = Fighters.spawn({
		Player = session.Player,
		Character = session.Character,
		At = where.At,
		Arena = where.Arena,
		SafeSeconds = where.SafeSeconds,
	})
	restore(session, fighter)
	Look.put(fighter)
	return fighter
end

Events.FighterRemoved:Connect(function(fighter)
	if fighter.Player and not taking[fighter] and Figures.Lost then
		Figures.Lost(fighter)
	end
end)

return Figures
