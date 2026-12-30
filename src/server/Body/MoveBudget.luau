--!strict
--[[
	MoveBudget: notices bodies that move faster than anything allowed them to. Owner: CORE_FEEL.
	A leaky bucket of studs: walking, dashes and pushes fill it, movement empties it. Lag can't empty it, because a body
	that arrives late has covered no more ground than its allowance. Numbers: Config.Feel.MoveBudget.

	False alarms are worse than cheaters. So the walk always counts as a sprint, whatever was allowed is kept for a while,
	falling is free, and what happens is mild: the body goes back to its last good place, and only somebody who keeps doing it
	is held there for a moment. Nobody is ever kicked.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Bucket = require("@game/ReplicatedStorage/Shared/Core/MoveAllowance")
local FightTypes = require("../Fight/FightTypes")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter
type Watch = { Bucket: Bucket.Bucket, Last: Vector3, Good: CFrame, ForgivenUntil: number }

local Rules = Config.Feel.MoveBudget

local MoveBudget = {
	Corrections = 0, -- since the server started; the tests read it
}

local watches: { [Fighter]: Watch } = setmetatable({}, { __mode = "k" }) :: any

local function watchOf(fighter: Fighter): Watch
	local watch = watches[fighter]
	if not watch then
		watch = {
			Bucket = Bucket.new(Rules),
			Last = fighter.Root.Position,
			Good = fighter.Root.CFrame,
			ForgivenUntil = 0,
		}
		watches[fighter] = watch
	end
	return watch
end

-- We moved this body, or let it move: studs are added at once.
function MoveBudget.allow(fighter: Fighter, studs: number)
	if fighter.Player then
		Bucket.allow(watchOf(fighter).Bucket, studs * Rules.Slack)
	end
end

-- Forget everything for a while: spawns, scenes, teleports.
function MoveBudget.forgive(fighter: Fighter, seconds: number)
	if fighter.Player then
		local watch = watchOf(fighter)
		watch.ForgivenUntil = math.max(watch.ForgivenUntil, os.clock() + seconds)
	end
end

local function putBack(fighter: Fighter, watch: Watch)
	MoveBudget.Corrections += 1
	MoveBudget.forgive(fighter, Rules.AfterCorrectionSeconds)
	Tell.body(fighter, { Kind = "Correct", At = watch.Good, Velocity = Vector3.zero })
end

function MoveBudget.step(dt: number)
	local now = os.clock()
	for fighter, watch in watches do
		local root = fighter.Root
		if not root.Parent or fighter.State.dead then
			watches[fighter] = nil
			continue
		end
		local at = root.Position
		if now < watch.ForgivenUntil then
			Bucket.refill(watch.Bucket)
			watch.Last, watch.Good = at, root.CFrame
			continue
		end
		local way = at - watch.Last
		watch.Last = at
		local flat = Vector3.new(way.X, 0, way.Z).Magnitude
		local sprint = fighter.Character.Sprint or Config.Feel.Walk.SprintSpeed
		local verdict = Bucket.step(watch.Bucket, dt, sprint, flat + math.max(0, way.Y - Rules.FreeRise * dt))
		if verdict == "Fine" then
			watch.Good = root.CFrame
		elseif verdict == "TooFar" then
			putBack(fighter, watch)
		end
	end
end

return MoveBudget
