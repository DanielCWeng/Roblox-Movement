--!strict
--[[
	Casts: one use of one move, and what a behaviour can do with it.

	A behaviour runs in a thread of its own. Every wait ends on a frame of the fighter's own time, counted from the start
	of the move, so nothing drifts and hitstop or slow motion hold it like everything else the body does. Fight/Moves
	decides what may start and resumes the threads; this module knows nothing about buttons.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("./FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("./Fighters")
local Hitbox = require("./Hitbox")
local Hits = require("./Hits")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")
local Place = require("../World/Place")
local Projectiles = require("./Projectiles")
local Puppets = require("../Body/Puppets")
local Push = require("../Body/Push")
local Shuffle = require("@game/ReplicatedStorage/Shared/Core/Shuffle")
local SlowMotion = require("../Body/SlowMotion")
local Statuses = require("./Statuses")
local Tell = require("./Tell")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast
type Aim = FightTypes.Aim

-- The runner's side of a cast. Behaviours never see it.
type Run = {
	Cast: Cast,
	Thread: thread?,
	StartedAt: number, -- the fighter's own time
	Due: number, -- when the thread goes on
	Look: Vector3, -- flat: the way the attack goes now
	NextMotion: number,
	Reached: { Fighter }, -- who the first hit of a list touched
	Pressed: number?, -- the frame of the second press
	Resuming: boolean, -- its frame has come in this very step
	StopAfter: string?, -- it was hit in the step in which it hits: both count
	Longer: number, -- frames that it takes on top of its data, as far as its player has been told
	Recovering: boolean,
	Broke: boolean, -- has already broken what stood around
	Over: boolean,
}

local FRAME = 1 / Config.Feel.FPS
local EPSILON = 1e-6
local DEFAULT_FACING = { Startup = "Camera", Active = "Locked", Recovery = "Locked" }
local EARLY_PRESS_FRAMES = Config.Feel.Buffer.Frames
local SWEEP_STEP = 6 -- studs between two tries on the way of a lunge, whose shape is 9 deep

local Casts = {}

local runs: { [Cast]: Run } = {}
local endedInside: { [Cast]: thread } = setmetatable({}, { __mode = "k" }) :: any
local lastId = 0

local function flat(v: Vector3, otherwise: Vector3): Vector3
	local level = Vector3.new(v.X, 0, v.Z)
	return if level.Magnitude > 0.01 then level.Unit else otherwise
end

-- A behaviour whose own blow has just ended it (the counter it ran into, a leaver) is still in the middle of a line. Its next
-- step ends here for good.
local function runOf(cast: Cast): Run
	while endedInside[cast] == coroutine.running() do
		coroutine.yield()
	end
	local run = runs[cast]
	assert(run, "this cast is over")
	return run
end

------------------------------------------------------------------------------------------------
-- Waiting and ending
------------------------------------------------------------------------------------------------

-- A hold or a walk that goes on after the active frames puts the end off. The player's screen has to know, or their next
-- press would begin there while this move still runs here.
local function tellLonger(run: Run)
	local cast = run.Cast
	local longer = math.round((run.Due - run.StartedAt) / FRAME) - cast.Move.Startup - cast.Move.Active
	if longer > run.Longer and not run.Recovering then
		run.Longer = longer
		Tell.vitals(cast.Fighter, { Kind = "Longer", Cast = cast.Id, Frames = longer })
	end
end

local function waitUntil(run: Run, due: number)
	run.Due = due
	tellLonger(run)
	if Fighters.time(run.Cast.Fighter) < due - EPSILON then
		coroutine.yield()
	end
	runOf(run.Cast)
end

local function finish(run: Run, reason: string)
	if run.Over then
		return
	end
	run.Over = true
	local cast = run.Cast
	local fighter = cast.Fighter
	runs[cast] = nil
	if fighter.Cast == cast then
		fighter.Cast = nil
	end
	if reason ~= "Done" then
		FighterState.clearIFrames(fighter.State, "Move")
		local motion = cast.Move.Motion and cast.Move.Motion[run.NextMotion]
		if motion then
			Push.excuse(fighter, motion)
		end
	end
	cast.Maid:Clean()
	Tell.near(fighter, { Kind = "End", Fighter = fighter.Id, Cast = cast.Id, Reason = reason })
	local thread = run.Thread
	if thread and coroutine.status(thread) == "suspended" then
		coroutine.close(thread)
	elseif thread then
		endedInside[cast] = thread
	end
end

local function stop(cast: Cast, reason: string)
	local run = runs[cast]
	if not run then
		return
	elseif reason == "Hit" and run.Resuming then
		run.StopAfter = reason
	else
		finish(run, reason)
	end
end

------------------------------------------------------------------------------------------------
-- What the data says a move does by itself
------------------------------------------------------------------------------------------------

local function frameOf(run: Run): number
	return math.floor((Fighters.time(run.Cast.Fighter) - run.StartedAt) / FRAME + EPSILON) + 1
end

local function phaseOf(run: Run): string
	local move, frame = run.Cast.Move, frameOf(run)
	if frame <= move.Startup then
		return "Startup"
	end
	return if frame <= move.Startup + move.Active then "Active" else "Recovery"
end

local function wantedLook(run: Run): (Vector3, number)
	local cast = run.Cast
	local fighter, phase = cast.Fighter, phaseOf(run)
	local rule = ((cast.Move.Facing or {}) :: any)[phase] or (DEFAULT_FACING :: any)[phase]
	local limit = cast.Params.TurnDegreesPerSecond or math.huge
	if rule == "Target" and cast.Target and not cast.Target.State.dead then
		return flat(cast.Target.Root.Position - fighter.Root.Position, run.Look), math.huge
	elseif rule == "Travel" or rule == "Free" then
		return flat(fighter.Root.CFrame.LookVector, run.Look), math.huge
	elseif rule == "Locked" then
		limit = math.min(limit, Config.Feel.Aim.ActiveTurnDegreesPerSecond)
	end
	return flat(fighter.Aim.Look, run.Look), if phase == "Startup" then math.huge else limit
end

local function turnLook(run: Run, dt: number)
	local wanted, degrees = wantedLook(run)
	local angle = run.Look:Angle(wanted)
	local most = math.rad(degrees) * dt
	if angle <= most or angle < 1e-4 then
		run.Look = wanted
	else
		local side = if run.Look:Cross(wanted).Y >= 0 then 1 else -1
		run.Look = CFrame.Angles(0, side * most, 0):VectorToWorldSpace(run.Look)
	end
end

-- The side a leap goes to: the one the stick asks for, otherwise the nearer way round the target.
local function sideOf(run: Run): number
	local cast = run.Cast
	local right = run.Look:Cross(Vector3.yAxis)
	local wish = cast.Fighter.Aim.Move:Dot(right)
	if math.abs(wish) > 0.3 then
		return math.sign(wish)
	end
	if cast.Target then
		local offset = (cast.Target.Root.Position - cast.Fighter.Root.Position):Dot(right)
		return if offset >= 0 then 1 else -1
	end
	return 1
end

local function aheadOf(run: Run): number?
	local target = run.Cast.Target
	return target and (target.Root.Position - run.Cast.Fighter.Root.Position):Dot(run.Look)
end

local function blink(run: Run, motion: any)
	local cast = run.Cast
	local fighter = cast.Fighter
	local target = cast.Target
	local to: CFrame?
	if motion.Behind and target and not target.State.dead then
		local feet = Fighters.feet(target)
		local away = flat(target.Root.CFrame.LookVector, run.Look)
		local spot = feet.Position - away * Config.Feel.M1.IdealDistance
		to = CFrame.lookAt(spot, Vector3.new(feet.X, spot.Y, feet.Z))
	elseif motion.Distance then
		local feet = Fighters.feet(fighter)
		to = CFrame.lookAt(feet.Position + run.Look * motion.Distance, feet.Position + run.Look * (motion.Distance + 1))
	end
	if to then
		-- Never through a wall: stop where the way is blocked.
		local from = fighter.Root.Position
		local goal = Fighters.rootAt(fighter, to).Position
		if Hitbox.clear(from, goal) then
			Fighters.place(fighter, to)
		end
	end
end

local function carry(run: Run)
	local cast = run.Cast
	local motions = cast.Move.Motion
	while motions and motions[run.NextMotion] and frameOf(run) >= motions[run.NextMotion].At do
		local motion = motions[run.NextMotion] :: any
		run.NextMotion += 1
		if motion.Kind == "Blink" then
			blink(run, motion)
		elseif motion.Kind == "Zip" then
			local to = if cast.Target then cast.Target.Root.Position else cast.Aim.Point
			if motion.Level and not cast.Target then
				to = cast.Fighter.Root.Position + run.Look * motion.Distance
			end
			Push.zip(cast.Fighter, motion, to, run.Look)
		elseif motion.Kind == "Swing" then
			Puppets.swing(cast.Fighter, cast.Aim.Point, cast.Params.Rope, run.Look)
		else
			if motion.Kind == "Leap" and motion.Side then
				motion = Paths.leap(motion, sideOf(run), aheadOf(run))
			end
			Push.motion(cast.Fighter, motion, run.Look)
		end
	end
end

local function protect(run: Run)
	local cast = run.Cast
	local window = cast.Move.IFrames
	if window then
		local from = run.StartedAt + (window.From - 1) * FRAME
		FighterState.addIFrames(
			cast.Fighter.State,
			from,
			run.StartedAt + window.To * FRAME,
			"Move",
			cast.Move.Evasive == true,
			from
		)
	end
end

------------------------------------------------------------------------------------------------
-- What a behaviour can do
------------------------------------------------------------------------------------------------

local Tools = {}

function Tools.Startup(cast: Cast)
	local run = runOf(cast)
	waitUntil(run, run.StartedAt + cast.Move.Startup * FRAME)
end

function Tools.Wait(cast: Cast, frames: number)
	local run = runOf(cast)
	if frames > 0 then
		waitUntil(run, math.max(run.Due, run.StartedAt) + frames * FRAME)
	end
end

function Tools.Recover(cast: Cast)
	local run = runOf(cast)
	waitUntil(run, math.max(run.Due, run.StartedAt + (cast.Move.Startup + cast.Move.Active) * FRAME))
	run.Recovering = true
	Tools.Wait(cast, cast.Move.Recovery)
	for _, outcome in cast.Landed do
		if outcome == "Hit" or outcome == "GuardBreak" then
			return
		end
	end
	Tools.Wait(cast, MoveClass.missed(cast.MoveId, cast.Move))
end

function Tools.Frame(cast: Cast): number
	local run = runs[cast]
	return if run then frameOf(run) else math.huge
end

-- Also asked about a cast that is over: its blow can be dealt once more, for a block that arrived late.
function Tools.Here(cast: Cast): CFrame
	local root, run = cast.Fighter.Root, runs[cast]
	local look = if run then run.Look else flat(root.CFrame.LookVector, Vector3.zAxis)
	return CFrame.lookAt(root.Position, root.Position + look)
end

function Tools.Muzzle(cast: Cast, offset: Vector3?): CFrame
	local from = (Tools.Here(cast) * CFrame.new(offset or Vector3.new(0, 0.6, -2))).Position
	local aim = cast.Fighter.Aim
	local to = aim.Point - from
	-- A point beside or behind the hand would send the shot sideways; then the camera's direction has to do.
	local look = if to.Magnitude > 6 and to:Dot(aim.Look) > to.Magnitude * 0.7 then to.Unit else aim.Look
	return CFrame.lookAt(from, from + look)
end

function Tools.Holding(cast: Cast): boolean
	local fighter = cast.Fighter
	local key = MoveClass.cooldownKey(fighter.Character, cast.Began)
	local slot = table.find(fighter.Slots, key)
	return fighter.Held[if slot then `Skill{Shuffle.buttonOf(Statuses.order(fighter), slot)}` else "Special"] == true
end

local function shapeOf(cast: Cast, hit: Types.Hit?): Types.Shape?
	local move = cast.Move
	return (hit and hit.Shape) or (move.Hit and move.Hit.Shape) or (move.Hits and move.Hits[1].Shape)
end

-- The blow has set off a scene, which comes first: what the move does next would happen behind it.
local function letScenePass(cast: Cast)
	local run, fighter = runs[cast], cast.Fighter
	if run and run.Thread == coroutine.running() and SlowMotion.isHeld(fighter) then
		local due = run.Due
		waitUntil(run, Fighters.time(fighter) + FRAME / 2)
		run.Due = due
	end
end

local function give(cast: Cast, victim: Fighter, hit: Types.Hit?): string
	local numbers = hit or cast.Move.Hit or (cast.Move.Hits and cast.Move.Hits[1])
	assert(numbers, `{cast.MoveId} has nothing to hit with`)
	local outcome = Hits.deal(cast.Fighter, victim, numbers, { Cast = cast, MoveId = cast.MoveId })
	cast.Landed[victim] = outcome
	letScenePass(cast)
	if not cast.Target and outcome ~= "Dodged" then
		cast.Target = victim
	end
	return outcome
end

local function landed(outcome: string): boolean
	return outcome == "Hit" or outcome == "GuardBreak"
end

-- Everybody in the shape who isn't in `already`. Returns who was really hit.
local function touch(cast: Cast, hit: Types.Hit?, at: CFrame, already: { [any]: boolean }): { Fighter }
	local run = runOf(cast)
	local shape = shapeOf(cast, hit)
	assert(shape, `{cast.MoveId} has no shape`)
	local most = cast.Params.MaxTargets or math.huge
	local struck = {}
	for _, victim in Hitbox.find(cast.Fighter, shape, at, cast.Params.ThroughWalls) do
		if already[victim] or most <= 0 then
			continue
		end
		already[victim] = true
		most -= 1
		local outcome = give(cast, victim, hit)
		if outcome ~= "Dodged" then
			table.insert(run.Reached, victim)
		end
		if landed(outcome) then
			table.insert(struck, victim)
		end
		if run.Over then
			break -- parried, countered or taken into a scene
		end
	end
	local damage = (hit or cast.Move.Hit or { Damage = 0 } :: any).Damage
	for _, thing in Hitbox.things(cast.Fighter, shape, at) do
		if not already[thing] then
			already[thing] = true
			thing.Struck(cast.Fighter, damage, at.Position + at.LookVector * 3)
		end
	end
	if not run.Broke and cast.Move.Kind ~= "M1" then
		run.Broke = true
		Place.breakIn(at, shape, Place.powerOf(cast.Fighter, hit or cast.Move.Hit), cast.Fighter)
	end
	return struck
end

function Tools.Strike(cast: Cast, hit: Types.Hit?, at: CFrame?): { Fighter }
	local run = runOf(cast)
	-- Later hits of a list go to whoever the first one reached, wherever the shape is by then.
	if hit and not hit.Shape and cast.Move.Hits and #run.Reached > 0 then
		local struck = {}
		for _, victim in table.clone(run.Reached) do
			if landed(give(cast, victim, hit)) then
				table.insert(struck, victim)
			end
		end
		return struck
	elseif hit and not hit.Shape and cast.Move.Hits and hit ~= cast.Move.Hits[1] then
		return {}
	end
	return touch(cast, hit, at or Tools.Here(cast), {})
end

-- Where the shape has to be tried to miss nobody between two places. The last one is `here`.
local function way(from: Vector3?, here: CFrame): { CFrame }
	local places = {}
	local gone = if from then here.Position - from else Vector3.zero
	local steps = math.ceil(gone.Magnitude / SWEEP_STEP)
	for i = 1, steps - 1 do
		places[i] = here - gone * (1 - i / steps)
	end
	table.insert(places, here)
	return places
end

function Tools.Sweep(cast: Cast, frames: number, hit: Types.Hit?, from: Vector3?): { Fighter }
	local already, struck = {}, {}
	local last = from
	for _ = 1, frames do
		local here = Tools.Here(cast)
		for _, at in way(last, here) do
			for _, victim in touch(cast, hit, at, already) do
				table.insert(struck, victim)
			end
		end
		last = if from then here.Position else nil
		Tools.Wait(cast, 1)
	end
	return struck
end

function Tools.Give(cast: Cast, victim: Fighter, hit: Types.Hit?): string
	return give(cast, victim, hit)
end

function Tools.Shoot(cast: Cast, shot: FightTypes.Shot)
	Projectiles.shoot(cast, shot)
end

function Tools.Show(cast: Cast, cue: string, data: { [string]: any }?)
	Tell.near(cast.Fighter, { Kind = "Show", Fighter = cast.Fighter.Id, Cast = cast.Id, Cue = cue, Data = data })
end

function Tools.Say(cast: Cast, line: string)
	Tell.near(cast.Fighter, { Kind = "Say", Fighter = cast.Fighter.Id, Line = line })
end

function Tools.Again(cast: Cast): boolean
	local again, pressed = cast.Move.Again, runOf(cast).Pressed
	if not (again and pressed) then
		return false
	end
	-- On the flash means on the flash. Everything else forgives an early press like the input buffer does.
	local early = if cast.Params.OnTheFlash then 0 else EARLY_PRESS_FRAMES
	return pressed >= again.From - early and pressed <= again.To
end

local function begin(run: Run, moveId: string, move: Types.Move)
	local cast = run.Cast
	cast.MoveId, cast.Move, cast.Params = moveId, move, move.Params or {}
	run.StartedAt = math.max(run.Due, run.StartedAt)
	run.Due = run.StartedAt
	run.NextMotion = 1
	run.Reached = {}
	run.Pressed = nil
	run.Broke, run.Longer, run.Recovering = false, 0, false
	protect(run)
end

function Tools.Turn(cast: Cast, moveId: string)
	local run = runOf(cast)
	begin(run, moveId, Casts.moveOf(cast.Fighter, moveId))
	Tell.near(cast.Fighter, {
		Kind = "Turn",
		Fighter = cast.Fighter.Id,
		Cast = cast.Id,
		Move = moveId,
		At = Tell.now(),
		Target = if cast.Target then cast.Target.Id else nil,
	})
end

function Tools.Become(cast: Cast, moveId: string)
	Tools.Turn(cast, moveId)
	Casts.behaviourOf(cast.Fighter, cast.Move.Kind)(cast)
end

function Tools.Finish(cast: Cast)
	finish(runOf(cast), "Done")
	coroutine.yield()
end

Tools.Stop = stop

------------------------------------------------------------------------------------------------
-- For Fight/Moves
------------------------------------------------------------------------------------------------

-- Moves puts these here; they need the lists of behaviours and kits.
Casts.moveOf = nil :: any
Casts.behaviourOf = nil :: any

-- Creates the cast and runs it up to its first wait. `prepare` may still change it (the kit's Starting).
function Casts.start(fighter: Fighter, moveId: string, move: Types.Move, aim: Aim, prepare: (Cast) -> ()): Cast
	lastId += 1
	local now = Fighters.time(fighter)
	local cast: any = {
		Id = lastId,
		Fighter = fighter,
		Began = moveId,
		MoveId = moveId,
		Move = table.clone(move),
		Params = move.Params or {},
		Aim = table.freeze(table.clone(aim)),
		Air = fighter.Humanoid.FloorMaterial == Enum.Material.Air,
		Maid = Trove.new(),
		Landed = {},
		Target = aim.Target,
		Paid = { Health = 0, Eval = 0 },
	}
	for name, tool in Tools :: { [string]: any } do
		cast[name] = tool
	end
	local run: Run = {
		Cast = cast,
		Thread = nil,
		StartedAt = now,
		Due = now,
		Look = flat(aim.Look, flat(fighter.Root.CFrame.LookVector, Vector3.new(0, 0, -1))),
		NextMotion = 1,
		Reached = {},
		Pressed = nil,
		Resuming = false,
		StopAfter = nil,
		Broke = false,
		Longer = 0,
		Recovering = false,
		Over = false,
	}
	runs[cast] = run
	fighter.Cast = cast
	prepare(cast)
	protect(run)
	return cast
end

local function resume(run: Run, ...: any)
	local thread = run.Thread :: thread
	run.Resuming = true
	local ok, problem = coroutine.resume(thread, ...)
	run.Resuming = false
	if not ok then
		local cast = run.Cast
		warn(`[Moves] {cast.Fighter.Character.Id}/{cast.MoveId}: {problem}\n{debug.traceback(thread)}`)
		finish(run, "Done")
	elseif coroutine.status(thread) == "dead" then
		finish(run, "Done")
	elseif run.StopAfter then
		finish(run, run.StopAfter)
	end
end

function Casts.run(cast: Cast, behaviour: FightTypes.Behaviour)
	local run = runOf(cast)
	run.Thread = coroutine.create(behaviour)
	resume(run, cast)
end

-- The second press of its button. True if this cast wants it: then it is used up, early or late.
function Casts.pressAgain(cast: Cast)
	local run = runs[cast]
	if run and not run.Pressed then
		run.Pressed = frameOf(run)
	end
end

function Casts.step(dt: number)
	local due = {}
	for cast, run in runs do
		turnLook(run, dt)
		carry(run)
		if not run.Over and run.Thread and Fighters.time(cast.Fighter) >= run.Due - EPSILON then
			run.Resuming = true
			table.insert(due, run)
		end
	end
	-- Always the same order, or two servers would judge the same fight differently.
	table.sort(due, function(a, b)
		return a.Cast.Id < b.Cast.Id
	end)
	for _, run in due do
		if not run.Over then
			resume(run)
		end
	end
end

return Casts
