--!strict
--[[
	BoardsSystem: the best of all time: K.O.s, longest streak, duel rating. Owner: MODES. docs/v3/GAME.md, section 14.
	Three ordered data stores, written when somebody leaves and every few minutes, read by every server every 90 seconds. If
	Roblox doesn't answer, the old lists stay up.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Private = require("./Private")
local Profiles = require("./Profiles")
local Publish = require("./Publish")
local Sessions = require("./Sessions")

local RULES = Config.Game.Data
local PREFIX = "Board"
local NAME_TRIES = 2

type Row = { Name: string, Value: number, UserId: number }

local BOARDS: { [string]: (Profiles.Data) -> number } = {
	Knockouts = function(data)
		return data.Knockouts
	end,
	Streak = function(data)
		return data.BestStreak
	end,
	Rating = function(data)
		return if data.Duels.Rated > 0 then data.Duels.Rating else 0
	end,
}

local lists: { [string]: { Row } } = { Knockouts = {}, Streak = {}, Rating = {} }
local names: { [number]: string } = {}
local written: { [Player]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any
local isMuteStudio = false -- no access to data stores in this Studio: said once, then quiet

-- Data store calls fail now and then; that is no reason to stop.
local function try(what: string, call: () -> any): any
	if isMuteStudio then
		return nil
	end
	local ok, result: any = pcall(call)
	if ok then
		return result
	elseif RunService:IsStudio() then
		isMuteStudio = true
	else
		warn(`[Boards] {what}: {result}`)
	end
	return nil
end

local function storeOf(board: string): OrderedDataStore?
	return try(board, function()
		return DataStoreService:GetOrderedDataStore(PREFIX .. board)
	end)
end

local function write(player: Player, data: Profiles.Data)
	if not Profiles.isSafe(player) and not RunService:IsStudio() then
		return
	end
	local last = written[player] or {}
	written[player] = last
	for board, valueOf in BOARDS do
		local value = math.floor(valueOf(data))
		if value > 0 and last[board] ~= value then
			last[board] = value
			local store = storeOf(board)
			if store then
				try(board, function()
					return store:SetAsync(tostring(player.UserId), value)
				end)
			end
		end
	end
end

local function nameOf(userId: number): string
	local player = Players:GetPlayerByUserId(userId)
	if player then
		names[userId] = player.DisplayName
	end
	for _ = 1, NAME_TRIES do
		if names[userId] then
			break
		end
		local ok, name = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		if ok then
			names[userId] = name
		end
	end
	return names[userId] or "Somebody"
end

local function read(board: string)
	local store = storeOf(board)
	local pages = store and try(board, function()
		return store:GetSortedAsync(false, RULES.LeaderboardSize)
	end)
	if not pages then
		return
	end
	local rows = {}
	for _, entry in pages:GetCurrentPage() do
		local userId = tonumber(entry.key)
		if userId then
			table.insert(rows, { Name = nameOf(userId), Value = entry.value, UserId = userId })
		end
	end
	lists[board] = rows
end

local function publish()
	for player in Sessions.all() do
		Publish.set(player, "Boards", lists)
	end
end

return {
	Needs = { "JoinSystem" },
	init = function()
		Profiles.Loaded:Connect(function(player)
			Publish.set(player, "Boards", lists)
		end)
		Sessions.Leaving:Connect(function(session)
			local data = Profiles.of(session.Player)
			if data and Private.counts() then
				task.spawn(write, session.Player, data)
			end
		end)
	end,
	start = function()
		task.spawn(function()
			while true do
				task.wait(RULES.LeaderboardWriteSeconds)
				for player in table.clone(Sessions.all()) do
					local data = Profiles.of(player)
					if data and Private.counts() then
						write(player, data)
						task.wait(0.5) -- spread out: Roblox counts requests per minute
					end
				end
			end
		end)
		while true do
			for board in BOARDS do
				read(board)
			end
			publish()
			task.wait(RULES.LeaderboardRefreshSeconds)
		end
	end,
}
