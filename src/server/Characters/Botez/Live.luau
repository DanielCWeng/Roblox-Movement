--!strict
--[[
	Live: the rules inside We Are Live. Every six seconds a vote ends and one of two rules holds: the left one helps the
	sisters, the right one everybody else. Each hit brings votes for its own side (Core/ChatVote); nothing is left to chance.
	Everybody inside sees the vote, how it stands, and what came of it: domain:Show to the client's World module.
]]

local ChatVote = require("@game/ReplicatedStorage/Shared/Core/ChatVote")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Pace = require("../../Body/Pace")
local Tell = require("../../Fight/Tell")

type Domain = FightTypes.Domain
type Fighter = FightTypes.Fighter
type Stream =
	{
		Vote: ChatVote.Vote?,
		Index: number, -- of the vote that is open, or of the last one
		VoteEnds: number, -- the owner's time
		Rule: string?,
		Since: number,
		Freezes: {
			{
				Warn: number,
				From: number,
				To: number,
				Warned: boolean,
				Stood: { [Fighter]: Vector3 }?,
				Told: boolean,
			}
		},
		Light: Vector3?,
		LightTold: number,
	}

local PACE = "Stream"
local LIGHT_EVERY = 0.15 -- seconds between two words about where the light is

local Live = {}

local function streamOf(domain: Domain): Stream
	return domain.Memory.Stream
end

local function openVote(domain: Domain, index: number)
	local stream, params = streamOf(domain), domain.Params
	local pair = params.Rules[index]
	stream.Index = index
	stream.VoteEnds = Fighters.time(domain.Owner) + params.VoteSeconds
	stream.Vote = if pair then ChatVote.new() else nil
	if pair then
		domain:Show("VoteOpens", { Left = pair.Left, Right = pair.Right, EndsAt = Tell.now() + params.VoteSeconds })
	end
end

local function guests(domain: Domain): { Fighter }
	local list = {}
	for _, guest in domain.Inside do
		if not guest.State.dead and domain:Affects(guest) > 0 then
			table.insert(list, guest)
		end
	end
	return list
end

------------------------------------------------------------------------------------------------
-- Rules that do something by themselves
------------------------------------------------------------------------------------------------

local begins: { [string]: (Domain, Stream, params: any) -> () } = {
	FastForward = function(domain, _, params)
		for _, guest in guests(domain) do
			Pace.set(guest, PACE, params.Speed)
		end
	end,
	FreezeDance = function(_, stream, params)
		for _, at in params.At do
			table.insert(stream.Freezes, {
				Warn = stream.Since + at - params.WarnSeconds,
				From = stream.Since + at,
				To = stream.Since + at + params.HoldSeconds,
				Warned = false,
				Stood = nil,
				Told = false,
			})
		end
	end,
	SpotOn = function(domain, stream)
		stream.Light = domain.Center.Position
	end,
}

-- The music stops: whoever is still dancing at the end of it pays. The sisters know when, it is their music.
local function freeze(domain: Domain, stream: Stream, now: number)
	local params = domain.Params.FreezeDance
	for i = #stream.Freezes, 1, -1 do
		local one = stream.Freezes[i]
		if not one.Warned and now >= one.Warn then
			one.Warned = true
			domain:Show("FreezeSoon", { Seconds = params.WarnSeconds, Hold = params.HoldSeconds })
		elseif not one.Stood and now >= one.From then
			local stood: { [Fighter]: Vector3 } = {}
			for _, guest in guests(domain) do
				stood[guest] = guest.Root.Position
			end
			one.Stood = stood
		elseif one.Stood and now >= one.To then
			table.remove(stream.Freezes, i)
			local moved = {}
			for guest, at in one.Stood do
				local way = guest.Root.Position - at
				if Vector3.new(way.X, 0, way.Z).Magnitude > params.Studs and table.find(domain.Inside, guest) then
					table.insert(moved, guest.Id)
					Hits.hurt(guest, params.Damage * domain:Affects(guest), "Domain", false, domain.Owner)
				end
			end
			domain:Show("FreezeOver", { Moved = moved })
		end
	end
end

local function light(domain: Domain, stream: Stream, dt: number)
	local params = domain.Params.SpotOn
	local at = stream.Light
	if not at then
		return
	end
	local best: Fighter?, distance = nil, math.huge
	for _, guest in guests(domain) do
		local studs = (guest.Root.Position - at).Magnitude
		if studs < distance then
			best, distance = guest, studs
		end
	end
	if best then
		local way = best.Root.Position - at
		way = Vector3.new(way.X, 0, way.Z)
		if way.Magnitude > 0.1 then
			at += way.Unit * math.min(way.Magnitude, params.Speed * dt)
		end
	end
	stream.Light = at
	stream.LightTold += dt
	if stream.LightTold >= LIGHT_EVERY then
		stream.LightTold = 0
		domain:Show("Light", { At = at })
	end
end

local function endRule(domain: Domain, stream: Stream)
	if stream.Rule == "FastForward" then
		for _, guest in domain.Inside do
			Pace.set(guest, PACE, 1)
		end
	end
	stream.Rule, stream.Light = nil, nil
	table.clear(stream.Freezes)
end

local function settle(domain: Domain, vote: ChatVote.Vote)
	local stream = streamOf(domain)
	endRule(domain, stream)
	local side = ChatVote.winner(vote)
	local rule = domain.Params.Rules[stream.Index][side]
	stream.Rule, stream.Since = rule, Fighters.time(domain.Owner)
	domain:Show("Rule", { Id = rule, Side = side, Share = ChatVote.share(vote), Seconds = domain.Params.VoteSeconds })
	if begins[rule] then
		begins[rule](domain, stream, domain.Params[rule])
	end
end

------------------------------------------------------------------------------------------------
-- For Fight/Domains
------------------------------------------------------------------------------------------------

function Live.Opened(domain: Domain)
	domain.Memory.Stream = {
		Vote = nil,
		Index = 0,
		VoteEnds = 0,
		Rule = nil,
		Since = 0,
		Freezes = {},
		Light = nil,
		LightTold = 0,
	} :: Stream
	domain:Show("FirstWave")
	for _, guest in table.clone(domain.Inside) do
		Hits.hurt(guest, domain.Params.OpenDamage * domain:Affects(guest), "Domain", false, domain.Owner)
	end
end

function Live.Step(domain: Domain, dt: number)
	local stream, now = streamOf(domain), Fighters.time(domain.Owner)
	if stream.Index == 0 then
		openVote(domain, 1) -- everybody can move from now on
	elseif stream.Vote and now >= stream.VoteEnds then
		settle(domain, stream.Vote)
		openVote(domain, stream.Index + 1)
	end
	if stream.Rule == "FreezeDance" then
		freeze(domain, stream, now)
	elseif stream.Rule == "SpotOn" then
		light(domain, stream, dt)
	elseif stream.Rule == "TeaBreak" then
		for _, guest in guests(domain) do
			Hits.heal(guest, domain.Params.TeaBreak.PerSecond * dt)
		end
	end
end

local function inLight(stream: Stream, victim: Fighter, radius: number): boolean
	local at = stream.Light
	local way = if at then victim.Root.Position - at else nil
	return way ~= nil and Vector3.new(way.X, 0, way.Z).Magnitude <= radius
end

function Live.Hit(domain: Domain, blow: FightTypes.Blow)
	local stream, params = streamOf(domain), domain.Params
	if not stream or (blow.Outcome ~= "Hit" and blow.Outcome ~= "GuardBreak") or blow.Damage <= 0 then
		return
	end
	local ours, rule = blow.Attacker == domain.Owner, stream.Rule
	if rule == "Encore" and ours and MoveClass.of(blow.MoveId) == "M1" then
		blow.Damage *= params.Encore.Damage
	elseif rule == "GuestStar" and not ours then
		blow.Damage *= params.GuestStar.Damage
	elseif rule == "SpotOn" and inLight(stream, blow.Victim, params.SpotOn.Radius) then
		blow.Damage *= params.SpotOn.Damage
	end
	if stream.Vote then
		ChatVote.add(stream.Vote, if ours then "Left" else "Right", params.VotesPerHit)
		domain:Show("Votes", { Share = ChatVote.share(stream.Vote), Left = ours })
	end
end

function Live.Closed(domain: Domain)
	local stream = streamOf(domain)
	if stream then
		endRule(domain, stream)
	end
end

return Live :: FightTypes.DomainRules
