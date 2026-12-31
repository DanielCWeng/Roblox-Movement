--!strict
--[[
	Mess ("A Mess on the Board"): crumbs on the floor. Whoever sprints or dashes over them sits down, once for each mess. Walking
	and jumping are safe, and so is somebody who is already being hit. It is bread.
]]

local Crumbs = require("@game/ReplicatedStorage/Shared/Core/Crumbs")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Dashes = require("../../Body/Dashes")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")
local Hits = require("../../Fight/Hits")

type Fighter = FightTypes.Fighter
type Patch = {
	Cast: FightTypes.Cast,
	At: Vector3,
	Arena: string,
	From: number,
	Until: number,
	Met: { [Fighter]: boolean },
}

local HIGH = 6 -- studs over or under the crumbs that are another floor

local Mess = {}

local patches: { [Fighter]: Patch } = setmetatable({}, { __mode = "k" }) :: any

function Mess.drop(cast: FightTypes.Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Startup()
	local ahead = Fighters.feet(fighter) * CFrame.new(0, 0, -params.Ahead)
	local floor = Ground.under(ahead.Position + Vector3.new(0, 3, 0), 12)
	-- Over an edge there is nothing to lie on: then it is at its own feet.
	local at = floor or Ground.under(fighter.Root.Position, 30) or Fighters.feet(fighter).Position
	local now = Fighters.time(fighter)
	patches[fighter] = {
		Cast = cast,
		At = at,
		Arena = fighter.Arena,
		From = now + params.ArmSeconds,
		Until = now + params.Seconds,
		Met = {},
	}
	cast:Show("MessLies", { At = CFrame.new(at), Radius = params.Radius, Seconds = params.Seconds })
	cast:Recover()
end

local function slips(patch: Patch, other: Fighter): boolean
	local now, state = Fighters.time(other), other.State
	if FighterState.isStunned(state, now) or FighterState.isRagdolled(state, now) then
		return false
	elseif FighterState.isInvulnerable(state, now) then
		return false -- a dash is out of reach at first; it slips when that is over and it still slides
	end
	local velocity = other.Root.AssemblyLinearVelocity
	local character, walk = other.Character, Config.Feel.Walk
	return Crumbs.slips(
		patch.Cast.Params :: any,
		Vector3.new(velocity.X, 0, velocity.Z).Magnitude,
		character.Walk or walk.Speed,
		character.Sprint or walk.SprintSpeed,
		Dashes.isDashing(other),
		Ground.height(other)
	)
end

function Mess.step(fighter: Fighter)
	local patch = patches[fighter]
	if not patch then
		return
	end
	local now, params = Fighters.time(fighter), patch.Cast.Params
	if now >= patch.Until or fighter.Arena ~= patch.Arena or fighter.State.dead then
		patches[fighter] = nil
		return
	elseif now < patch.From then
		return
	end
	for _, other in Fighters.near(fighter.Arena, patch.At, params.Radius + HIGH) do
		local apart = other.Root.Position - patch.At
		local onIt = Vector3.new(apart.X, 0, apart.Z).Magnitude <= params.Radius and math.abs(apart.Y) <= HIGH
		if onIt and not patch.Met[other] and Fighters.canHurt(fighter, other) and slips(patch, other) then
			patch.Met[other] = true
			local outcome =
				Hits.deal(fighter, other, params.Slip, { MoveId = "Mess", Family = "Area", From = patch.At })
			if outcome == "Hit" then
				patch.Cast:Show("Slip", { Victim = other.Id })
				patch.Cast:Say("MessSlip")
				Events.Deed:Fire(fighter, "OnlyBread", 1)
			end
		end
	end
end

return Mess
