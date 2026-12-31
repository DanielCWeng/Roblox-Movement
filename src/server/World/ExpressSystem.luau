--!strict
--[[
	ExpressSystem: the Rook Express runs somebody over. docs/v3/MAP.md, section 3.
	Where it is comes from Core/Clockwork; every client draws it from the same function. Whoever stands on its roof rides.
]]

local RunService = game:GetService("RunService")

local Clockwork = require("@game/ReplicatedStorage/Shared/Core/Clockwork")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local MoveBudget = require("../Body/MoveBudget")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local RunOver = require("./RunOver")

type Fighter = FightTypes.Fighter

local PLAN = Config.Place.Express
local BODY = 1 -- half a body
local FEET = 3
local ROOF_SLACK = 1.5 -- studs that feet may be under the roof and still be on it

local RUN_OVER = { Source = "RookExpress", Damage = PLAN.Damage, Launch = PLAN.Launch }

local function look(fighter: Fighter, ride: Clockwork.Ride)
	local at = fighter.Root.Position
	local beside, along = math.abs(at.X - ride.X), math.abs(at.Z - ride.Z)
	local reached = beside <= PLAN.HalfWidth + BODY and along <= PLAN.Length / 2 + BODY
	if not reached or at.Y < 0 or fighter.Arena ~= "Town" then
		return
	end
	local feet = at.Y - FEET
	if feet > PLAN.Height - ROOF_SLACK then
		MoveBudget.forgive(fighter, 0.5) -- faster than anybody can run, and that's the point
	else
		local side = if at.X >= ride.X then 1 else -1
		RunOver.hit(fighter, RUN_OVER, ride.Number, Vector3.new(side, 0, ride.Direction * 0.7))
	end
end

return {
	Needs = { "PlaceSystem" },
	start = function()
		local belled = 0
		RunService.Heartbeat:Connect(function()
			local ride = Clockwork.express(workspace:GetServerTimeNow())
			if ride.Warning and belled ~= ride.Number then
				belled = ride.Number
				Net.tell("World", nil, { Kind = "Cue", Name = "ExpressBell", Data = { X = ride.X } })
			end
			if ride.Running then
				for _, fighter in Fighters.all() do
					look(fighter, ride)
				end
			end
		end)
	end,
}
