--!strict
--[[
	EnPassant: he slips past and strikes from behind. Pressing again on the flash of his fist turns the end of it into a
	Stunner, up to three in a row; pressing early or never gives the ordinary end that knocks them down.
	Somebody who dashed a moment ago is taken "in passing": that hit counts as a Stunner by itself.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

local PASS_FRAMES = 10 -- of the active ones, in which the backhand can meet somebody

local EnPassant = {}

local dashedAt: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any
Events.Acted:Connect(function(fighter, what)
	if what == "Dash" then
		dashedAt[fighter] = Fighters.time(fighter)
	end
end)

local function inPassing(cast: Cast): boolean
	local victim = cast.Target
	local at = victim and dashedAt[victim]
	return at ~= nil and Fighters.time(victim :: Fighter) - at <= cast.Params.CaptureFrames / 60
end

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

local function stunner(cast: Cast, count: number)
	cast:Turn("Stunner")
	local params, hit = cast.Params, cast.Move.Hit :: any
	local isLast = count >= params.MaxInARow
	cast:Startup()
	if isLast then
		hit = table.clone(hit)
		hit.Stun = nil
		for name, value in params.Last do
			hit[name] = value
		end
	end
	cast:Show("StunnerCount", { Count = count })
	local struck = cast:Strike(hit)
	if isLast then
		if #struck > 0 then
			Events.Deed:Fire(cast.Fighter, "Teacher", 1)
		end
	elseif #struck > 0 and flash(cast) then
		stunner(cast, count + 1)
		return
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
	cast:Startup()
	local first = hits[1]
	if inPassing(cast) then
		first = table.clone(first)
		first.Damage, first.Badge, first.Shake = params.CaptureDamage, "Brilliant", "Medium"
	end
	cast:Sweep(PASS_FRAMES, first)
	if next(cast.Landed) == nil then
		-- Nobody there to look back at.
		cast:Wait(params.WhiffFrame - cast:Frame() + 1)
		cast:Finish()
		return
	end
	if flash(cast) then
		stunner(cast, 1)
		return
	end
	cast:Wait(cast.Move.Startup + hits[2].At - cast:Frame() + 1)
	cast:Strike(hits[2])
	cast:Recover()
end

return EnPassant
