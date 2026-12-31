--!strict
--[[
	Bluff: she holds up a sign with a tower on it, a blow that a block stops. A second press turns the sign round, for everybody
	to see: a horse, which takes hold of whoever blocks or only stands there, and misses whoever steps in. Answered right, she
	stands open for a free hit.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local WATCHED = 26 -- studs: farther away nobody can step in
local LEFT_UP = 10 -- frames that the sign is still there after the blow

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
	local turned = false
	cast:Show("BluffSign", { Sign = "Tower", Frames = cast.Move.Startup })
	while cast:Frame() <= params.DecideAt do
		if cast:Again() then
			turned = true
			cast:Show("BluffTurns", { Sign = "Horse", Frames = cast.Move.Startup - cast:Frame() + LEFT_UP })
			break
		end
		cast:Wait(1)
	end
	cast:Wait(math.max(0, params.DecideAt - cast:Frame()))
	cast:Show("BluffPlays", { Sign = if turned then "Horse" else "Tower", Frames = cast.Move.Startup - cast:Frame() })
	-- What counts as stepping in is measured from a moment ago, before her own rush.
	local stood: { [Fighter]: Vector3 } = {}
	for _, other in Fighters.near(fighter.Arena, fighter.Root.Position, WATCHED) do
		if other ~= fighter and not FighterState.isStunned(other.State, Fighters.time(other)) then
			stood[other] = other.Root.Position
		end
	end
	cast:Startup()
	if turned then
		horse(cast, stood)
	else
		tower(cast)
	end
	if turned then
		for _, outcome in cast.Landed do
			if outcome == "Hit" or outcome == "GuardBreak" then
				cast:Say("BluffLied")
				Events.Deed:Fire(fighter, "NobodySaw", 1)
				break
			end
		end
	end
	cast:Recover()
end
