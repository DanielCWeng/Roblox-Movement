--!strict
--[[
	Tap: Speaks for Itself and, awakened, Louder. One finger touches somebody and nothing happens. The blow arrives a moment later,
	wherever they are by then; a dodge at the right moment is the only thing that helps. It waits on his own time, so it is lost
	with him. If he hasn't attacked meanwhile it does more: he never looks back.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter
type Waiting = {
	Cast: Cast,
	MoveId: string,
	Hit: Types.Hit,
	Params: { [string]: any },
	Victim: Fighter,
	From: Vector3, -- where he stood: they fly away from there
	Due: number,
	Attacked: boolean,
}

local Tap = {}

local function waiting(fighter: Fighter): { Waiting }
	fighter.Memory.Taps = fighter.Memory.Taps or {}
	return fighter.Memory.Taps
end

function Tap.run(cast: Cast)
	local fighter, move, params = cast.Fighter, cast.Move, cast.Params
	local hit = move.Hit :: any
	local touch: any = table.clone(hit)
	touch.Damage, touch.Down, touch.Launch, touch.Badge = 0, nil, nil, nil
	touch.Stun, touch.Stop, touch.Shake, touch.Parryable = params.TapStun, 3, "Tiny", false
	touch.IsTap = true -- for the rules of the show: this is not yet the hit
	cast.Params = table.clone(params)
	cast.Params.MaxTargets = 1

	cast:Startup()
	local victim: Fighter?
	for _ = 1, move.Active do
		victim = cast:Strike(touch)[1]
		if victim or next(cast.Landed) then
			break
		end
		cast:Wait(1)
	end
	if victim then
		-- `Due` counts from the touch; the hitstop of the touch holds his clock, so the silence is always as long.
		table.insert(waiting(fighter), {
			Cast = cast,
			MoveId = cast.MoveId,
			Hit = hit,
			Params = params,
			Victim = victim,
			From = fighter.Root.Position,
			Due = Fighters.time(fighter) + params.DelayFrames / 60,
			Attacked = false,
		})
		cast:Show(cast.MoveId .. "Touch", { Victim = victim.Id, Frames = params.DelayFrames })
	end
	cast:Say(if victim then "SpeaksForItself" else "TapMissed")
	cast:Recover()
end

-- Starting another attack while the blow is on its way: no bonus.
function Tap.starting(fighter: Fighter, cast: Cast)
	if cast.Move.Hit or cast.Move.Hits or MoveClass.of(cast.MoveId) == "M1" then
		for _, one in waiting(fighter) do
			one.Attacked = true
		end
	end
end

local function splash(fighter: Fighter, one: Waiting)
	local params = one.Params
	if not params.SplashRadius then
		return
	end
	local at = one.Victim.Root.Position
	for _, other in Fighters.near(fighter.Arena, at, params.SplashRadius) do
		if other ~= one.Victim and Fighters.canHurt(fighter, other) then
			Hits.deal(
				fighter,
				other,
				params.Splash,
				{ Cast = one.Cast, MoveId = one.MoveId, Family = "Area", From = at }
			)
		end
	end
end

local function arrive(fighter: Fighter, one: Waiting)
	if Fighters.get(one.Victim.Id) ~= one.Victim or one.Victim.State.dead then
		return
	end
	local hit: any = table.clone(one.Hit)
	hit.Parryable, hit.Grounded = false, true -- it was said long ago; lying down doesn't help
	if not one.Attacked then
		hit.Damage += one.Params.ColdShoulderBonus
	end
	splash(fighter, one)
	local outcome = Hits.deal(fighter, one.Victim, hit, {
		Cast = one.Cast,
		MoveId = one.MoveId,
		Family = "Area",
		From = one.From,
	})
	if outcome == "Hit" and not one.Attacked then
		Events.Deed:Fire(fighter, "Speaks", 1)
	end
end

function Tap.step(fighter: Fighter)
	local list = waiting(fighter)
	local now = Fighters.time(fighter)
	for i = #list, 1, -1 do
		if now >= list[i].Due then
			arrive(fighter, table.remove(list, i) :: Waiting)
		end
	end
end

return Tap
