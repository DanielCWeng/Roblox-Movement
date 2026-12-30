--!strict
--[[
	Takes: he points at a piece and it is his: over the floor to his feet, and up. A block holds them where they are.
	With R during the wind-up he goes to them instead. That is the Premove he has, so it has to come back afterwards.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")
local Moves = require("../../Fight/Moves")
local Push = require("../../Body/Push")
local Sights = require("./Sights")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

local LOST_STUDS = 6 -- somebody who has run this far out of reach since the press is gone

local Takes = {}

local function inReach(cast: Cast, victim: Fighter): boolean
	local from, to = cast.Fighter.Root.Position, victim.Root.Position
	return not victim.State.dead
		and Fighters.canHurt(cast.Fighter, victim)
		and (to - from).Magnitude <= cast.Params.Range + LOST_STUDS
		and Hitbox.clear(from, to)
end

local function pull(cast: Cast, victim: Fighter)
	local way = cast.Fighter.Root.Position - victim.Root.Position
	way = Vector3.new(way.X, 0, way.Z)
	local studs = way.Magnitude - cast.Params.EndDistance
	if studs > 0 then
		Push.slide(victim, way.Unit, studs, cast.Params.PullFrames)
	end
end

function Takes.run(cast: Cast)
	local hits, victim = cast.Move.Hits :: any, Sights(cast)
	cast:Say("Takes")
	cast:Startup()
	if victim and inReach(cast, victim) then
		local outcome = cast:Give(victim, hits[1])
		if outcome == "Hit" or outcome == "GuardBreak" then
			cast:Show("TakesPull", { Victim = victim.Id, From = Fighters.feet(victim).Position })
			pull(cast, victim)
			cast:Wait(hits[2].At)
			cast:Strike(hits[2])
		end
	end
	cast:Recover()
end

function Takes.behind(cast: Cast)
	local premove = Characters.move("Hikaru", "Premove")
	Moves.cooldown(cast.Fighter, "Premove", premove.Cooldown or 0)
	cast:Startup()
	cast:Sweep(cast.Move.Active)
	cast:Recover()
end

return Takes
