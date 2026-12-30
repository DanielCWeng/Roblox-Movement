--!strict
--[[
	Barrage: the same hit again and again while the move is active, and a last one that throws.
	Data: Every (frames between hits), Params.Hits (at most so many), Params.Last (the end), TurnDegreesPerSecond.
	With the label HOLD it goes on only as long as the button is down.
]]

local FightTypes = require("../FightTypes")

return function(cast: FightTypes.Cast)
	local move, params = cast.Move, cast.Params
	local every = move.Every or 6
	local most = params.Hits or math.huge
	local held = move.Labels ~= nil and table.find(move.Labels, "HOLD") ~= nil
	cast:Startup()
	local hits, passed = 0, 0
	while passed + every <= move.Active and hits < most do
		cast:Strike()
		hits += 1
		cast:Wait(every)
		passed += every
		if held and not cast:Holding() then
			break
		end
	end
	if params.Last then
		local last = table.clone(move.Hit :: any)
		-- The end replaces the stun of the small hits with its own numbers.
		last.Stun, last.Push = nil, nil
		for key, value in params.Last do
			last[key] = value
		end
		cast:Show(cast.MoveId .. "Last")
		cast:Strike(last)
	end
	cast:Recover()
end
