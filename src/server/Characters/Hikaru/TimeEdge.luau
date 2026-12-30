--!strict
--[[
	TimeEdge: he has already moved. The first punch of a string goes through the place where he was. It only works while he
	could have stepped aside: a skill that hits first, a grab or a throw is the answer to it.
	The model's attribute "TimeEdge" says whether it is ready; the piping of his shirt glows with it.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")
local Punches = require("@game/ReplicatedStorage/Shared/Core/Punches")
local Push = require("../../Body/Push")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter

local PARAMS: any = Characters.get("Hikaru").Passive.Params
local FIRST_PUNCH = "M1_1"
local ATTRIBUTE = "TimeEdge"
local STEP_FRAMES = 6

local TimeEdge = {}

function TimeEdge.ready(fighter: Fighter)
	fighter.Memory.TimeEdgeAt = nil
	fighter.Model:SetAttribute(ATTRIBUTE, true)
end

function TimeEdge.isReady(fighter: Fighter): boolean
	local at = fighter.Memory.TimeEdgeAt
	return at == nil or Fighters.time(fighter) >= at
end

function TimeEdge.step(fighter: Fighter)
	if TimeEdge.isReady(fighter) and fighter.Model:GetAttribute(ATTRIBUTE) ~= true then
		TimeEdge.ready(fighter)
	end
end

-- The side with room, from the attacker's fist.
local function aside(fighter: Fighter, attacker: Fighter): Vector3
	local way = fighter.Root.Position - attacker.Root.Position
	way = Vector3.new(way.X, 0, way.Z)
	local forward = if way.Magnitude > 0.1 then way.Unit else attacker.Root.CFrame.LookVector
	local right, at = forward:Cross(Vector3.yAxis), fighter.Root.Position
	return if Hitbox.clear(at, at + right * (PARAMS.StepStuds + 1)) then right else -right
end

function TimeEdge.dodge(fighter: Fighter, blow: FightTypes.Blow)
	if blow.Outcome ~= "Hit" or Punches.plain(blow.MoveId) ~= FIRST_PUNCH or not TimeEdge.isReady(fighter) then
		return
	end
	local now, state = Fighters.time(fighter), fighter.State
	if
		FighterState.isStunned(state, now)
		or FighterState.isRagdolled(state, now)
		or FighterState.isLocked(state, now)
	then
		return
	end
	blow.Outcome, blow.Perfect = "Dodged", false
	fighter.Memory.TimeEdgeAt = now + PARAMS.RechargeSeconds
	fighter.Model:SetAttribute(ATTRIBUTE, false)
	local way = aside(fighter, blow.Attacker)
	Tell.near(fighter, {
		Kind = "Show",
		Fighter = fighter.Id,
		Cast = 0,
		Cue = "TimeEdge",
		Data = { At = fighter.Root.CFrame, Way = way },
	})
	Push.slide(fighter, way, PARAMS.StepStuds, STEP_FRAMES)
	Events.Deed:Fire(fighter, "Premover", 1)
end

return TimeEdge
