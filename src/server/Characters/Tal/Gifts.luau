--!strict
--[[
	Gifts: the row of pieces he gives away. Each one that isn't at home makes him hit harder; what lies on the floor can be walked
	over and taken, comes home by itself after a while, and in his bright year comes home through whoever is in the way. The rules
	of the row are in Core/GiftRow. The attribute "Row" tells every client which places are empty.
]]

local Awakenings = require("../../Fight/Awakenings")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local GiftRow = require("@game/ReplicatedStorage/Shared/Core/GiftRow")
local Ground = require("../../Body/Ground")
local Hits = require("../../Fight/Hits")
local Minions = require("../../Fight/Minions")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Piece = GiftRow.Piece

-- What a piece on the floor needs to be found again. Back: the blow it does on its way home by itself.
type Lying = { Minion: Minions.Minion?, Cast: FightTypes.Cast, Back: any? }
type State = { Row: GiftRow.Row, Lying: { [Piece]: Lying }, Arena: string, NextLook: number }

local LOOK_EVERY = 0.1 -- seconds
local LOW = { Radius = 0.1, Height = 0.4 } -- nothing that flies past is stopped by them
local PRICE = "Present" -- the word for the K.O. list

local Gifts = {}

-- Set by Homing, which needs this module.
Gifts.sendHome = nil :: ((Fighter, Piece, Vector3, Lying) -> ())?

local function rulesOf(fighter: Fighter): any
	return fighter.Character.Passive.Params
end

local function stateOf(fighter: Fighter): State
	local state: State? = fighter.Memory.Gifts
	if not state then
		state = { Row = GiftRow.new(rulesOf(fighter).Row), Lying = {}, Arena = fighter.Arena, NextLook = 0 }
		fighter.Memory.Gifts = state
	end
	return state :: State
end

local function tell(fighter: Fighter)
	local text = GiftRow.text(stateOf(fighter).Row)
	if fighter.Model:GetAttribute("Row") ~= text then
		fighter.Model:SetAttribute("Row", text)
	end
end

function Gifts.given(fighter: Fighter): number
	return GiftRow.given(stateOf(fighter).Row)
end

function Gifts.isEmpty(fighter: Fighter): boolean
	return GiftRow.isEmpty(stateOf(fighter).Row)
end

function Gifts.lying(fighter: Fighter): { Piece }
	return GiftRow.lying(stateOf(fighter).Row)
end

function Gifts.placeOf(piece: Piece): Vector3
	return Vector3.new(piece.X, piece.Y, piece.Z)
end

local function lift(fighter: Fighter, piece: Piece, reason: string)
	local state = stateOf(fighter)
	local lying = state.Lying[piece]
	state.Lying[piece] = nil
	if lying and lying.Minion then
		lying.Minion:Remove(reason)
	end
end

function Gifts.home(fighter: Fighter, piece: Piece)
	lift(fighter, piece, "Home")
	GiftRow.home(stateOf(fighter).Row, piece)
	tell(fighter)
end

function Gifts.allHome(fighter: Fighter)
	local state = stateOf(fighter)
	for _, piece in state.Row.Out do
		lift(fighter, piece, "Home")
	end
	state.Row.Out = {}
	tell(fighter)
end

-- From the floor into the air, on its way home. Returns what lay there.
function Gifts.pickUp(fighter: Fighter, piece: Piece): Lying?
	local lying = stateOf(fighter).Lying[piece]
	lift(fighter, piece, "Flies")
	piece.State = "Flying"
	return lying
end

-- Out of the row. An empty row costs him, except in his bright year and in his own forest, where there is always one more.
function Gifts.give(fighter: Fighter): Piece
	local state, rules = stateOf(fighter), rulesOf(fighter)
	local before = GiftRow.isEmpty(state.Row)
	if before then
		local free = Awakenings.isAwake(fighter) or fighter.Memory.InForest
		if not free then
			Hits.hurt(fighter, rules.Price, PRICE, false)
		end
	end
	local old = table.clone(state.Row.Out)
	local piece = GiftRow.give(state.Row, Fighters.time(fighter))
	if old[piece.Index] then
		lift(fighter, old[piece.Index], "Again")
	end
	if not before and GiftRow.isEmpty(state.Row) and not fighter.Memory.SaidLastPiece then
		fighter.Memory.SaidLastPiece = true
		Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "LastPiece" })
	end
	tell(fighter)
	return piece
end

-- Puts it on the floor under `spot`, or at his own feet where there is none.
function Gifts.land(cast: FightTypes.Cast, piece: Piece, spot: Vector3, back: any?)
	local fighter = cast.Fighter
	local state, rules = stateOf(fighter), rulesOf(fighter)
	if not GiftRow.has(state.Row, piece) or fighter.State.dead or Fighters.get(fighter.Id) ~= fighter then
		return
	end
	local floor = Ground.under(spot + Vector3.new(0, 1, 0), rules.FloorStuds) or Fighters.feet(fighter).Position
	GiftRow.lie(piece, floor.X, floor.Y, floor.Z, Fighters.time(fighter), rules.LiesSeconds)
	state.Lying[piece] = {
		Cast = cast,
		Back = back,
		Minion = Minions.add(fighter, {
			Look = `Gift{cast.Params.Piece or piece.Kind}`,
			At = CFrame.new(floor),
			Health = 1,
			Radius = LOW.Radius,
			Height = LOW.Height,
			Seconds = rules.LiesSeconds + 1,
			Think = function() end,
			Hurt = function() end,
		}),
	}
end

-- Where he was and where the piece was: they change places.
function Gifts.move(fighter: Fighter, piece: Piece, spot: Vector3)
	local state = stateOf(fighter)
	local lying = state.Lying[piece]
	piece.X, piece.Y, piece.Z = spot.X, spot.Y, spot.Z
	piece.Since = Fighters.time(fighter)
	if lying and lying.Minion then
		lying.Minion.At = CFrame.new(spot)
	end
end

function Gifts.aimed(fighter: Fighter, look: Vector3, reach: number, degrees: number): Piece?
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.01 then
		return nil
	end
	local at, ahead = fighter.Root.Position, flat.Unit
	return GiftRow.aimed(stateOf(fighter).Row, at.X, at.Z, ahead.X, ahead.Z, reach, degrees)
end

-- Whoever stands on one of them has it now.
local function takers(fighter: Fighter, state: State, now: number)
	local rules = rulesOf(fighter)
	for _, piece in GiftRow.lying(state.Row) do
		if now - piece.Since < rules.TakeAfterSeconds then
			continue
		end
		local spot = Gifts.placeOf(piece)
		for _, other in Fighters.near(fighter.Arena, spot + Vector3.new(0, 3, 0), rules.TakeRadius + 3) do
			local way = other.Root.Position - spot
			if
				Vector3.new(way.X, 0, way.Z).Magnitude <= rules.TakeRadius
				and Fighters.canHurt(fighter, other)
				and not FighterState.isRagdolled(other.State, Fighters.time(other))
			then
				lift(fighter, piece, "Taken")
				GiftRow.take(piece, now, rules.TakenSeconds)
				Hits.heal(other, rules.TakerHeals)
				tell(fighter)
				Tell.near(fighter, {
					Kind = "Show",
					Fighter = fighter.Id,
					Cast = 0,
					Cue = "GiftTaken",
					Data = { At = CFrame.new(spot), Victim = other.Id, Piece = piece.Kind },
				})
				break
			end
		end
	end
end

-- In his bright year nothing stays on the floor for long.
local function restless(fighter: Fighter, state: State, now: number)
	if not Awakenings.isAwake(fighter) then
		return
	end
	local awake: any = fighter.Character.Awakening.Params
	for _, piece in GiftRow.lying(state.Row) do
		if now - piece.Since >= awake.BackAfterSeconds and Gifts.sendHome then
			local lying = Gifts.pickUp(fighter, piece)
			if lying then
				lying.Back = lying.Back or awake.BackHit
				Gifts.sendHome(fighter, piece, Gifts.placeOf(piece), lying)
			end
		end
	end
end

-- True: he has gone somewhere else, and everything he had given is back with him.
function Gifts.step(fighter: Fighter): boolean
	local state, now = stateOf(fighter), Fighters.time(fighter)
	if state.Arena ~= fighter.Arena then
		state.Arena = fighter.Arena
		Gifts.allHome(fighter)
		return true
	elseif now < state.NextLook then
		return false
	end
	state.NextLook = now + LOOK_EVERY
	for _, piece in GiftRow.late(state.Row, now) do
		Gifts.home(fighter, piece)
	end
	takers(fighter, state, now)
	restless(fighter, state, now)
	return false
end

-- The more he has given, the more dangerous he is.
function Gifts.sharpen(fighter: Fighter, blow: FightTypes.Blow)
	blow.Damage *= 1 + Gifts.given(fighter) * rulesOf(fighter).PerPiece
end

return Gifts
