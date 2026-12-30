--!strict
--[[
	Shards: how things and walls come apart and come back. Owner: MAP. docs/v3/MAP.md, section 5.
	A thing flies apart in its own parts, a wall in chunks of the panels that were hit (Chunks). Before something returns,
	one sees where it will stand.
]]

local BreakSounds = require("./BreakSounds")
local Build = require("../Model/Build")
local Camera = require("../View/Camera")
local Chunks = require("./Chunks")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../Fx/Fx")
local MapVoice = require("./MapVoice")
local Paper = require("../Fx/Paper")
local Pool = require("../Fx/Pool")
local Quality = require("../Fx/Quality")
local Rubble = require("./Rubble")
local Sounds = require("../Sound/Sounds")
local Timeline = require("../Fx/Timeline")

export type Panel = Chunks.Panel

local FALLS = 4 -- the power of a blow by which something only falls
local LEAST_ROOM = 6 -- pieces a blow may always throw, however full it is
local THING_PIECES = 9
local LARGEST = 5 -- studs, of a piece of a thing
local SMALLEST = 0.3
local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local IVORY = Build.rgb(Config.Art.Colors.Ivory)

local random = Random.new()

local Shards = {}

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

--[[
	Panels of one wall that have just given way. look: of its bench. from: where the blow came from; power: 1 to 3, or 4
	for something that only falls.
]]
function Shards.panels(panels: { Panel }, look: string, from: Vector3, power: number)
	if #panels == 0 then
		return
	end
	local way = Chunks.wayOf(look)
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
		Chunks.fall(panels, way, room)
	else
		local wanted = (way.Slabs + way.Points + way.Chips) * #panels
		local share = math.min(1, room / wanted) * math.max(detail, 0.35)
		for _, panel in panels do
			Chunks.panel(panel, way, from, power, share)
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
	local way = Chunks.wayOf(look)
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
			Velocity = Chunks.push(part.Position, from, power, way.Lift + 6),
			Spin = 1.3,
			Flutter = way.Flutter,
			Bounce = way.Bounce,
			Rest = random:NextNumber(1.5, 3.5),
		})
	end
	Fx.dust(middle, math.clamp(model:GetExtentsSize().Magnitude * 0.4, 2, 6))
end

-- Somebody hits something that holds. at: on the wall, looking out of it.
function Shards.impact(at: CFrame, power: number)
	local weight = if power > 1 then "Heavy" else "Medium"
	Sounds.play("Wall", at.Position)
	Camera.shake(weight, at.Position, false)
	Fx.debris(at.Position, 5 * power, 14)
	Fx.squares(at, 4 * power, 12, Build.rgb(Config.Art.Colors.Ivory))
	Fx.ring(at, 5 + 3 * power, 0.2, Build.rgb(Config.Art.Colors.Ivory))
	if at.LookVector.Y < 0.6 then
		-- What can't break shows it on the floor below: those walls keep their paint.
		Fx.crack(at.Position + at.LookVector * 1.5, 2.5 + power)
	end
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
			Color = Chunks.shaded(panel.Color, 0.1),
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
