--!strict
-- KingLaunch: the biggest throw he has. The camera steers the king; where it stops, it goes off.

local Delayed = require("../../Fight/Delayed")
local FightTypes = require("../../Fight/FightTypes")

return function(cast: FightTypes.Cast)
	local params = cast.Params
	cast:Say("KingLaunch")
	cast:Startup()
	cast:Shoot({
		From = cast:Muzzle(Vector3.new(1.2, 1.6, -2.4)),
		Speed = params.Speed,
		Range = params.Range,
		Radius = params.Radius,
		SteerDegreesPerSecond = params.SteerDegreesPerSecond,
		Hit = params.Touch,
		Look = "KingLaunchShot",
		Touched = function(_, at)
			cast:Show("KingLaunchBurst", { At = CFrame.new(at.Position) })
			Delayed.strike(cast, CFrame.new(at.Position), cast.Move.Hit :: any, 0)
		end,
	})
	cast:Recover()
end
