--!strict
--[[
	Look: what the sisters' effects are made of. Hers is sound: rows and rings of upright bars, like the ones on a mixer. The
	big one's is cards, ours, with a chess piece on them. Whatever they do together has a bit of both. docs/v3/ART.md
]]

local Players = game:GetService("Players")

local ClientTypes = require("../../ClientTypes")
local Pool = require("../../Fx/Pool")
local Quality = require("../../Fx/Quality")
local Sounds = require("../../Sound/Sounds")
local Timeline = require("../../Fx/Timeline")

export type RingOptions = {
	High: number?, -- of a bar, studs
	Count: number?,
	Color: Color3?, -- one colour instead of the two in turns
	Delay: number?,
	Fades: boolean?, -- false: full height until the end
}

local NEON = Enum.Material.Neon

local Look = {}

Look.Pink = Color3.fromRGB(238, 84, 150)
Look.Teal = Color3.fromRGB(38, 186, 176)
Look.Ink = Color3.fromRGB(38, 24, 56)
Look.Paper = Color3.fromRGB(250, 246, 240)
Look.Brass = Color3.fromRGB(226, 178, 96)
Look.Of = { Younger = Look.Pink, Elder = Look.Teal } :: { [string]: Color3 }

function Look.smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Look.out(t: number): number
	return 1 - (1 - math.clamp(t, 0, 1)) ^ 3
end

function Look.flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 0.01 then f.Unit else -Vector3.zAxis
end

-- Seconds to the server and back.
function Look.ping(): number
	local ok, seconds = pcall(function()
		return Players.LocalPlayer:GetNetworkPing()
	end)
	return if ok and type(seconds) == "number" then math.clamp(seconds, 0, 0.6) else 0
end

function Look.sound(name: string, at: (BasePart | Vector3)?, options: { Pitch: number?, Volume: number? }?)
	Sounds.play(name, at, {
		Character = "Botez",
		Pitch = if options then options.Pitch else nil,
		Volume = if options then options.Volume else nil,
	})
end

-- How high the i-th bar stands at this moment, 0.35 to 1. Sound has no straight lines.
function Look.level(i: number, t: number): number
	return 0.68 + 0.32 * math.sin(i * 2.4 + t * 21) * math.cos(i * 1.3 - t * 9)
end

--[[
	A ring of bars on the floor that runs from one radius to another. radius: the same for the same t, or two numbers for a
	ring that starts fast. Returns a function that ends it.
]]
function Look.ring(
	floor: Vector3,
	from: number,
	to: number,
	seconds: number,
	options: RingOptions?,
	path: ((t: number) -> number)?
): () -> ()
	local o: RingOptions = options or {}
	local high = o.High or 1.4
	local count = math.clamp(math.floor((o.Count or 24) * Quality.at(floor)), 10, 48)
	local parts: { BasePart } = {}
	for i = 1, count do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = o.Color or (if i % 2 == 0 then Look.Pink else Look.Teal),
			Material = NEON,
		})
	end
	return Timeline.add(seconds, function(t)
		local radius = from + (to - from) * (if path then path(t) else Look.out(t))
		local left = if o.Fades == false then 1 else math.clamp((1 - t) * 2.2, 0, 1)
		local wide = math.clamp(radius * math.pi * 2 / count * 0.5, 0.12, 1.2)
		for i, part in parts do
			local tall = math.max(0.06, high * left * Look.level(i, t))
			part.Size = Vector3.new(wide, tall, math.min(0.35, wide * 0.6))
			part.CFrame = CFrame.new(floor)
				* CFrame.Angles(0, i / count * math.pi * 2, 0)
				* CFrame.new(0, tall / 2, -radius)
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end, o.Delay)
end

-- A line between two places, there at once and gone at once: the way somebody took without going it.
function Look.line(from: Vector3, to: Vector3, width: number, seconds: number, color: Color3)
	local way = to - from
	if way.Magnitude < 0.2 then
		return
	end
	local part = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = color, Material = NEON })
	Timeline.add(seconds, function(t)
		local wide = math.max(0.02, width * (1 - t))
		part.Size = Vector3.new(wide, wide, way.Magnitude)
		part.CFrame = CFrame.lookAlong((from + to) / 2, way.Unit)
	end, function()
		Pool.give(part)
	end)
end

-- Whoever opens somewhere else: upright bars where a body stood or stands, as tall as she is, gone in a blink.
function Look.column(floor: Vector3, color: Color3, seconds: number?)
	local parts: { BasePart } = {}
	for i = 1, 7 do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 3 == 0 then Look.Paper else color,
			Material = NEON,
		})
	end
	Timeline.add(seconds or 0.26, function(t)
		for i, part in parts do
			local angle = i / #parts * math.pi * 2
			local tall = 5.6 * Look.level(i, 0) * (1 - t) ^ 1.6 + 0.05
			part.Size = Vector3.new(0.26 * (1 - t) + 0.03, tall, 0.26 * (1 - t) + 0.03)
			part.CFrame = CFrame.new(floor)
				* CFrame.Angles(0, angle + t, 0)
				* CFrame.new(0, tall / 2 + t * 2, -1.1 - t * 0.9)
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end)
end

-- A model that belongs to an effect: out of sight until somebody moves it.
function Look.put(model: Model, maid: ClientTypes.Maid?, parent: Instance?): Model
	model:PivotTo(Pool.Away)
	model.Parent = parent or workspace:FindFirstChild("Effects")
	if maid then
		maid:Add(model)
	end
	return model
end

return Look
