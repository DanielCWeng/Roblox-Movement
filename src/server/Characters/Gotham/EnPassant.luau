--!strict
--[[
	EnPassant: a punch that lands twice, the second time a moment later. Pressing again on the flash of his fist, while he
	still winds up, turns it into a Stunner: he is behind them, and hits hard. Each of those flashes again, up to three in a
	row; whoever was not pressed for lets go of them with a last push.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")

type Cast = FightTypes.Cast

local EnPassant = {}

-- Waits for the second press until the window closes. True: it came on the flash.
local function flash(cast: Cast): boolean
	local again = cast.Move.Again :: any
	while cast:Frame() <= again.To do
		if cast:Again() then
			return true
		end
		cast:Wait(1)
	end
	return false
end

local function missed(cast: Cast): boolean
	if next(cast.Landed) ~= nil then
		return false
	end
	cast:Wait(cast.Params.MissRecovery)
	cast:Finish()
	return true
end

local function stunner(cast: Cast, count: number)
	cast:Turn("Stunner")
	local params, target = cast.Params, cast.Target
	if target and (target.Root.Position - cast.Fighter.Root.Position).Magnitude > params.Range then
		cast.Target = nil
	end
	cast.Landed = {}
	cast:Startup()
	cast:Show("StunnerCount", { Count = count })
	local isLast = count >= params.MaxInARow
	local struck = cast:Strike(if isLast then params.Last else nil)
	if missed(cast) then
		return
	elseif isLast then
		if #struck > 0 then
			Events.Deed:Fire(cast.Fighter, "Teacher", 1)
		end
	elseif #struck > 0 then
		if flash(cast) then
			stunner(cast, count + 1)
			return
		end
		cast:Strike(params.Push)
	end
	cast:Recover()
end

function EnPassant.run(cast: Cast)
	if cast.MoveId == "Stunner" then
		stunner(cast, 1)
		return
	end
	local hits, params = cast.Move.Hits :: any, cast.Params
	cast:Say("EnPassant")
	if flash(cast) then
		stunner(cast, 1)
		return
	end
	cast:Startup()
	cast:Sweep(params.StrikeFrames, hits[1])
	if missed(cast) then
		return
	end
	cast:Wait(hits[2].At - params.StrikeFrames - params.PawnFrames)
	cast:Show("EnPassantPawn", { Frames = params.PawnFrames })
	cast:Wait(params.PawnFrames)
	cast:Strike(hits[2])
	cast:Recover()
end

return EnPassant
