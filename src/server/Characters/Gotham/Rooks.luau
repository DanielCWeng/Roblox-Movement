--!strict
--[[
	Rooks: THE ROOOOK! and THE ROOOOKS!
	The slam catches whoever stands right in front of him; if nobody does, he throws the thing instead. What it costs him he
	gets back when either lands. Awakened: one rook thrown, and one that falls from the sky where the first one ended.
]]

local Delayed = require("../../Fight/Delayed")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")

type Cast = FightTypes.Cast

local Rooks = {}

local function payBack(cast: Cast)
	if cast.Paid.Health > 0 then
		Hits.heal(cast.Fighter, cast.Paid.Health)
		cast.Paid.Health = 0
	end
end

local function throw(cast: Cast)
	cast:Turn("RookThrow")
	local params = cast.Params
	cast:Startup()
	cast:Shoot({
		From = cast:Muzzle(Vector3.new(0, 1.4, -2)),
		Speed = params.Speed,
		Range = params.Range,
		Radius = params.Radius,
		Look = "RookThrowShot",
		Touched = function(victim)
			if victim and cast.Landed[victim] == "Hit" then
				payBack(cast)
			elseif not victim and Fighters.get(cast.Fighter.Id) == cast.Fighter then
				cast:Say("RookMissed")
				Events.Deed:Fire(cast.Fighter, "RookDonor", 1)
			end
		end,
	})
	cast:Recover()
end

function Rooks.slam(cast: Cast)
	local throwAt = cast.Params.ThrowAt
	cast:Say("TheRook")
	cast:Startup()
	if #cast:Sweep(cast.Move.Active) > 0 then
		payBack(cast)
		cast:Recover()
	else
		cast:Wait(throwAt - cast.Move.Startup - cast.Move.Active)
		throw(cast)
	end
end

function Rooks.double(cast: Cast)
	local first, second = (cast.Move.Hits :: any)[1], (cast.Move.Hits :: any)[2]
	local params = cast.Params
	local fighter = cast.Fighter
	cast:Say("TheRook")
	cast:Startup()
	cast:Shoot({
		From = cast:Muzzle(Vector3.new(1.4, 1.6, -2)),
		Speed = params.Speed,
		Range = params.Range,
		Radius = params.Radius,
		Hit = first,
		Look = "DoubleRookShot",
		Touched = function(victim, at)
			if Fighters.get(fighter.Id) ~= fighter then
				return
			end
			local foot = if victim then Fighters.feet(victim).Position else at.Position
			cast:Show("DoubleRookFall", { At = CFrame.new(foot), Frames = second.At })
			Delayed.strike(cast, CFrame.new(foot + Vector3.new(0, 2, 0)), second, second.At)
		end,
	})
	cast:Recover()
end

return Rooks
