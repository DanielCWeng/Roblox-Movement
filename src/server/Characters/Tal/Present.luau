--!strict
--[[
	Present: he throws one of his pieces at somebody, in a box with a bow, or a whole queen straight through all of them. It lies
	where it ends: a few studs behind whoever got it, so that the way home leads through them.
]]

local FightTypes = require("../../Fight/FightTypes")
local Gifts = require("./Gifts")
local Hitbox = require("../../Fight/Hitbox")

local CLEAR = 1.5 -- studs kept to a wall

-- So far behind them as there is room for.
local function behind(at: Vector3, way: Vector3, studs: number): Vector3
	local flat = Vector3.new(way.X, 0, way.Z)
	if flat.Magnitude < 0.05 then
		return at
	end
	for distance = studs, 1, -1 do
		if Hitbox.clear(at, at + flat.Unit * (distance + CLEAR)) then
			return at + flat.Unit * distance
		end
	end
	return at
end

return function(cast: FightTypes.Cast)
	local fighter, params = cast.Fighter, cast.Params
	if params.Piece then
		cast:Say("QueenGoes")
	end
	cast:Startup()
	local piece = Gifts.give(fighter)
	local from = cast:Muzzle()
	cast:Shoot({
		From = from,
		Speed = params.Speed,
		Range = params.Range,
		Radius = params.Radius,
		Pierces = params.Pierces,
		Look = params.Look,
		Touched = function(victim, at)
			if victim and params.Pierces then
				return
			end
			local spot = if victim then behind(victim.Root.Position, from.LookVector, params.Behind) else at.Position
			Gifts.land(cast, piece, spot, params.Back)
		end,
	})
	cast:Recover()
end
