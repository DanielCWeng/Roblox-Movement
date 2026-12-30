--!strict
--[[
	JoinSystem: from joining to standing on the map, and the last goodbye. Owner: MODES. docs/v3/GAME.md, section 3.
	The body is there almost at once; the saved profile may take longer, and one plays meanwhile.
]]

local Players = game:GetService("Players")

local Asks = require("./Asks")
local Badges = require("./Badges")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Daily = require("./Daily")
local Fighters = require("../Fight/Fighters")
local Figures = require("./Figures")
local Profiles = require("./Profiles")
local Publish = require("./Publish")
local Sessions = require("./Sessions")
local Tasks = require("@game/ReplicatedStorage/Shared/Core/Tasks")
local Town = require("./Town")

type Session = Sessions.Session

local Game = Config.Game
local FOREVER = 3600 -- safe until the picture is there; begin() cuts it to the usual time

local function isPlayable(id: string): boolean
	return Characters.has(id) and Characters.get(id).Order ~= nil
end

local function firstSpot(): CFrame
	local at = Config.Place.FirstSpawn
	return CFrame.new(at[1], 0, at[2]) -- looks along -z: the king, the board, the tower
end

local function stand(session: Session, at: CFrame?)
	Figures.give(session, {
		At = at or if session.First then firstSpot() else Town.spawnPoint(session.Player),
		SafeSeconds = if session.Phase == "Loading" or session.Phase == "Title"
			then FOREVER
			else Game.Spawn.SafeSeconds,
	})
end

local function play(session: Session)
	Sessions.setPhase(session, "Playing")
	local fighter = Fighters.ofPlayer(session.Player)
	if fighter and fighter.Safe then
		Fighters.protect(fighter, Game.Spawn.SafeSeconds)
	end
	if session.First then
		session.OfferedUntil = os.clock() + Game.Tutorial.OfferSeconds
		Publish.toast(session.Player, "Offer", {})
	end
end

local function skipTitle(session: Session)
	if session.Phase == "Title" then
		play(session)
	end
end

-- The client can see now. The first visit starts with the title, every other one in the middle of it.
local function begin(session: Session)
	if session.Phase ~= "Loading" then
		return
	end
	if session.First then
		Sessions.setPhase(session, "Title")
		task.delay(Game.Join.TitleSeconds, function()
			skipTitle(session)
		end)
	else
		play(session)
	end
end

local function loaded(player: Player, data: Profiles.Data)
	local session = Sessions.of(player)
	if not session then
		return
	end
	local today = Tasks.day(DateTime.now().UnixTimestamp)
	session.First = data.Visits == 0
	data.Visits += 1
	if data.LastDay ~= today then
		data.LastDay = today
		Profiles.give(player, { Pawns = Game.Pawns.FirstDay, Reason = "FirstDay" })
	end
	Badges.give(player, "Welcome")
	Daily.turn(player)
	task.spawn(Badges.settle, player)

	local fighter = Fighters.ofPlayer(player)
	if isPlayable(data.LastCharacter) and (not fighter or fighter.Safe) then
		Sessions.setCharacter(session, data.LastCharacter)
		if fighter and fighter.Character.Id ~= data.LastCharacter then
			stand(session, Fighters.feet(fighter)) -- the profile was late, and nothing has happened yet
		end
	end
end

local function join(player: Player)
	if Sessions.of(player) then
		return
	end
	local session = Sessions.open(player)
	task.spawn(Profiles.load, player)
	local since = os.clock()
	while not Profiles.of(player) and os.clock() - since < Game.Join.WaitForProfileSeconds do
		task.wait()
	end
	if Sessions.of(player) ~= session then
		return
	end
	if not Fighters.ofPlayer(player) then
		stand(session)
	end
	if session.Ready then
		begin(session)
	else
		task.wait(Game.Join.ReadyWithinSeconds)
		if Sessions.of(player) == session then
			begin(session)
		end
	end
end

local function leave(player: Player)
	Sessions.close(player)
	Profiles.release(player)
end

return {
	Needs = { "PlaceSystem", "FightSystem" },
	init = function()
		Players.CharacterAutoLoads = false
		Profiles.Loaded:Connect(loaded)
		Asks.on("Ready", "None", function(session)
			if not session.Ready then
				session.Ready = true
				Publish.open(session.Player)
				if Fighters.ofPlayer(session.Player) then
					begin(session)
				end
			end
		end)
		Asks.on("Begin", "None", skipTitle)
	end,
	start = function()
		Players.PlayerAdded:Connect(join)
		Players.PlayerRemoving:Connect(leave)
		for _, player in Players:GetPlayers() do
			task.spawn(join, player)
		end
	end,
}
