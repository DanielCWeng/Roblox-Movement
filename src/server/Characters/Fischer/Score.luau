--!strict
--[[
	Score: One Against All. No evaluation bar: a clean knockdown is a point, a K.O. two, six points awaken him.
	And the more of them there are, the harder he hits.
]]

local Awakenings = require("../../Fight/Awakenings")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local Score = {}

local function rules(fighter: Fighter): { [string]: any }
	return fighter.Character.Passive.Params :: any
end

function Score.add(fighter: Fighter, points: number)
	if Awakenings.isAwake(fighter) or fighter.State.dead then
		return
	end
	local most = rules(fighter).PointsToAwaken
	if fighter.Score >= most then
		return
	end
	fighter.Score = math.min(most, fighter.Score + points)
	Tell.vitals(fighter, { Kind = "Meter", Eval = fighter.Eval.value, Score = fighter.Score })
	if fighter.Score >= most then
		Events.Deed:Fire(fighter, "SixNil", 1) -- a K.O. against him would have taken the points away
	end
end

local function outnumbered(fighter: Fighter): number
	local params = rules(fighter)
	local enemies = 0
	for _, other in Fighters.near(fighter.Arena, fighter.Root.Position, params.Radius) do
		if Fighters.canHurt(fighter, other) then
			enemies += 1
		end
	end
	return math.min(params.MaxExtra, math.max(0, enemies - 1) * params.PerExtraEnemy)
end

function Score.sharpen(fighter: Fighter, blow: Blow)
	blow.Damage *= 1 + outnumbered(fighter)
	fighter.Memory.WasDown = FighterState.isRagdolled(blow.Victim.State, Fighters.time(blow.Victim))
end

function Score.count(fighter: Fighter, blow: Blow)
	local down = blow.Hit.Down
	if blow.Outcome == "Hit" and down and down > 0 and not blow.Killed and not fighter.Memory.WasDown then
		Score.add(fighter, rules(fighter).KnockdownPoints)
	end
end

function Score.knockout(fighter: Fighter)
	Score.add(fighter, rules(fighter).KnockoutPoints)
end

-- The training room's "full meter" speaks of the evaluation bar, so he looks after his own.
function Score.step(fighter: Fighter)
	local most = rules(fighter).PointsToAwaken
	if fighter.Training.FullMeter and fighter.Score < most and not Awakenings.isAwake(fighter) then
		fighter.Score = most
		Tell.vitals(fighter, { Kind = "Meter", Eval = fighter.Eval.value, Score = most })
	end
end

return Score
