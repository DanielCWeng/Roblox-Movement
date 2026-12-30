--!strict
--[[
	Chunks: how a panel of a wall comes apart, by material: few, large pieces, most of them thrown on with the blow. A roof
	falls in whole panels. Owner: MAP.
]]

local Build = require("../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Pool = require("../Fx/Pool")
local Rubble = require("./Rubble")

-- How a material comes apart. Slabs: big pieces of a panel; Points: wedges broken off them; Chips: small stuff.
export type Way = {
	Sound: string,
	Slabs: number,
	Points: number,
	Chips: number,
	Long: number, -- how much longer than wide a chip is
	Thin: number, -- share of the wall's thickness
	Flutter: number,
	Bounce: number,
	Lift: number,
	Dust: number,
	Shade: number, -- how much darker it is inside
}

-- A panel of a wall in the world. Front: the way through the wall.
export type Panel = { At: CFrame, Size: Vector3, Color: Color3, Material: Enum.Material }

local WOOD: Way = {
	Sound = "Wood",
	Slabs = 2,
	Points = 0,
	Chips = 2,
	Long = 6,
	Thin = 0.7,
	Flutter = 0.03,
	Bounce = 0.32,
	Lift = 12,
	Dust = 0.5,
	Shade = 0.16,
}
local PAPER: Way = {
	Sound = "Paper",
	Slabs = 2,
	Points = 1,
	Chips = 1,
	Long = 1.6,
	Thin = 0.3,
	Flutter = 0.5,
	Bounce = 0.12,
	Lift = 15,
	Dust = 0.35,
	Shade = 0.08,
}
local STONE: Way = {
	Sound = "Stone",
	Slabs = 1,
	Points = 2,
	Chips = 2,
	Long = 1.2,
	Thin = 0.95,
	Flutter = 0,
	Bounce = 0.2,
	Lift = 9,
	Dust = 1,
	Shade = 0.12,
}
local WAYS: { [string]: Way } = {
	Wood = WOOD,
	Dominoes = WOOD,
	Paper = PAPER,
	Felt = PAPER,
	Stone = STONE,
	Sugar = STONE,
	Glass = {
		Sound = "Glass",
		Slabs = 0,
		Points = 4,
		Chips = 2,
		Long = 2,
		Thin = 0.3,
		Flutter = 0,
		Bounce = 0.25,
		Lift = 6,
		Dust = 0,
		Shade = -0.2,
	},
	Metal = {
		Sound = "Metal",
		Slabs = 1,
		Points = 0,
		Chips = 1,
		Long = 3,
		Thin = 1,
		Flutter = 0,
		Bounce = 0.42,
		Lift = 14,
		Dust = 0.1,
		Shade = 0.05,
	},
}

local BACK = 0.35 -- of the pieces of a wall
local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local IVORY = Build.rgb(Config.Art.Colors.Ivory)

local random = Random.new()

local Chunks = {}

function Chunks.wayOf(look: string): Way
	return WAYS[look] or WOOD
end

function Chunks.shaded(color: Color3, amount: number): Color3
	local way = amount + random:NextNumber(-0.05, 0.05)
	return color:Lerp(if way > 0 then EBONY else IVORY, math.abs(way))
end

local function away(at: Vector3, from: Vector3): Vector3
	local flat = Vector3.new(at.X - from.X, 0, at.Z - from.Z)
	return if flat.Magnitude > 0.1 then flat.Unit else Vector3.zAxis
end

-- The thin side of a panel, and its two others: width and height.
local function sides(size: Vector3): (Vector3, Vector3, Vector3)
	if size.Z <= size.X and size.Z <= size.Y then
		return Vector3.zAxis, Vector3.xAxis, Vector3.yAxis
	elseif size.X <= size.Y then
		return Vector3.xAxis, Vector3.zAxis, Vector3.yAxis
	end
	return Vector3.yAxis, Vector3.xAxis, Vector3.zAxis
end

-- Most goes on with the blow. Some of it falls out towards whoever struck: they want to see something, too.
function Chunks.push(at: Vector3, from: Vector3, power: number, lift: number): Vector3
	local near = 1.5 - math.clamp((at - from).Magnitude / 14, 0, 1) -- whatever is close to the blow flies farthest
	local side = random:NextUnitVector() * 5
	local back = if random:NextNumber() < BACK then -0.45 else 1
	return away(at, from) * random:NextNumber(10, 20) * near * (0.7 + 0.3 * power) * back
		+ Vector3.new(side.X, lift * random:NextNumber(0.3, 1.1), side.Z)
end

-- One panel in chunks. share: of the pieces its material would like to have.
function Chunks.panel(panel: Panel, way: Way, from: Vector3, power: number, share: number)
	local thin, wide, high = sides(panel.Size)
	local deep, width, height = panel.Size:Dot(thin), panel.Size:Dot(wide), panel.Size:Dot(high)
	local function piece(kind: Pool.Kind, w: number, h: number, d: number, x: number, y: number, weight: number)
		local at = panel.At * CFrame.new(wide * x * width + high * y * height)
		local size = Vector3.new(w, h, d)
		local turn = CFrame.fromMatrix(Vector3.zero, wide, high, wide:Cross(high))
		Rubble.throw({
			Kind = kind,
			At = at * turn * CFrame.Angles(0, 0, random:NextNumber(-0.25, 0.25)),
			Size = size:Max(Vector3.one * 0.12),
			Color = Chunks.shaded(panel.Color, way.Shade * random:NextNumber(0.2, 1)),
			Material = panel.Material,
			Velocity = Chunks.push(at.Position, from, power, way.Lift) * weight,
			Spin = 1.6 / math.max(0.6, w * h / 6),
			Flutter = way.Flutter,
			Bounce = way.Bounce,
			Rest = random:NextNumber(3, 6),
		})
	end
	local function wants(count: number): number
		local exact = count * share
		return math.floor(exact) + (if random:NextNumber() < exact % 1 then 1 else 0)
	end
	local slabs = wants(way.Slabs)
	for i = 1, slabs do
		local y = (i - (slabs + 1) / 2) / math.max(slabs, 1)
		piece(
			"Block",
			width * random:NextNumber(0.6, 0.95),
			height / slabs * random:NextNumber(0.6, 0.9),
			math.min(deep * way.Thin, 1.6),
			random:NextNumber(-0.1, 0.1),
			y,
			0.8
		)
	end
	for _ = 1, wants(way.Points) do
		-- A wedge's profile lies in its own y and z, so it is as wide as the wall is deep.
		local w, h = width * random:NextNumber(0.35, 0.65), height * random:NextNumber(0.3, 0.6)
		local at = panel.At
			* CFrame.new(wide * random:NextNumber(-0.35, 0.35) * width + high * random:NextNumber(-0.35, 0.35) * height)
		Rubble.throw({
			Kind = "Wedge",
			At = at * CFrame.fromMatrix(Vector3.zero, thin, high, thin:Cross(high)),
			Size = Vector3.new(math.clamp(deep * way.Thin, 0.12, 1.8), h, w),
			Color = Chunks.shaded(panel.Color, way.Shade * random:NextNumber(0.2, 1)),
			Material = panel.Material,
			Velocity = Chunks.push(at.Position, from, power, way.Lift * 1.2),
			Spin = 1.4,
			Flutter = way.Flutter,
			Bounce = way.Bounce,
			Rest = random:NextNumber(2.5, 5),
		})
	end
	for _ = 1, wants(way.Chips) do
		local short = random:NextNumber(0.18, 0.4)
		piece(
			"Block",
			math.min(short * way.Long * random:NextNumber(0.7, 1.2), width),
			short,
			short * 0.8,
			random:NextNumber(-0.45, 0.45),
			random:NextNumber(-0.45, 0.45),
			1.5
		)
	end
end

-- A roof: whole panels that let go one after the other, from the middle outwards, and break on the floor.
function Chunks.fall(panels: { Panel }, way: Way, room: number)
	local step = math.max(1, #panels / room)
	local index = 1
	while index <= #panels do
		local panel = panels[math.floor(index)]
		local thin = sides(panel.Size)
		local size = panel.Size * (Vector3.one - thin) * random:NextNumber(0.82, 0.98) * math.min(1.5, math.sqrt(step))
			+ thin * math.min(panel.Size:Dot(thin), 1.4)
		local side = random:NextUnitVector() * 3
		Rubble.throw({
			At = panel.At * CFrame.Angles(random:NextNumber(-0.08, 0.08), 0, random:NextNumber(-0.08, 0.08)),
			Size = size,
			Color = Chunks.shaded(panel.Color, way.Shade * random:NextNumber(0, 0.8)),
			Material = panel.Material,
			Velocity = Vector3.new(side.X, -2, side.Z),
			Spin = random:NextNumber(0.12, 0.4),
			Bounce = 0.12,
			Rest = random:NextNumber(4, 7),
			Wait = random:NextNumber(0, 0.28),
		})
		index += step
	end
end

return Chunks
