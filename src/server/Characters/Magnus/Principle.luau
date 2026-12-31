--!strict
--[[
	Principle: he folds his arms and refuses. Every beat he holds out makes his next skill stronger and larger.
	How many beats he has in hand is an attribute of the model, "Principle"; clients draw the outline from it.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Statuses = require("../../Fight/Statuses")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter
type Beats = { Count: number, Until: number, Params: { [string]: any } }

local ATTRIBUTE = "Principle"
local SHRUGGED_OFF = { "Pinned", "Slowed", "Tilted" }

local Principle = {}

local function set(fighter: Fighter, beats: Beats?)
	fighter.Memory.Beats = beats
	fighter.Model:SetAttribute(ATTRIBUTE, if beats then beats.Count else nil)
end

function Principle.run(cast: Cast)
	local fighter, move, params = cast.Fighter, cast.Move, cast.Params
	cast:Say("Principle")
	for _, id in SHRUGGED_OFF do
		if Statuses.has(fighter, id) then
			Statuses.clear(fighter, id)
		end
	end
	set(fighter, nil)
	cast:Startup()
	local held, beats = 0, 0
	while held < move.Active and cast:Holding() do
		cast:Wait(1)
		held += 1
		if held % params.BeatFrames == 0 and beats < params.MaxBeats then
			beats += 1
			set(fighter, { Count = beats, Until = Fighters.time(fighter) + params.KeepsSeconds, Params = params })
			cast:Show("PrincipleBeat", { Beat = beats })
		end
	end
	cast:Show("PrincipleDone", { Beats = beats })
	cast:Wait(move.Recovery)
end

local function larger(shape: any, factor: number): any
	local copy: any = table.clone(shape)
	for _, name in { "Radius", "Length", "Width" } do
		if copy[name] then
			copy[name] *= factor
		end
	end
	if copy.Size then
		copy.Size = { copy.Size[1] * factor, copy.Size[2], copy.Size[3] * factor }
		local offset = copy.Offset or { 0, 0, 0 }
		copy.Offset = { offset[1], offset[2], offset[3] * factor }
	end
	return copy
end

-- When a skill begins: it takes the beats with it, and they are gone when it is over.
function Principle.strengthen(fighter: Fighter, cast: Cast)
	local beats: Beats? = fighter.Memory.Beats
	local move = cast.Move
	if not beats or MoveClass.of(cast.MoveId) ~= "Skill" or not (move.Hit or move.Hits or move.Whole) then
		return
	elseif Fighters.time(fighter) >= beats.Until then
		set(fighter, nil)
		return
	end
	if move.Hit and move.Hit.Shape then
		local hit = table.clone(move.Hit)
		hit.Shape = larger(hit.Shape, 1 + beats.Count * beats.Params.SizePerBeat)
		move.Hit = hit
	end
	cast.Maid:Add(function()
		if fighter.Memory.Beats == beats then
			set(fighter, nil)
		end
	end)
end

-- One blow with the beats in it. Several small hits share them, so that a barrage gains no more than a single fist.
function Principle.bonus(fighter: Fighter, move: { [string]: any }): number
	local beats: Beats? = fighter.Memory.Beats
	if not beats then
		return 0
	end
	local hits = if move.Every then math.max(1, math.floor(move.Active / move.Every)) else #(move.Hits or { 1 })
	return beats.Count * beats.Params.DamagePerBeat / hits
end

function Principle.step(fighter: Fighter)
	local beats: Beats? = fighter.Memory.Beats
	if beats and not fighter.Cast and Fighters.time(fighter) >= beats.Until then
		set(fighter, nil)
	end
end

return Principle
