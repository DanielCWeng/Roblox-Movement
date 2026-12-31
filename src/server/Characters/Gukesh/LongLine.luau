--!strict
--[[
	LongLine: a line of light with three squares on it, and they go off one after the other, away from him. Everybody is hit once.
	EveryLine: five squares, each laid where the other one will be if they go on as they do now.
]]

local Delayed = require("../../Fight/Delayed")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")
local Hitbox = require("../../Fight/Hitbox")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

local CHEST = Vector3.new(0, 3, 0)
local DROP = 14 -- studs below him in which a square still finds a floor

local LongLine = {}

local function onFloor(cast: Cast, spot: Vector3): Vector3
	local own = Fighters.feet(cast.Fighter).Position
	local floor = Ground.under(Vector3.new(spot.X, own.Y + 3, spot.Z), DROP)
	return floor or Vector3.new(spot.X, own.Y, spot.Z)
end

-- What stands around takes the blow; people are judged by the line itself, so that nobody is hit by two squares.
local function breakThings(cast: Cast, at: CFrame)
	local params = cast.Params
	cast.Params = table.clone(params)
	cast.Params.MaxTargets = 0
	cast:Strike(nil, at)
	cast.Params = params
end

function LongLine.run(cast: Cast)
	local params = cast.Params
	local spots = {}
	cast:Wait(cast.Move.Startup - 1)
	local here = cast:Here()
	for i, studs in params.Squares do
		spots[i] = onFloor(cast, (here * CFrame.new(0, 0, -studs)).Position)
	end
	cast:Show("LongLineLaid", { Spots = spots, Every = params.EveryFrames })
	cast:Startup()
	for i, spot in spots do
		if i > 1 then
			cast:Wait(params.EveryFrames)
		end
		local at = CFrame.new(spot + CHEST) * here.Rotation
		breakThings(cast, at)
		for _, victim in Hitbox.find(cast.Fighter, (cast.Move.Hit :: any).Shape, at) do
			if not cast.Landed[victim] then
				cast:Give(victim)
			end
		end
	end
	cast:Recover()
end

-- Where somebody will be in so many frames if they don't change their mind.
local function ahead(target: Fighter, frames: number, most: number): Vector3
	local speed = target.Root.AssemblyLinearVelocity
	local way = Vector3.new(speed.X, 0, speed.Z) * (frames / 60)
	return Fighters.feet(target).Position + (if way.Magnitude > most then way.Unit * most else way)
end

function LongLine.every(cast: Cast)
	local params, hit = cast.Params, cast.Move.Hit :: any
	cast:Startup()
	local fallback = cast:Here()
	for i = 1, params.Squares do
		local target = cast.Target
		local spot = if target and not target.State.dead
			then ahead(target, params.WarnFrames, params.MostAhead)
			else (fallback * CFrame.new(0, 0, -6 * i)).Position
		spot = onFloor(cast, spot)
		local own = table.clone(hit)
		local isLast = i == params.Squares
		if isLast then
			own.Stun = nil
			for key, value in params.Last do
				own[key] = value
			end
		end
		cast:Show("LineSquare", { At = spot, Frames = params.WarnFrames, Index = i, Last = isLast })
		Delayed.strike(cast, CFrame.new(spot + CHEST), own, params.WarnFrames)
		cast:Wait(params.EveryFrames)
	end
	cast:Recover()
end

return LongLine
