--!strict
--[[
	People: what to call somebody. With "Hide player names" on, everybody but you is a number, always the same one as long
	as the game runs.
]]

local Players = game:GetService("Players")

local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")
local Settings = require("../../Modes/Settings")
local Words = require("../Words")

local People = {}

local numbers: { [any]: number } = {}
local count = 0

-- key: whatever tells them apart; a user id if there is one.
function People.called(key: any, name: string): string
	if not Settings.get("Streamer") or key == Players.LocalPlayer.UserId then
		return name
	end
	if not numbers[key] then
		count += 1
		numbers[key] = count
	end
	return Words.hiddenName(numbers[key])
end

function People.body(body: ClientTypes.Body): string
	local player = body.Player
	return if player then People.called(player.UserId, player.DisplayName) else body.Model.Name
end

function People.fighter(id: number?): string
	local body = if id then Bodies.get(id) else nil
	return if body then People.body(body) else Words.Somebody
end

function People.user(userId: number): string
	local player = Players:GetPlayerByUserId(userId)
	return if player then People.called(userId, player.DisplayName) else Words.Somebody
end

-- by: user id of whoever took you, or else any other player: somebody to watch. nil if you are alone here.
function People.watchable(by: number?): number?
	local winner = if by then Players:GetPlayerByUserId(by) else nil
	if winner and winner ~= Players.LocalPlayer and winner.Character then
		return winner.UserId
	end
	for _, player in Players:GetPlayers() do
		if player ~= Players.LocalPlayer and player.Character then
			return player.UserId
		end
	end
	return nil
end

return People
