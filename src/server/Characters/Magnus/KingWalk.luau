--!strict
--[[
	KingWalk: hands in the pockets, straight at them. The runner walks and wears the armour, from the data; here are the
	second press, the shoulder for whoever is still in the way, and the scene when two of these meet.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local KingWalks = require("../../Fight/KingWalks")

type Cast = FightTypes.Cast

local IN_THE_WAY_DEGREES = 50

local function someoneInTheWay(cast: Cast): boolean
	local here, reach = cast:Here(), cast.Params.BumpWithin
	for _, other in Fighters.near(cast.Fighter.Arena, here.Position, reach) do
		if Fighters.canHurt(cast.Fighter, other) then
			local to = other.Root.Position - here.Position
			local flat = Vector3.new(to.X, 0, to.Z)
			if flat.Magnitude < 1 or here.LookVector:Angle(flat) <= math.rad(IN_THE_WAY_DEGREES) then
				return true
			end
		end
	end
	return false
end

return function(cast: Cast)
	local move = cast.Move
	local again = move.Again :: any
	cast:Say("KingWalk")
	cast:Startup()
	while cast:Frame() <= move.Startup + move.Active do
		if KingWalks.meet(cast) then
			return
		elseif cast:Again() or (cast:Frame() >= again.From and someoneInTheWay(cast)) then
			cast:Become(again.Move)
			return
		end
		cast:Wait(1)
	end
	cast:Recover()
end
