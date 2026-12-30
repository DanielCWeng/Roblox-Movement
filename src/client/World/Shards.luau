--!strict
--[[
	Shards: how things and walls come apart and come back. Owner: MAP. docs/v3/MAP.md, section 5.
	A thing flies apart in its own parts, a wall in chunks of the panels that were hit: few, large, thrown away from the
	blow. A roof falls in whole panels. Before something returns, one sees where it will stand.
]]

local BreakSounds = require("./BreakSounds")
local Build = require("../Model/Build")
local Camera = require("../View/Camera")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../Fx/Fx")
local MapVoice = require("./MapVoice")
local Paper = require("../Fx/Paper")
local Pool = require("../Fx/Pool")
local Quality = require("../Fx/Quality")
local Rubble = require("./Rubble")
local Sounds = require("../Sound/Sounds")
local Timeline = require("../Fx/Timeline")

-- How a material comes apart. Slabs: big pieces of a panel; Points: wedges broken off them; Chips: small stuff.
type Way = {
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

local FALLS = 4 -- the power of a blow by which something only falls
local LEAST_ROOM = 6 -- pieces a blow may always throw, however full it is
local THING_PIECES = 9
local LARGEST = 5 -- studs, of a piece of a thing
local SMALLEST = 0.3
local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local IVORY = Build.rgb(Config.Art.Colors.Ivory)

local random = Random.new()

local Shards = {}

local function shaded(color: Color3, amount: number): Color3
	local way = amount + random:NextNumber(-0.05, 0.05)
	return color:Lerp(if way > 0 then EBONY else IVORY, math.abs(way))
end

-- A cloud that swells where a wall was. It hangs for a moment and hides that the pieces are fewer than the hole.
local function cloud(at: Vector3, size: number, color: Color3, detail: number)
	local count = math.max(3, math.round((3 + size * 0.7) * detail))
	for _ = 1, count do
		local way = random:NextUnitVector() * Vector3.new(1, 0.6, 1)
		local far, big = size * random:NextNumber(0.3, 0.75), size * random:NextNumber(0.22, 0.42)
		local turn = random:NextNumber(0, 6)
		local puff = Pool.take("Ball", Vector3.one * 0.1, Pool.Away, { Color = color, Transparency = 0.6 })
		Timeline.add(random:NextNumber(0.5, 1), function(t)
			local out = 1 - (1 - t) ^ 3
			puff.Size = Vector3.one * big * (0.5 + 0.5 * out)
			puff.CFrame = CFrame.new(at + way * far * out + Vector3.new(0, t * 1.2, 0)) * CFrame.Angles(0, turn, 0)
			puff.Transparency = 0.62 + 0.38 * t
		end, function()
			Pool.give(puff)
		end)
	end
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

local function push(at: Vector3, from: Vector3, power: number, lift: number): Vector3
	local near = 1.5 - math.clamp((at - from).Magnitude / 14, 0, 1) -- whatever is close to the blow flies farthest
	local side = random:NextUnitVector() * 5
	return away(at, from) * random:NextNumber(10, 20) * near * (0.7 + 0.3 * power)
		+ Vector3.new(side.X, lift * random:NextNumber(0.3, 1.1), side.Z)
end

-- One panel in chunks. share: of the pieces its material would like to have.
local function chunks(panel: Panel, way: Way, from: Vector3, power: number, share: number)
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
			Color = shaded(panel.Color, way.Shade * random:NextNumber(0.2, 1)),
			Material = panel.Material,
			Velocity = push(at.Position, from, power, way.Lift) * weight,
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
			Color = shaded(panel.Color, way.Shade * random:NextNumber(0.2, 1)),
			Material = panel.Material,
			Velocity = push(at.Position, from, power, way.Lift * 1.2),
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
local function fall(panels: { Panel }, way: Way, room: number)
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
			Color = shaded(panel.Color, way.Shade * random:NextNumber(0, 0.8)),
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

--[[
	Panels of one wall that have just given way. look: of its bench. from: where the blow came from; power: 1 to 3, or 4
	for something that only falls.
]]
function Shards.panels(panels: { Panel }, look: string, from: Vector3, power: number)
	if #panels == 0 then
		return
	end
	local way = WAYS[look] or WOOD
	local middle, reach = Vector3.zero, 2
	for _, panel in panels do
		middle += panel.At.Position / #panels
	end
	for _, panel in panels do
		reach = math.max(reach, (panel.At.Position - middle).Magnitude + 1.5)
	end
	local falls = power >= FALLS
	BreakSounds(if falls then "Fall" else way.Sound, middle)
	Camera.shake(if falls then "Heavy" elseif power > 1 then "Medium" else "Light", middle, false)
	local detail = Quality.at(middle)
	if detail == 0 then
		return
	end
	local most = Quality.limits().Rubble
	local room = math.max(LEAST_ROOM, math.min(most * (if falls then 0.6 else 0.3), Rubble.room() + most * 0.15))
	if falls then
		fall(panels, way, room)
	else
		local wanted = (way.Slabs + way.Points + way.Chips) * #panels
		local share = math.min(1, room / wanted) * math.max(detail, 0.35)
		for _, panel in panels do
			chunks(panel, way, from, power, share)
		end
	end
	if way.Dust > 0 then
		local color = panels[1].Color:Lerp(IVORY, 0.55)
		cloud(middle, math.min(reach, 9) * way.Dust + 1, color, detail)
		Fx.dust(middle, math.clamp(reach * way.Dust, 1.5, 7))
	end
end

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

-- A thing of its own: its largest parts fly as they are, what is thicker than a board as a piece of itself.
function Shards.burst(model: Model, from: Vector3, power: number)
	local middle = model:GetBoundingBox().Position
	local look = model:GetAttribute("Look") :: string
	local way = WAYS[look] or WOOD
	if look == "Dominoes" then
		Sounds.play("WoodFall", middle, { Pitch = 1.4 })
	else
		BreakSounds(way.Sound, middle, 0.8)
	end
	Camera.shake("Light", middle, false)
	local detail = Quality.at(middle)
	if detail == 0 then
		return
	end
	local parts = visible(model)
	local count = math.max(3, math.round(THING_PIECES * detail))
	for i = 1, math.min(count, math.max(#parts, 4)) do
		local part = parts[(i - 1) % math.max(1, #parts) + 1]
		if not part then
			break
		end
		local size = part.Size * (if #parts < 4 then random:NextNumber(0.35, 0.6) else random:NextNumber(0.6, 0.9))
		local round = part:IsA("Part") and part.Shape == Enum.PartType.Cylinder
		Rubble.throw({
			Kind = if round then "Cylinder" else "Block",
			At = part.CFrame * CFrame.new(random:NextUnitVector() * part.Size * 0.15),
			Size = size:Max(Vector3.one * SMALLEST):Min(Vector3.one * LARGEST),
			Color = part.Color,
			Material = part.Material,
			Transparency = part.Transparency,
			Velocity = push(part.Position, from, power, way.Lift + 6),
			Spin = 1.3,
			Flutter = way.Flutter,
			Bounce = way.Bounce,
			Rest = random:NextNumber(1.5, 3.5),
		})
	end
	Fx.dust(middle, math.clamp(model:GetExtentsSize().Magnitude * 0.4, 2, 6))
end

-- Crumbs that trickle out of something that is about to give.
function Shards.trickle(panel: Panel)
	if Quality.at(panel.At.Position) == 0 then
		return
	end
	for _ = 1, 3 do
		Paper.throw({
			At = (panel.At * CFrame.new(random:NextUnitVector() * panel.Size * 0.5)).Position,
			Velocity = random:NextUnitVector() * 3,
			Size = Vector3.one * random:NextNumber(0.15, 0.4),
			Color = shaded(panel.Color, 0.1),
			Material = panel.Material,
			Flutter = 0.1,
			Rest = 0.8,
		})
	end
end

-- Twelve pencil lines around a box, for so long.
function Shards.outline(at: CFrame, size: Vector3, seconds: number)
	if Quality.at(at.Position) == 0 then
		return
	end
	MapVoice.once("Sketch", at.Position)
	local color = EBONY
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

-- share: how loud, for a panel among many.
function Shards.returned(at: Vector3, share: number?)
	Fx.dust(at, if share then 1.5 else 3)
	Sounds.play("BoardClack", at, { Volume = 0.5 * (share or 1), Group = "World" })
end

return Shards
