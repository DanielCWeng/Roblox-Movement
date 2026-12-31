--!strict
--[[
	ComeBack: everything he has left on the floor comes home, through whoever is in the way. With nothing on the floor he throws one
	and lets it turn round. In his bright year eight more stand in a wide ring around him first.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Gifts = require("./Gifts")
local Hitbox = require("../../Fight/Hitbox")
local Homing = require("./Homing")

type Cast = FightTypes.Cast

local TURNS_ROUND = 8 -- frames that one thrown for nothing hangs there
local CHEST = Vector3.new(0, 3, 0)
local RING = { "Pawn", "Knight", "Bishop", "Rook", "Queen", "Rook", "Bishop", "Knight" }

local ComeBack = {}

local function callAll(cast: Cast, volley: Homing.Volley): number
	local fighter, called = cast.Fighter, 0
	for _, piece in Gifts.lying(fighter) do
		local from = Gifts.placeOf(piece)
		local lying = Gifts.pickUp(fighter, piece)
		local look = if lying then lying.Cast.Params.Piece else nil
		Homing.send(fighter, volley, piece, from, look or piece.Kind, called * cast.Params.EveryFrames)
		called += 1
	end
	return called
end

function ComeBack.run(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Startup()
	local volley = Homing.volley(cast, cast.Move.Hit)
	if callAll(cast, volley) == 0 then
		local piece = Gifts.give(fighter)
		local feet, look = Fighters.feet(fighter).Position, cast:Here().LookVector
		local far = params.Throws
		while far > 2 and not Hitbox.clear(feet + CHEST, feet + CHEST + look * far) do
			far -= 1
		end
		Homing.send(fighter, volley, piece, feet + look * far, piece.Kind, TURNS_ROUND)
	end
	cast:Recover()
end

function ComeBack.ring(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	local middle = Fighters.feet(fighter)
	cast:Show("Ring", { At = middle, Radius = params.Ring, Pieces = RING })
	cast:Startup()
	local volley = Homing.volley(cast, cast.Move.Hit)
	for i = 1, params.Pieces do
		local spot = middle
			* CFrame.Angles(0, 2 * math.pi * (i - 1) / params.Pieces, 0)
			* CFrame.new(0, 0, -params.Ring)
		Homing.send(fighter, volley, nil, spot.Position, RING[(i - 1) % #RING + 1], (i - 1) * params.EveryFrames)
	end
	callAll(cast, volley)
	cast:Recover()
end

return ComeBack
