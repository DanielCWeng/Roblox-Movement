--!strict
-- The pawns: called with a horn, on somebody's ankles, or underneath him as a fountain. And the pool he goes down into.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local Hands = require("../../../Moves/Hands")
local Paint = require("../Paint")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")
local StormPawn = require("../StormPawn")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local random = Random.new()

------------------------------------------------------------------------------------------------
-- The horn
------------------------------------------------------------------------------------------------

local WEDGE = 9 -- studs in front of him where they come up

local function pawnStorm(cue: Cue)
	local body = cue.Body
	local contact = if cue.Move then cue.Move.Startup else 16
	local horn = Pieces.piece("Pawn", 1.7, { Color = Paint.Bone, Trim = Paint.Leaf, Detail = 0.5 })
	horn.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(horn)
	cue.Maid:Add(Hands.draw(body, contact + 13, function(frame)
		local head = Hands.limb(body, "Head").CFrame
		local blown = if frame > contact then 1 + 0.16 * math.abs(math.sin((frame - contact) * 0.9)) else 1
		-- His mouth on the pawn's head; the foot is the bell.
		local mouth = head * CFrame.new(0, -0.28, -0.62) * CFrame.Angles(math.rad(12), 0, 0)
		horn:PivotTo(
			if frame < 4 or frame > contact + 10
				then Pool.Away
				else mouth * CFrame.new(0, 0, -1.55 * blown) * CFrame.Angles(math.pi / 2, 0, 0)
		)
	end))
	local look = Paint.flat(body.Root.CFrame.LookVector)
	local feet = Hands.feet(body)
	cue:Wait(6)
	cue.Maid:Add(Fx.square(CFrame.lookAlong(feet + look * WEDGE / 2, look), 7, (contact - 6) / 60, Paint.Green, {
		Depth = WEDGE,
	}))
	cue:Wait(contact - 6)
	local mouth = Hands.limb(body, "Head").CFrame * CFrame.new(0, -0.2, -2.4)
	for i = 0, 2 do
		Fx.ring(CFrame.lookAlong(mouth.Position + look * i * 1.8, look), 3.5 + i * 2, 0.18 + 0.05 * i, Paint.Green)
	end
	Fx.dust(feet + look * 3, 4)
end

------------------------------------------------------------------------------------------------
-- One of them
------------------------------------------------------------------------------------------------

local LEAP = 0.32 -- seconds of a jump at an ankle
local STEP = 1.5 -- radians per stud

local function stormPawn(cue: Cue)
	local height = cue.Data.Height or 2.4
	local pawn = StormPawn.new(height, cue.Detail)
	cue.Maid:Add(pawn.Model)
	local age, walked, last = 0, random:NextNumber(0, 6), cue.At.Position
	local leapt, salutes, hurt = -1, false, 0
	local own = random:NextNumber(0.92, 1.08)
	Fx.squares(CFrame.lookAlong(cue.At.Position, Vector3.yAxis), 3, 7, Paint.Green)
	cue.Data.Said(function(name: string)
		if name == "PawnJump" then
			leapt = age
			Sounds.play("PawnJump", cue.At.Position, { Character = "Witty" })
		elseif name == "PawnSalute" then
			salutes, leapt = true, -1
		else
			hurt = age
		end
	end)
	cue.Data.Each(function(at: CFrame, dt: number)
		age += dt
		local moved = (at.Position - last) * Vector3.new(1, 0, 1)
		last = at.Position
		walked += moved.Magnitude * STEP * own
		local speed = if dt > 0 then moved.Magnitude / dt else 0
		local running = math.clamp(speed / 10, 0, 1)
		local born = Paint.over(age / 0.22)
		local feet = at * CFrame.new(0, (math.min(1, born) - 1) * height, 0)
		if leapt >= 0 then
			local u = (age - leapt) / LEAP
			if u < 1 then
				pawn:Pose(feet, { Hop = math.sin(u * math.pi) * 2.4, Pitch = 30 - 70 * u, Swing = 0.7 * (0.5 - u) })
			else
				-- Holding on, shaking with effort.
				local shake = math.sin(age * 34 + walked)
				pawn:Pose(feet * CFrame.new(0, 0.5, 0), {
					Pitch = -24 + 3 * shake,
					Roll = 7 * shake,
					Swing = 0.25 * shake,
				})
			end
			return
		end
		local flinch = math.max(0, 1 - (age - hurt) * 5) * (if hurt > 0 then 1 else 0)
		pawn:Pose(feet, {
			Step = walked,
			Reach = 0.55 * running,
			Hop = math.abs(math.sin(walked)) * 0.4 * running,
			Pitch = if salutes then -16 * math.abs(math.sin(age * 9)) else -13 * running,
			Roll = 9 * math.sin(walked) * running + 20 * flinch,
			Swing = 0.35 * math.cos(walked * 2) * running,
		})
	end)
end

local function stormPawnEnd(cue: Cue)
	local reason = cue.Data.Reason
	local at = cue.At.Position + Vector3.new(0, 1.2, 0)
	if reason == "Home" or reason == "Time" then
		Fx.squares(CFrame.lookAlong(at, Vector3.yAxis), 3, 6, Paint.Green)
		return
	end
	-- One good hit and it is paper.
	Fx.squares(CFrame.lookAlong(at, Vector3.yAxis), 7, 13, Paint.Bone)
	Fx.star(at, 2, Paint.Green)
	Sounds.play("PawnPops", at, { Character = "Witty" })
end

------------------------------------------------------------------------------------------------
-- The pool
------------------------------------------------------------------------------------------------

local POOL = 2.7
local SINKS, HIDDEN = 3, 7 -- frames: the pool opens; from here on he isn't there

local function lights(count: number): { BasePart }
	local parts = {}
	for i = 1, count do
		parts[i] = Pool.take("Cylinder", Vector3.new(0.05, 1, 1), Pool.Away, {
			Color = if i == 1 then Paint.Leaf elseif i == 2 then Paint.Night else Paint.Window,
			Material = Enum.Material.Neon,
		})
	end
	return parts
end

local function lay(part: BasePart, at: Vector3, up: number, radius: number, fade: number)
	part.Size = Vector3.new(0.05, math.max(0.05, radius * 2), math.max(0.05, radius * 2))
	part.CFrame = CFrame.new(at + Vector3.new(0, up, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	part.Transparency = fade
end

-- Under the light there is nothing to see of him but the antennae: other storeys have ceilings.
local function vanish(cue: Cue): (boolean) -> ()
	local limbs: { BasePart } = {}
	for _, part in cue.Body.Model:GetDescendants() do
		if part:IsA("BasePart") and not part:FindFirstAncestor("Antenna") then
			table.insert(limbs, part)
		end
	end
	local gone = false
	local function set(hide: boolean)
		gone = hide
		for _, part in limbs do
			part.LocalTransparencyModifier = if hide then 1 else 0
		end
	end
	cue.Maid:Add(function()
		if gone then
			set(false)
		end
	end)
	return set
end

local function bonjour(cue: Cue)
	local body = cue.Body
	local parts = lights(3)
	local rim = Glow.circle(16, Paint.Green)
	local set = vanish(cue)
	local frames = if cue.Move then cue.Move.Startup + cue.Move.Active + cue.Move.Recovery else 86
	local last, isUnder = body.Root.Position, false
	local function close(at: Vector3)
		Timeline.add(0.25, function(t)
			local radius = POOL * (1 - t)
			lay(parts[1], at, 0.05, radius, 0.1)
			lay(parts[2], at, 0.07, radius * 0.8, 0.25)
			lay(parts[3], at, 0.09, 0, 1)
			rim.Place(CFrame.new(at), radius, 0.25, 0.1)
		end, function()
			for _, part in parts do
				Pool.give(part)
			end
			rim.Release()
		end)
	end
	local floor = Hands.feet(body)
	cue.Maid:Add(Hands.draw(body, frames, function(frame)
		if frame >= HIDDEN then
			isUnder = true
			set(true)
		end
		floor = Glow.floor(body.Root.Position)
		local radius = POOL * Paint.over((frame - SINKS + 2) / 6)
		local ripple = (frame % 24) / 24
		lay(parts[1], floor, 0.05, radius, 0.1)
		lay(parts[2], floor, 0.07, radius * 0.8, 0.25)
		lay(parts[3], floor, 0.09, radius * 0.75 * ripple, 0.35 + 0.65 * ripple)
		rim.Place(CFrame.new(floor) * CFrame.Angles(0, frame * 0.05, 0), radius, 0.28, 0.05)
		local now = body.Root.Position
		if isUnder and (now - last).Magnitude > 3 then
			Fx.squares(CFrame.lookAlong(floor + Vector3.new(0, 0.3, 0), Vector3.yAxis), 2, 6, Paint.Green)
			last = now
		end
	end, function()
		close(floor)
	end))
	if cue.Mine then
		-- What he hears down there.
		Fx.tint("Pool", { TintColor = Color3.fromRGB(196, 255, 204), Brightness = -0.04 }, 0.15)
		cue.Maid:Add(function()
			Fx.tint("Pool", nil, 0.12)
		end)
	end
end

local function comeUp(cue: Cue)
	local feet = Glow.floor(cue.Body.Root.Position)
	Glow.cropCircle(feet, 2.6, 0.7)
	Fx.squares(CFrame.lookAlong(feet, Vector3.yAxis), 10, 15, Paint.Green)
	Fx.ring(Fx.down(feet + Vector3.new(0, 0.3, 0)), 8, 0.24, Paint.Green)
end

------------------------------------------------------------------------------------------------
-- Up on their shoulders
------------------------------------------------------------------------------------------------

local CARRIERS = 6

local function stormSurf(cue: Cue)
	local body = cue.Body
	local move = cue.Move
	local contact = if move then move.Startup else 8
	local whole = if move then move.Startup + move.Active + move.Recovery else 30
	local pawns: { StormPawn.StormPawn } = {}
	for i = 1, CARRIERS do
		pawns[i] = StormPawn.new(2.2, cue.Detail)
	end
	local scattered: { { From: Vector3, Way: Vector3 } } = {}
	Hands.draw(body, whole + 16, function(frame)
		local base = body.Root.CFrame * CFrame.new(0, -3.2, 0)
		for i, pawn in pawns do
			local angle = i / CARRIERS * math.pi * 2
			if frame <= whole then
				-- A pile that keeps climbing over itself so that he stays on top.
				local rise = Paint.over(frame / contact)
				local round = CFrame.Angles(0, angle + frame * 0.08, 0)
				local at = base * round * CFrame.new(0, -2.1 * rise + (if i % 2 == 0 then 0.5 else 0), -1.2)
				pawn:Pose(at, { Step = frame * 0.9 + i, Reach = 0.4, Roll = 10 * math.sin(frame * 0.5 + i) })
			else
				if not scattered[i] then
					local from = body.Root.Position - Vector3.new(0, 2.6, 0)
					scattered[i] = {
						From = from,
						Way = CFrame.Angles(0, angle, 0) * Vector3.new(0, 0, -6),
					}
				end
				local t = (frame - whole) / 16
				local one = scattered[i]
				local at = one.From + one.Way * t + Vector3.new(0, 5 * t * (1 - t) - 1.2 * t, 0)
				pawn:Pose(CFrame.lookAlong(at, one.Way.Unit), { Pitch = -300 * t, Squash = 1 })
				pawn:Fade(t * t)
			end
		end
	end, function()
		for _, pawn in pawns do
			pawn.Model:Destroy()
		end
	end)
	local feet = Glow.floor(body.Root.Position)
	Glow.cropCircle(feet, 3, 0.8)
	cue:Wait(contact)
	Glow.whump(feet, 6)
	for i = 0, 1 do
		Fx.ring(Fx.down(feet + Vector3.new(0, 0.4 + i, 0)), 20 - 6 * i, 0.28 + 0.06 * i, Paint.Green)
	end
	Fx.squares(CFrame.lookAlong(feet, Vector3.yAxis), 26, 24, Paint.Green)
	Fx.dust(feet, 7)
end

return {
	PawnStorm = pawnStorm,
	StormPawn = stormPawn,
	StormPawnEnd = stormPawnEnd,
	Bonjour = bonjour,
	ComeUp = comeUp,
	StormSurf = stormSurf,
}
