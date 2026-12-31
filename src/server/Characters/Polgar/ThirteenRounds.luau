--!strict
--[[
	Thirteen Rounds: she is at them, and then the cuts come from six sides. Her body stays where the cord has brought it, so that
	her own camera rests; the sides are drawn by the clients.
]]

local FightTypes = require("../../Fight/FightTypes")

type Cast = FightTypes.Cast

-- Around whoever she went for; without anybody, around herself.
local function middle(cast: Cast): CFrame
	local fighter, target = cast.Fighter, cast.Target
	if target and not target.State.dead then
		local way = target.Root.Position - fighter.Root.Position
		if way.Magnitude <= cast.Params.Near then
			return CFrame.new(target.Root.Position)
		end
	end
	return cast:Here() * CFrame.new(0, 0, -3)
end

return function(cast: Cast)
	local move, params = cast.Move, cast.Params
	local every = move.Every :: number
	cast:Startup()
	local at = middle(cast)
	cast:Show("ThirteenRoundsStorm", { At = at })
	for _ = 1, params.Hits - 1 do
		cast:Strike(nil, at)
		cast:Wait(every)
	end
	local last = table.clone(move.Hit :: any)
	last.Stun = nil
	for key, value in params.Last do
		last[key] = value
	end
	cast:Show("ThirteenRoundsLast", { At = at })
	cast:Strike(last, at)
	cast:Recover()
end
