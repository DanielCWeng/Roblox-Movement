--!strict
--[[
	Look: what Anna's effects are made of. Black and white spots, milk, grass, and one ring: the ring of a moo is made of the same
	spots as the cow, so nobody has to ask whose it is. docs/v3/ART.md
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Paper = require("../../Fx/Paper")
local Pool = require("../../Fx/Pool")
local Quality = require("../../Fx/Quality")
local Sounds = require("../../Sound/Sounds")
local Timeline = require("../../Fx/Timeline")

local NEON = Enum.Material.Neon

local Look = {}

Look.Sky = Color3.fromRGB(116, 186, 244)
Look.Pink = Color3.fromRGB(255, 178, 190)
Look.Milk = Color3.fromRGB(252, 250, 242)
Look.Spot = Color3.fromRGB(42, 38, 48)
Look.Grass = Color3.fromRGB(128, 190, 84)
Look.Brass = Color3.fromRGB(250, 204, 104)
Look.Moon = Color3.fromRGB(255, 244, 196)

local random = Random.new()

function Look.smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Look.out(t: number): number
	return 1 - (1 - math.clamp(t, 0, 1)) ^ 3
end

-- Up, a little too far, and back.
function Look.pop(t: number): number
	t = math.clamp(t, 0, 1) - 1
	return 1 + 2.7 * t * t * t + 1.7 * t * t
end

function Look.flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 0.01 then f.Unit else -Vector3.zAxis
end

function Look.floor(at: Vector3): Vector3
	local height = Paper.floor(at + Vector3.new(0, 2, 0), 20)
	return Vector3.new(at.X, height or at.Y, at.Z)
end

function Look.sound(name: string, at: (BasePart | Vector3)?, options: { Pitch: number?, Volume: number? }?)
	Sounds.play(name, at, {
		Character = "Anna",
		Pitch = if options then options.Pitch else nil,
		Volume = if options then options.Volume else nil,
	})
end

--[[
	A moo as one sees it: a ring of black and white pieces that runs out along the floor and stands up as it goes. Every third one is
	a spot. tall: studs, at its highest.
]]
function Look.moo(floor: Vector3, radius: number, seconds: number, tall: number, delay: number?)
	local count = math.clamp(math.floor(36 * Quality.at(floor)), 14, 36)
	local parts: { BasePart } = {}
	for i = 1, count do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 3 == 0 then Look.Spot elseif i % 9 == 1 then Look.Pink else Look.Milk,
			Material = if i % 3 == 0 then Enum.Material.SmoothPlastic else NEON,
		})
	end
	Timeline.add(seconds, function(t)
		local far = 1.5 + (radius - 1.5) * Look.out(t)
		local high = tall * math.sin(math.min(1, t * 1.5) * math.pi * 0.5) * math.clamp((1 - t) * 2.6, 0, 1)
		local wide = far * math.pi * 2 / count * 0.82
		for i, part in parts do
			local own = high * (0.72 + 0.28 * math.sin(i * 2.4 + t * 16)) + 0.05
			part.Size = Vector3.new(wide, own, math.min(0.8, wide * 0.5) * (1 - t * 0.6))
			part.CFrame = CFrame.new(floor)
				* CFrame.Angles(0, i / count * math.pi * 2, 0)
				* CFrame.new(0, own / 2, -far)
				* CFrame.Angles(math.rad(-24), 0, 0)
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end, delay)
end

-- Drops of milk that fly and stay where they fall for a moment.
function Look.drops(at: Vector3, count: number, speed: number, up: number)
	for _ = 1, math.max(2, math.round(count * Quality.at(at))) do
		local angle = random:NextNumber(0, math.pi * 2)
		local size = random:NextNumber(0.16, 0.42)
		Paper.throw({
			At = at,
			Velocity = Vector3.new(math.cos(angle) * speed, up, math.sin(angle) * speed) * random:NextNumber(0.5, 1.1),
			Size = Vector3.new(size, size * 0.7, size),
			Color = Look.Milk,
			Flutter = 0,
			Rest = 0.5,
		})
	end
end

-- Turf: what hooves throw up. way: where they come from.
function Look.turf(at: Vector3, way: Vector3, count: number)
	for i = 1, math.max(1, math.round(count * Quality.at(at))) do
		local side = way:Cross(Vector3.yAxis) * random:NextNumber(-1, 1)
		Paper.throw({
			At = at + Vector3.new(0, 0.3, 0),
			Velocity = (way * random:NextNumber(4, 14) + side * 7 + Vector3.new(0, random:NextNumber(10, 22), 0)),
			Size = Vector3.new(0.3, 0.2, 0.26) * random:NextNumber(0.7, 1.4),
			Color = if i % 3 == 0 then Color3.fromRGB(120, 86, 60) else Look.Grass,
			Flutter = 0.1,
			Rest = 0.4,
		})
	end
end

-- Two short puffs out of a nose.
function Look.snort(from: CFrame)
	for side = -1, 1, 2 do
		local ball = Pool.take("Ball", Vector3.one * 0.1, Pool.Away, { Color = Look.Milk, Transparency = 0.25 })
		Timeline.add(0.42, function(t)
			ball.Size = Vector3.one * (0.3 + 1.1 * Look.out(t))
			ball.Transparency = 0.25 + 0.75 * t
			ball.CFrame = from * CFrame.new(side * (0.35 + 0.9 * t), -0.5 * t, -0.4 - 2.2 * Look.out(t))
		end, function()
			Pool.give(ball)
		end)
	end
end

-- A thin moon out of seven pieces, standing upright across `at`, with its horns up. size: from tip to tip.
function Look.crescent(at: CFrame, size: number, seconds: number, show: (t: number) -> number)
	local parts: { BasePart } = {}
	for i = 1, 9 do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Moon, Material = NEON })
	end
	Timeline.add(seconds, function(t)
		local s = size * show(t)
		for i, part in parts do
			local u = (i - 5) / 4 -- from tip to tip
			local angle = u * 1.25
			local thick = 0.26 * (1 - u * u) + 0.05
			part.Size = Vector3.new(0.2 * s, thick * s, (0.3 - 0.12 * math.abs(u)) * s)
			part.CFrame = at
				* CFrame.new(math.sin(angle) * s * 0.5, (1 - math.cos(angle)) * s * 0.5, 0)
				* CFrame.Angles(0, 0, angle)
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end)
end

function Look.put(model: Model, maid: ClientTypes.Maid?, parent: Instance?): Model
	model:PivotTo(Pool.Away)
	model.Parent = parent or workspace:FindFirstChild("Effects")
	if maid then
		maid:Add(model)
	end
	return model
end

Look.turn = Build.turn

return Look
