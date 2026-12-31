--!strict
--[[
	Cat: the study's cat, as large as a house from down here. It sleeps on the notebooks in the south. When somebody slams a
	table it goes straight up, comes down with a tail like a brush and stares at the town until it is bored.
	Every ten minutes it walks past above; then only its tail hangs into the picture and the notebooks are empty.
]]

local Backdrop = require("./Backdrop")
local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Build = require("../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")

local Cat = {}

local WAKES = Config.Place.Shaken.WakesCat
local FUR, TIP = "Ebony+", "Ivory"
local AWAY = CFrame.new(0, 5000, 0)

local WALK = { EverySeconds = 600, Lasts = 22, Links = 14, Link = 24, Width = 26, Leaves = 2.5 }

-- Its bed: on top of the notebooks, looking at the town. Studs from the middle of the room.
local BED = CFrame.new(Vector3.new(-84, 29, 350) * Backdrop.Scale) * CFrame.Angles(0, math.rad(-13), 0)
-- Seconds: hears it, is in the air, stares, gets bored, sleeps again.
local HEARS, FLIES, STARES, CALMS = 0.22, 0.95, 5, 2.4
local JUMP = 62 -- studs. For a cat of this size that is a metre.
local TAIL = 9 -- links

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

------------------------------------------------------------------------------------------------
-- The walk
------------------------------------------------------------------------------------------------

-- A tail that hangs into the picture from above, sways and is pulled up again.
local function walking(parent: Instance): (number, CFrame) -> ()
	local bench = Bench.new(parent, CFrame.identity, 1)
	local parts: { BasePart } = {}
	for i = 1, WALK.Links do
		parts[i] = bench:ball((WALK.Width - i * 0.7) * Backdrop.Scale, AWAY, if i > WALK.Links - 3 then TIP else FUR, {
			Drawn = true,
			Shadow = false,
			Material = Enum.Material.Fabric,
		})
	end
	local away = true
	return function(now, origin)
		local since = now % WALK.EverySeconds
		if since > WALK.Lasts then
			if not away then
				away = true
				for _, part in parts do
					part.CFrame = AWAY
				end
			end
			return
		end
		away = false
		local t = since / WALK.Lasts
		local down = math.sin(t * math.pi) ^ 0.5
		local at = Vector3.new(-60 + t * 160, 470 + (1 - down) * 340, -300) * Backdrop.Scale
		local lean = 0
		for i, part in parts do
			lean += math.sin(now * 1.5 - i * 0.42) * 0.09
			at += Vector3.new(math.sin(lean), -math.cos(lean), 0) * WALK.Link * 0.8 * Backdrop.Scale
			part.CFrame = origin * CFrame.new(at)
		end
	end
end

------------------------------------------------------------------------------------------------
-- The nap
------------------------------------------------------------------------------------------------

-- What it does, each from 0 to 1. Up: studs above the bed. Awake: head and eyes. Puff: every hair. Stiff: legs straight.
type Mood = { Up: number, Awake: number, Puff: number, Stiff: number }

local function moodAt(since: number): Mood
	local t = since - HEARS
	if t < 0 or t > FLIES + STARES + CALMS then
		return { Up = 0, Awake = 0, Puff = 0, Stiff = 0 }
	end
	local u = math.clamp(t / FLIES, 0, 1)
	local bored = smooth((t - FLIES - STARES) / CALMS)
	local landed = t - FLIES
	-- Four stiff legs that give a little when they are down again.
	local gives = if landed > 0 then math.exp(-landed * 7) * math.cos(landed * 18) * 0.5 else 0
	return {
		Up = JUMP * 4 * u * (1 - u),
		Awake = smooth(t / 0.06) * (1 - bored),
		Puff = smooth(t / 0.1) * (1 - smooth((landed - 1.5) / 3)),
		Stiff = math.clamp(smooth(t / 0.12) * (1 - bored) - gives, 0, 1),
	}
end

local function napping(parent: Instance): (number, CFrame, number) -> ()
	local folder = Instance.new("Model")
	folder.Name = "Cat"
	folder.Parent = parent
	local function part(shape: Build.Shape, x: number, y: number, z: number, paint: string, glows: boolean?): BasePart
		local one = Build.part(shape, Vector3.new(x, y, z), AWAY, Paint.color(paint), {
			Material = if glows then Enum.Material.SmoothPlastic else Enum.Material.Fabric,
			Anchored = true,
			Shadow = false,
		})
		one.Parent = folder
		return one
	end
	local chest, back = part("Ball", 40, 34, 44, FUR), part("Ball", 46, 38, 56, FUR)
	local bib, head = part("Ball", 22, 24, 12, TIP), part("Ball", 32, 27, 27, FUR)
	local muzzle, nose = part("Ball", 15, 9, 10, TIP), part("Ball", 3.4, 2.4, 2.4, "Flag")
	local sides = {}
	for side = -1, 1, 2 do
		table.insert(sides, {
			Side = side,
			Ear = part("Wedge", 4, 13, 11, FUR),
			Eye = part("Ball", 9.5, 9.5, 4, "Brass+", true),
			Pupil = part("Ball", 4, 7, 2, "Ebony--", true),
			Front = part("Block", 8, 22, 8, FUR),
			Paw = part("Ball", 11, 7, 14, TIP),
			Rear = part("Block", 9, 20, 10, FUR),
			Whiskers = part("Block", 22, 0.5, 0.5, "Ivory"),
		})
	end
	local tail: { BasePart } = {}
	for i = 1, TAIL do
		tail[i] = part("Ball", 11, 11, 11, if i > TAIL - 2 then TIP else FUR)
	end

	return function(now, origin, since)
		local mood = moodAt(since)
		-- For its walk it gets up and goes down behind the notebooks.
		local phase = now % WALK.EverySeconds
		local gone = math.max(
			smooth((phase - WALK.EverySeconds + WALK.Leaves) / WALK.Leaves),
			1 - smooth((phase - WALK.Lasts) / WALK.Leaves)
		)
		if gone >= 1 then
			folder:PivotTo(AWAY)
			for _, one in folder:GetChildren() do
				(one :: BasePart).CFrame = AWAY
			end
			return
		end
		local breath = math.sin(now * 1.5) * (1 - mood.Awake)
		local legs = 5 + 17 * mood.Stiff
		local at = origin * BED * CFrame.new(0, mood.Up - 62 * gone, 74 * math.sqrt(gone))
		local arch = mood.Puff * 9
		local shiver = math.sin(now * 55) * 0.35 * mood.Puff
		chest.CFrame = at * CFrame.new(shiver, legs + 11, -16)
		back.CFrame = at
			* CFrame.new(shiver, legs + 13 + arch + breath * 0.8, 15)
			* CFrame.Angles(math.rad(-10) * mood.Puff, 0, 0)
		bib.CFrame = at * CFrame.new(shiver, legs + 9, -35)
		-- Asleep the head lies on the paws, a little to one side. Awake it is up, and tilts: who was that?
		local tilt = mood.Awake * (0.16 * math.sin(now * 0.9) * (1 - mood.Puff)) + 0.2 * (1 - mood.Awake)
		local face = at
			* CFrame.new(-5 * (1 - mood.Awake), 14 + (legs + 17) * mood.Awake, -38 - 2 * mood.Awake)
			* CFrame.Angles(math.rad(-7) * mood.Awake, 0, tilt)
		head.CFrame = face
		muzzle.CFrame = face * CFrame.new(0, -5.5, -11)
		nose.CFrame = face * CFrame.new(0, -2.6, -15.6)
		-- A twitch of one ear every few seconds, for those who look long enough.
		local twitch = math.max(0, math.sin(now * 0.8)) ^ 40 * math.sin(now * 40) * 0.3
		for _, one in sides do
			local side = one.Side
			one.Ear.CFrame = face
				* CFrame.new(side * 9.5, 14 + 2 * mood.Awake, 0)
				* CFrame.Angles(0, math.rad(90) * side, math.rad(8) * side + (if side > 0 then twitch else 0))
			local open = math.max(0.08, mood.Awake)
			one.Eye.Size = Vector3.new(9.5 + 1.5 * mood.Puff, (9.5 + 1.5 * mood.Puff) * open, 4)
			one.Eye.CFrame = face * CFrame.new(side * 7.4, 2.6, -11.6) * CFrame.Angles(0, math.rad(-16) * side, 0)
			one.Eye.Color = if mood.Awake > 0.1 then Paint.color("Brass+") else Paint.color("Ink++")
			-- Large in the first fright, then narrow: it has decided whose fault it was.
			local wide = 2 + 5 * mood.Puff
			one.Pupil.Size = Vector3.new(wide, 7.6, 2) * math.max(0.01, mood.Awake)
			one.Pupil.CFrame = one.Eye.CFrame * CFrame.new(0, 0, -1.5)
			one.Whiskers.CFrame = face * CFrame.new(side * 15, -5, -11) * CFrame.Angles(0, 0, math.rad(-6) * side)
			local spread = side * (13 + 5 * mood.Up / JUMP)
			one.Front.Size = Vector3.new(8, legs + 6, 8)
			one.Front.CFrame = at * CFrame.new(spread, (legs + 6) / 2, -28 - 6 * mood.Up / JUMP)
			one.Paw.CFrame = at * CFrame.new(spread, 3.4, -34 - 6 * mood.Up / JUMP)
			one.Rear.Size = Vector3.new(9, legs + 6, 10)
			one.Rear.CFrame = at * CFrame.new(side * 15, (legs + 6) / 2, 28 + 6 * mood.Up / JUMP)
		end
		-- The tail lies around it, or stands up like a chimney brush.
		for i, link in tail do
			local share = i / TAIL
			local around = math.rad(100 - 115 * share)
			local lies = Vector3.new(34 * math.sin(around + 0.5), 6, 6 + 40 * math.cos(around) * 0.9)
			local stands = Vector3.new(math.sin(now * 3 + i * 0.5) * 2.5 * share, legs + 18 + i * 9, 40 + 5 * share)
			link.Size = Vector3.one * (11 + 10 * mood.Puff)
			link.CFrame = at * CFrame.new(lies:Lerp(stands, mood.Stiff))
		end
	end
end

-- Returns the step (time of the server, middle of the room) and what to call when a table was slammed, with its reach.
function Cat.new(parent: Instance): ((number, CFrame) -> (), (number) -> ())
	local walk, nap = walking(parent), napping(parent)
	local frightened = -math.huge
	return function(now, origin)
		walk(now, origin)
		nap(now, origin, os.clock() - frightened)
	end, function(reach)
		if reach >= WAKES and os.clock() - frightened > HEARS + FLIES + STARES / 2 then
			frightened = os.clock()
		end
	end
end

return Cat
