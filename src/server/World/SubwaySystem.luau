--!strict
--[[
	SubwaySystem: the train of the Bishop Line runs over whoever is in its way. docs/v3/MAP.md, section 10.
	Where it is comes from Core/Clockwork; every client draws it from the same function. Whoever stands on its roof rides.
]]

local RunService = game:GetService("RunService")

local Clockwork = require("@game/ReplicatedStorage/Shared/Core/Clockwork")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local MoveBudget = require("../Body/MoveBudget")
local RunOver = require("./RunOver")
local Underground = require("@game/ReplicatedStorage/Shared/Core/Underground")

type Fighter = FightTypes.Fighter
type Train = Clockwork.Train

local PLAN = Config.Place.Subway
local TRAIN, LINE = PLAN.Train, PLAN.Line
local RUN_OVER = { Source = "Subway", Damage = PLAN.Damage, Launch = PLAN.Launch }
local BODY = 1 -- half a body
local FEET = 3
local ROOF_SLACK = 1.5 -- studs that feet may be under the roof and still be on it
local BEHIND = 26 -- studs: so far behind the train its riders may seem to be, with a bad line
local MOST_LAG = 0.15 -- seconds
local AT_THE_END = 14 -- studs from the end wall: from there one is thrown back into the hall and not into the wall
local OUT_OF_THERE = 1.3 -- as much along the track for one to the side: still far enough to land on a platform

-- Somebody's place is as old here as it takes to arrive: they are judged by where they saw the train at that moment.
local function lagOf(fighter: Fighter): number
	return if fighter.Player then math.min(fighter.Player:GetNetworkPing() / 2, MOST_LAG) else 0
end

local function thrown(at: Vector3, train: Train): Vector3
	local side = Underground.sideOf(at)
	local fromEnd = PLAN.Hall[3] - math.abs(at.X)
	local along = if fromEnd < AT_THE_END then -math.sign(at.X) * OUT_OF_THERE else train.Direction * 0.5
	return Vector3.new(along, 0, side)
end

local function look(fighter: Fighter, now: number)
	local train = Clockwork.subway(now - lagOf(fighter))
	if not train.Running then
		return
	end
	local at = fighter.Root.Position
	local feet = at - Vector3.new(0, FEET, 0)
	local along, beside = math.abs(at.X - train.X), math.abs(at.Z - LINE.Z)
	local high = feet.Y - PLAN.Floor
	if high > TRAIN.Height - ROOF_SLACK then
		if beside < TRAIN.Width / 2 + BODY and along < TRAIN.Length / 2 + BEHIND then
			MoveBudget.forgive(fighter, 0.5) -- faster than anybody can run, and that's the point
		end
	elseif along < TRAIN.Length / 2 + BODY and (beside < TRAIN.Width / 2 + BODY or Underground.onTrack(feet, 0)) then
		RunOver.hit(fighter, RUN_OVER, train.Number, thrown(at, train))
	end
end

return {
	Needs = { "PlaceSystem" },
	start = function()
		if Config.Place.Empty then
			return
		end
		RunService.Heartbeat:Connect(function()
			local now = workspace:GetServerTimeNow()
			if not Clockwork.subway(now).Running and not Clockwork.subway(now - MOST_LAG).Running then
				return
			end
			for _, fighter in Fighters.all() do
				if fighter.Arena == "Town" and fighter.Root.Position.Y < 0 then
					look(fighter, now)
				end
			end
		end)
	end,
}
