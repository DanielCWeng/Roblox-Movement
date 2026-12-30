--!strict
--[[
	Show: the rules inside All the Stars Aligned. Rounds of ten seconds (Core/ShowRounds): he wins one by landing two different
	show moves, the people inside by stopping two: a block, a parry, a counter, or a hit that breaks his wind-up. One round won
	ends the show and pays, and so does losing them all, only less (Leading.pay). He is awakened when it begins; the clock of
	the awakening stands still until everybody is home.

	How it stands is on his model as the attribute "ShowLamps" ("LLR-"), so that the tent outside, the scenes and the
	world inside all show the same. The rest goes to the client's World module with domain:Show.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Leading = require("./Leading")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Moves = require("../../Fight/Moves")
local Scenes = require("../../Fight/Scenes")
local ShowRounds = require("@game/ReplicatedStorage/Shared/Core/ShowRounds")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Domain = FightTypes.Domain
type Night = {
	Show: ShowRounds.Show,
	Phase: "Waiting" | "Round" | "Scene" | "Over",
	Judged: { [FightTypes.Cast]: boolean }, -- one cast is one landing or one stop
	Result: ShowRounds.Result?, -- of the round, waiting for its scene
	SceneAt: number, -- not before; his own time
	Guests: { Fighter }, -- inside in the last step
	Cleared: boolean, -- he knocked the last of them out
	LastSeconds: number, -- told to the clock on the board
}

local SELF = Characters.get("Niemann")
local BEAT = 0.3 -- seconds between the blow that decides a round and its scene
local LONG = 60 -- seconds: the rounds end this domain, not the clock of the shared rules

local Show = {}

local function nightOf(domain: Domain): Night
	local night: Night? = domain.Memory.Night
	if not night then
		local fresh: Night = {
			Show = ShowRounds.new(domain.Params :: any),
			Phase = "Waiting",
			Judged = setmetatable({}, { __mode = "k" }) :: any,
			Result = nil,
			SceneAt = 0,
			Guests = {},
			Cleared = false,
			LastSeconds = -1,
		}
		domain.Memory.Night = fresh
		return fresh
	end
	return night
end

local function origin(domain: Domain): CFrame
	return domain.Center * CFrame.new(0, 0, Config.Fight.Domain.MarkDistance / 2)
end

local function showLamps(domain: Domain)
	domain.Owner.Model:SetAttribute("ShowLamps", ShowRounds.lamps(nightOf(domain).Show))
end

-- Which of his skills this is, if any: the air version counts as the skill it stands in for.
local function showMove(moveId: string): string?
	local key = MoveClass.cooldownKey(SELF, moveId)
	return if table.find(SELF.Awakening.Slots, key) or table.find(SELF.Slots, key) then key else nil
end

------------------------------------------------------------------------------------------------
-- The end
------------------------------------------------------------------------------------------------

-- Who was still inside a step ago, and is not any more?
local function watchGuests(domain: Domain): boolean
	local night = nightOf(domain)
	for _, guest in night.Guests do
		if not table.find(domain.Inside, guest) then
			night.Cleared = guest.State.dead
		end
	end
	night.Guests = table.clone(domain.Inside)
	return #domain.Inside > 0
end

-- Won, lost, or neither, because it never came to that.
local function outcome(domain: Domain): ShowRounds.Result?
	local night = nightOf(domain)
	if night.Cleared then
		return "Won"
	end
	return if ShowRounds.isOver(night.Show) then night.Show.Results[#night.Show.Results] else nil
end

local function pay(domain: Domain)
	local owner, result = domain.Owner, outcome(domain)
	if not result or owner.State.dead or Fighters.get(owner.Id) ~= owner then
		return
	end
	local hasWon = result == "Won"
	if hasWon and #nightOf(domain).Show.Results >= domain.Params.Rounds then
		Events.Deed:Fire(owner, "StillLeading", 1)
	end
	if hasWon and owner.Memory.KeepWonLastShow then
		Events.Deed:Fire(owner, "Encore", 1)
	end
	owner.Memory.KeepWonLastShow = hasWon
	Leading.pay(owner, hasWon)
end

local function cast(domain: Domain): { Fighter }
	local list = { domain.Owner }
	table.move(domain.Inside, 1, #domain.Inside, 2, list)
	return list
end

-- He has knocked out everybody who could have stopped him, and that wins it; or they have gone, and then there is no show.
-- The shared rules close the room.
local function nobodyLeft(domain: Domain)
	local night, owner = nightOf(domain), domain.Owner
	night.Phase = "Over"
	if night.Cleared then
		ShowRounds.clear(night.Show)
		showLamps(domain)
		domain:Show("Result", { Won = true, Number = night.Show.Number })
	else
		domain:Show("NoAudience", {})
	end
	Tell.near(owner, { Kind = "Say", Fighter = owner.Id, Line = if night.Cleared then "RoundWon" else "NoAudience" })
end

------------------------------------------------------------------------------------------------
-- A round
------------------------------------------------------------------------------------------------

local function nextRound(domain: Domain)
	local night, owner = nightOf(domain), domain.Owner
	ShowRounds.begin(night.Show, Fighters.time(owner))
	night.Phase, night.Result = "Round", nil
	-- Every round he has all four to choose from, or the first round would decide the other three.
	for _, id in owner.Slots do
		Moves.cooldown(owner, id, 0)
	end
	showLamps(domain)
	domain:Show("Round", { Number = night.Show.Number, Seconds = domain.Params.RoundSeconds })
end

local function decided(domain: Domain, result: ShowRounds.Result?)
	if result then
		local night = nightOf(domain)
		night.Result = result
		night.SceneAt = Fighters.time(domain.Owner) + BEAT
	end
end

-- The board has the last word on every round, then it goes on.
local function playRound(domain: Domain): boolean
	local night = nightOf(domain)
	for _, fighter in cast(domain) do
		if Scenes.isLocked(fighter) then
			return false -- somebody is still in the end of a fight
		end
	end
	showLamps(domain)
	domain:Show("Result", { Won = night.Result == "Won", Number = night.Show.Number })
	local isFirst = #night.Show.Results == 1
	local scene = Scenes.play(
		"Niemann",
		if night.Result == "Won" then "Round" else "RoundLost",
		cast(domain),
		origin(domain),
		if isFirst then nil else { Short = true }
	)
	if not scene then
		return false
	end
	night.Phase = "Scene"
	scene.Ended = function(reason)
		if reason == "CasterLeft" or night.Phase == "Over" then
			return
		end
		-- The next one may only start once this one has let everybody go.
		task.defer(function()
			if night.Phase ~= "Scene" or domain.Owner.State.dead then
				return
			elseif ShowRounds.isOver(night.Show) then
				domain:Close(night.Result or "Done")
			else
				nextRound(domain)
			end
		end)
	end
	return true
end

local function tellClock(domain: Domain)
	local night = nightOf(domain)
	local left = math.max(0, math.ceil(night.Show.EndsAt - Fighters.time(domain.Owner)))
	if left ~= night.LastSeconds then
		night.LastSeconds = left
		domain:Show("Clock", { Seconds = left })
	end
end

local function tellMove(domain: Domain, what: string, moveId: string?)
	local show = nightOf(domain).Show
	domain:Show(what, { Move = moveId, Landed = #show.Landed, Stops = show.Stops })
end

------------------------------------------------------------------------------------------------
-- For Fight/Domains
------------------------------------------------------------------------------------------------

Show.Rules = {
	Opened = function(domain)
		nightOf(domain).Guests = table.clone(domain.Inside)
		showLamps(domain)
		domain:Show("Rules", {})
	end,

	Step = function(domain)
		local night = nightOf(domain)
		local now = Fighters.time(domain.Owner)
		if night.Phase == "Over" then
			return
		end
		domain.EndsAt = now + LONG
		if night.Phase == "Scene" then
			return
		end
		if not watchGuests(domain) then
			nobodyLeft(domain)
		elseif night.Phase == "Waiting" then
			nextRound(domain)
		elseif night.Result == nil then
			tellClock(domain)
			decided(domain, ShowRounds.tick(night.Show, now))
		elseif now >= night.SceneAt then
			playRound(domain)
		end
	end,

	Hit = function(domain, blow)
		local night, owner = nightOf(domain), domain.Owner
		local how = blow.Outcome
		local running = night.Phase == "Round" and night.Result == nil
		if not running then
			return
		end
		if blow.Victim == owner then
			local own = owner.Cast
			local broken = how == "Hit" or how == "GuardBreak"
			if
				broken
				and own
				and showMove(own.MoveId)
				and own:Frame() <= own.Move.Startup
				and not night.Judged[own]
			then
				night.Judged[own] = true
				decided(domain, ShowRounds.stop(night.Show))
				tellMove(domain, "Stopped", showMove(own.MoveId))
			end
			return
		end
		local id, own = showMove(blow.MoveId), blow.Cast
		if blow.Attacker ~= owner or not id or not own or night.Judged[own] or (blow.Hit :: any).IsTap then
			return
		end
		if how == "Hit" or how == "GuardBreak" then
			if domain:Affects(blow.Victim) > 0 then
				night.Judged[own] = true
				decided(domain, ShowRounds.land(night.Show, id))
				tellMove(domain, "Landed", id)
			end
		elseif how == "Blocked" or how == "Parried" or how == "Countered" then
			night.Judged[own] = true
			decided(domain, ShowRounds.stop(night.Show))
			tellMove(domain, "Stopped", id)
		end
	end,

	Closed = function(domain, reason)
		local owner = domain.Owner
		watchGuests(domain)
		nightOf(domain).Phase = "Over"
		if reason == "Broken" then
			owner.Memory.KeepWonLastShow = false
		end
		pay(domain)
		-- The lamps keep their last word while the tent comes down.
		task.delay(Config.Fight.Domain.CloseSeconds, function()
			owner.Model:SetAttribute("ShowLamps", nil)
		end)
	end,
} :: FightTypes.DomainRules

return Show
