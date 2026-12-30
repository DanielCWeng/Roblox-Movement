--!strict
--[[
	Hyperbullet: he is gone, and the blows come from every side. His body stays where he stood, so that his own camera
	rests; the sides are drawn by the clients. Somebody dashing away in time takes the blows with them no further.
]]

local FightTypes = require("../../Fight/FightTypes")
local Hitbox = require("../../Fight/Hitbox")

type Cast = FightTypes.Cast

-- The middle of the storm: the one he looked at, or the floor in front of him.
local function middle(cast: Cast): CFrame
	local fighter, target = cast.Fighter, cast.Target
	if target and not target.State.dead then
		local way = target.Root.Position - fighter.Root.Position
		if way.Magnitude <= cast.Params.Range and Hitbox.clear(fighter.Root.Position, target.Root.Position) then
			return CFrame.new(target.Root.Position)
		end
	end
	return cast:Here() * CFrame.new(0, 0, -cast.Params.Ahead)
end

return function(cast: Cast)
	local move, params = cast.Move, cast.Params
	local every = move.Every :: number
	cast:Say("Hyperbullet")
	cast:Startup()
	local at = middle(cast)
	cast:Show("HyperbulletStorm", { At = at })
	for _ = 1, move.Active // every do
		cast:Strike(nil, at)
		cast:Wait(every)
	end
	local last = table.clone(move.Hit :: any)
	last.Stun = nil
	for key, value in params.Last do
		last[key] = value
	end
	cast:Show("HyperbulletLast", { At = at })
	cast:Strike(last, at)
	cast:Recover()
end
