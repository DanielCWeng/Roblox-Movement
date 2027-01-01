--!strict
--[[
	LessonKing: the lone king of a lesson. He hops to where the next move needs him, like a piece that is being moved: always in
	the picture of whoever it is for, at the right distance. Then he does what shows what the move is good for.
	Numbers: Config.Game.Tutorial.King.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Driver = require("../Sparring/Driver")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Health = require("../Fight/Health")
local LessonPlan = require("@game/ReplicatedStorage/Shared/Core/LessonPlan")
local Push = require("../Body/Push")
local Puppets = require("../Body/Puppets")
local Ragdoll = require("../Body/Ragdoll")

type Fighter = FightTypes.Fighter

export type King = {
	Fighter: Fighter,
	Middle: Vector3, -- of the board
	For: Fighter, -- whoever it is about: the learner, or the double
	Step: LessonPlan.Step,
	OffSince: number?, -- he isn't where he should be
	HopUntil: number,
	HitAt: number,
	StrikeAt: number, -- the next one that comes by itself
	SeenAt: number?, -- the move of this step has been used on him
	RunUntil: number,
}

local RULES = Config.Game.Tutorial.King
local HEAL_BELOW = Config.Game.Tutorial.HealBelow
local ROOM = Config.Place.DuelBoards.Size / 2 - 6 -- from the middle of the board
local HOP_SECONDS = 0.55 -- in the air, and a breath
local LIE_SECONDS = 0.9 -- of a knockdown one may look at; then he gets up for the next
local TURNS = { 0, 30, -30, 60, -60, 90, -90, 135, -135, 180 } -- degrees out of the picture, if there is no room in it
local CLOSE = 5 -- studs: a run ends here
local SEEN_SECONDS = 0.35 -- until he acts on what has been done

local LessonKing = {}

local flat = Driver.flat

function LessonKing.new(arena: string, middle: Vector3, at: CFrame, who: Fighter, step: LessonPlan.Step): King
	return {
		Fighter = Fighters.spawn({ Character = "Dummy", Name = Config.Practice.KingName, At = at, Arena = arena }),
		Middle = middle,
		For = who,
		Step = step,
		OffSince = nil,
		HopUntil = 0,
		HitAt = -math.huge,
		StrikeAt = math.huge,
		SeenAt = nil,
		RunUntil = 0,
	}
end

-- The nearest place to it where he may stand.
local function onBoard(king: King, at: Vector3): Vector3
	local away = at - king.Middle
	return king.Middle + Vector3.new(math.clamp(away.X, -ROOM, ROOM), away.Y, math.clamp(away.Z, -ROOM, ROOM))
end

-- Where somebody looks along the floor.
local function lookOf(who: Fighter): Vector3
	local look = flat(who.Aim.Look)
	return if look.Magnitude > 0.05 then look.Unit else flat(who.Root.CFrame.LookVector).Unit
end

-- In front of them, or as near to it as the board has room.
local function goalOf(king: King): Vector3
	local feet, look = Fighters.feet(king.For).Position, lookOf(king.For)
	for _, degrees in TURNS do
		local wanted = feet + CFrame.Angles(0, math.rad(degrees), 0) * look * king.Step.Studs
		local at = onBoard(king, wanted)
		if (at - wanted).Magnitude <= RULES.OffStuds then
			return at
		end
	end
	return king.Middle
end

function LessonKing.order(king: King, who: Fighter, step: LessonPlan.Step)
	local now = os.clock()
	Driver.hold(king.Fighter, "Block", false)
	Driver.walk(king.Fighter, Vector3.zero)
	king.For, king.Step = who, step
	king.OffSince = now - RULES.AfterSeconds -- at once, if he has to
	king.StrikeAt, king.SeenAt, king.RunUntil = now + RULES.StrikeEverySeconds, nil, 0
end

function LessonKing.hit(king: King)
	king.HitAt = os.clock()
end

local function isReady(king: King, now: number): boolean
	local fighter = king.Fighter
	if fighter.Cast or now < king.HopUntil then
		return false
	elseif FighterState.isRagdolled(fighter.State, Fighters.time(fighter)) then
		if now - king.HitAt >= LIE_SECONDS then
			Ragdoll.stop(fighter)
		end
		return false
	end
	return Driver.isFree(fighter)
end

local function hop(king: King, goal: Vector3, now: number)
	local fighter = king.Fighter
	local way = flat(goal - fighter.Root.Position)
	Driver.hold(fighter, "Block", false)
	king.OffSince, king.HopUntil = nil, now + HOP_SECONDS
	if way.Magnitude > 0.5 then
		Push.launch(fighter, way.Unit, { Distance = way.Magnitude, Height = RULES.HopHeight }, 0)
	end
end

-- Too near, too far, or out of the picture; and nobody is in the middle of a move.
local function isOff(king: King): boolean
	local who = king.For
	local way = flat(king.Fighter.Root.Position - who.Root.Position)
	if math.abs(way.Magnitude - king.Step.Studs) > RULES.OffStuds then
		return true
	end
	local angle = math.deg(math.acos(math.clamp(way.Unit:Dot(lookOf(who)), -1, 1)))
	return angle > RULES.OffDegrees and flat(goalOf(king) - king.Fighter.Root.Position).Magnitude > RULES.OffStuds
end

local function strike(king: King, now: number, every: number)
	king.StrikeAt = now + every
	Driver.press(king.Fighter, "M1")
end

-- Is the learner waiting for a blow: with a guard, a counter, or in a move that walks through it?
local function isAskedFor(king: King): boolean
	local who, cast = king.For, king.For.Cast
	return who.Guard.blocking or (cast ~= nil and cast.MoveId == king.Step.Move and cast:Frame() > cast.Move.Startup)
end

local does: { [string]: (King, now: number) -> () } = {
	Stand = function() end,
	Block = function(king)
		-- His guard never gets tired here: what is taught is that this move goes past it.
		king.Fighter.Guard.meter = 0
		Driver.hold(king.Fighter, "Block", true)
	end,
	Strike = function(king, now)
		local away = flat(king.For.Root.Position - king.Fighter.Root.Position).Magnitude
		if away <= RULES.StrikeStuds and (now >= king.StrikeAt or isAskedFor(king)) then
			strike(king, now, RULES.StrikeEverySeconds)
		end
	end,
	Away = function() end, -- it is only about where he looks
	Wait = function() end, -- he stays where he is, and somebody walks up to him
	Run = function(king, now)
		if king.SeenAt and now - king.SeenAt > SEEN_SECONDS and not king.For.Cast then
			king.SeenAt, king.RunUntil = nil, now + RULES.RunSeconds
		end
		local way = flat(king.For.Root.Position - king.Fighter.Root.Position)
		local runs = now < king.RunUntil and way.Magnitude > CLOSE
		Driver.walk(king.Fighter, if runs then way.Unit else Vector3.zero)
	end,
	Busy = function(king, now)
		if king.SeenAt and now >= king.StrikeAt then
			strike(king, now, RULES.BusyEverySeconds)
		end
	end,
}

local function look(king: King, dt: number)
	local fighter = king.Fighter
	local away = king.For.Root.Position - fighter.Root.Position
	local point = fighter.Root.Position + (if king.Step.King == "Away" then -away else away)
	Driver.aim(fighter, point, king.For)
	Driver.watch(fighter, point, dt)
end

-- About 60 times a second.
function LessonKing.step(king: King, dt: number)
	local fighter, now = king.Fighter, os.clock()
	local state = fighter.State
	if state.hp < state.maxHp * HEAL_BELOW then
		Health.heal(fighter, state.maxHp)
	end
	local cast = king.For.Cast
	if cast and cast.MoveId == king.Step.Move and not king.SeenAt then
		king.SeenAt = now
		king.StrikeAt = if king.Step.King == "Busy" then now + SEEN_SECONDS else king.StrikeAt
	end
	if not cast or king.Step.Counts == "Counter" then
		look(king, dt) -- not while somebody is on their way round him
	end
	if not isReady(king, now) then
		return
	elseif
		king.Step.King ~= "Wait"
		and now >= king.RunUntil
		and isOff(king)
		and not cast
		and king.For.Humanoid.FloorMaterial ~= Enum.Material.Air
	then
		king.OffSince = king.OffSince or now
		if now - (king.OffSince :: number) >= RULES.AfterSeconds then
			hop(king, goalOf(king), now)
			return
		end
	else
		king.OffSince = nil
	end
	does[king.Step.King](king, now)
end

-- Where he stands for it, and ready for what comes.
function LessonKing.isThere(king: King): boolean
	return isReady(king, os.clock()) and not isOff(king)
end

function LessonKing.turn(king: King)
	Puppets.face(king.Fighter, flat(king.For.Root.Position - king.Fighter.Root.Position))
end

return LessonKing
