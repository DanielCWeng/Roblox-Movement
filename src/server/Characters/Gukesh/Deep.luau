--!strict
--[[
	Deep: Five Moves Deep and To the Very End. While the button is down he sits with his eyes closed and counts; let go, and he plays
	all of it at whoever is in his sights. A partner has no finger on the button, so it counts as far as its data says.
]]

local Driver = require("../../Sparring/Driver")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local FightsOn = require("./FightsOn")
local Hitbox = require("../../Fight/Hitbox")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

local Deep = {}

local function goesOn(cast: Cast, count: number): boolean
	if count >= cast.Params.Most then
		return false
	elseif Driver.opponent(cast.Fighter) then
		return count < cast.Params.BotCount
	end
	return cast:Holding()
end

function Deep.count(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Startup()
	cast:Say("FiveDeep")
	local every = FightsOn.countFrames(fighter, params.CountFrames)
	local count = 0
	repeat
		cast:Wait(every)
		count += 1
		cast:Show("Deeper", { Count = count, Of = params.Most })
	until not goesOn(cast, count)
	if count == params.Most then
		cast:Say("CountFull")
	end
	fighter.Memory.Counted = count
	-- He has had his eyes closed: who it is for is decided now, by where he looks.
	cast.Target = Hitbox.aimedAt(fighter, fighter.Aim.Look, params.Range, params.AimDegrees, fighter.Aim.Target)
	cast:Become(params.Into)
end

-- He is quicker than his line: the first blow waits until the server, too, has him in front of them.
local function arrives(cast: Cast)
	local target, params = cast.Target, cast.Params
	for _ = 1, params.ArriveFrames do
		if not target or (target.Root.Position - cast.Fighter.Root.Position).Magnitude <= params.Reach then
			return
		end
		cast:Wait(1)
	end
end

local function lastBlow(cast: Cast, count: number): any
	local params = cast.Params
	local last = table.clone(cast.Move.Hit :: any)
	last.Stun = nil
	for key, value in params.Last do
		last[key] = value
	end
	last.Damage += params.PerCount * count
	last.BreaksGuard = params.BreaksGuardFrom ~= nil and count >= params.BreaksGuardFrom
	return last
end

function Deep.play(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	local count: number = fighter.Memory.Counted or 1
	fighter.Memory.Counted = nil
	local move, full = cast.Move, count == params.Hits + 1
	local small = table.clone(move :: any)
	small.Cut = nil -- the signature cut belongs to the last blow of a full count
	cast.Move = small
	cast:Show("DeepBlows", { Count = count, Every = move.Every })
	cast:Startup()
	arrives(cast)
	for _ = 1, count - 1 do
		cast:Strike()
		cast:Wait(move.Every :: number)
	end
	if full then
		cast.Move = move
	end
	cast:Show("DeepLast", { Count = count })
	local struck = cast:Strike(lastBlow(cast, count))
	if #struck > 0 and full then
		Events.Deed:Fire(fighter, "ToTheFifth", 1)
	end
	cast:Wait(move.Recovery) -- a short count is over sooner than the data says
end

return Deep
