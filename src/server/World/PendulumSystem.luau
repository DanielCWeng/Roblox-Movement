--!strict
-- PendulumSystem: the pendulum in the arch of the Tower pushes whoever it meets. Owner: MAP. It swings by Core/Clockwork.

local RunService = game:GetService("RunService")

local Clockwork = require("@game/ReplicatedStorage/Shared/Core/Clockwork")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Hits = require("../Fight/Hits")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Push = require("../Body/Push")

type Fighter = FightTypes.Fighter

local RULE = Config.Place.Pendulum
local TOWER = Config.Place.Districts.ClockTower.At
local AHEAD = 1 / 60

local last: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any

return {
	Needs = { "PlaceSystem" },
	start = function()
		RunService.Heartbeat:Connect(function()
			local now = workspace:GetServerTimeNow()
			local x, y = Clockwork.bob(now)
			local bob = Vector3.new(TOWER[1] + x, y, TOWER[2])
			for _, fighter in Fighters.near("Town", bob, RULE.Reach) do
				if fighter.Safe or fighter.State.dead or now - (last[fighter] or 0) < RULE.AgainSeconds then
					continue
				end
				last[fighter] = now
				-- It pushes the way it swings, and out of the arch: nobody is knocked from wall to wall.
				local swing = math.sign(Clockwork.bob(now + AHEAD) - x)
				local out = if fighter.Root.Position.Z >= TOWER[2] then 1 else -1
				Hits.hurt(fighter, RULE.Damage, "Pendulum", true)
				Push.slide(fighter, Vector3.new(swing * 0.5, 0, out).Unit, RULE.Push.Distance, RULE.Push.Frames)
				Net.tell("World", nil, { Kind = "Cue", Name = "Pendulum", Data = { At = bob, Fighter = fighter.Id } })
			end
		end)
	end,
}
