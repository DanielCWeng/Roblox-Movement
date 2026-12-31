--!strict
--[[
	Runs: whatever comes galloping along a line: the cow, the herd, the knights, a stampede over the meadow. The server moves a
	point; every client draws the animals on the same line from one word ("Run"), so nothing about them has to be sent again.

	A run goes on when the move that sent it is over. It is lost with its owner. Whom it meets it hits once; with a Throw it takes
	them along in front of it and lets go at the end, or at a wall. Whoever blocks a single animal stops it.
]]

local Blows = require("../../World/Blows")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Grabs = require("../../Fight/Grabs")
local Ground = require("../../Body/Ground")
local Hitbox = require("../../Fight/Hitbox")
local Hits = require("../../Fight/Hits")
local Jumps = require("../Botez/Jumps")
local Push = require("../../Body/Push")
local Tell = require("../../Fight/Tell")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

export type Plan = {
	From: CFrame, -- on the floor, looking the way it runs
	Length: number,
	Speed: number,
	Half: number, -- to either side of its middle
	Look: string, -- "Cow", "Herd", "Knight", "Wave": what the clients draw
	Contact: Types.Hit,
	Throw: Types.Hit?, -- at the end, for those it has taken along
	Ahead: number?, -- and how far in front of its middle they are
	Rest: number?, -- those it takes along are left standing at the end; frames of stun they have then
	WallReach: number?,
	Tall: number?, -- feet higher than this are over it
	Jump: boolean?, -- runs so low that any jump clears it, also one that is still on its way here
	Stops: boolean?, -- a block stops it
	Met: { [Fighter]: boolean }?, -- shared by several that count as one
	Wait: number?, -- frames until it starts
	Ghost: boolean?, -- goes through walls: those of the meadow are clouds
	Family: string?,
	MoveId: string?, -- without a cast
	Skips: ((Fighter) -> boolean)?,
	Began: (() -> ())?,
	Each: ((Fighter, outcome: string) -> ())?,
	Ended: ((at: CFrame) -> ())?,
}

type Run = {
	Id: number,
	Plan: Plan,
	Owner: Fighter,
	Cast: Cast?,
	MoveId: string,
	Arena: string,
	Starts: number, -- the owner's own time
	Gone: number,
	Met: { [Fighter]: boolean },
	Struck: { [any]: boolean }, -- buckets and minions
	Carried: { Fighter },
	Asked: { [Fighter]: number }, -- whoever may have jumped already, until when we wait to hear of it
	Wall: RaycastResult?, -- it ends here
	Power: number,
}

local DEPTH = 7 -- studs from the nose to the tail that somebody can be touched by
local LONG_ENOUGH = 8 -- frames: a stun outlasts the ride by so many
local LOST = 7 -- studs: whoever is farther off than this has got away on the way
local WAKE = 120 -- studs per second: whoever is taken along late comes after at this speed
local HEARD = 0.02 -- seconds on top of the ping until a jump has got here
local BREAK_EVERY = 6 -- studs
local BREAK_RADIUS = 3
local EYES = 2.4 -- studs over the floor: what stands lower than this doesn't stop a cow
local ROOM = 3 -- it stops so far from a wall

local Runs = {}

local lastId = 0
local active: { [Fighter]: { Run } } = setmetatable({}, { __mode = "k" }) :: any

local walls = RaycastParams.new()
walls.FilterType = Enum.RaycastFilterType.Exclude
walls.RespectCanCollide = true

local function wall(from: Vector3, way: Vector3): RaycastResult?
	walls.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: any }
	local hit = workspace:Raycast(from, way, walls)
	return if hit and math.abs(hit.Normal.Y) < 0.6 then hit else nil
end

-- Starts it and tells everybody. The line ends in front of the first wall.
function Runs.start(owner: Fighter, cast: Cast?, plan: Plan): number
	lastId += 1
	local eyes = plan.From.Position + Vector3.new(0, EYES, 0)
	local stop = if plan.Ghost then nil else wall(eyes, plan.From.LookVector * (plan.Length + ROOM))
	if stop then
		plan.Length = math.max(1, stop.Distance - ROOM)
	end
	local run: Run = {
		Id = lastId,
		Plan = plan,
		Owner = owner,
		Cast = cast,
		MoveId = plan.MoveId or (if cast then cast.MoveId else ""),
		Arena = owner.Arena,
		Starts = Fighters.time(owner) + (plan.Wait or 0) / 60,
		Gone = 0,
		Met = plan.Met or {},
		Struck = {},
		Carried = {},
		Asked = {},
		Wall = stop,
		Power = Blows.powerOf(owner, plan.Throw or plan.Contact),
	}
	local list = active[owner] or {}
	active[owner] = list
	table.insert(list, run)
	Tell.near(owner, {
		Kind = "Show",
		Fighter = owner.Id,
		Cast = if cast then cast.Id else 0,
		Cue = "Run",
		Data = {
			Run = run.Id,
			Look = plan.Look,
			From = plan.From,
			Length = plan.Length,
			Speed = plan.Speed,
			Half = plan.Half,
			Wait = plan.Wait or 0,
			Move = run.MoveId,
			Wall = stop ~= nil,
		},
	})
	return run.Id
end

local function say(run: Run, cue: string, data: { [string]: any })
	data.Run = run.Id
	Tell.near(run.Owner, {
		Kind = "Show",
		Fighter = run.Owner.Id,
		Cast = if run.Cast then run.Cast.Id else 0,
		Cue = cue,
		Data = data,
	})
end

local function poseAt(run: Run): CFrame
	return run.Plan.From * CFrame.new(0, 0, -run.Gone)
end

local function ping(victim: Fighter): number
	return if victim.Player then victim.Player:GetNetworkPing() else 0
end

-- How far somebody still has to be taken, and how many frames that takes.
local function rideOf(run: Run, victim: Fighter): (number, number)
	local plan = run.Plan
	local left = plan.Length - run.Gone
	local ahead = poseAt(run):PointToObjectSpace(victim.Root.Position)
	local studs = left + math.max(0, (plan.Ahead or 0) + ahead.Z)
	return studs, math.max(1, math.ceil(left / plan.Speed * 60), math.ceil(studs / WAKE * 60))
end

local function deal(run: Run, victim: Fighter, hit: Types.Hit, from: Vector3): string
	local outcome = Hits.deal(run.Owner, victim, hit, {
		Cast = run.Cast,
		MoveId = run.MoveId,
		Family = run.Plan.Family or "Summon",
		From = from,
	})
	if run.Cast then
		run.Cast.Landed[victim] = outcome
	end
	return outcome
end

local function takeAlong(run: Run, victim: Fighter)
	local studs, frames = rideOf(run, victim)
	Push.slide(victim, poseAt(run).LookVector, studs, frames, studs / frames * 60)
	table.insert(run.Carried, victim)
end

local function strike(run: Run, victim: Fighter): string
	local plan, pose = run.Plan, poseAt(run)
	local carries = plan.Throw ~= nil or plan.Rest ~= nil
	local hit = plan.Contact
	if carries then
		local _, frames = rideOf(run, victim)
		hit = table.clone(hit)
		hit.Stun = frames + (plan.Rest or LONG_ENOUGH)
	end
	local outcome = deal(run, victim, hit, pose.Position - pose.LookVector * 4)
	if carries and outcome == "Hit" and not victim.State.dead and not Grabs.isHeld(victim) then
		takeAlong(run, victim)
	end
	if plan.Each then
		plan.Each(victim, outcome)
	end
	return outcome
end

-- True: they have stopped it.
local function meet(run: Run, victim: Fighter): boolean
	local plan = run.Plan
	run.Met[victim] = true
	if plan.Jump and run.Cast then
		if plan.Throw or plan.Rest then
			local most = run.Cast.Params.JumpGraceSeconds or 0
			run.Asked[victim] = Fighters.time(run.Owner)
				+ (if victim.Player then math.min(ping(victim) + HEARD, most) else 0)
		else
			Jumps.ask(run.Cast, victim, plan.Contact, poseAt(run).Position)
		end
		return false
	end
	return strike(run, victim) == "Blocked" and plan.Stops == true
end

-- They saw it pass half a ping after us, and their jump takes as long to get here.
local function hear(run: Run, now: number)
	for victim, due in table.clone(run.Asked) do
		if Fighters.get(victim.Id) ~= victim or victim.State.dead then
			run.Asked[victim] = nil
		elseif Ground.isAirborne(victim) then
			run.Asked[victim] = nil
			if run.Cast then
				run.Cast:Show("Jumped", { Victim = victim.Id })
			end
		elseif now >= due then
			run.Asked[victim] = nil
			strike(run, victim)
		end
	end
end

local function feetOver(run: Run, victim: Fighter): number
	return Fighters.feet(victim).Position.Y - run.Plan.From.Position.Y
end

-- Everybody its body is over now. True: somebody has stopped it.
local function touch(run: Run): boolean
	local plan, pose = run.Plan, poseAt(run)
	local shape: Types.Shape = { Kind = "Box", Size = { plan.Half * 2, 9, DEPTH }, Offset = { 0, 3, 0 } }
	for _, victim in Hitbox.find(run.Owner, shape, pose, true, true) do
		if run.Met[victim] or feetOver(run, victim) > (plan.Tall or 4) then
			continue
		elseif plan.Skips and plan.Skips(victim) then
			continue
		elseif meet(run, victim) then
			return true
		end
	end
	for _, thing in Hitbox.things(run.Owner, shape, pose) do
		if not run.Struck[thing] then
			run.Struck[thing] = true
			thing.Struck(run.Owner, plan.Contact.Damage, pose.Position)
		end
	end
	return false
end

local function letGo(run: Run, victim: Fighter, from: Vector3)
	local throw = run.Plan.Throw
	if throw and Fighters.get(victim.Id) == victim and not victim.State.dead then
		deal(run, victim, throw, from)
	end
end

local function hitWall(run: Run, victim: Fighter, hit: RaycastResult)
	Push.stop(victim)
	letGo(run, victim, victim.Root.Position - poseAt(run).LookVector * 4)
	say(run, "RunWall", { At = CFrame.lookAt(hit.Position, hit.Position + hit.Normal) })
	Blows.breakAt(hit.Position, 4, run.Power, run.Owner)
end

-- Whoever it carries hits a wall before it does.
local function meetWalls(run: Run)
	local reach = run.Plan.WallReach
	local look = poseAt(run).LookVector
	for i = #run.Carried, 1, -1 do
		local victim = run.Carried[i]
		local hit = if reach then wall(victim.Root.Position, look * reach) else nil
		if hit then
			table.remove(run.Carried, i)
			hitWall(run, victim, hit)
		end
	end
end

-- Is somebody it has taken along still with it? Their own machine moves them, so here they are a ping behind.
local function isWith(run: Run, victim: Fighter): boolean
	local plan = run.Plan
	local p = (poseAt(run) * CFrame.new(0, 0, -(plan.Ahead or 0))):PointToObjectSpace(victim.Root.Position)
	return math.abs(p.X) <= LOST + plan.Half and p.Z <= LOST + plan.Half + ping(victim) * plan.Speed
end

local function finish(run: Run, stopped: boolean)
	local pose = poseAt(run)
	for _, victim in run.Carried do
		if isWith(run, victim) then
			local wallAt = run.Wall
			if wallAt and run.Plan.WallReach and not stopped then
				hitWall(run, victim, wallAt)
			else
				letGo(run, victim, pose.Position - pose.LookVector * 4)
			end
		end
	end
	if stopped then
		say(run, "RunStopped", { At = pose })
	end
	if run.Plan.Ended then
		run.Plan.Ended(pose)
	end
end

local function advance(run: Run, now: number): boolean
	local plan = run.Plan
	if now < run.Starts then
		return false
	elseif plan.Began then
		plan.Began()
		plan.Began = nil
	end
	local before = run.Gone
	run.Gone = math.min(plan.Length, (now - run.Starts) * plan.Speed)
	if math.floor(before / BREAK_EVERY) ~= math.floor(run.Gone / BREAK_EVERY) and not plan.Ghost then
		Blows.breakAt(poseAt(run).Position + Vector3.new(0, 2, 0), BREAK_RADIUS, 1, run.Owner)
	end
	if touch(run) then
		finish(run, true)
		return true
	end
	meetWalls(run)
	hear(run, now)
	if run.Gone >= plan.Length and not next(run.Asked) then
		finish(run, false)
		return true
	end
	return false
end

function Runs.step(fighter: Fighter)
	local list = active[fighter]
	if list then
		local now = Fighters.time(fighter)
		for _, run in table.clone(list) do
			if run.Arena ~= fighter.Arena or advance(run, now) then
				local index = table.find(list, run)
				if index then
					table.remove(list, index)
				end
			end
		end
	end
	Jumps.step(fighter)
end

function Runs.count(fighter: Fighter): number
	return #(active[fighter] or {})
end

function Runs.clear(fighter: Fighter)
	active[fighter] = nil
end

return Runs
