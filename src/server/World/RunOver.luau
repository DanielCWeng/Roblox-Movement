--!strict
--[[
	RunOver: what happens to somebody who stands on the rails when something comes. Owner: MAP. The same for the Rook Express and
	the Bishop Line: once per ride, no block helps, i-frames do, and the K.O. belongs to whoever hit them last.
]]

local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Hits = require("../Fight/Hits")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Push = require("../Body/Push")
local Ragdoll = require("../Body/Ragdoll")
local Tell = require("../Fight/Tell")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter
export type Plan = { Source: string, Damage: number, Launch: Types.Launch }

local DOWN = 70 -- frames

local RunOver = {}

local struck: { [Fighter]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any

-- ride: which run this is; nobody is hit twice by the same one.
function RunOver.hit(fighter: Fighter, plan: Plan, ride: number, direction: Vector3)
	local rides = struck[fighter] or {}
	if
		rides[plan.Source] == ride
		or fighter.Safe
		or fighter.State.dead
		or FighterState.isInvulnerable(fighter.State, Fighters.time(fighter))
	then
		return
	end
	struck[fighter] = rides
	rides[plan.Source] = ride
	Hits.hurt(fighter, plan.Damage, plan.Source, true)
	if not fighter.State.dead then
		Push.stop(fighter)
		Ragdoll.start(fighter, DOWN, true)
	end
	Push.launch(fighter, direction.Unit, plan.Launch, DOWN)
	Net.tell("World", Tell.audience(fighter), {
		Kind = "Cue",
		Name = "ExpressHit",
		Data = { At = fighter.Root.Position, Fighter = fighter.Id },
	})
end

return RunOver
