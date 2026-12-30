--!strict
--[[
	ExpressSystem: the Rook Express runs somebody over. Owner: MAP. docs/v3/MAP.md, section 3.
	Where it is comes from Core/Clockwork; every client draws it from the same function. Whoever stands on its roof rides.
]]

local RunService = game:GetService("RunService")

local Clockwork = require("@game/ReplicatedStorage/Shared/Core/Clockwork")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Hits = require("../Fight/Hits")
local MoveBudget = require("../Body/MoveBudget")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Push = require("../Body/Push")
local Ragdoll = require("../Body/Ragdoll")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter

local PLAN = Config.Place.Express
local BODY = 1 -- half a body
local FEET = 3
local ROOF_SLACK = 1.5 -- studs that feet may be under the roof and still be on it
local DOWN = 70 -- frames

local struck: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any

local function strike(fighter: Fighter, ride: Clockwork.Ride)
	struck[fighter] = ride.Number
	local side = if fighter.Root.Position.X >= PLAN.X then 1 else -1
	local direction = Vector3.new(side, 0, ride.Direction * 0.7).Unit
	Hits.hurt(fighter, PLAN.Damage, "RookExpress", true)
	if not fighter.State.dead then
		Push.stop(fighter)
		Ragdoll.start(fighter, DOWN, true)
	end
	Push.launch(fighter, direction, PLAN.Launch, DOWN)
	Net.tell("World", Tell.audience(fighter), {
		Kind = "Cue",
		Name = "ExpressHit",
		Data = { At = fighter.Root.Position, Fighter = fighter.Id },
	})
end

local function look(fighter: Fighter, ride: Clockwork.Ride)
	local at = fighter.Root.Position
	local beside, along = math.abs(at.X - PLAN.X), math.abs(at.Z - ride.Z)
	if beside > PLAN.HalfWidth + BODY or along > PLAN.Length / 2 + BODY or fighter.Arena ~= "Town" then
		return
	end
	local feet = at.Y - FEET
	if feet > PLAN.Height - ROOF_SLACK then
		MoveBudget.forgive(fighter, 0.5) -- faster than anybody can run, and that's the point
	elseif
		struck[fighter] ~= ride.Number
		and not fighter.Safe
		and not FighterState.isInvulnerable(fighter.State, Fighters.time(fighter))
	then
		strike(fighter, ride)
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
				Net.tell("World", nil, { Kind = "Cue", Name = "ExpressBell" })
			end
			if ride.Running then
				for _, fighter in Fighters.all() do
					look(fighter, ride)
				end
			end
		end)
	end,
}
