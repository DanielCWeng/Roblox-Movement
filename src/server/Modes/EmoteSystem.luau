--!strict
-- EmoteSystem: may this player do that emote now? And what ends it. Owner: MODES. docs/v3/GAME.md, section 10.

local Asks = require("./Asks")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Emotes = require("./Emotes")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Goods = require("./Goods")
local Health = require("../Fight/Health")
local Progress = require("./Progress")
local Sessions = require("./Sessions")

type Fighter = FightTypes.Fighter

local RULES = Config.Game.Emotes
local LOOK_SECONDS = 0.15

local nextAt: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

local function mayNow(session: Sessions.Session): Fighter?
	local fighter = Fighters.ofPlayer(session.Player)
	if
		session.Phase ~= "Playing"
		or not fighter
		or fighter.State.dead
		or fighter.Cast
		or fighter.Guard.blocking
		or not FighterState.canAct(fighter.State, Fighters.time(fighter))
		or Health.secondsOfPeace(fighter) < RULES.PeaceSeconds
		or os.clock() < (nextAt[session.Player] or 0)
	then
		return nil
	end
	return fighter
end

local function show(session: Sessions.Session, id: string)
	local fighter = mayNow(session)
	if fighter and Goods.mayEmote(session.Player, fighter.Character.Id, id) then
		nextAt[session.Player] = os.clock() + RULES.CooldownSeconds
		Emotes.show(fighter, id)
	end
end

local function join(session: Sessions.Session, fighterId: number)
	local fighter, first = mayNow(session), Fighters.get(fighterId)
	if
		fighter
		and first
		and first ~= fighter
		and first.Player
		and first.Arena == fighter.Arena
		and (first.Root.Position - fighter.Root.Position).Magnitude <= RULES.JoinRange
		and Emotes.room(first) > 0
	then
		nextAt[session.Player] = os.clock() + RULES.CooldownSeconds
		Emotes.join(fighter, first)
	end
end

return {
	Needs = { "JoinSystem" },
	init = function()
		Asks.on("Emote", "Text", show)
		Asks.on("JoinEmote", "Number", join)
		Events.MoveStarted:Connect(function(cast)
			Emotes.stop(cast.Fighter)
		end)
		Events.Acted:Connect(function(fighter)
			Emotes.stop(fighter)
		end)
		Events.HitLanded:Connect(function(blow)
			if blow.Outcome ~= "Dodged" then
				Emotes.stop(blow.Victim)
			end
		end)
		-- After a streak that everybody hears of, the character shows what it thinks of itself.
		Progress.StreakReached:Connect(function(player)
			task.delay(RULES.CooldownSeconds, function()
				local session = Sessions.of(player)
				local fighter = session and mayNow(session)
				if fighter then
					Emotes.show(fighter, "Win")
				end
			end)
		end)
	end,
	start = function()
		while true do
			task.wait(LOOK_SECONDS)
			Emotes.look()
		end
	end,
}
