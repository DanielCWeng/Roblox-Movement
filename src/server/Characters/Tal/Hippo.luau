--!strict
--[[
	Hippo: the floor turns to mud, and what comes out of it is a hippopotamus. The mud follows whoever it is for only for a moment,
	then it stays where it is: whoever sees it bubble walks off it. Three of them in his bright year, from him to them.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Gifts = require("./Gifts")
local Ground = require("../../Body/Ground")
local Hitbox = require("../../Fight/Hitbox")

type Cast = FightTypes.Cast

local NEAREST = 6 -- studs from him to the first one
local STEP = 3 -- up from the floor to the middle of the blow

local Hippo = {}

-- On the floor there, or nil: nobody comes out of the air, nor from behind a wall.
local function floorAt(cast: Cast, spot: Vector3): Vector3?
	local root = cast.Fighter.Root
	local at = Vector3.new(spot.X, root.Position.Y, spot.Z)
	if not Hitbox.clear(root.Position, at) then
		return nil
	end
	return Ground.under(at + Vector3.new(0, 2, 0), 30)
end

-- How far away the one it is for stands, and where.
local function aim(cast: Cast): (Vector3, number)
	local fighter, params = cast.Fighter, cast.Params
	local target = Hitbox.aimedAt(fighter, fighter.Aim.Look, params.Range, params.AimDegrees, cast.Target)
	cast.Target = target
	if target then
		local way = target.Root.Position - fighter.Root.Position
		way = Vector3.new(way.X, 0, way.Z)
		if way.Magnitude > 0.5 then
			return way.Unit, way.Magnitude
		end
	end
	return cast:Here().LookVector, params.Ahead
end

local function marshes(cast: Cast): { Vector3 }
	local params = cast.Params
	local look, away = aim(cast)
	local first = if params.Marshes > 1 then math.max(NEAREST, away - params.ApartStuds) else away
	local found = {}
	for i = 1, params.Marshes do
		local spot = floorAt(cast, cast.Fighter.Root.Position + look * (first + (i - 1) * params.ApartStuds))
		if spot then
			table.insert(found, spot)
		end
	end
	if #found == 0 then
		table.insert(found, Fighters.feet(cast.Fighter).Position + look * NEAREST)
	end
	return found
end

function Hippo.run(cast: Cast)
	local fighter, params, move = cast.Fighter, cast.Params, cast.Move
	cast:Say(if params.Marshes > 1 then "HippoFamily" else "Hippo")
	cast:Wait(params.PlaceFrame)
	local spots = marshes(cast)
	for i, spot in spots do
		cast:Show("Marsh", {
			At = CFrame.lookAt(spot, spot + cast:Here().LookVector),
			Frames = move.Startup - params.PlaceFrame + (i - 1) * params.ApartFrames,
			Radius = (move.Hit :: any).Shape.Radius,
			Small = i > 1 and i == #spots,
		})
	end
	cast:Startup()
	local lifted = 0
	for i, spot in spots do
		if i > 1 then
			cast:Wait(params.ApartFrames)
		end
		lifted += #cast:Strike(nil, CFrame.new(spot + Vector3.new(0, STEP, 0)))
	end
	Gifts.land(cast, Gifts.give(fighter), spots[#spots])
	if lifted > 0 then
		Events.Deed:Fire(fighter, "HippoRescue", lifted)
	end
	cast:Recover()
end

-- It brings them to him, from however far away: asked before the blow lands.
function Hippo.pull(blow: FightTypes.Blow)
	local hit, move = blow.Hit, blow.Move
	if not (move and move.Kind == "Hippo" and hit.Launch and blow.Outcome == "Hit") then
		return
	end
	local params: any = move.Params
	local way = blow.Victim.Root.Position - blow.Attacker.Root.Position
	local away = Vector3.new(way.X, 0, way.Z).Magnitude
	local studs = math.clamp(away - params.PullsTo, 0, params.MostPull)
	hit.Launch = { Distance = -studs, Height = hit.Launch.Height }
end

return Hippo
