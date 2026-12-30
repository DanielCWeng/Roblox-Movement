--!strict
--[[
	Unseen: what being out of sight gives him. After the back room, or while the cameras are off, his next hit is harder.
	The body stays where it is for the rules; that nobody sees it is drawn by the clients (Effects/Unseen).
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local GONE = "Hidden" -- attribute of the model: whoever draws names and markers leaves them out

local Unseen = {}

-- The next hit within so many seconds does this much more.
function Unseen.sharpen(fighter: Fighter, bonus: number, seconds: number)
	fighter.Memory.NextHit = { Bonus = bonus, Until = Fighters.time(fighter) + seconds }
end

function Unseen.spend(fighter: Fighter, blow: Blow)
	local next = fighter.Memory.NextHit
	if next and (blow.Outcome == "Hit" or blow.Outcome == "GuardBreak") then
		fighter.Memory.NextHit = nil
		if Fighters.time(fighter) <= next.Until then
			blow.Damage += next.Bonus
		end
	end
end

function Unseen.isGone(fighter: Fighter): boolean
	return fighter.Memory.Gone ~= nil
end

function Unseen.appear(fighter: Fighter)
	local gone = fighter.Memory.Gone
	if not gone then
		return
	end
	fighter.Memory.Gone = nil
	fighter.Maid:Remove(gone.Maid)
end

local function vanish(fighter: Fighter, params: { [string]: any })
	Unseen.appear(fighter)
	fighter.Model:SetAttribute(GONE, true)
	Tell.body(fighter, { Kind = "Slow", Reason = "NoCameras", Share = params.SpeedMultiplier })
	local function over()
		fighter.Model:SetAttribute(GONE, nil)
		Tell.body(fighter, { Kind = "Slow", Reason = "NoCameras", Share = 1 })
		Tell.near(fighter, { Kind = "Show", Fighter = fighter.Id, Cast = 0, Cue = "CamerasBack" })
	end
	fighter.Maid:Add(over) -- also on a K.O. or when he leaves
	fighter.Memory.Gone = { Until = Fighters.time(fighter) + params.Seconds, Maid = over }
	Unseen.sharpen(fighter, params.NextHitBonus, params.Seconds)
end

function Unseen.noCameras(cast: FightTypes.Cast)
	local params = cast.Params
	cast:Startup()
	vanish(cast.Fighter, params)
	cast:Show("CamerasOff", { Seconds = params.Seconds, Radius = params.Radius })
	cast:Recover()
end

-- Any hit, given or taken, switches the lamps back on.
function Unseen.touched(fighter: Fighter, blow: Blow)
	if blow.Outcome ~= "Dodged" and blow.Outcome ~= "Clashed" then
		Unseen.appear(fighter)
	end
end

function Unseen.step(fighter: Fighter)
	local gone = fighter.Memory.Gone
	if gone and Fighters.time(fighter) >= gone.Until then
		Unseen.appear(fighter)
	end
end

return Unseen
