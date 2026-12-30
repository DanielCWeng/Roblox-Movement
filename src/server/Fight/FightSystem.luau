--!strict
--[[
	FightSystem: the server's one fighting loop, 60 steps a second in a fixed order. Nothing else in the fight
	connects to Heartbeat. Owner: CORE_KIT; the order is part of the contract with CORE_FEEL.
]]

local RunService = game:GetService("RunService")

local Domains = require("./Domains")
local Fighters = require("./Fighters")
local History = require("../Body/History")
local InputIntake = require("../Body/InputIntake")
local Minions = require("./Minions")
local MoveBudget = require("../Body/MoveBudget")
local Moves = require("./Moves")
local Projectiles = require("./Projectiles")

local STEP = 1 / 60
local MAX_STEPS = 4 -- after a hitch the server doesn't try to catch up on more than this

local left = 0

local function step(dt: number)
	InputIntake.step(dt) -- buttons that are due
	Fighters.step(dt) -- clocks, statuses, plug-ins
	Moves.step(dt) -- move threads that wait for their frame
	Projectiles.step(dt)
	Minions.step(dt)
	Domains.step(dt)
	History.record() -- where everybody is, for the next attacks
	MoveBudget.step(dt)
end

return {
	start = function()
		RunService.Heartbeat:Connect(function(dt)
			left = math.min(left + dt, STEP * MAX_STEPS)
			while left >= STEP do
				left -= STEP
				step(STEP)
			end
		end)
	end,
}
