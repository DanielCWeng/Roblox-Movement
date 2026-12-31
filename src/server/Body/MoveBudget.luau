--!strict
--[[
	MoveBudget: notices bodies that move faster than anything allowed them to.
	A leaky bucket of studs: walking, dashes and pushes fill it, movement empties it. Lag can't empty it, because a body
	that arrives late has covered no more ground than its allowance. Numbers: Config.Feel.MoveBudget.

	Upwards there is a second account (Core/RiseAllowance): a jump, one more in the air, a climb beside a wall, and
	what the server itself lifts somebody. So nobody jumps a third time.

	False alarms are worse than cheaters. So the walk always counts as a sprint, whatever was allowed is kept for a while,
	falling is free, and what happens is mild: the body goes back to its last good place. Nobody is ever kicked.
]]

local AirJump = require("@game/ReplicatedStorage/Shared/Core/AirJump")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Bucket = require("@game/ReplicatedStorage/Shared/Core/MoveAllowance")
local FightTypes = require("../Fight/FightTypes")
local Ground = require("./Ground")
local Pace = require("./Pace")
local RiseAllowance = require("@game/ReplicatedStorage/Shared/Core/RiseAllowance")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter
type Watch = {
	Bucket: Bucket.Bucket,
	Rise: RiseAllowance.State,
	Last: Vector3,
	MovedAt: number, -- when the body was last somewhere new: its news come in packets
	Falling: number, -- studs per second downwards, as of then
	Good: CFrame,
	ForgivenUntil: number,
}

local Rules = Config.Feel.MoveBudget
local Jump = Config.Feel.Jump
local STILL = 0.001

local MoveBudget = {
	Corrections = 0, -- since the server started; the tests read it
}

local watches: { [Fighter]: Watch } = setmetatable({}, { __mode = "k" }) :: any

local around = OverlapParams.new()
around.FilterType = Enum.RaycastFilterType.Exclude
around.RespectCanCollide = true
around.MaxParts = 1

local function newRise(): RiseAllowance.State
	local gravity = workspace.Gravity
	return RiseAllowance.new({
		First = AirJump.height(Jump.Power, gravity),
		Second = AirJump.height(Jump.Air.Power, gravity) * Jump.Air.PerJump,
		Climb = Config.Feel.Vault.MaxClimbHeight + 0.5,
		Slack = Rules.Rise.Slack,
		GraceSeconds = Rules.Rise.GraceSeconds,
		MemorySeconds = Rules.Rise.MemorySeconds,
		LiftSeconds = Rules.Rise.LiftSeconds,
	})
end

local function watchOf(fighter: Fighter): Watch
	local watch = watches[fighter]
	if not watch then
		watch = {
			Bucket = Bucket.new(Rules),
			Rise = newRise(),
			Last = fighter.Root.Position,
			MovedAt = os.clock(),
			Falling = 0,
			Good = fighter.Root.CFrame,
			ForgivenUntil = 0,
		}
		watches[fighter] = watch
	end
	return watch
end

-- We moved this body, or let it move: studs are added at once. lift: so many of them straight up.
function MoveBudget.allow(fighter: Fighter, studs: number, lift: number?)
	if fighter.Player then
		local watch = watchOf(fighter)
		Bucket.allow(watch.Bucket, studs * Rules.Slack)
		RiseAllowance.lift(watch.Rise, os.clock(), lift or 0)
	end
end

-- They have jumped a second time. False: that was one too many, or the floor in between hasn't been seen yet.
function MoveBudget.jumpAgain(fighter: Fighter): boolean
	return RiseAllowance.again(watchOf(fighter).Rise, os.clock())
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

-- Between two packets the feet may have been lower than anything we have seen: a jump on the spot turns round on the floor.
local function wasOnFloor(fighter: Fighter, watch: Watch, now: number, up: number): boolean
	local height = Ground.height(fighter)
	local unseen = if up > 0 and watch.Falling > 0 then watch.Falling * (now - watch.MovedAt) + up else 0
	return height - unseen <= Rules.Rise.FloorStuds
end

local function hasWall(fighter: Fighter): boolean
	around.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	local reach = 2 * Rules.Rise.WallStuds
	-- From the knees up: the floor itself is no wall.
	return #workspace:GetPartBoundsInBox(fighter.Root.CFrame, Vector3.new(reach, 4, reach), around) > 0
end

local function watchRise(fighter: Fighter, watch: Watch, now: number, up: number): RiseAllowance.Verdict
	local verdict: RiseAllowance.Verdict = RiseAllowance.step(
		watch.Rise,
		now,
		up,
		wasOnFloor(fighter, watch, now, up),
		function()
			return hasWall(fighter)
		end
	)
	watch.Falling, watch.MovedAt = -fighter.Root.AssemblyLinearVelocity.Y, now
	return verdict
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
			watch.Rise = newRise()
			watch.Last, watch.Good = at, root.CFrame
			continue
		end
		local way = at - watch.Last
		local height: RiseAllowance.Verdict = "Fine"
		if way.Magnitude > STILL or watch.Rise.DebtSince then
			height = watchRise(fighter, watch, now, way.Y)
		end
		watch.Last = at
		local flat = Vector3.new(way.X, 0, way.Z).Magnitude
		local sprint = (fighter.Character.Sprint or Config.Feel.Walk.SprintSpeed) * math.max(1, Pace.of(fighter))
		local verdict = Bucket.step(watch.Bucket, dt, sprint, flat + math.max(0, way.Y - Rules.FreeRise * dt))
		if verdict == "Fine" and height == "Fine" then
			watch.Good = root.CFrame
		elseif verdict == "TooFar" or height == "TooHigh" then
			putBack(fighter, watch)
		end
	end
end

return MoveBudget
