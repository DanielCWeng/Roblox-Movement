--!strict
--[[
	Queens: The Gambit. Their giant queen flies in an arc; whoever she hits is hit by the hardest single blow there is. If
	she hits nobody she lies there (LooseQueens), and then she belongs to whoever is quicker.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local LooseQueens = require("./LooseQueens")
local Sister = require("./Sister")

type Cast = FightTypes.Cast

local HANDS = Vector3.new(0, 3.2, -2) -- over both heads
local GAMBIT = "Gambit"

local Queens = {}

local function aimed(from: Vector3, look: Vector3, lift: number): CFrame
	return CFrame.lookAlong(from, look) * CFrame.Angles(math.rad(lift), 0, 0)
end

local function throw(cast: Cast, from: CFrame, hit: any)
	local fighter = cast.Fighter
	local params = (fighter.Character.Moves :: any)[GAMBIT].Params
	cast:Shoot({
		From = aimed(from.Position, from.LookVector, params.Lift),
		Speed = params.Speed,
		Range = params.Range,
		Radius = params.Radius,
		Gravity = params.Gravity,
		Hit = hit,
		Look = "GambitShot",
		Touched = function(victim, at)
			if Fighters.get(fighter.Id) ~= fighter or fighter.State.dead then
				return
			elseif not victim then
				LooseQueens.lay(fighter, at.Position, params)
				cast:Say("QueenMissed")
				Events.Deed:Fire(fighter, "OhNoMyQueen", 1)
			elseif cast.Landed[victim] ~= "Blocked" then
				cast:Say("QueenHit")
			end
		end,
	})
end

function Queens.gambit(cast: Cast)
	cast:Startup()
	throw(cast, cast:Muzzle(HANDS), cast.Move.Hit)
	cast:Recover()
end

-- The second one comes from wherever the sister stands by then, at the same person.
function Queens.double(cast: Cast)
	local fighter, hits = cast.Fighter, cast.Move.Hits :: any
	cast:Startup()
	throw(cast, cast:Muzzle(HANDS), hits[1])
	cast:Wait(cast.Params.SecondAfter)
	local sister, victim = Sister.of(fighter), cast.Target
	if sister then
		local from = (sister.At * CFrame.new(0, 5.6, -2)).Position
		local to = if victim and not victim.State.dead then victim.Root.Position else fighter.Aim.Point
		sister:Say("SisterThrows")
		throw(cast, CFrame.lookAt(from, to), hits[2])
	end
	cast:Recover()
end

return Queens
