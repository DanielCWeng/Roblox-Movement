--!strict
--[[
	Tears: the shape of damage on a wall: the torn edge of a hole by material, and cracks. Owner: MAP. Every part comes from
	the Pool and goes into the list it is given; Scars decides which walls are drawn.
]]

local Build = require("../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Panels = require("@game/ReplicatedStorage/Shared/Core/Panels")
local Pool = require("../Fx/Pool")
local WallBook = require("./WallBook")

type Wall = WallBook.Wall
-- How far a torn edge reaches into the hole; how much of a corner stays; what the inside looks like (below 0: lighter).
type Tear = { Out: { number }, Corner: number, Thick: number, Shade: number, Lean: number }

local TEARS: { [string]: Tear } = {
	Wood = { Out = { 0.6, 2.1 }, Corner = 0.36, Thick = 0.6, Shade = -0.24, Lean = 0.12 },
	Paper = { Out = { 0.4, 1.4 }, Corner = 0.42, Thick = 0.5, Shade = -0.3, Lean = 0.5 },
	Stone = { Out = { 0.3, 1.1 }, Corner = 0.46, Thick = 0.92, Shade = 0.14, Lean = 0 },
	Glass = { Out = { 0.5, 1.5 }, Corner = 0.4, Thick = 0.8, Shade = -0.1, Lean = 0 },
	Metal = { Out = { 0.2, 0.7 }, Corner = 0.25, Thick = 0.7, Shade = 0.1, Lean = 0.6 },
}
local TOOTH = 1.25 -- studs of an edge that one tooth covers
local CRACK_WIDE, CRACK_DEEP = 0.16, 0.05
local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local IVORY = Build.rgb(Config.Art.Colors.Ivory)

local Tears = {}

local function shade(color: Color3, amount: number): Color3
	return color:Lerp(if amount > 0 then EBONY else IVORY, math.abs(amount))
end

local AXES = { X = Vector3.xAxis, Y = Vector3.yAxis, Z = Vector3.zAxis }
Tears.Axes = AXES

type Side = { At: Vector3, Along: Vector3, Into: Vector3, Long: number, Room: number }

-- The sides on which something that stands meets something that is gone, seen from what stands.
local function tornSides(wall: Wall): { Side }
	local cut, gone = wall.Cut, wall.Gone
	local along, up = AXES[cut.Along], AXES[cut.Up]
	local list: { Side } = {}
	for index in gone do
		local panel = cut.Panels[index]
		if not panel then
			continue
		end
		local box = panel.Box
		local middle = Vector3.new(box.X, box.Y, box.Z)
		local size = Vector3.new(box.SizeX, box.SizeY, box.SizeZ)
		for _, other in Panels.neighbours(cut, index) do
			local that = cut.Panels[other]
			if gone[other] or that.Layer ~= panel.Layer then
				continue
			end
			if that.Row == panel.Row then
				local way = if that.Column < panel.Column then 1 else -1
				table.insert(list, {
					At = middle - along * way * size:Dot(along) / 2,
					Along = up,
					Into = along * way,
					Long = size:Dot(up),
					Room = size:Dot(along),
				})
			else
				local way = if that.Row < panel.Row then 1 else -1
				local from, to = math.max(panel.From, that.From), math.min(panel.To, that.To)
				table.insert(list, {
					At = middle * (Vector3.one - along) + along * (from + to) / 2 - up * way * size:Dot(up) / 2,
					Along = along,
					Into = up * way,
					Long = to - from,
					Room = size:Dot(up),
				})
			end
		end
	end
	return list
end

type Corner = { At: Vector3, Right: Vector3, Up: Vector3 } -- the point, and the two ways into the hole, as long as it is

-- The corners of a hole, where something stands on both sides.
local function corners(wall: Wall): { Corner }
	local cut, gone = wall.Cut, wall.Gone
	local along, up = AXES[cut.Along], AXES[cut.Up]
	local list: { Corner } = {}
	for index in gone do
		local panel = cut.Panels[index]
		if not panel then
			continue
		end
		local stands: { [string]: boolean } = {}
		for _, other in Panels.neighbours(cut, index) do
			local that = cut.Panels[other]
			if not gone[other] and that.Layer == panel.Layer then
				if that.Row == panel.Row then
					stands[if that.Column < panel.Column then "Left" else "Right"] = true
				else
					stands[if that.Row < panel.Row then "Below" else "Above"] = true
				end
			end
		end
		local box = panel.Box
		local middle = Vector3.new(box.X, box.Y, box.Z)
		local width = along * Vector3.new(box.SizeX, box.SizeY, box.SizeZ):Dot(along)
		local height = up * Vector3.new(box.SizeX, box.SizeY, box.SizeZ):Dot(up)
		for x = -1, 1, 2 do
			for y = -1, 1, 2 do
				if stands[if x > 0 then "Left" else "Right"] and stands[if y > 0 then "Below" else "Above"] then
					local at = middle - width * x / 2 - height * y / 2
					table.insert(list, { At = at, Right = width * x, Up = height * y })
				end
			end
		end
	end
	return list
end

-- A wedge that stands on what is left: `foot` along the edge, `out` into the gap, its upright side at `at`.
local function tooth(
	wall: Wall,
	tear: Tear,
	at: Vector3,
	out: Vector3,
	foot: Vector3,
	thick: number,
	shift: number,
	lean: number,
	dark: number
)
	local y, z = out.Unit, -foot.Unit
	local place = wall.At
		* CFrame.fromMatrix(at, y:Cross(z), y, z)
		* CFrame.Angles(0, 0, lean)
		* CFrame.new(0, out.Magnitude / 2 - 0.05, shift)
	return Pool.take("Wedge", Vector3.new(thick, out.Magnitude, foot.Magnitude), place, {
		Color = shade(wall.Color, tear.Shade * dark),
		Material = wall.Material,
	})
end

-- Teeth along the edges of a hole, and what hangs on in its corners: nothing breaks at right angles.
function Tears.edges(wall: Wall, parts: { BasePart }, random: Random, share: number)
	local tear = TEARS[wall.Look] or TEARS.Wood
	local thickness = wall.Size:Dot(AXES[wall.Cut.Deep])
	if thickness < 0.8 then
		return -- a rail has no edge to speak of
	end
	local layers = #wall.Cut.Layers
	local deep = thickness / math.max(1, layers - 1) * tear.Thick
	for _, corner in corners(wall) do
		local right, up = corner.Right * tear.Corner, corner.Up * tear.Corner
		right *= random:NextNumber(0.6, 1.3)
		up *= random:NextNumber(0.6, 1.3)
		table.insert(
			parts,
			tooth(wall, tear, corner.At, up, right, deep, -right.Magnitude / 2, 0, random:NextNumber(0.3, 0.8))
		)
	end
	for _, side in tornSides(wall) do
		local count = math.max(1, math.round(side.Long / TOOTH * share))
		local each = side.Long / count
		for i = 1, count do
			local out = math.min(random:NextNumber(tear.Out[1], tear.Out[2]), side.Room * 0.6)
			local foot = side.Along * each * random:NextNumber(0.7, 1.25)
			local at = side.At + side.Along * ((i - 0.5) * each - side.Long / 2)
			local flip = if random:NextNumber() < 0.5 then 1 else -1
			table.insert(
				parts,
				tooth(
					wall,
					tear,
					at,
					side.Into * out,
					foot * flip,
					deep * random:NextNumber(0.75, 1),
					0,
					random:NextNumber(-tear.Lean, tear.Lean),
					random:NextNumber(0.6, 1.3)
				)
			)
		end
	end
end

-- Lines from where it was hit towards the edges of what is cracked, on both sides of the wall.
function Tears.cracks(wall: Wall, parts: { BasePart }, random: Random, share: number)
	local cut = wall.Cut
	local along, up, deep = AXES[cut.Along], AXES[cut.Up], AXES[cut.Deep]
	local middle, count = Vector3.zero, 0
	local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
	for index in wall.Cracks do
		local panel = cut.Panels[index]
		if panel then
			local box = panel.Box
			local at, half = Vector3.new(box.X, box.Y, box.Z), Vector3.new(box.SizeX, box.SizeY, box.SizeZ) / 2
			middle += at
			count += 1
			low, high = low:Min(at - half), high:Max(at + half)
		end
	end
	if count == 0 then
		return
	end
	middle /= count
	local round = wall.Carrier and wall.Look == "Stone" and cut.At[2] == nil and wall.Size.Y > 1.5
	local reach = math.max((high - low):Dot(along), (high - low):Dot(up)) * 0.6
	local arms = math.max(3, math.round(6 * share))
	local color = shade(wall.Color, 0.72)
	for face = -1, 1, 2 do
		local surface = deep * (wall.Size:Dot(deep) / 2 + (if round then -0.1 else 0.015)) * face
		local turn = random:NextNumber(0, 6)
		for arm = 1, arms do
			local angle = turn + (arm + random:NextNumber(-0.3, 0.3)) / arms * math.pi * 2
			local point = middle * (Vector3.one - deep)
			local steps = if arm % 2 == 0 then 3 else 2
			for step = 1, steps do
				angle += random:NextNumber(-0.7, 0.7)
				local way = along * math.cos(angle) + up * math.sin(angle)
				local to = (point + way * reach / steps * random:NextNumber(0.6, 1.1)):Max(low):Min(high)
				local line = to - point
				if line.Magnitude > 0.3 then
					local wide = CRACK_WIDE * (1.5 - step / steps)
					table.insert(
						parts,
						Pool.take(
							"Block",
							Vector3.new(wide, CRACK_DEEP, line.Magnitude + wide * 0.6),
							wall.At
								* CFrame.lookAlong((point + to) / 2 * (Vector3.one - deep) + surface, line.Unit, deep),
							{ Color = color }
						)
					)
				end
				point = to
			end
		end
	end
end

return Tears
