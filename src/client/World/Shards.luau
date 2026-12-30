--!strict
--[[
	Shards: how a breakable thing falls to pieces and comes back. Owner: MAP. docs/v3/MAP.md, section 5.
	A few pieces of its own parts fly away from the blow; before it returns, a pencil line shows where it will stand.
]]

local Build = require("../Model/Build")
local Camera = require("../View/Camera")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../Fx/Fx")
local MapVoice = require("./MapVoice")
local Paper = require("../Fx/Paper")
local Pool = require("../Fx/Pool")
local Quality = require("../Fx/Quality")
local Sounds = require("../Sound/Sounds")

type Way = { Sound: string, Pitch: number, Flutter: number, Shrink: number, Lift: number }

local RULE = Config.Place.Breakables
local MIN_PIECES, MAX_PIECES = 3, 8
local SMALLEST, LARGEST = 0.35, 2.6 -- studs

local WAYS: { [string]: Way } = {
	Wood = { Sound = "WoodBreak", Pitch = 1, Flutter = 0.1, Shrink = 0.45, Lift = 20 },
	Paper = { Sound = "Debris", Pitch = 1.5, Flutter = 0.85, Shrink = 0.8, Lift = 26 },
	Felt = { Sound = "Debris", Pitch = 0.9, Flutter = 0.5, Shrink = 0.5, Lift = 18 },
	Glass = { Sound = "GlassBreak", Pitch = 1, Flutter = 0.05, Shrink = 0.35, Lift = 12 },
	Stone = { Sound = "WoodBreak", Pitch = 0.6, Flutter = 0, Shrink = 0.4, Lift = 16 },
	Sugar = { Sound = "Debris", Pitch = 1.2, Flutter = 0.05, Shrink = 0.5, Lift = 20 },
	Dominoes = { Sound = "WoodFall", Pitch = 1.4, Flutter = 0.1, Shrink = 0.8, Lift = 15 },
}

local random = Random.new()

local Shards = {}

local function visible(model: Instance): { BasePart }
	local parts = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 0.9 then
			table.insert(parts, part)
		end
	end
	table.sort(parts, function(a, b)
		return a.Size.X * a.Size.Y * a.Size.Z > b.Size.X * b.Size.Y * b.Size.Z
	end)
	return parts
end

local function small(size: Vector3, share: number): Vector3
	return (size * share):Max(Vector3.one * SMALLEST * 0.5):Min(Vector3.one * LARGEST)
end

-- from: where the blow came from. power: 1 or 2.
function Shards.burst(model: Model, from: Vector3, power: number)
	local middle = model:GetBoundingBox().Position
	local way = WAYS[model:GetAttribute("Look") :: string] or WAYS.Wood
	Sounds.play(way.Sound, middle, { Pitch = way.Pitch })
	Camera.shake("Light", middle, false)
	local detail = Quality.at(middle)
	if detail == 0 then
		return
	end
	local parts = visible(model)
	local wanted = math.clamp(math.round(MAX_PIECES * detail), MIN_PIECES, MAX_PIECES)
	local count = math.min(wanted, RULE.MaxFlyingPieces - Paper.count())
	for i = 1, count do
		local part = parts[(i - 1) % math.max(1, #parts) + 1]
		if not part then
			break
		end
		local away = (part.Position - from) * Vector3.new(1, 0, 1)
		away = if away.Magnitude > 0.1 then away.Unit else Vector3.zAxis
		local side = random:NextUnitVector() * 8
		Paper.throw({
			At = part.Position + random:NextUnitVector() * part.Size.Magnitude * 0.2,
			Velocity = away * random:NextNumber(14, 26) * power
				+ Vector3.new(side.X, way.Lift * random:NextNumber(0.6, 1.2), side.Z),
			Size = small(part.Size, way.Shrink * random:NextNumber(0.6, 1)),
			Color = part.Color,
			Material = part.Material,
			Flutter = way.Flutter,
			Rest = RULE.DebrisSeconds * random:NextNumber(0.4, 0.8),
		})
	end
	Fx.dust(middle, math.clamp(model:GetExtentsSize().Magnitude * 0.4, 2, 6))
end

-- Twelve pencil lines around a box, for so long.
function Shards.outline(at: CFrame, size: Vector3, seconds: number)
	if Quality.at(at.Position) == 0 then
		return
	end
	MapVoice.once("Sketch", at.Position)
	local color = Build.rgb(Config.Art.Colors.Ebony)
	local lines: { BasePart } = {}
	local half = size / 2
	local function line(long: Vector3, x: number, y: number, z: number)
		local thick = Vector3.one * 0.12
		table.insert(
			lines,
			Pool.take("Block", long + thick, at * CFrame.new(x, y, z), { Color = color, Transparency = 0.35 })
		)
	end
	for a = -1, 1, 2 do
		for b = -1, 1, 2 do
			line(Vector3.new(size.X, 0, 0), 0, a * half.Y, b * half.Z)
			line(Vector3.new(0, size.Y, 0), a * half.X, 0, b * half.Z)
			line(Vector3.new(0, 0, size.Z), a * half.X, b * half.Y, 0)
		end
	end
	task.delay(seconds, function()
		for _, part in lines do
			Pool.give(part)
		end
	end)
end

function Shards.returned(at: Vector3)
	Fx.dust(at, 3)
	Sounds.play("BoardClack", at, { Volume = 0.5, Group = "World" })
end

return Shards
