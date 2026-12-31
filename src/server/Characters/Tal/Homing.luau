--!strict
--[[
	Homing: pieces on their way back to him, straight through whoever stands in between. They fly on when the move that called them
	is over, and even when he has been hit; only a K.O. or a change of place stops them. Clients draw the same flight from its
	start ("Homing"), so nothing has to be sent while they fly.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local GiftRow = require("@game/ReplicatedStorage/Shared/Core/GiftRow")
local Gifts = require("./Gifts")
local Hitbox = require("../../Fight/Hitbox")
local Hits = require("../../Fight/Hits")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Piece = GiftRow.Piece

-- Pieces that were called together: so many of them on the same person knock them down.
export type Volley = {
	Cast: FightTypes.Cast,
	MoveId: string,
	Hit: any,
	DownFrom: number?,
	Last: any?,
	Heal: number,
	Landed: { [Fighter]: number },
}
type Flight = {
	Volley: Volley,
	Piece: Piece?, -- from the row; one of the ring belongs to nobody
	At: Vector3,
	SetsOff: number,
	Met: { [Fighter]: boolean },
	HasHit: boolean,
}

local CHEST = Vector3.new(0, 2.6, 0)
local CAUGHT_WITHIN = 2 -- studs from his chest

local Homing = {}

local function flightsOf(fighter: Fighter): { Flight }
	local flights = fighter.Memory.Homing
	if not flights then
		flights = {}
		fighter.Memory.Homing = flights
	end
	return flights
end

-- from: where it lies. waits: frames before it sets off.
function Homing.send(fighter: Fighter, volley: Volley, piece: Piece?, from: Vector3, look: string, waits: number)
	table.insert(flightsOf(fighter), {
		Volley = volley,
		Piece = piece,
		At = from + CHEST,
		SetsOff = Fighters.time(fighter) + waits / 60,
		Met = {},
		HasHit = false,
	})
	Tell.near(fighter, {
		Kind = "Show",
		Fighter = fighter.Id,
		Cast = 0,
		Cue = "Homing",
		Data = {
			At = CFrame.new(from),
			Piece = look,
			Waits = waits,
			Speed = fighter.Character.Passive.Params.ReturnSpeed,
		},
	})
end

local function strike(fighter: Fighter, flight: Flight, at: Vector3, from: Vector3)
	local volley = flight.Volley
	local shape: any = { Kind = "Sphere", Radius = fighter.Character.Passive.Params.ReturnRadius }
	for _, victim in Hitbox.find(fighter, shape, CFrame.new(at), true) do
		if flight.Met[victim] then
			continue
		end
		flight.Met[victim] = true
		local count = (volley.Landed[victim] or 0) + 1
		local hit = if volley.Last and volley.DownFrom and count >= volley.DownFrom then volley.Last else volley.Hit
		local outcome = Hits.deal(fighter, victim, hit, {
			MoveId = volley.MoveId,
			Cast = volley.Cast,
			Family = "Projectile",
			From = from,
		})
		if outcome == "Hit" or outcome == "GuardBreak" then
			volley.Landed[victim] = count
			flight.HasHit = true
		end
	end
end

local function arrive(fighter: Fighter, flight: Flight)
	if flight.Piece then
		Gifts.home(fighter, flight.Piece)
	end
	if flight.HasHit then
		Hits.heal(fighter, flight.Volley.Heal)
	end
end

function Homing.step(fighter: Fighter, dt: number)
	local flights = flightsOf(fighter)
	if #flights == 0 then
		return
	end
	local now = Fighters.time(fighter)
	local studs = fighter.Character.Passive.Params.ReturnSpeed * dt
	local home = Fighters.feet(fighter).Position + CHEST
	for i = #flights, 1, -1 do
		local flight = flights[i]
		if now < flight.SetsOff then
			continue
		end
		local way = home - flight.At
		if way.Magnitude <= math.max(CAUGHT_WITHIN, studs) then
			table.remove(flights, i)
			arrive(fighter, flight)
			continue
		end
		local before = flight.At
		flight.At += way.Unit * studs
		strike(fighter, flight, flight.At, before - way.Unit * 4)
	end
end

function Homing.isBusy(fighter: Fighter): boolean
	return #flightsOf(fighter) > 0
end

-- He is somewhere else now: they are at home already.
function Homing.forget(fighter: Fighter)
	fighter.Memory.Homing = nil
end

function Homing.volley(cast: FightTypes.Cast, hit: any): Volley
	local params = cast.Params
	return {
		Cast = cast,
		MoveId = cast.MoveId,
		Hit = hit,
		DownFrom = params.DownFrom,
		Last = params.Last,
		Heal = params.HealPerPiece or 0,
		Landed = {},
	}
end

Gifts.sendHome = function(fighter, piece, from, lying)
	Homing.send(fighter, {
		Cast = lying.Cast,
		MoveId = lying.Cast.MoveId,
		Hit = lying.Back,
		DownFrom = nil,
		Last = nil,
		Heal = 0,
		Landed = {},
	}, piece, from, lying.Cast.Params.Piece or piece.Kind, 0)
end

Events.FighterRemoved:Connect(Homing.forget)

return Homing
