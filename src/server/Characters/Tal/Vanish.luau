--!strict
--[[
	Vanish: he changes places with one of his pieces on the floor. Without one he is a few steps further on, and a piece stands where
	he was. In his bright year his cape stays behind as well, and somebody left something in it.
]]

local Blinks = require("../../Body/Blinks")
local Delayed = require("../../Fight/Delayed")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Gifts = require("./Gifts")

local EYES = Vector3.new(0, 3, 0)

return function(cast: FightTypes.Cast)
	local fighter, params = cast.Fighter, cast.Params
	local goal = Gifts.aimed(fighter, fighter.Aim.Look, params.Reach, params.AimDegrees)
	if goal then
		cast:Show("VanishTo", { At = CFrame.new(Gifts.placeOf(goal)) })
	end
	cast:Startup()
	local here, look = Fighters.feet(fighter), cast:Here().LookVector
	local target = cast.Target
	local there: Vector3? = nil
	if goal and goal.State == "Lying" then
		local spot = Gifts.placeOf(goal)
		local toward = if target and not target.State.dead then target.Root.Position else spot + look * 8
		if Blinks.to(fighter, spot, toward, spot + EYES) then
			Gifts.move(fighter, goal, here.Position)
			there = spot
		end
	end
	if not there then
		Blinks.along(fighter, look, params.Step)
		there = Fighters.feet(fighter).Position
		Gifts.land(cast, Gifts.give(fighter), here.Position)
	end
	cast:Show("Vanished", { At = here, To = CFrame.new(there :: Vector3) })
	local cape = params.Cape
	if cape then
		cast:Show("CapeStays", { At = here, Frames = cape.Frames })
		Delayed.strike(cast, here + EYES, cape.Hit, cape.Frames)
	end
	cast:Sweep(cast.Move.Active)
	cast:Recover()
end
