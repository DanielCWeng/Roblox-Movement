--!strict
-- Peck, A Mess on the Board, Strut and Victory Lap.

local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Flock = require("../Flock")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Pool = require("../../../Fx/Pool")
local Shout = require("../../../Fx/Shout")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local NEON = Enum.Material.Neon

------------------------------------------------------------------------------------------------
-- Peck
------------------------------------------------------------------------------------------------

local EYES_THEM = 7 -- frame at which it leans back for a look

local function peck(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 13
	cue:Wait(EYES_THEM)
	Fx.star(Hands.limb(body, "Head").Position, 1.6, Look.Orange)
	cue:Wait(startup - EYES_THEM)
	local every: number = move and (move :: any).Every or 6
	for i = 1, 5 do
		-- From the left and from the right of its head: straight ahead its own back would hide them from whoever plays it.
		local side = (i % 2 - 0.5) * 2
		local at = body.Root.CFrame * CFrame.new(side * 1.5, 2 - (i % 3) * 0.5, -1.2)
		Look.beak(at * CFrame.Angles((i % 3) * -0.1, side * 0.26, 0), 5.4, 0.13)
		Look.sound("PeckOne", body.Root, { Pitch = 0.92 + i * 0.07 })
		if i % 2 == 1 then
			Look.feathers(body.Root.CFrame * CFrame.Angles(0, math.pi, 0), 2, 8)
		end
		cue:Wait(every)
	end
end

local function pecked(cue: Cue)
	Fx.star(cue.At.Position, 1.9, Look.Orange)
	Fx.streaks(cue.At, 3, 3.4, Look.Pale)
end

------------------------------------------------------------------------------------------------
-- A Mess on the Board. The floor says exactly how far it goes: a rim of toast squares, crumbs inside
------------------------------------------------------------------------------------------------

local RIM, PIECES, SLICES = 20, 34, 5
local ROLLS = 0.5 -- seconds until the crumbs lie still: as ArmSeconds
local LEAVES = 0.4

local function messStarts(cue: Cue)
	local body = cue.Body
	for i = 0, 2 do -- it shakes itself, and more comes out of it each time
		cue:Wait(5)
		local side = if i % 2 == 0 then 1 else -1
		Look.feathers(body.Root.CFrame * CFrame.Angles(0, side * 1.4, 0), 3, 11)
		Look.crumbs(body.Root.Position, 3 + i * 2, 9)
	end
end

type Bit = { Part: BasePart, At: CFrame, Up: number, Delay: number }

local function mess(cue: Cue)
	local radius: number, seconds: number = cue.Data.Radius, cue.Data.Seconds
	local middle = (cue.Data.At :: CFrame).Position
	local floor = Paper.floor(middle + Vector3.new(0, 2, 0), 8) or middle.Y
	local at = CFrame.new(middle.X, floor, middle.Z)
	local from = cue.Body.Root.Position
	Look.sound("CrumbsFall", middle)
	local random = Random.new(14)
	local bits: { Bit } = {}
	local function lay(kind: Pool.Kind, size: Vector3, place: CFrame, color: Color3, glows: boolean?)
		local part = Pool.take(kind, size, Pool.Away, { Color = color, Material = if glows then NEON else nil })
		table.insert(
			bits,
			{ Part = part, At = at * place, Up = random:NextNumber(2.5, 6), Delay = random:NextNumber(0, 0.14) }
		)
	end
	local detail = math.max(0.5, cue.Detail)
	for i = 1, RIM do
		local color = if i % 2 == 0 then Look.Orange else Look.Crumb
		local place = CFrame.Angles(0, i / RIM * math.pi * 2, 0) * CFrame.new(0, 0.06, -radius)
		lay("Block", Vector3.new(radius * 0.17, 0.1, 0.34), place, color, i % 2 == 0)
	end
	for i = 1, math.ceil(PIECES * detail) do
		local far = math.sqrt(random:NextNumber(0.02, 0.92)) * radius
		local size = random:NextNumber(0.24, 0.62)
		local place = CFrame.Angles(0, i * 2.4, 0) * CFrame.new(0, size * 0.36, -far)
		local color = if i % 3 == 0 then Look.Crust else Look.Crumb
		lay("Block", Vector3.new(size, size * 0.72, size * 0.9), place * CFrame.Angles(0, i, 0), color)
	end
	for i = 1, SLICES do
		-- Whole slices: a crust, the soft part on it.
		local place = CFrame.Angles(0, i * 1.9, 0)
			* CFrame.new(0, 0.12, -radius * (0.3 + 0.12 * i))
			* CFrame.Angles(0, i, 0)
		lay("Block", Vector3.new(1.7, 0.2, 1.5), place, Look.Crust)
		lay("Block", Vector3.new(1.4, 0.24, 1.2), place, Look.Crumb)
	end
	for i = 1, math.ceil(10 * detail) do
		local place = CFrame.Angles(0, i * 2.1, 0) * CFrame.new(0, 0.04, -radius * (i % 5 + 1) / 6)
		lay(
			"Block",
			Vector3.new(0.3, 0.05, 1.1),
			place * CFrame.Angles(0, i * 1.3, 0),
			if i % 2 == 0 then Look.Grey else Look.Pale
		)
	end
	local hop = Vector3.new(from.X, floor + 1, from.Z)
	-- Not in the cue's maid and not by its body's clock: the bread lies there long after the move is over, and
	-- the clock of somebody who has left no longer runs.
	local stop: (() -> ())?
	stop = Timeline.add(seconds, function(t)
		if stop and not cue.Body.Model.Parent then
			stop() -- whoever dropped it has left
			return
		end
		local now = t * seconds
		for _, bit in bits do
			local u = math.clamp((now - bit.Delay) / (ROLLS - 0.14), 0, 1)
			if u >= 1 and now < seconds - LEAVES then
				bit.Part.CFrame = bit.At
				continue
			end
			local sinks = math.max(0, now - seconds + LEAVES) / LEAVES
			local place = hop:Lerp(bit.At.Position, 1 - (1 - u) ^ 2)
				+ Vector3.new(0, bit.Up * 4 * u * (1 - u) - sinks * 0.8, 0)
			bit.Part.CFrame = CFrame.new(place) * bit.At.Rotation * CFrame.Angles((1 - u) * 9, 0, (1 - u) * 7)
		end
	end, function()
		for _, bit in bits do
			Pool.give(bit.Part)
		end
	end)
end

local function slip(cue: Cue)
	local victim = Bodies.get(cue.Data.Victim)
	if not victim then
		return
	end
	local floor = Hands.feet(victim)
	Look.sound("Slips", victim.Root)
	Look.crumbs(floor + Vector3.new(0, 0.5, 0), 14, 13)
	Fx.streaks(CFrame.lookAlong(floor + Vector3.new(0, 0.4, 0), victim.Root.CFrame.LookVector), 5, 5, Look.Crumb)
	Shout.word(Shout.beside(victim.Root.Position, 3.4, 2.6), "IT IS BREAD", { Height = 1.2, Color = Look.Crumb })
end

------------------------------------------------------------------------------------------------
-- Strut: a print of three toes for every step, and a light on its chest while nothing can touch it
------------------------------------------------------------------------------------------------

local STEP = 8 -- frames
local TOES = { -0.5, 0, 0.5 }

local function footprint(body: ClientTypes.Body, side: number, color: Color3)
	local floor = Hands.feet(body)
	local height = Paper.floor(floor + Vector3.new(0, 1, 0), 5)
	if not height then
		return
	end
	local way = Look.flat(body.Root.CFrame.LookVector)
	local at = CFrame.lookAlong(Vector3.new(floor.X, height + 0.06, floor.Z), way) * CFrame.new(side * 0.7, 0, 0)
	for _, turn in TOES do
		local toe = at * CFrame.Angles(0, -turn, 0)
		Fx.arrow(toe.Position, (toe * CFrame.new(0, 0, -1.5)).Position, 0.17, 0.5, color)
	end
end

local function strut(cue: Cue)
	local body, move = cue.Body, cue.Move
	local frames = if move then move.Startup + move.Active else 50
	local color = if body.Model:GetAttribute("Awake") == true then Look.Orange else Look.Pale
	cue:Wait(6)
	Fx.star(body.Root.Position + body.Root.CFrame.LookVector * 1.4 + Vector3.new(0, 0.5, 0), 2.6, Look.Pale)
	local side = 1
	for _ = 1, math.floor((frames - 6) / STEP) do
		footprint(body, side, color)
		Look.sound("Step", body.Root, { Pitch = if side > 0 then 1 else 1.12 })
		side = -side
		cue:Wait(STEP)
	end
end

local function argumentWon(cue: Cue)
	local body = cue.Body
	local at = Hands.limb(body, "Head").Position + Vector3.new(0, 1, 0)
	Look.sound("ArgumentWon", body.Root)
	Look.feathers(CFrame.lookAlong(at, Vector3.yAxis), 10, 17)
	Look.crumbs(at, 8, 12)
	Fx.ring(Fx.down(Hands.feet(body) + Vector3.new(0, 0.3, 0)), 9, 0.3, Look.Orange)
end

------------------------------------------------------------------------------------------------
-- Victory Lap: the same, with two rows of friends who do it exactly as it does
------------------------------------------------------------------------------------------------

local ROWS, IN_ROW = 2, 6
local GAP = 7 -- frames one is behind the other
local FRIEND = 1.15
local ARRIVE, LEAVE = 10, 14

local function victoryLap(cue: Cue)
	local body, move = cue.Body, cue.Move
	local frames = if move then move.Startup + move.Active + move.Recovery else 71
	local flock = Flock.new(ROWS * IN_ROW, FRIEND, if cue.Detail < 0.6 then "Plain" else "Fine")
	local way: { CFrame } = {}
	cue.Maid:Add(Hands.draw(body, frames + LEAVE, function(frame)
		local now = math.floor(frame)
		local flat = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector))
		for f = #way + 1, now + 1 do
			way[f] = flat
		end
		local hidden = Doubles.isCovered(body)
		for i = 1, flock.Count do
			local row, back = (i - 1) % ROWS, math.floor((i - 1) / ROWS) + 1
			local seen = way[math.max(1, now + 1 - back * GAP)]
			-- Those who are not on the way yet stand behind its first place.
			local late = math.max(0, back * GAP - now) / GAP * 1.6
			local step = frame / STEP * math.pi + back * 0.6
			local comes = math.max(0, 1 - frame / ARRIVE)
			local goes = math.clamp((frame - frames) / LEAVE, 0, 1)
			local high = (comes + goes) ^ 1.5 * 7
			local at = seen
				* CFrame.new((row - 0.5) * 3.4 * (1 + goes), Flock.Stands * FRIEND + high, 2.4 + late + comes * 5)
				* CFrame.Angles(0.18 + 0.1 * math.sin(step * 2), 0.12 * math.sin(step), 0.16 * math.sin(step))
			if hidden then
				flock.Hide(i)
			else
				flock.Put(i, at, if high > 0.4 then Flock.flap(frame / 60, i) else nil, -0.2)
			end
		end
		flock.Show()
	end, flock.Give))
	strut(cue)
	cue:Wait(LEAVE)
end

return {
	Peck = peck,
	PeckHit = pecked,
	Mess = messStarts,
	Slip = slip,
	Strut = strut,
	ArgumentWon = argumentWon,
	VictoryLap = victoryLap,
	MessLies = mess,
}
