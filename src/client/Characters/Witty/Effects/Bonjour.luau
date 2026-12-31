--!strict
-- The pool he goes down into, and how he comes up: behind somebody, or on a fountain of pawns.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local Hands = require("../../../Moves/Hands")
local Paint = require("../Paint")
local Pool = require("../../../Fx/Pool")
local StormPawn = require("../StormPawn")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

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
	local rim = Glow.circle(16, Paint.Green, false, cue.Detail)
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
	Bonjour = bonjour,
	ComeUp = comeUp,
	StormSurf = stormSurf,
}
