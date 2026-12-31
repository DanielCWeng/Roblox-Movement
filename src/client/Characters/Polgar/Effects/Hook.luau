--!strict
--[[
	Her cord: thrown, caught, taut while she hangs on it or is pulled along it, and back on the reel.
	Her own screen knows the place from the press; everybody else hears it from the server (cue Cord) while it is still flying.
	The pose of the swing follows the cord: Poses/Cords.
]]

local Animator = require("../../../Anim/Animator")
local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cord = require("../Cord")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Own = require("../../../Control/Own")
local Punches = require("./Punches")
local RunService = game:GetService("RunService")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local FLAG = Build.rgb(Config.Art.Colors.Flag)
local WIDTH = 0.17
local OUT_FROM = 5 -- the frame it leaves her hand
local WILD = 30 -- studs a cord flies that catches nothing
local FAST = 46 -- studs per second: from here on the air shows on her own screen
local TURNS = 14 -- per second: how quickly the body follows the cord
local FLIES_ON = 7 -- studs over the floor that make the turn in the air worth it
-- Degrees the cord leads (negative: trails) and the second of the pose that belongs to it.
local ANGLES = { { 58, 0 }, { 34, 20 / 60 }, { 8, 32 / 60 }, { -46, 1 } }

local points: { [number]: Vector3 } = {} -- by cast, as the server says it

local function pointOf(cue: Cue): Vector3?
	if cue.Mine then
		return Own.Cast and Own.Cast.Point
	end
	return points[cue.CastId]
end

local function flying(cue: Cue, from: () -> Vector3, to: () -> Vector3, frames: number, slack: number)
	local cord = Cord.new(WIDTH)
	cue.Maid:Add(Hands.draw(cue.Body, frames, function(_, t)
		local hand, goal = from(), to()
		local out = 1 - (1 - t) ^ 2
		cord.Place(hand, hand:Lerp(goal, out), slack * (1 - t), t * 14)
	end, cord.Give))
end

-- Taut from her hand to a place, for as long as the move lasts.
local function taut(cue: Cue, to: () -> Vector3?)
	local cord = Cord.new(WIDTH)
	cue.Maid:Add(cord.Give)
	cue.Maid:Connect(RunService.RenderStepped, function()
		local goal = to()
		if goal then
			cord.Place(Hands.at(cue.Body, "Right"), goal, 0)
		end
	end)
end

local function holds(at: Vector3, from: Vector3)
	local way = from - at
	if way.Magnitude > 1 then
		Fx.squares(CFrame.lookAlong(at, way.Unit), 5, 10, Look.Brass)
		Fx.ring(CFrame.lookAlong(at + way.Unit * 0.3, way.Unit), 3.4, 0.2, Look.Paper)
	end
	Look.sound("CordHolds", at)
end

local function back(body: Body, from: Vector3)
	local cord = Cord.new(WIDTH)
	Timeline.add(0.2, function(t)
		local hand = Hands.at(body, "Right")
		cord.Place(hand, from:Lerp(hand, t * t), 1.8 * (1 - t), -t * 12)
	end, cord.Give)
end

------------------------------------------------------------------------------------------------
-- The throw
------------------------------------------------------------------------------------------------

local function throw(cue: Cue)
	local body = cue.Body
	cue:Wait(OUT_FROM)
	Look.sound("CordOut", body.Root)
	local target = Look.target(cue)
	local ahead = body.Root.Position + body.Root.CFrame.LookVector * WILD + Vector3.new(0, 7, 0)
	flying(cue, function()
		return Hands.at(body, "Right")
	end, function()
		return if target then target.Root.Position else pointOf(cue) or ahead
	end, 60, 1.6)
end

local function cordKnown(cue: Cue)
	points[cue.CastId] = cue.Data.To
end

local function missed(cue: Cue)
	Look.sound("CordMissed", cue.Body.Root)
	local to: Vector3 = cue.Data.To or cue.Body.Root.Position + cue.Body.Root.CFrame.LookVector * WILD
	local hand = Hands.at(cue.Body, "Right")
	local way = to - hand
	back(cue.Body, hand + way.Unit * math.min(way.Magnitude, WILD))
end

------------------------------------------------------------------------------------------------
-- Swinging
------------------------------------------------------------------------------------------------

local function secondFor(angle: number): number
	for i = 2, #ANGLES do
		local a, b = ANGLES[i - 1], ANGLES[i]
		if angle >= b[1] then
			return b[2] + (a[2] - b[2]) * math.clamp((angle - b[1]) / (a[1] - b[1]), 0, 1)
		end
	end
	return 1
end

local function hangs(cue: Cue)
	local body = cue.Body
	local point = pointOf(cue)
	if not point then
		return
	end
	local root = body.Root
	holds(point, root.Position)
	taut(cue, function()
		return point
	end)
	local shown: number?
	cue.Maid:Connect(RunService.PreSimulation, function(dt: number)
		local to = point - root.Position
		local angle = math.deg(math.atan2(to:Dot(Look.flat(root.CFrame.LookVector)), math.max(to.Y, 0.1)))
		local second = secondFor(angle)
		shown = if shown then shown + (second - shown) * (1 - math.exp(-TURNS * dt)) else second
	end)
	Animator.play(body, "HookSwing", "Action", {
		FadeSeconds = 0.1,
		Time = function()
			return shown or 0
		end,
	})
	Look.edges(cue, 0.22)
	local airs = 0
	while true do
		cue:Wait(8)
		local speed = root.AssemblyLinearVelocity.Magnitude
		if cue.Mine and speed > FAST then
			Fx.speedLines(math.clamp((speed - FAST) / 40, 0.15, 0.5), 0.2)
		end
		airs += 1
		if airs % 4 == 1 and speed > FAST * 0.7 then
			Look.sound("Rush", root, { Pitch = 0.7 + speed / 120, Volume = 0.35 })
		end
	end
end

local function letsGo(cue: Cue)
	local body = cue.Body
	local reason = cue.Data.Reason
	points[cue.CastId] = nil
	if Bodies.get(body.Id) ~= body then
		return
	end
	Look.sound("CordLets", body.Root)
	back(body, Hands.at(body, "Right") + body.Root.CFrame.UpVector * 14)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { body.Model.Parent :: Instance }
	local isFree = reason ~= "Hit" and reason ~= "Gone"
	if isFree and not workspace:Raycast(body.Root.Position, Vector3.new(0, -FLIES_ON, 0), params) then
		Animator.play(body, "SwingOff", "Action", { FadeSeconds = 0.12 })
	end
end

------------------------------------------------------------------------------------------------
-- Pulled along it
------------------------------------------------------------------------------------------------

local function toThem(cue: Cue)
	local body, victim = cue.Body, Look.target(cue)
	if not victim then
		return
	end
	local startup = if cue.Move then cue.Move.Startup else 7
	holds(victim.Root.Position, body.Root.Position)
	taut(cue, function()
		return victim.Root.Position
	end)
	if victim.IsLocal then
		-- It has you: there is still time to block or dash.
		Fx.square(Fx.down(Hands.feet(victim) + Vector3.new(0, 0.1, 0)), 6, 0.4, FLAG, { Danger = true })
	end
	cue:Wait(startup)
	Look.sound("Rush", body.Root)
	Look.edges(cue, 0.25)
	if cue.Mine then
		Fx.speedLines(0.5, 0.3)
	end
	for _ = 1, 3 do
		Fx.afterimage(body, Look.Red, 0.16)
		cue:Wait(4)
	end
end

local function zipHits(cue: Cue)
	Punches.cut(cue, { { Up = 0.4, Roll = -14, From = -80, To = 95, Radius = 5.6, Width = 1.5, Seconds = 0.22 } })
end

local function toWall(cue: Cue)
	local point = pointOf(cue)
	if not point then
		return
	end
	holds(point, cue.Body.Root.Position)
	taut(cue, function()
		return point
	end)
	Look.sound("Rush", cue.Body.Root, { Pitch = 1.2, Volume = 0.5 })
	Look.edges(cue, 0.22)
	if cue.Mine then
		Fx.speedLines(0.35, 0.3)
	end
end

local function over(cue: Cue)
	points[cue.CastId] = nil
end

return {
	Hook = throw,
	HookEnd = over,
	HookZipEnd = over,
	HookPullEnd = over,
	Cord = cordKnown,
	CordMissed = missed,
	HookSwing = hangs,
	HookSwingEnd = letsGo,
	HookZip = toThem,
	HookZipHit = zipHits,
	HookPull = toWall,
}
