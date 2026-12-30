--!strict
--[[
	Duels: who is in one, and what the rest of the game may ask about it. Owner: MODES. docs/v3/GAME.md, section 6.
	Asking and answering: DuelRequests. The rounds: DuelRun. What it pays: DuelPay.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local DuelScore = require("@game/ReplicatedStorage/Shared/Core/DuelScore")
local FightTypes = require("../Fight/FightTypes")
local Publish = require("./Publish")
local Sessions = require("./Sessions")
local Town = require("./Town")

type Fighter = FightTypes.Fighter
type Session = Sessions.Session

export type Side = {
	Session: Session?, -- nil: a partner made of clockwork
	Name: string,
	Character: string, -- in this round
	Difficulty: string?,
	Fighter: Fighter?,
	Home: CFrame?, -- where in town they came from
	Eval: number, -- carried from round to round
	Fell: boolean, -- in this round
	Lead: number, -- the furthest they have been ahead in one round, in health
	LeadAs: string, -- the character they were then
	Rematch: boolean?,
	Change: number?, -- of the rating
	Gone: boolean?, -- has left the game
	TownMeter: Sessions.Meter?, -- the Eval they had in town, for afterwards
}

export type Duel = {
	Id: number,
	Sides: { Side }, -- two
	Stage: string, -- as in ClientState
	EndsAt: number, -- server time
	Board: number,
	Score: DuelScore.Score,
	Rated: boolean,
	SuddenDeath: boolean,
	Over: boolean, -- decided, for whatever reason
	Winner: number?,
	Void: boolean, -- no result: it counts as if it had never been
	Rematches: number,
}

local Duels = {}

local duels: { [number]: Duel } = {}
local ofPlayers: { [Player]: Duel } = {}
local boards: { [number]: Duel } = {}
local lastId = 0

------------------------------------------------------------------------------------------------
-- Asking about it
------------------------------------------------------------------------------------------------

function Duels.all(): { [number]: Duel }
	return duels
end

function Duels.of(player: Player): (Duel?, number)
	local duel = ofPlayers[player]
	if duel then
		return duel, Duels.sideOf(duel, player)
	end
	return nil, 0
end

function Duels.sideOf(duel: Duel, player: Player): number
	local first = duel.Sides[1].Session
	return if first and first.Player == player then 1 else 2
end

-- On a board, or on the way there. Waiting for a free one isn't yet.
function Duels.isDuelling(player: Player): boolean
	local duel = ofPlayers[player]
	return duel ~= nil and duel.Stage ~= "Waiting"
end

-- One of the two bodies of a duel, also while a domain has them.
function Duels.has(fighter: Fighter): boolean
	for _, duel in duels do
		if duel.Sides[1].Fighter == fighter or duel.Sides[2].Fighter == fighter then
			return true
		end
	end
	return false
end

-- Between two rounds one may become somebody else.
function Duels.mayChoose(player: Player): boolean
	local duel = ofPlayers[player]
	return duel ~= nil and (duel.Stage == "BetweenRounds" or duel.Stage == "Result")
end

Town.Busy.Duel = Duels.isDuelling

------------------------------------------------------------------------------------------------
-- Beginning and ending one
------------------------------------------------------------------------------------------------

function Duels.add(one: Side, other: Side, rated: boolean): Duel
	lastId += 1
	local duel: Duel = {
		Id = lastId,
		Sides = { one, other },
		Stage = "Waiting",
		EndsAt = 0,
		Board = 0,
		Score = DuelScore.new(),
		Rated = rated,
		SuddenDeath = false,
		Over = false,
		Winner = nil,
		Void = false,
		Rematches = 0,
	}
	duels[duel.Id] = duel
	for _, side in duel.Sides do
		if side.Session then
			ofPlayers[side.Session.Player] = duel
		end
	end
	return duel
end

function Duels.remove(duel: Duel)
	duels[duel.Id] = nil
	if boards[duel.Board] == duel then
		boards[duel.Board] = nil :: any
	end
	for _, side in duel.Sides do
		local session = side.Session
		if session and ofPlayers[session.Player] == duel then
			ofPlayers[session.Player] = nil
			Publish.set(session.Player, "Duel", nil)
		end
	end
end

function Duels.forget(player: Player)
	ofPlayers[player] = nil
end

-- A free board for this duel, if there is one.
function Duels.takeBoard(duel: Duel): boolean
	for board = 1, Config.Game.Duel.Boards do
		if not boards[board] then
			boards[board] = duel
			duel.Board = board
			return true
		end
	end
	return false
end

------------------------------------------------------------------------------------------------
-- What the two of them see
------------------------------------------------------------------------------------------------

function Duels.show(duel: Duel)
	for index, side in duel.Sides do
		local other = duel.Sides[3 - index]
		if side.Session then
			Publish.set(side.Session.Player, "Duel", {
				Id = duel.Id,
				Stage = duel.Stage,
				Opponent = if other.Session then other.Session.Player.UserId else 0,
				OpponentName = other.Name,
				Partner = other.Session == nil,
				Board = duel.Board,
				Round = duel.Score.Round,
				EndsAt = duel.EndsAt,
				Score = { duel.Score.Won[index], duel.Score.Won[3 - index] },
				Rated = duel.Rated,
				SuddenDeath = duel.SuddenDeath,
				Result = if duel.Stage ~= "Result" or duel.Void
					then nil
					elseif duel.Winner == nil then "Drawn"
					elseif duel.Winner == index then "Won"
					else "Lost",
				RatingChange = side.Change,
				RematchAsked = if duel.Stage == "Result" then { side.Rematch == true, other.Rematch == true } else nil,
			})
		end
	end
end

function Duels.setStage(duel: Duel, stage: string, endsAt: number)
	duel.Stage = stage
	duel.EndsAt = endsAt
	Duels.show(duel)
end

return Duels
