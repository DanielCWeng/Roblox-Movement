--!strict
--[[
	Run: Twenty in a Row. Every move that lands is a stroke on his slate and makes the next one a little harder. The first
	health he loses, to whomever or whatever, wipes it, and so does too long a pause.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow
type Slate = { Strokes: number, Until: number, Cast: FightTypes.Cast? } -- Until: his own time

local GATE = 5 -- strokes that are crossed out together

local Run = {}

local function rules(fighter: Fighter): { [string]: any }
	return fighter.Character.Passive.Params :: any
end

-- strokes: on the slate from now on. cue: what the others see, with as many strokes as `seen`.
local function show(fighter: Fighter, strokes: number, cue: string?, seen: number)
	Tell.vitals(fighter, { Kind = "Passive", Data = { Run = strokes } })
	if cue then
		Tell.near(fighter, { Kind = "Show", Fighter = fighter.Id, Cast = 0, Cue = cue, Data = { Strokes = seen } })
	end
end

function Run.strokes(fighter: Fighter): number
	local slate: Slate? = fighter.Memory.Slate
	return if slate then slate.Strokes else 0
end

function Run.sharpen(fighter: Fighter, blow: Blow)
	blow.Damage *= 1 + Run.strokes(fighter) * rules(fighter).PerStroke
end

-- One stroke for each move, however often it hits.
function Run.count(fighter: Fighter, blow: Blow)
	local slate: Slate = fighter.Memory.Slate or { Strokes = 0, Until = 0, Cast = nil }
	fighter.Memory.Slate = slate
	slate.Until = Fighters.time(fighter) + rules(fighter).RunSeconds
	if slate.Strokes >= rules(fighter).RunMost or (blow.Cast and blow.Cast == slate.Cast) then
		return
	end
	slate.Cast = blow.Cast
	slate.Strokes += 1
	show(fighter, slate.Strokes, if slate.Strokes % GATE == 0 then "RunCounts" else nil, slate.Strokes)
	if slate.Strokes == rules(fighter).RunMost then
		Events.Deed:Fire(fighter, "TwentyInARow", 1)
	end
end

function Run.wipe(fighter: Fighter)
	local strokes = Run.strokes(fighter)
	fighter.Memory.Slate = nil
	if strokes > 0 then
		show(fighter, 0, if strokes >= GATE then "RunWiped" else nil, strokes)
	end
end

function Run.step(fighter: Fighter)
	local slate: Slate? = fighter.Memory.Slate
	if slate and Fighters.time(fighter) > slate.Until then
		Run.wipe(fighter)
	end
end

Events.Hurt:Connect(function(victim: Fighter)
	if victim.Memory.Slate then
		Run.wipe(victim)
	end
end)

return Run
