--!strict
--[[
	ClosingSystem: the server is about to stop. Owner: MODES. docs/v3/GAME.md, section 15. Everybody sees a card, duels end
	without a result, and ProfileStore saves all profiles by itself before it lets the server go.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local DuelRun = require("./DuelRun")
local Publish = require("./Publish")
local Sessions = require("./Sessions")
local Tell = require("../Fight/Tell")

local function close()
	if RunService:IsStudio() then
		return -- pressing Stop shouldn't take ten seconds
	end
	DuelRun.callOff()
	local ends = Tell.now() + Config.Game.Server.ClosingSeconds
	for player in Sessions.all() do
		Publish.set(player, "Closing", ends)
	end
	while Tell.now() < ends and #Players:GetPlayers() > 0 do
		task.wait(0.2)
	end
end

return {
	Needs = { "JoinSystem" },
	init = function()
		game:BindToClose(close)
	end,
}
