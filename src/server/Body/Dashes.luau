--!strict
--[[
	Dashes: side, back, front and chase dash as the server sees them: whether, how long, who can't be hit meanwhile, and the
	strike at the end of a front dash. Owner: CORE_FEEL. The body itself is moved by its owner (Control/Predict) or, for
	dummies, by Puppets. The rules are in docs/v3/FEEL.md, section 3.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local DashChoice = require("@game/ReplicatedStorage/Shared/Core/DashChoice")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Ground = require("./Ground")
local Guard = require("@game/ReplicatedStorage/Shared/Core/Guard")
local History = require("./History")
local MoveBudget = require("./MoveBudget")
local Moves = require("../Fight/Moves")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")
local Puppets = require("./Puppets")
local Rules = require("../Fight/Rules")
local SoftTarget = require("@game/ReplicatedStorage/Shared/Core/SoftTarget")
local Statuses = require("../Fight/Statuses")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter
type Running = { Kind: string, At: number, Direction: Vector3, Seq: number? } -- At: own time

local Feel = Config.Feel
local FPS = Feel.FPS
local PATH_CONE = 40 -- a target this far off the path of a front dash is in its way
local LENIENCE = 1.15 -- the client saw the runner a little earlier than we do

local Dashes = {}

local running: { [Fighter]: Running } = setmetatable({}, { __mode = "k" }) :: any
local inAir: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any -- dashes since leaving the ground

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

function Dashes.isDashing(fighter: Fighter): boolean
	return running[fighter] ~= nil
end

function Dashes.stop(fighter: Fighter)
	running[fighter] = nil
	Puppets.stop(fighter)
end

-- Hit in the middle of it: the dash is over, also the strike it would have ended with.
function Dashes.caught(fighter: Fighter)
	if running[fighter] then
		Dashes.stop(fighter)
	end
end

local function startCooldown(fighter: Fighter, key: string, seconds: number)
	if fighter.Training.NoCooldowns then
		return
	end
	seconds /= Rules.CooldownRate
	Cooldowns.start(fighter.Cooldowns, key, Fighters.time(fighter), seconds)
	Tell.vitals(fighter, { Kind = "Cooldown", Move = key, EndsAt = Tell.now() + seconds, Seconds = seconds })
end

local function candidates(fighter: Fighter, range: number, runnersOnly: boolean?): { SoftTarget.Candidate }
	local here = fighter.Root.Position
	local list = {}
	for _, other in Fighters.near(fighter.Arena, here, range) do
		if other ~= fighter and Fighters.canHurt(fighter, other) then
			local way = flat(History.seenBy(fighter, other).Position - here)
			local away = flat(other.Root.AssemblyLinearVelocity)
			if not runnersOnly or away:Dot(way) > Feel.Dash.Chase.RunnerSpeed * way.Magnitude / LENIENCE then
				table.insert(list, { Id = other.Id, X = way.X, Z = way.Z })
			end
		end
	end
	return list
end

-- May a dash replace what the fighter does now? Own wind-ups can be cancelled early by a side or back dash.
local function free(fighter: Fighter, kind: string): (boolean, string?)
	local ok, reason = FighterState.canAct(fighter.State, Fighters.time(fighter))
	if not ok then
		return false, if reason == "Hitstop" then "Hitstop" else "Stunned"
	elseif running[fighter] then
		return false, "Busy"
	elseif fighter.Cast and not Moves.mayCancel(fighter, "Dash") then
		local early = fighter.Cast:Frame() <= Feel.Dash.CancelStartupFrames
		if not (early and (kind == "Side" or kind == "Back")) then
			return false, "Busy"
		end
	end
	return true, nil
end

type Choice = { Kind: string?, Direction: Vector3, Meant: string }

-- Which dash a press would be now. Kind is nil if that one isn't ready.
function Dashes.choose(fighter: Fighter, aim: FightTypes.Aim): Choice
	local now = Fighters.time(fighter)
	local look = flat(aim.Look)
	look = if look.Magnitude > 0.01 then look.Unit else flat(fighter.Root.CFrame.LookVector)
	local chase = Feel.Dash.Chase
	local runner = SoftTarget.inCone(
		candidates(fighter, chase.Range * LENIENCE, true),
		look.X,
		look.Z,
		chase.Range * LENIENCE,
		chase.ConeDegrees * LENIENCE
	)
	local kind, x, z, meant = DashChoice.choose({
		StickX = aim.Move.X,
		StickZ = aim.Move.Z,
		LookX = look.X,
		LookZ = look.Z,
		SideReady = Cooldowns.isReady(fighter.Cooldowns, "Dash", now),
		FrontReady = Cooldowns.isReady(fighter.Cooldowns, "FrontDash", now),
		ChaseReady = Cooldowns.isReady(fighter.Cooldowns, "ChaseDash", now),
		Runner = runner ~= nil,
	})
	return { Kind = kind, Direction = Vector3.new(x, 0, z), Meant = meant }
end

function Dashes.press(fighter: Fighter, aim: FightTypes.Aim, seq: number?): (boolean, string?)
	local choice = Dashes.choose(fighter, aim)
	local kind = choice.Kind
	local ok, reason = free(fighter, kind or choice.Meant)
	if not ok then
		return false, reason
	elseif not kind then
		return false, "Cooldown"
	end
	local airborne = Ground.isAirborne(fighter)
	if airborne and (inAir[fighter] or 0) >= Feel.Dash.PerJump then
		return false, "Airborne"
	end
	local allowed, why = Statuses.act(fighter, "Dash")
	if not allowed then
		return false, why
	end
	if airborne then
		inAir[fighter] = (inAir[fighter] or 0) + 1
	end
	Moves.interrupt(fighter, "Dash")
	Dashes.start(fighter, kind, choice.Direction, seq)
	startCooldown(fighter, DashChoice.cooldown(kind), Feel.Dash[kind].Cooldown)
	return true, nil
end

-- Starts a dash without asking for a cooldown: the press above, and the clock escape.
function Dashes.start(fighter: Fighter, kind: string, direction: Vector3, seq: number?)
	local dash = Feel.Dash[kind]
	local now = Fighters.time(fighter)
	Guard.endBlock(fighter.Guard, now, Feel.Block)
	Fighters.endProtection(fighter)
	FighterState.clearIFrames(fighter.State, "WakeUp")
	running[fighter] = { Kind = kind, At = now, Direction = direction, Seq = seq }
	local safe = dash.IFrames
	if safe then
		FighterState.addIFrames(
			fighter.State,
			now + (safe.From - 1) / FPS,
			now + safe.To / FPS,
			kind .. "Dash",
			true,
			now
		)
	end
	local path = Paths.dash(kind, dash, Feel.Dash.SteerDegreesPerSecond[kind], Feel.Dash.SteerUntil)
	MoveBudget.allow(fighter, path.Reach)
	Puppets.play(fighter, path, direction)
	Tell.near(fighter, { Kind = "Dash", Fighter = fighter.Id, Dash = kind, Direction = direction, At = Tell.now() })
end

-- The front dash has arrived, or run out: strike. The dasher is judged where they are, the target where they saw it.
local function strikeWhenThere(fighter: Fighter, dash: Running, frame: number)
	local front = Feel.Dash.Front
	if frame < front.MinFrames then
		return
	end
	local reach = front.StopShort + front.ReachSlack
	local ahead = flat(fighter.Root.CFrame.LookVector)
	local met = SoftTarget.inCone(candidates(fighter, reach + 6), ahead.X, ahead.Z, reach, PATH_CONE)
	if met or frame > front.Frames then
		running[fighter] = nil
		fighter.Aim.Target = met and Fighters.get(met.Id) or fighter.Aim.Target
		Puppets.stop(fighter)
		fighter.Memory.KeepSeq = dash.Seq
		Moves.start(fighter, "DashStrike", fighter.Aim)
	end
end

function Dashes.step()
	for fighter, dash in running do
		local now = Fighters.time(fighter)
		local frame = (now - dash.At) * FPS + 1
		if dash.Kind == "Front" then
			strikeWhenThere(fighter, dash, frame)
		elseif frame > Feel.Dash[dash.Kind].Frames then
			running[fighter] = nil
		end
	end
	for fighter in inAir do
		if not running[fighter] and not Ground.isAirborne(fighter) then
			inAir[fighter] = nil
		end
	end
end

return Dashes
