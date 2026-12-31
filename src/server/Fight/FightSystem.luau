--!strict
--[[
	FightSystem: the server's one fighting loop, 60 steps a second in a fixed order. Nothing else in the fight
	connects to Heartbeat, and what a player feels depends on the order: change it with care.
]]

local RunService = game:GetService("RunService")

local Clash = require("./Clash")
local Delayed = require("./Delayed")
local Domains = require("./Domains")
local Events = require("../Events")
local Fighters = require("./Fighters")
local History = require("../Body/History")
local InputIntake = require("../Body/InputIntake")
local Minions = require("./Minions")
local MoveBudget = require("../Body/MoveBudget")
local Moves = require("./Moves")
local Projectiles = require("./Projectiles")
local Scenes = require("./Scenes")
local Upkeep = require("./Upkeep")

local STEP = 1 / 60
local MAX_STEPS = 4 -- after a hitch the server doesn't try to catch up on more than this

local left = 0

local function step(dt: number)
	InputIntake.step(dt) -- buttons that are due
	Fighters.step(dt) -- everybody's own time
	Upkeep.step() -- statuses, regeneration, awakenings, plug-ins
	Moves.step(dt) -- move threads that wait for their frame
	Projectiles.step(dt)
	Delayed.step()
	Minions.step(dt)
	Scenes.step() -- marks and ends
	Domains.step(dt)
	Clash.step()
	History.record() -- where everybody is, for the next attacks
	MoveBudget.step(dt)
end

return {
	init = function()
		Events.HitLanded:Connect(Moves.landed)
	end,
	start = function()
		Scenes.watchPlayers()
		RunService.Heartbeat:Connect(function(dt)
			left = math.min(left + dt, STEP * MAX_STEPS)
			while left >= STEP do
				left -= STEP
				step(STEP)
			end
		end)
	end,
}
