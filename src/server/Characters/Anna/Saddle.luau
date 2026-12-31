--!strict
--[[
	Saddle: getting on, getting off, and being thrown off. In the saddle her style is "Riding": the cow's punches, another first
	skill, a wider body that can't block (shared/Core/Stature) and a faster one. Small blows don't trip a cow. A big one, or too
	many small ones, and she is on the floor without her.
]]

local Awakenings = require("../../Fight/Awakenings")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Grabs = require("../../Fight/Grabs")
local Moves = require("../../Fight/Moves")
local Pace = require("../../Body/Pace")
local Runs = require("./Runs")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow
type Cast = FightTypes.Cast

local RIDING = "Riding"
local PACE = "Saddle"
local FALL = { Distance = 8, Height = 7 }
local QUIET = { "Spawned", "Held" } -- ways to lose the saddle that nobody has to be told about

local Saddle = {}

local function rules(fighter: Fighter): any
	return fighter.Character.Moves.HopOn.Params
end

function Saddle.isUp(fighter: Fighter): boolean
	return fighter.Style == RIDING
end

local function arrange(fighter: Fighter)
	if Awakenings.isAwake(fighter) then
		return -- the herd's skills, whoever sits where
	end
	local up = Saddle.isUp(fighter)
	fighter.Slots = table.clone(if up then (fighter.Character.Styles :: any).Riding.Slots else fighter.Character.Slots)
	fighter.Special = if up then "HopOff" else fighter.Character.Special
end

function Saddle.mount(fighter: Fighter)
	fighter.Style = RIDING
	fighter.Model:SetAttribute("Style", RIDING)
	fighter.Memory.Hurt = { Sum = 0, At = -math.huge }
	Pace.set(fighter, PACE, rules(fighter).Pace)
	arrange(fighter)
end

-- how: "Off", "Thrown", "Held", "Spawned".
function Saddle.leave(fighter: Fighter, how: string)
	local wasUp = Saddle.isUp(fighter)
	fighter.Style = nil
	fighter.Model:SetAttribute("Style", nil)
	Pace.set(fighter, PACE, 1)
	arrange(fighter)
	if wasUp and not table.find(QUIET, how) then
		Tell.near(fighter, { Kind = "Show", Fighter = fighter.Id, Cast = 0, Cue = "Dismount", Data = { How = how } })
	end
end

function Saddle.hopOn(cast: Cast)
	cast:Startup()
	Saddle.mount(cast.Fighter)
	Moves.cooldown(cast.Fighter, "HopOff", 1)
	cast:Show("Mounted")
	cast:Recover()
end

function Saddle.hopOff(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Startup()
	local look = cast:Here().LookVector
	local feet = Fighters.feet(fighter).Position
	Saddle.leave(fighter, "Off")
	Moves.cooldown(fighter, "HopOn", params.OnCooldown)
	Runs.start(fighter, cast, {
		From = CFrame.lookAt(feet, feet + look),
		Length = params.Length,
		Speed = params.Speed,
		Half = params.Half,
		Look = "Cow",
		Contact = cast.Move.Hit :: any,
		Stops = true,
	})
	cast:Recover()
end

------------------------------------------------------------------------------------------------
-- Blows
------------------------------------------------------------------------------------------------

-- What this blow does to somebody in a saddle. Called before it lands.
function Saddle.bear(fighter: Fighter, blow: Blow)
	if not Saddle.isUp(fighter) or blow.Outcome ~= "Hit" or blow.Damage <= 0 then
		return
	end
	local rule, now = rules(fighter), Fighters.time(fighter)
	local hurt = fighter.Memory.Hurt or { Sum = 0, At = now }
	if now - hurt.At > rule.PatienceSeconds then
		hurt.Sum = 0
	end
	hurt.Sum += blow.Damage
	hurt.At = now
	fighter.Memory.Hurt = hurt
	local hit = blow.Hit
	local big = blow.Damage >= rule.SmallBlow or blow.Family == "Grab" or blow.Scene ~= nil
	blow.Damage *= rule.Weight -- after both have been judged by what the blow was
	if Awakenings.isAwake(fighter) then
		-- The herd is behind her: she and her cow fall together and get up together.
		if big then
			return
		end
	elseif big or hurt.Sum >= rule.Patience then
		hit.Launch = hit.Launch or FALL
		hit.Down = math.max(hit.Down or 0, rule.ThrownDown)
		hit.Stun, hit.Push = nil, nil
		fighter.Memory.Thrown = blow
		return
	end
	hit.Down, hit.Launch, hit.Push = nil, nil, nil
	hit.Stun = math.min(hit.Stun or rule.SmallStun, rule.SmallStun)
end

function Saddle.after(fighter: Fighter, blow: Blow)
	if fighter.Memory.Thrown ~= blow then
		return
	end
	fighter.Memory.Thrown = nil
	if Saddle.isUp(fighter) and not Awakenings.isAwake(fighter) then
		Saddle.leave(fighter, "Thrown")
		Moves.cooldown(fighter, "HopOn", rules(fighter).ThrownCooldown)
		if not blow.Killed then
			Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "Thrown" })
		end
	end
end

--[[
	Nobody is lifted out of a saddle together with the cow. With the herd behind her she only lets go for as long as she is held or
	on the floor, and is up again when she is.
]]
function Saddle.step(fighter: Fighter)
	local up, held = Saddle.isUp(fighter), Grabs.isHeld(fighter)
	if Awakenings.isAwake(fighter) then
		local down = held or fighter.Model:GetAttribute("Downed") == true or fighter.State.dead
		if up == down then
			if down then
				Saddle.leave(fighter, "Held")
			else
				Saddle.mount(fighter)
			end
		end
	elseif up and held then
		Saddle.leave(fighter, "Held")
		Moves.cooldown(fighter, "HopOn", rules(fighter).ThrownCooldown)
	end
end

function Saddle.calmed(fighter: Fighter)
	arrange(fighter) -- the herd goes home. Hers stays
end

return Saddle
