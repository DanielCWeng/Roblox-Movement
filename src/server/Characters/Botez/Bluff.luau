--!strict
--[[
	Bluff: she holds up one of two signs and may play the other. The tower is a blow that a block stops; the horse takes hold
	of whoever blocks or only stands there, and misses whoever steps in. Called right, she stands open for a free hit.
	A second press swaps what she plays; from then on her face says so for a moment, and the sign doesn't.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local OTHER: { [string]: string } = { Tower = "Horse", Horse = "Tower" }
local WATCHED = 26 -- studs: farther away nobody can step in

-- The stick pulled back when the button went down asks for the horse.
local function signOf(cast: Cast): string
	local look = cast.Aim.Look
	local flat = Vector3.new(look.X, 0, look.Z)
	local back = if flat.Magnitude > 0.01 then -cast.Aim.Move:Dot(flat.Unit) else 0
	return if back > cast.Params.PullsBack then "Horse" else "Tower"
end

local function called(cast: Cast, by: Fighter)
	local fighter, frames = cast.Fighter, cast.Params.CaughtFrames
	cast:Say("BluffCalled")
	cast:Show("BluffCalled", { Victim = by.Id, Frames = frames })
	FighterState.applyStun(fighter.State, Fighters.time(fighter), frames / 60, "Parried")
	Tell.body(fighter, { Kind = "Stun", Frames = frames, Reason = "Stagger" })
	cast:Finish()
end

local function tower(cast: Cast)
	cast:Strike()
	for victim, outcome in cast.Landed do
		if outcome == "Blocked" then
			called(cast, victim)
		end
	end
end

local function horse(cast: Cast, stood: { [Fighter]: Vector3 })
	local here = cast.Fighter.Root.Position
	for victim, at in stood do
		local way = Vector3.new(here.X - at.X, 0, here.Z - at.Z)
		local studs = (victim.Root.Position - at):Dot(if way.Magnitude > 0.1 then way.Unit else Vector3.zero)
		if studs >= cast.Params.SteppedIn and Fighters.canHurt(cast.Fighter, victim) then
			called(cast, victim)
		end
	end
	cast:Strike(cast.Params.Horse)
end

return function(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	local sign = signOf(cast)
	local lied = false
	cast:Show("BluffSign", { Sign = sign, Frames = cast.Move.Startup })
	while cast:Frame() <= params.DecideAt do
		if not lied and cast:Again() then
			lied = true
			cast:Show("BluffTell", { Frames = params.TellFrames })
		end
		cast:Wait(1)
	end
	local plays = if lied then OTHER[sign] else sign
	cast:Show("BluffPlays", { Plays = plays, Sign = sign, Frames = cast.Move.Startup - cast:Frame() })
	-- What counts as stepping in is measured from a moment ago, before her own rush.
	local stood: { [Fighter]: Vector3 } = {}
	for _, other in Fighters.near(fighter.Arena, fighter.Root.Position, WATCHED) do
		if other ~= fighter and not FighterState.isStunned(other.State, Fighters.time(other)) then
			stood[other] = other.Root.Position
		end
	end
	cast:Startup()
	if plays == "Tower" then
		tower(cast)
	else
		horse(cast, stood)
	end
	if lied and next(cast.Landed) then
		for _, outcome in cast.Landed do
			if outcome == "Hit" or outcome == "GuardBreak" then
				cast:Say("BluffLied")
				Events.Deed:Fire(fighter, "NobodyCalled", 1)
				break
			end
		end
	end
	cast:Recover()
end
