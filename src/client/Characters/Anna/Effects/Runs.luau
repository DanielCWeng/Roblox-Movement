--!strict
--[[
	Runs: whatever gallops along a line, as the server says it does (server/Characters/Anna/Runs): her own cow, a herd of them, the
	knights, a wave of milk, a cow of the meadow. The server moves none of it frame by frame; it says where, how far and how fast.
]]

local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Props = require("../Props")
local Stable = require("../Cow/Stable")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue
type Run = { Stop: (at: CFrame?) -> () }
type Trotter = Company.Trotter

local DUST_EVERY = 7 -- studs
local HEAD = 5.2 -- studs from her middle to whoever is on her head
local FADES = 0.3 -- seconds a borrowed cow needs to be gone
-- Where the others are, seen from the middle of the herd, in studs. She herself is the seventh.
local HERD = {
	Vector3.new(-3.2, 0, 1.4),
	Vector3.new(3.2, 0, 0.6),
	Vector3.new(-6.2, 0, 3.0),
	Vector3.new(6.2, 0, 3.4),
	Vector3.new(-8.8, 0, 0.8),
	Vector3.new(8.8, 0, 1.6),
}
local KNIGHT_COLORS = { Look.Sky, Look.Pink, Look.Brass, Look.Grass }

local running: { [number]: Run } = {}

local function onFloor(pose: CFrame, height: number?): CFrame
	local floor = Look.floor(pose.Position)
	return CFrame.new(0, (height or floor.Y) - pose.Y, 0) * pose
end

-- Seconds from its own clock: before 0 it waits. draw(gone, t, dt) until it is there or somebody stops it.
local function start(
	data: any,
	draw: (gone: number, t: number, dt: number) -> (),
	over: (at: CFrame?, whole: boolean) -> ()
)
	local id: number = data.Run
	local wait, length, speed = (data.Wait or 0) / 60, data.Length :: number, data.Speed :: number
	local began = os.clock()
	local seconds = wait + length / speed
	local last, dead, ended = began, false, nil :: CFrame?
	local gone = 0
	local stop
	local function finish(at: CFrame?, whole: boolean)
		if not dead then
			dead = true
			running[id] = nil
			over(at, whole)
		end
	end
	stop = Timeline.add(seconds, function()
		if dead then
			return
		end
		local now = os.clock()
		local t = now - began - wait
		gone = math.clamp(t * speed, 0, length)
		draw(gone, t, now - last)
		last = now
	end, function()
		finish(ended, ended == nil)
	end)
	running[id] = {
		Stop = function(at: CFrame?)
			ended = at or (data.From :: CFrame) * CFrame.new(0, 0, -gone)
			stop()
		end,
	}
end

local function dusty(from: CFrame): (gone: number) -> ()
	local last = -DUST_EVERY
	return function(gone: number)
		if gone - last >= DUST_EVERY then
			last = gone
			local at = Look.floor((from * CFrame.new(0, 0, -gone + 2)).Position)
			Fx.dust(at, 2.4)
			Look.turf(at, -from.LookVector, 3)
		end
	end
end

------------------------------------------------------------------------------------------------
-- Cows
------------------------------------------------------------------------------------------------

-- A cow of the herd comes out of the ground dust and goes the same way.
local function borrow(at: CFrame): Trotter
	return Company.trotter(Stable.take(), at)
end

local function goHome(own: Trotter, look: Vector3)
	local from = own.At
	Timeline.add(FADES, function(t)
		local ahead = CFrame.new(0, 0, -7 * t) :: CFrame
		Company.move(own, onFloor(from * ahead) * CFrame.new(0, -4.8 * t * t, 0), 1 / 60, nil)
	end, function()
		Fx.dust(Look.floor(from.Position + look * 5), 3)
		Stable.give(own.Cow)
	end)
end

local function cow(cue: Cue)
	local data = cue.Data
	local from: CFrame = data.From
	local own, isMine, back = nil :: Trotter?, nil :: (() -> boolean)?, nil :: (() -> ())?
	-- In the meadow they are other people's cows.
	if data.Move ~= "Domain" then
		local mine, is, home = Company.lend(cue.Body)
		own, isMine, back = mine, is, home
	end
	local stranger = own == nil
	local it: Trotter = own or borrow(from)
	local start0 = it.At
	local shown = 0
	if own then
		(own :: Company.Company).Load = nil
	end
	local dust = dusty(from)
	Look.sound("Gallop", if data.Move == "Domain" then from.Position else cue.Body.Root)
	start(data, function(gone, _, dt)
		if isMine and not isMine() then
			return
		end
		-- Whoever she carries is where the server last said, a moment ago: she stays behind them, not in them.
		local load = own and (own :: Company.Company).Load
		if load and load.Root.Parent then
			local along = -from:PointToObjectSpace(load.Root.Position).Z - HEAD
			gone = math.clamp(along, shown, gone)
		end
		shown = gone
		local at = from * CFrame.new(0, 0, -gone)
		-- She was somewhere else when the word came: the first few studs bring her onto her line.
		local on = Look.smooth(gone / 9)
		local place = onFloor(
			if stranger then at else start0.Rotation:Lerp(at.Rotation, on) + start0.Position:Lerp(at.Position, on)
		)
		Company.move(it, place, dt, nil)
		dust(gone)
	end, function(at, whole)
		if isMine and not isMine() then
			return
		end
		if stranger then
			goHome(it, from.LookVector)
			return
		end
		if at and not whole then
			-- Somebody stood fast. She sits back on her hooves and thinks less of them.
			Company.act(cue.Body, "M1_3")
		end
		if back then
			back()
		end
	end)
end

local function herd(cue: Cue)
	local data = cue.Data
	local from: CFrame = data.From
	local others: { Trotter } = {}
	local count = if cue.Detail < 0.5 then 4 else #HERD
	for i = 1, count do
		others[i] = borrow(from * CFrame.new(HERD[i]))
	end
	local dust, dust2 = dusty(from * CFrame.new(-5, 0, 0)), dusty(from * CFrame.new(5, 0, 0))
	Look.sound("Stampede", cue.Body.Root)
	start(data, function(gone, t, dt)
		for i, other in others do
			-- Shoulder to shoulder, but nobody has ever seen seven cows in one line.
			local sway = math.sin(t * 5 + i * 2.1)
			local at = from
				* CFrame.new(HERD[i] + Vector3.new(0.3 * sway, 0, 0.8 * math.sin(t * 3 + i)))
				* CFrame.new(0, 0, -gone)
			Company.move(other, onFloor(at), dt, nil)
		end
		dust(gone)
		dust2(gone)
	end, function()
		for _, other in others do
			goHome(other, from.LookVector)
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Knights: out from her in one leap, a turn, and back with their heads down
------------------------------------------------------------------------------------------------

local LEAP = 7 -- studs high
local STRIDE = 5.5 -- studs of one hop on the way back

local function knight(cue: Cue, index: number)
	local data = cue.Data
	local from: CFrame = data.From
	local params: any = if cue.Move then cue.Move.Params else {}
	local out, stand = (params.OutFrames or 14) / 60, (params.StandFrames or 10) / 60
	local middle = from * CFrame.new(0, 0, -(params.Side or 18))
	local model = Look.put(Props.knight(KNIGHT_COLORS[index]))
	local dust = dusty(from)
	local landed = false
	start(data, function(gone, t)
		local at: CFrame
		if t < 0 then
			local since = t + out + stand
			local u = math.clamp(since / out, 0, 1)
			local v = math.clamp((since - out) / stand, 0, 1)
			local place = middle.Position:Lerp(from.Position, Look.out(u) * 0.35 + u * 0.65)
			-- Away from her on the way out, once round on the spot, and it looks at her.
			local turn = CFrame.Angles(0, math.pi * (1 - Look.smooth(v)), 0)
			local paw = if u >= 1 then math.abs(math.sin(v * math.pi * 2)) * 0.5 else 0
			at = onFloor(from.Rotation + place)
				* turn
				* CFrame.new(0, LEAP * math.sin(u * math.pi) + paw, 0)
				* CFrame.Angles(math.rad(-34 * math.cos(u * math.pi) * (1 - v) * (if u < 1 then -1 else 0)), 0, 0)
			if u >= 1 and not landed then
				landed = true
				local floor = Look.floor(from.Position)
				Fx.dust(floor, 4)
				Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), 7, 0.22, KNIGHT_COLORS[index])
				Look.sound("KnightLands", floor)
			end
		else
			local hop = (gone / STRIDE) % 1
			at = onFloor(from * CFrame.new(0, 0, -gone))
				* CFrame.new(0, 1.1 * math.sin(hop * math.pi), 0)
				* CFrame.Angles(math.rad(-22 + 16 * math.cos(hop * math.pi)), 0, 0)
			dust(gone)
		end
		model:PivotTo(at)
	end, function(at)
		local stop = onFloor(at or from * CFrame.new(0, 0, -data.Length))
		Fx.dust(stop.Position, 3)
		-- They tip their heads to each other and are gone, up and small.
		Timeline.add(0.36, function(t)
			model:PivotTo(stop * CFrame.new(0, 3.5 * Look.out(t), 0) * CFrame.Angles(0, t * 7, 0))
			if t > 0.4 then
				model:ScaleTo(math.max(0.02, 1 - (t - 0.4) / 0.6))
			end
		end, function()
			Fx.squares(stop * CFrame.new(0, 5, 0) * CFrame.Angles(math.pi / 2, 0, 0), 5, 14, KNIGHT_COLORS[index])
			model:Destroy()
		end)
	end)
end

-- Where they will come along. Everybody sees it before they come.
local function knights(cue: Cue)
	local data = cue.Data
	local middle: CFrame = data.At
	local params: any = if cue.Move then cue.Move.Params else {}
	local ways: { number } = if cue.Move and cue.Move.Hits then { 0, 90, 180, -90 } else { 90, -90 }
	local seconds = (data.Out + data.Stand + data.Back) / 60
	for i, degrees in ways do
		local side = middle * CFrame.Angles(0, math.rad(degrees), 0)
		local far = (side * CFrame.new(0, 0, -data.Side)).Position
		local near = (side * CFrame.new(0, 0, -(params.Beside or 3.6))).Position
		local floor = Look.floor(middle.Position).Y + 0.12
		Fx.arrow(
			Vector3.new(far.X, floor, far.Z),
			Vector3.new(near.X, floor, near.Z),
			(params.Half or 3) * 1.1,
			seconds,
			KNIGHT_COLORS[i]
		)
	end
	Look.sound("KnightsOut", middle.Position)
	Fx.dust(middle.Position, 4)
end

------------------------------------------------------------------------------------------------
-- Milk
------------------------------------------------------------------------------------------------

local WAVE_PIECES = 11
local WAVE_HIGH = 2.4

local function wave(cue: Cue)
	local data = cue.Data
	local from: CFrame, half: number = data.From, data.Half
	local width = half * 2 / WAVE_PIECES
	local crest, foam, sheet = {}, {}, Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Milk })
	for i = 1, WAVE_PIECES do
		crest[i] = Pool.take("Cylinder", Vector3.one * 0.05, Pool.Away, { Color = Look.Milk })
		foam[i] = Pool.take(
			"Ball",
			Vector3.one * 0.05,
			Pool.Away,
			{ Color = Color3.new(1, 1, 1), Material = Enum.Material.Neon }
		)
	end
	local dropsAt = 0
	Look.sound("Wave", cue.Body.Root)
	start(data, function(gone, t)
		local rise = Look.out(t * 6)
		local left = math.clamp((data.Length - gone) / 9, 0.25, 1)
		local base = onFloor(from * CFrame.new(0, 0, -gone))
		for i, part in crest do
			local x = (i - (WAVE_PIECES + 1) / 2) * width
			local bend = (x / half) ^ 2
			local tall = WAVE_HIGH * rise * left * (1 - 0.35 * bend) * (0.88 + 0.12 * math.sin(t * 14 + i * 1.9))
			part.Size = Vector3.new(width * 1.06, tall * 1.5, tall * 1.5)
			part.CFrame = base * CFrame.new(x, tall * 0.3, bend * 1.6)
			foam[i].Size = Vector3.one * (0.7 + 0.35 * math.sin(t * 19 + i * 2.7)) * rise * left
			foam[i].CFrame = base * CFrame.new(x, tall * 1.02, bend * 1.6 - tall * 0.45)
		end
		local long = math.min(gone, 14)
		sheet.Size = Vector3.new(half * 1.9, 0.14, math.max(0.1, long))
		sheet.CFrame = base * CFrame.new(0, 0.08, long / 2)
		if gone > dropsAt then
			dropsAt += 6
			Look.drops((base * CFrame.new(math.random(-6, 6), 2, 0)).Position, 4, 9, 18)
		end
	end, function(at)
		local stop = onFloor(at or from * CFrame.new(0, 0, -data.Length))
		Look.drops((stop * CFrame.new(-4, 1, 0)).Position, 8, 12, 24)
		Look.drops((stop * CFrame.new(4, 1, 0)).Position, 8, 12, 24)
		Look.sound("Splash", stop.Position)
		Timeline.add(0.35, function(t)
			for i, part in crest do
				local x = (i - (WAVE_PIECES + 1) / 2) * width
				local tall = WAVE_HIGH * 0.3 * (1 - t) + 0.05
				part.Size = Vector3.new(width * 1.06, tall, tall + 3 * t)
				part.CFrame = stop * CFrame.new(x, tall * 0.2, -2 * t)
				foam[i].CFrame = Pool.Away
			end
			sheet.Transparency = t
		end, function()
			Pool.give(sheet)
			for i = 1, WAVE_PIECES do
				Pool.give(crest[i])
				Pool.give(foam[i])
			end
		end)
	end)
end

------------------------------------------------------------------------------------------------

local function run(cue: Cue)
	local look: string = cue.Data.Look
	local index = tonumber(string.match(look, "^Knight(%d)$"))
	if index then
		knight(cue, index)
	elseif look == "Herd" then
		herd(cue)
	elseif look == "Wave" then
		wave(cue)
	else
		cow(cue)
	end
end

-- At: the wall where she met it, looking out of it.
local function hitsWall(cue: Cue)
	local it = running[cue.Data.Run]
	local wall: CFrame = cue.Data.At
	local floor = Look.floor(wall.Position + wall.LookVector)
	Fx.debris(wall.Position, 10, 30)
	Fx.dust(floor, 7)
	Fx.star(wall.Position + wall.LookVector * 0.5, 4, Look.Brass)
	Look.sound("RunWall", wall.Position)
	if it then
		it.Stop()
	end
end

local function stopped(cue: Cue)
	local it = running[cue.Data.Run]
	if it then
		local at: CFrame = cue.Data.At
		local floor = Look.floor(at.Position)
		Fx.dust(floor + at.LookVector * 4, 5)
		Look.turf(floor + at.LookVector * 3, at.LookVector, 8)
		it.Stop(at)
	end
end

-- Somebody jumped a cow. That deserves a line under it.
local function jumped(cue: Cue)
	local victim = cue.Victim
	if victim then
		Fx.squares(
			CFrame.new(victim.Root.Position - Vector3.new(0, 2.6, 0)) * CFrame.Angles(math.pi / 2, 0, 0),
			6,
			16,
			Look.Sky
		)
		Look.sound("Jumped", victim.Root)
	end
end

local effects = {
	Run = run,
	RunWall = hitsWall,
	RunStopped = stopped,
	Jumped = jumped,
	Knights = knights,
}

return effects
