--!strict
-- WallBreaker: both cords and straight on: through a raised guard, and through what the town has in the way.

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Place = require("../../World/Place")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local EVERY = 2 -- frames between two bites into a wall
local CHEST = Vector3.new(0, 0.6, 0)

local WallBreaker = {}

function WallBreaker.run(cast: Cast)
	local move = cast.Move
	cast:Say(cast.MoveId)
	cast:Startup()
	cast:Sweep(move.Active)
	local burst = cast.Params.Burst
	if burst then
		local all: any = table.clone(burst)
		all.Shape = { Kind = "Sphere", Radius = burst.Radius }
		cast:Show("EveryWallBurst")
		cast:Strike(all)
	end
	cast:Recover()
end

-- 60 times a second for every fighter of hers: nothing to do unless she is on her way.
function WallBreaker.step(fighter: Fighter)
	local cast = fighter.Cast
	if not cast or cast.Move.Kind ~= "WallBreaker" then
		return
	end
	local move, frame = cast.Move, cast:Frame()
	if frame <= move.Startup - EVERY or frame > move.Startup + move.Active or frame % EVERY ~= 0 then
		return
	end
	local here = cast:Here()
	local ahead = here.Position + CHEST + here.LookVector * cast.Params.BreakAhead
	Place.breakAt(ahead, cast.Params.BreakRadius, cast.Params.BreakPower, fighter)
end

local counted: { [Cast]: boolean } = setmetatable({}, { __mode = "k" }) :: any

Events.PlaceBroken:Connect(function(_, fighter)
	local cast = fighter and fighter.Cast
	if fighter and cast and cast.Move.Kind == "WallBreaker" and not counted[cast] then
		counted[cast] = true
		Events.Deed:Fire(fighter, "WallCame", 1)
	end
end)

return WallBreaker
