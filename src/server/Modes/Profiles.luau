--!strict
--[[
	Profiles: saved data, with session locking, through server/Vendor/ProfileStore. Owner: MODES. docs/v3/GAME.md, 14.
	Anything that gives a player something goes through here, on the server, and nowhere else.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Levels = require("@game/ReplicatedStorage/Shared/Core/Levels")
local ProfileStore = require("../Vendor/ProfileStore")
local Publish = require("./Publish")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

local Game = Config.Game

export type Data = typeof(Game.NewProfile)
export type Reward = { Pawns: number?, Xp: number?, Reason: string }

type Entry = {
	Data: Data?,
	Saved: any, -- the ProfileStore profile; nil when nothing will be saved
	Waiting: { (Data) -> () },
	Telling: boolean,
}

-- Changes in the shape of what is saved. STEPS[n] turns version n into n + 1. Never edit one that has been live.
local STEPS: { (data: any) -> () } = {}

local HIDDEN = { Receipts = true, Settings = true } -- settings have their own field

local Profiles = {
	Loaded = Signal.new() :: Signal.Signal<Player, Data>, -- also when it is an empty one that won't be saved
}

local store = ProfileStore.New(Game.Data.StoreName, Game.NewProfile)
local entries: { [Player]: Entry } = {}

local function keyOf(userId: number): string
	return tostring(userId)
end

local function copy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local new = {}
	for key, item in value do
		new[key] = copy(item)
	end
	return new
end

local function migrate(data: any)
	while data.Version < Game.Data.Version do
		STEPS[data.Version](data)
		data.Version += 1
	end
end

------------------------------------------------------------------------------------------------
-- Showing it
------------------------------------------------------------------------------------------------

local function tell(player: Player, entry: Entry)
	local data = entry.Data
	if not data then
		return
	end
	local page: { [string]: any } = {}
	for field, value in data :: any do
		if not HIDDEN[field] then
			page[field] = value
		end
	end
	local level, into, cost = Levels.of(data.Xp, Game.Xp)
	local _, rank = Levels.rank(data.Knockouts, Game.Ranks)
	page.Level, page.LevelXp, page.LevelCost, page.RankName = level, into, cost, rank.Name
	Publish.set(player, "Profile", page)
end

-- Something in it has changed: the player hears once, at the end of the frame.
function Profiles.touch(player: Player)
	local entry = entries[player]
	if entry and entry.Data and not entry.Telling then
		entry.Telling = true
		task.defer(function()
			entry.Telling = false
			if entries[player] == entry then
				tell(player, entry)
			end
		end)
	end
end

------------------------------------------------------------------------------------------------
-- Reading and writing
------------------------------------------------------------------------------------------------

-- nil while it is loading. Never write to it from outside server/Modes.
function Profiles.of(player: Player): Data?
	local entry = entries[player]
	return if entry then entry.Data else nil
end

-- Will it be saved?
function Profiles.isSafe(player: Player): boolean
	local entry = entries[player]
	return entry ~= nil and entry.Saved ~= nil
end

-- Changes the profile now, or as soon as it is there, so that nothing done while it was loading is forgotten.
function Profiles.change(player: Player, change: (Data) -> ())
	local entry = entries[player]
	if not entry then
		return
	elseif entry.Data then
		change(entry.Data)
		Profiles.touch(player)
	else
		table.insert(entry.Waiting, change)
	end
end

-- Pawns and XP, with everything that follows: the toast, new levels and what they bring.
function Profiles.give(player: Player, reward: Reward)
	Profiles.change(player, function(data)
		local before = Levels.of(data.Xp, Game.Xp)
		local pawns, xp = math.floor(reward.Pawns or 0), math.floor(reward.Xp or 0)
		data.Pawns += pawns
		data.Xp += xp
		if pawns > 0 or xp > 0 then
			Publish.toast(player, "Rewards", { Pawns = pawns, Xp = xp, Reason = reward.Reason })
		end
		for level = before + 1, (Levels.of(data.Xp, Game.Xp)) do
			data.Pawns += Game.Pawns.LevelUp
			Publish.toast(player, "Level", { Level = level })
			Publish.toast(player, "Rewards", { Pawns = Game.Pawns.LevelUp, Xp = 0, Reason = "LevelUp" })
		end
	end)
end

-- Takes the Pawns if there are enough of them.
function Profiles.pay(player: Player, pawns: number): boolean
	local data = Profiles.of(player)
	if not data or data.Pawns < pawns then
		return false
	end
	data.Pawns -= pawns
	Profiles.touch(player)
	return true
end

-- What belongs to one character, made when it is first needed.
function Profiles.character(data: Data, id: string): { Knockouts: number, Falls: number, Deeds: { [string]: any } }
	local own = data.Characters[id]
	if not own then
		own = { Knockouts = 0, Falls = 0, Deeds = {} }
		data.Characters[id] = own
	end
	return own
end

------------------------------------------------------------------------------------------------
-- Loading and letting go
------------------------------------------------------------------------------------------------

local function begin(player: Player, entry: Entry, data: Data)
	entry.Data = data
	Publish.set(player, "ProfileSafe", entry.Saved ~= nil)
	Profiles.Loaded:Fire(player, data)
	for _, change in entry.Waiting do
		change(data)
	end
	table.clear(entry.Waiting)
	tell(player, entry)
end

-- Yields until there is a profile, at most Game.Data.LoadTimeoutSeconds: then it is an empty one that is never saved.
function Profiles.load(player: Player)
	local entry: Entry = { Data = nil, Saved = nil, Waiting = {}, Telling = false }
	entries[player] = entry
	local gaveUp = false
	local function pointless(): boolean
		return gaveUp or entries[player] ~= entry
	end

	local timer = task.delay(Game.Data.LoadTimeoutSeconds, function()
		gaveUp = true
		if entries[player] == entry and not entry.Data then
			begin(player, entry, copy(Game.NewProfile))
		end
	end)
	local ok, saved: any = pcall(function()
		return store:StartSessionAsync(keyOf(player.UserId), { Cancel = pointless })
	end)
	if not ok then
		warn(`[Profiles] could not load a profile: {saved}`)
		saved = nil
	end
	if pointless() then
		if saved then
			saved:EndSession()
		end
		return
	end
	task.cancel(timer)
	if not saved then
		begin(player, entry, copy(Game.NewProfile))
		return
	end

	saved:AddUserId(player.UserId)
	saved:Reconcile()
	migrate(saved.Data)
	entry.Saved = saved
	saved.OnSessionEnd:Connect(function()
		-- Another server has taken it over. Playing on would mean that everything from now on is lost.
		if entries[player] == entry and not (ProfileStore :: any).IsClosing then
			entries[player] = nil
			player:Kick("Your game goes on in another server. Join again if it doesn't.")
		end
	end)
	begin(player, entry, saved.Data)
end

-- Writes it out now and waits until `holds` is true of what has really been saved. False if that doesn't happen in time.
function Profiles.saveNow(player: Player, holds: (Data) -> boolean): boolean
	local entry = entries[player]
	local saved = entry and entry.Saved
	if not saved then
		return false
	end
	saved:Save()
	local since = os.clock()
	while os.clock() - since < Game.Data.SaveWaitSeconds do
		if saved.LastSavedData and holds(saved.LastSavedData) then
			return true
		end
		task.wait(0.2)
	end
	return false
end

-- The player has gone: saves it and gives it back. The last to hear of it, after everybody else has written theirs.
function Profiles.release(player: Player)
	local entry = entries[player]
	entries[player] = nil
	if entry and entry.Saved then
		entry.Saved:EndSession()
	end
end

-- For requests to be forgotten. From the server console: require(game.ServerScriptService.Server.Modes.Profiles).erase(id)
function Profiles.erase(userId: number): boolean
	for player in entries do
		if player.UserId == userId then
			return false -- they are here: it would only be written again
		end
	end
	return store:RemoveAsync(keyOf(userId))
end

return Profiles
