--!strict
--[[
	Look: the strokes the Pigeon's effects are made of. Feathers that stand in a fan where a wing went by, crumbs, and an orange
	point where the beak was. Feathers sail, crumbs jump. docs/v3/ART.md
]]

local ClientTypes = require("../../ClientTypes")
local Own = require("../../Control/Own")
local Paper = require("../../Fx/Paper")
local Pool = require("../../Fx/Pool")
local Sounds = require("../../Sound/Sounds")
local Quality = require("../../Fx/Quality")
local Timeline = require("../../Fx/Timeline")

local NEON = Enum.Material.Neon
local QUILL = 13 -- degrees of a fan for each feather in it
local MOST_QUILLS = 26

local random = Random.new()

local Look = {}

Look.Grey = Color3.fromRGB(112, 128, 160)
Look.Pale = Color3.fromRGB(226, 232, 246)
Look.Ink = Color3.fromRGB(42, 46, 60)
Look.Orange = Color3.fromRGB(255, 138, 48)
Look.Crumb = Color3.fromRGB(244, 208, 140)
Look.Crust = Color3.fromRGB(198, 126, 58)
Look.Green = Color3.fromRGB(76, 186, 146)
Look.Purple = Color3.fromRGB(162, 104, 190)
Look.Paper = Color3.fromRGB(250, 244, 230)

local FEATHERS = { Look.Grey, Look.Pale, Look.Pale, Look.Grey, Look.Ink }
local BREAD = { Look.Crumb, Look.Crumb, Look.Crust }

function Look.flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 0.01 then f.Unit else -Vector3.zAxis
end

--[[
	The feathers a wing leaves in the air. at: the middle of the turn, its y the axis; the fan opens towards -z. from, to: degrees
	round the axis, 0 = straight ahead, to the left of it positive. They stand up one after the other and thin out.
]]
function Look.fan(
	at: CFrame,
	radius: number,
	from: number,
	to: number,
	long: number,
	seconds: number,
	color: Color3?,
	delay: number?,
	hidden: (() -> boolean)? -- while a scene shows them in its own way
)
	local detail = Quality.at(at.Position)
	if detail == 0 then
		return
	end
	local count = math.clamp(math.ceil(math.abs(to - from) / QUILL * detail), 4, MOST_QUILLS)
	local parts: { BasePart } = {}
	for i = 1, count do
		local isEdge = i % 3 == 0
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if isEdge then color or Look.Grey else Look.Pale,
			Material = if (isEdge and color) or i % 3 == 1 then NEON else nil, -- all of them bright would be one white sheet
		})
	end
	local wide = math.rad(math.abs(to - from)) * radius / count * 0.56
	Timeline.add(seconds, function(t)
		local head = if hidden and hidden() then 0 else math.min(1, t * 3.4)
		for i, part in parts do
			local share = (i - 0.5) / count
			local age = (head - share) + math.max(0, t - 0.3)
			if share > head then
				part.CFrame = Pool.Away
				continue
			end
			local left = 1 - math.clamp((t - 0.3 - share * 0.25) / 0.45, 0, 1)
			if left <= 0.02 then
				part.CFrame = Pool.Away
				continue
			end
			local length = long * (0.7 + 0.3 * math.sin(share * math.pi)) * (0.55 + 0.45 * math.min(1, age * 6))
			part.Size = Vector3.new(wide * left, 0.06, length)
			part.CFrame = at
				* CFrame.Angles(0, math.rad(from + (to - from) * share), 0)
				* CFrame.new(0, -0.5 * (1 - left), -radius + length / 2)
				* CFrame.Angles(0.12, 0, math.rad(24))
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end, delay)
end

-- Loose feathers. They fly along at.LookVector and take their time coming down.
function Look.feathers(at: CFrame, count: number, speed: number)
	local detail = Quality.at(at.Position, count < 6)
	local floor = Paper.floor(at.Position)
	for i = 1, math.ceil(count * detail) do
		local long = random:NextNumber(0.5, 1.05)
		local way = at.LookVector * random:NextNumber(0.3, 1) + random:NextUnitVector() * 0.7
		Paper.throw({
			At = at.Position + random:NextUnitVector() * 0.4,
			Velocity = way * speed + Vector3.new(0, speed * random:NextNumber(0.2, 0.7), 0),
			Size = Vector3.new(long * 0.26, 0.035, long),
			Color = FEATHERS[i % #FEATHERS + 1],
			Flutter = 0.95,
			Floor = floor,
		})
	end
end

-- Bread, small.
function Look.crumbs(at: Vector3, count: number, speed: number, way: Vector3?)
	local detail = Quality.at(at, count < 6)
	local floor = Paper.floor(at)
	for i = 1, math.ceil(count * detail) do
		local size = random:NextNumber(0.12, 0.34)
		local side = random:NextUnitVector()
		Paper.throw({
			At = at,
			Velocity = (Vector3.new(side.X, random:NextNumber(0.5, 1.2), side.Z) + (way or Vector3.zero)) * speed,
			Size = Vector3.new(size, size * 0.8, size),
			Color = BREAD[i % #BREAD + 1],
			Flutter = 0.1,
			Floor = floor,
		})
	end
end

-- Where a beak was a moment ago: a long orange point that is pulled out again.
function Look.beak(at: CFrame, long: number, seconds: number)
	if Quality.at(at.Position) == 0 then
		return
	end
	local upper = Pool.take("Wedge", Vector3.one * 0.05, Pool.Away, { Color = Look.Orange, Material = NEON })
	local lower = Pool.take("Wedge", Vector3.one * 0.05, Pool.Away, { Color = Look.Pale, Material = NEON })
	Timeline.add(seconds, function(t)
		local out = math.sin(math.min(1, t * 1.15 + 0.2) * math.pi) ^ 0.6
		local length, wide = long * math.max(0.05, out), 0.62 * (1 - t * 0.6)
		-- A wedge is highest at its back (+z): two of them, one upside down, are a beak.
		upper.Size = Vector3.new(wide, wide * 0.5, length)
		lower.Size = Vector3.new(wide * 0.8, wide * 0.34, length * 0.86)
		upper.CFrame = at * CFrame.new(0, wide * 0.25, -length / 2)
		lower.CFrame = at * CFrame.new(0, -wide * 0.18, -length * 0.43) * CFrame.Angles(0, 0, math.pi)
	end, function()
		Pool.give(upper)
		Pool.give(lower)
	end)
end

-- Whom a move is aimed at. The own one begins before the server has said so, with the target of the press.
function Look.target(cue: ClientTypes.Cue): ClientTypes.Body?
	return cue.Victim or (if cue.Mine and Own.Cast then Own.Cast.Target else nil)
end

-- One of its own sounds.
function Look.sound(name: string, at: BasePart | Vector3, options: { Pitch: number?, Volume: number?, Delay: number? }?)
	local o = options or {} :: { Pitch: number?, Volume: number?, Delay: number? }
	Sounds.play(name, at, { Character = "Pigeon", Pitch = o.Pitch, Volume = o.Volume, Delay = o.Delay })
end

-- A model that belongs to an effect.
function Look.put(model: Model, maid: ClientTypes.Maid): Model
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	maid:Add(model)
	return model
end

return Look
