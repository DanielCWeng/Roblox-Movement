--!strict
--[[
	Glow: light as the ship makes it: circles on the grass, a beam from above, a dome that goes whump. Parts from the Pool;
	whoever makes one releases it.
]]

local Fx = require("../../Fx/Fx")
local Paint = require("./Paint")
local Paper = require("../../Fx/Paper")
local Pool = require("../../Fx/Pool")
local Quality = require("../../Fx/Quality")
local Timeline = require("../../Fx/Timeline")

local NEON = Enum.Material.Neon
local UPRIGHT = CFrame.Angles(0, 0, math.pi / 2)
local SKY = 70 -- studs a beam is long
local LEAST = 7 -- pieces that still make a ring
local SIMPLE_UNDER = 0.55 -- detail: from here on the grass keeps one ring, not the whole figure

export type Circle = { Place: (at: CFrame, radius: number, wide: number, fade: number) -> (), Release: () -> () }
export type Beam = { Place: (floor: Vector3, radius: number, fade: number) -> (), Release: () -> () }

local Glow = {}

local function releaser(parts: { BasePart }): () -> ()
	local isOver = false
	return function()
		if not isOver then
			isOver = true
			for _, part in parts do
				Pool.give(part)
			end
		end
	end
end

-- The place on the floor under a point; the point itself where there is none.
function Glow.floor(at: Vector3): Vector3
	local height = Paper.floor(at, 30)
	return Vector3.new(at.X, height or at.Y, at.Z)
end

-- A flat ring of so many short pieces, fewer where there is little room (detail: Quality.at, cue.Detail). dashed leaves every
-- second one shorter, as a spinning mark wants it.
function Glow.circle(most: number, color: Color3, dashed: boolean?, detail: number?): Circle
	local parts = {}
	local count = math.clamp(math.ceil(most * (detail or 1)), math.min(LEAST, most), most)
	for i = 1, count do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = color, Material = NEON })
	end
	return {
		Place = function(at, radius, wide, fade)
			local long = 2 * math.max(radius, 0.05) * math.tan(math.pi / count) + wide * 0.4
			for i, part in parts do
				part.Size = Vector3.new(long * (if dashed and i % 2 == 0 then 0.45 else 1), 0.06, math.max(wide, 0.02))
				part.CFrame = at * CFrame.Angles(0, i / count * math.pi * 2, 0) * CFrame.new(0, 0.08, -radius)
				part.Transparency = fade
			end
		end,
		Release = releaser(parts),
	}
end

-- Green light straight down: three shells, a bright heart, and rings that climb inside it.
function Glow.beam(detail: number): Beam
	local shells, rings = {}, {}
	local parts = {}
	local function take(color: Color3): BasePart
		local part = Pool.take("Cylinder", Vector3.one, Pool.Away, { Color = color, Material = NEON })
		table.insert(parts, part)
		return part
	end
	for i = 1, 3 do
		shells[i] = take(if i == 1 then Paint.Window else Paint.Green)
	end
	for i = 1, math.ceil(5 * detail) do
		rings[i] = take(Paint.Window)
	end
	local born = os.clock()
	return {
		Place = function(floor, radius, fade)
			for i, shell in shells do
				local wide = radius * 2 * (0.28 + 0.36 * (i - 1))
				shell.Size = Vector3.new(SKY, wide, wide)
				shell.CFrame = CFrame.new(floor + Vector3.new(0, SKY / 2, 0)) * UPRIGHT
				shell.Transparency = 1 - (1 - fade) * (0.42 - 0.13 * (i - 1))
			end
			for i, ring in rings do
				local u = ((os.clock() - born) * 0.7 + i / #rings) % 1
				ring.Size = Vector3.new(0.14, radius * 2.08, radius * 2.08)
				ring.CFrame = CFrame.new(floor + Vector3.new(0, u * 16, 0)) * UPRIGHT
				ring.Transparency = 1 - (1 - fade) * 0.5 * (1 - u)
			end
		end,
		Release = releaser(parts),
	}
end

-- A soft green explosion: a dome that is there at once, breathes out and goes; a circle runs over the floor.
function Glow.whump(at: Vector3, radius: number, color: Color3?)
	local floor = Glow.floor(at)
	local dome = Pool.take("Ball", Vector3.one, Pool.Away, { Color = color or Paint.Green, Material = NEON })
	local heart = Pool.take("Ball", Vector3.one, Pool.Away, { Color = Paint.Bone, Material = NEON })
	local circle = Glow.circle(20, Paint.Window, false, Quality.at(at))
	Timeline.add(0.42, function(t)
		local out = 1 - (1 - t) ^ 4
		dome.Size = Vector3.one * radius * 2 * (0.45 + 0.55 * out)
		dome.CFrame = CFrame.new(floor)
		dome.Transparency = 0.25 + 0.75 * t ^ 0.8
		heart.Size = Vector3.one * radius * 0.8 * math.max(0.02, 1 - t * 2.2)
		heart.CFrame = CFrame.new(floor + Vector3.new(0, radius * 0.25, 0))
		heart.Transparency = math.min(1, 0.15 + t * 2)
		circle.Place(CFrame.new(floor), radius * (0.5 + 0.85 * out), 1.1 * (1 - t), 0.1 + 0.9 * t * t)
	end, function()
		Pool.give(dome)
		Pool.give(heart)
		circle.Release()
	end)
end

--[[
	What a beam leaves in the grass: rings and four small discs, as if somebody very careful had been there with a rope.
	Fades after `seconds`.
]]
function Glow.cropCircle(at: Vector3, radius: number, seconds: number)
	local floor = CFrame.new(Glow.floor(at))
	local detail = Quality.at(at)
	if detail == 0 then
		return
	end
	local outer = Glow.circle(16, Paint.Green, false, detail)
	local inner = if detail < SIMPLE_UNDER then nil else Glow.circle(10, Paint.Green, true, detail)
	local dots = {}
	for i = 1, if inner then 4 else 0 do
		dots[i] = Pool.take("Cylinder", Vector3.new(0.06, 1, 1), Pool.Away, { Color = Paint.Green, Material = NEON })
	end
	Timeline.add(seconds, function(t)
		local grown = math.min(1, t * seconds / 0.12)
		local fade = 0.15 + 0.85 * math.clamp((t - 0.45) / 0.55, 0, 1)
		outer.Place(floor, radius * grown, radius * 0.1, fade)
		if inner then
			inner.Place(floor * CFrame.Angles(0, t, 0), radius * 0.55 * grown, radius * 0.08, fade)
		end
		for i, dot in dots do
			local wide = radius * 0.3 * grown
			dot.Size = Vector3.new(0.06, wide, wide)
			dot.CFrame = floor
				* CFrame.Angles(0, i * math.pi / 2 + 0.4, 0)
				* CFrame.new(0, 0.07, -radius * 1.22)
				* UPRIGHT
			dot.Transparency = fade
		end
	end, function()
		outer.Release()
		if inner then
			inner.Release()
		end
		for _, dot in dots do
			Pool.give(dot)
		end
	end)
end

-- A knight that has gone off: everything a gambit leaves in the air and in the grass.
function Glow.explode(at: Vector3, radius: number)
	Glow.whump(at, radius)
	Glow.cropCircle(at, radius * 0.7, 1.3)
	local up = CFrame.lookAlong(at + Vector3.new(0, 1.5, 0), Vector3.yAxis)
	Fx.squares(up, 16, 22, Paint.Green)
	Fx.streaks(up, 7, 9, Paint.Green)
	Fx.dust(at, 5)
end

return Glow
