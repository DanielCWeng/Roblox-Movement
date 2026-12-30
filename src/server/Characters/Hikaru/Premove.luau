--!strict
--[[
	Premove: for eight frames his ghost stands beside them, then he is there. The ghost is the whole tell, so it always stands
	where he will come out; the camera, or S, picks the side until the last frame (Core/PremoveSide).
	In the air above them it ends in a kick. Nobody in his sights: he goes for a King Walk.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")
local PremoveSide = require("@game/ReplicatedStorage/Shared/Core/PremoveSide")
local Blinks = require("./Blinks")
local Sights = require("./Sights")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

local OTHERS: { PremoveSide.Side } = { "Right", "Left", "Behind" }

local function level(v: Vector3, otherwise: Vector3): Vector3
	local flat = Vector3.new(v.X, 0, v.Z)
	return if flat.Magnitude > 0.05 then flat.Unit else otherwise
end

local function input(cast: Cast): PremoveSide.Input
	local aim, before = cast.Fighter.Aim, level(cast.Aim.Look, Vector3.zAxis)
	local now = level(aim.Look, before)
	local right = now:Cross(Vector3.yAxis)
	return {
		Turned = math.deg(math.atan2(before:Cross(now):Dot(-Vector3.yAxis), before:Dot(now))),
		Right = aim.Move:Dot(right),
		Back = -aim.Move:Dot(now),
	}
end

-- `ahead`: from him to them when he pressed; the sides are as he saw them then.
local function spotBeside(cast: Cast, victim: Fighter, side: PremoveSide.Side, ahead: Vector3): Vector3
	local x, z = PremoveSide.offset(side, cast.Params.Side)
	return Fighters.feet(victim).Position + ahead:Cross(Vector3.yAxis) * x + ahead * z
end

local function kick(cast: Cast, victim: Fighter)
	local params = cast.Params
	local over = Fighters.feet(victim).Position + Vector3.new(0, params.KickHeight, 0)
	Fighters.place(cast.Fighter, CFrame.lookAt(over, over + cast.Fighter.Root.CFrame.LookVector))
	cast:Become(params.AirKick)
end

return function(cast: Cast)
	local fighter, victim = cast.Fighter, Sights(cast)
	if not victim then
		cast:Become(cast.Params.Otherwise)
		return
	end
	local ahead = level(victim.Root.Position - fighter.Root.Position, fighter.Root.CFrame.LookVector)
	local side: PremoveSide.Side?
	while cast:Frame() <= cast.Move.Startup do
		local wanted = PremoveSide.choose(input(cast), side)
		if wanted ~= side then
			side = wanted
			cast:Show("PremoveGhost", { Victim = victim.Id, Side = side, Ahead = ahead })
		end
		cast:Wait(1)
	end
	if victim.State.dead or not Fighters.canHurt(fighter, victim) then
		cast:Finish()
	elseif Ground.isAirborne(victim) then
		kick(cast, victim)
		return
	end
	local tries = { side :: PremoveSide.Side, table.unpack(OTHERS) }
	for _, try in tries do
		local at = victim.Root.Position
		if Blinks.to(fighter, spotBeside(cast, victim, try, ahead), at, at) then
			break
		end
	end
	cast:Recover()
end
