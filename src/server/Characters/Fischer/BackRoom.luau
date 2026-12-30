--!strict
--[[
	BackRoom: a door beside him, and another one behind whoever he was looking at. The knock on that second door comes a fixed
	time before he does, and from then on the door doesn't move: whoever hears it can turn round or walk away.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")
local Unseen = require("./Unseen")

type Fighter = FightTypes.Fighter

local STRIDE = 1 -- studs between two tries when a wall is in the way
local BODY = 1.5

-- As far from a point as asked, or as far as there is room.
local function spotFrom(fighter: Fighter, feet: Vector3, way: Vector3, studs: number): Vector3
	local chest = feet + (fighter.Root.Position - Fighters.feet(fighter).Position)
	while studs > STRIDE and not Hitbox.clear(chest, chest + way * (studs + BODY)) do
		studs -= STRIDE
	end
	return feet + way * studs
end

local function level(v: Vector3): Vector3
	local flat = Vector3.new(v.X, 0, v.Z)
	return if flat.Magnitude > 0.01 then flat.Unit else -Vector3.zAxis
end

local function wayOut(cast: FightTypes.Cast): CFrame
	local fighter, params, target = cast.Fighter, cast.Params, cast.Target
	if target and Fighters.canHurt(fighter, target) then
		local back = -level(target.Root.CFrame.LookVector)
		local at = spotFrom(target, Fighters.feet(target).Position, back, params.Behind)
		return CFrame.lookAt(at, at - back)
	end
	local ahead = level(fighter.Aim.Look)
	local at = spotFrom(fighter, Fighters.feet(fighter).Position, ahead, params.Forward)
	return CFrame.lookAt(at, at + ahead)
end

return function(cast: FightTypes.Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Startup()
	cast:Wait(cast.Move.Active - params.KnockFramesBefore)
	local out = wayOut(cast)
	cast:Show("BackRoomKnock", { At = out, Frames = params.KnockFramesBefore })
	cast:Wait(params.KnockFramesBefore - params.BehindDoorFrames)
	Fighters.place(fighter, out)
	cast:Wait(params.BehindDoorFrames)
	Unseen.sharpen(fighter, params.NextHitBonus, params.NextHitSeconds)
	cast:Recover()
end
