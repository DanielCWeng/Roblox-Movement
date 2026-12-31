--!strict
--[[
	MoveBudget: notices bodies that move faster than anything allowed them to.
	A leaky bucket of studs: walking, dashes and pushes fill it, movement empties it. Lag can't empty it, because a body
	that arrives late has covered no more ground than its allowance. Numbers: Config.Feel.MoveBudget.

	Upwards there is a second account (Core/RiseAllowance): a jump, one more in the air, a climb beside a wall, and
	what the server itself lifts somebody. So nobody jumps a third time.

	False alarms are worse than cheaters. So the walk always counts as a sprint, whatever was allowed is kept for a while,
	falling is free, and what happens is mild: the body goes back to its last good place. Nobody is ever kicked.
	But a client that pays no heed is put back again, to the same place, for as long as it goes on.

	Whoever hangs in the air without falling, longer than any flight we know, and has nothing under them, is put down as well.
]]

local AirJump = require("@game/ReplicatedStorage/Shared/Core/AirJump")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Bucket = require("@game/ReplicatedStorage/Shared/Core/MoveAllowance")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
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
	Back: { By: number, Studs: number }?, -- they have been put back: until when, and how far they may be from there by then
	Hanging: number, -- seconds in the air without coming down
	HangFrom: number, -- the highest place of these seconds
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
			Back = nil,
			Hanging = 0,
			HangFrom = fighter.Root.Position.Y,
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
		if watch.Back then
			watch.Back.Studs += studs * Rules.Slack
		end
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
		watch.Back = nil
	end
end

local function sprintOf(fighter: Fighter): number
	return (fighter.Character.Sprint or Config.Feel.Walk.SprintSpeed) * math.max(1, Pace.of(fighter))
end

-- We move the body ourselves; the message lets an honest client glide there instead of jumping.
local function putBack(fighter: Fighter, watch: Watch)
	MoveBudget.Corrections += 1
	local seconds = Rules.AfterCorrectionSeconds
	watch.Back = {
		By = os.clock() + seconds,
		Studs = sprintOf(fighter) * seconds * Rules.Slack + Rules.DebtStuds,
	}
	watch.Hanging = 0
	fighter.Root.CFrame = watch.Good
	Tell.body(fighter, { Kind = "Correct", At = watch.Good, Velocity = Vector3.zero })
end

-- After putting them back nothing counts for a moment: their old places are still on the way to us. Then they have to be near.
local function waitsForThem(fighter: Fighter, watch: Watch, now: number): boolean
	local back = watch.Back
	if not back then
		return false
	elseif now >= back.By then
		watch.Back = nil
		if (fighter.Root.Position - watch.Good.Position).Magnitude > back.Studs then
			putBack(fighter, watch)
			return true
		end
	end
	return true
end

-- Between two packets the feet may have been lower than anything we have seen: a jump on the spot turns round on the floor.
local function wasOnFloor(fighter: Fighter, watch: Watch, now: number, up: number): boolean
	local height = Ground.height(fighter)
	local unseen = if up > 0 and watch.Falling > 0 then watch.Falling * (now - watch.MovedAt) + up else 0
	return height - unseen <= Rules.Rise.FloorStuds
end

-- From a little under the feet up: whoever comes over the edge has the wall below them, and only asked of somebody so high
-- over the last floor that it can't be the floor.
local function hasWall(fighter: Fighter): boolean
	around.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	local reach, root = 2 * Rules.Rise.WallStuds, fighter.Root
	local top = root.Size.Y
	local bottom = -(fighter.Humanoid.HipHeight + root.Size.Y / 2 + Rules.Rise.EdgeStuds)
	local box = Vector3.new(reach, top - bottom, reach)
	return #workspace:GetPartBoundsInBox(root.CFrame * CFrame.new(0, (top + bottom) / 2, 0), box, around) > 0
end

-- Is there something to stand on that a look straight down has missed, such as the edge of a step?
local function hasFooting(fighter: Fighter): boolean
	around.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	local root = fighter.Root
	local feet = root.Position.Y - fighter.Humanoid.HipHeight - root.Size.Y / 2
	local at = CFrame.new(root.Position.X, feet, root.Position.Z)
	return #workspace:GetPartBoundsInBox(at, Vector3.new(4, 2 * Rules.Rise.FloorStuds, 4), around) > 0
end

-- In the air for longer than any jump, and no lower for it? Only time in which news of the body come counts: whoever has
-- lost the connection seems to hang there too. Casts and holds may keep somebody up.
local function hangs(fighter: Fighter, watch: Watch, dt: number, now: number): boolean
	local y = fighter.Root.Position.Y
	local isFree = not fighter.Cast and FighterState.canAct(fighter.State, Tell.timeOf(fighter))
	watch.HangFrom = math.max(watch.HangFrom, y)
	if not isFree or watch.HangFrom - y > Rules.Hang.DropStuds or Ground.height(fighter) <= Rules.Rise.FloorStuds then
		watch.Hanging, watch.HangFrom = 0, y
	elseif now - watch.MovedAt < Rules.Hang.NewsSeconds then
		watch.Hanging += dt
	end
	if watch.Hanging < Rules.Hang.Seconds then
		return false
	end
	watch.Hanging = 0
	return not hasFooting(fighter)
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
		elseif waitsForThem(fighter, watch, now) then
			Bucket.refill(watch.Bucket)
			watch.Rise = newRise()
			watch.Last = at
			continue
		end
		local way = at - watch.Last
		local height: RiseAllowance.Verdict = "Fine"
		if way.Magnitude > STILL or watch.Rise.DebtSince then
			height = watchRise(fighter, watch, now, way.Y)
		end
		watch.Last = at
		local flat = Vector3.new(way.X, 0, way.Z).Magnitude
		local verdict =
			Bucket.step(watch.Bucket, dt, sprintOf(fighter), flat + math.max(0, way.Y - Rules.FreeRise * dt))
		if hangs(fighter, watch, dt, now) then
			local floor = Ground.under(at)
			if floor then
				watch.Good = root.CFrame
					+ Vector3.new(0, floor.Y - at.Y + fighter.Humanoid.HipHeight + root.Size.Y / 2, 0)
			end
			putBack(fighter, watch)
		elseif verdict == "Fine" and height == "Fine" then
			watch.Good = root.CFrame
		elseif verdict == "TooFar" or height == "TooHigh" then
			putBack(fighter, watch)
		end
	end
end

return MoveBudget
