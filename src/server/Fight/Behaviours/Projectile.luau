--!strict
--[[
	Projectile: throws one thing where the camera looks.
	Data: Params Speed, Range, Radius, Gravity, Bounces, SteerDegreesPerSecond, Pierces. Clients draw it with the effect
	`<MoveId>Shot` of the character, or Params.Look.
]]

local FightTypes = require("../FightTypes")

return function(cast: FightTypes.Cast)
	local params = cast.Params
	cast:Startup()
	cast:Shoot({
		From = cast:Muzzle(),
		Speed = params.Speed,
		Range = params.Range,
		Radius = params.Radius,
		Gravity = params.Gravity,
		Bounces = params.Bounces,
		SteerDegreesPerSecond = params.SteerDegreesPerSecond,
		Pierces = params.Pierces,
		Look = params.Look or `{cast.MoveId}Shot`,
	})
	cast:Recover()
end
