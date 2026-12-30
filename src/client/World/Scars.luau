--!strict
--[[
	Scars: what stays to be seen of a blow: cracks across a wall that still holds, the torn edge of a hole, the panel that
	is on its way back, craters (CraterSystem). Owner: MAP. Drawn on this client only, the nearest first, never more than
	Art.Limits.Scars parts. The same wall tears the same way for everybody: what looks thrown is thrown with its number.
]]

local Build = require("../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Panels = require("@game/ReplicatedStorage/Shared/Core/Panels")
local Pool = require("../Fx/Pool")
local Quality = require("../Fx/Quality")
local Shards = require("./Shards")
local Timeline = require("../Fx/Timeline")
local Walls = require("./Walls")

type Tear = { Out: { number }, Thick: number, Shade: number, Lean: number } -- how far a torn edge reaches into the hole
export type Draw = (parts: { BasePart }, share: number) -> () -- puts what it takes from the Pool into parts
type Scar = { Draw: Draw, Middle: Vector3, Parts: { BasePart }?, Wanted: number }

local TEARS: { [string]: Tear } = {
	Wood = { Out = { 0.5, 1.7 }, Thick = 0.55, Shade = 0.18, Lean = 0.12 },
	Paper = { Out = { 0.4, 1.3 }, Thick = 0.28, Shade = 0.08, Lean = 0.5 },
	Stone = { Out = { 0.3, 0.9 }, Thick = 0.92, Shade = 0.1, Lean = 0 },
	Glass = { Out = { 0.5, 1.5 }, Thick = 0.8, Shade = -0.1, Lean = 0 },
	Metal = { Out = { 0.2, 0.7 }, Thick = 0.7, Shade = 0.1, Lean = 0.6 },
}
local REACH = 130 -- studs from which one still sees them
local LOOK_EVERY = 0.35 -- seconds
local TOOTH = 1.25 -- studs of an edge that one tooth covers
local CRACK_WIDE, CRACK_DEEP = 0.16, 0.05
local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local IVORY = Build.rgb(Config.Art.Colors.Ivory)

local Scars = {}

local scars: { [any]: Scar } = {}
local ghosts: { [Walls.Wall]: { [number]: () -> () } } = {}
local used = 0

local function shade(color: Color3, amount: number): Color3
	return color:Lerp(if amount > 0 then EBONY else IVORY, math.abs(amount))
end

local AXES = { X = Vector3.xAxis, Y = Vector3.yAxis, Z = Vector3.zAxis }

type Side = { At: Vector3, Along: Vector3, Into: Vector3, Long: number, Room: number }

-- The sides on which something that stands meets something that is gone, seen from what stands.
local function tornSides(wall: Walls.Wall): { Side }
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

-- Teeth along the edges of a hole: wedges that stand on what is left and point into the gap.
local function drawEdges(wall: Walls.Wall, parts: { BasePart }, random: Random, share: number)
	local tear = TEARS[wall.Look] or TEARS.Wood
	local deepAxis = AXES[wall.Cut.Deep]
	local deep = wall.Size:Dot(deepAxis) / #wall.Cut.Layers * (#wall.Cut.Layers / math.max(1, #wall.Cut.Layers - 1))
	if wall.Size:Dot(deepAxis) < 0.8 then
		return -- a rail has no edge to speak of
	end
	for _, side in tornSides(wall) do
		local count = math.max(1, math.round(side.Long / TOOTH * share))
		local each = side.Long / count
		for i = 1, count do
			local out = math.min(random:NextNumber(tear.Out[1], tear.Out[2]), side.Room * 0.6)
			local wide = each * random:NextNumber(0.7, 1.25)
			local at = side.At + side.Along * ((i - 0.5) * each - side.Long / 2)
			local flip = if random:NextNumber() < 0.5 then 1 else -1
			-- A wedge: thick along x, its upright side along y, its foot along z.
			local y, z = side.Into, side.Along * flip
			local x = y:Cross(z)
			local thick = deep * tear.Thick * random:NextNumber(0.75, 1)
			local lean = CFrame.Angles(0, 0, random:NextNumber(-tear.Lean, tear.Lean))
			local place = wall.At * CFrame.fromMatrix(at, x, y, z) * lean * CFrame.new(0, out / 2 - 0.05, 0)
			local part = Pool.take("Wedge", Vector3.new(thick, out, wide), place, {
				Color = shade(wall.Color, tear.Shade * random:NextNumber(0.6, 1.3)),
				Material = wall.Material,
			})
			table.insert(parts, part)
		end
	end
end

-- Lines from where it was hit towards the edges of what is cracked, on both sides of the wall.
local function drawCracks(wall: Walls.Wall, parts: { BasePart }, random: Random, share: number)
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

local function release(scar: Scar)
	if scar.Parts then
		for _, part in scar.Parts do
			Pool.give(part)
		end
		used -= #scar.Parts
		table.clear(scar.Parts) -- whoever still holds the list sees that they are gone
		scar.Parts = nil
	end
end

local function draw(scar: Scar)
	release(scar)
	local parts: { BasePart } = {}
	scar.Draw(parts, math.max(0.5, Quality.limits().Detail))
	scar.Parts, scar.Wanted = parts, #parts
	used += #parts
end

local function drawWall(wall: Walls.Wall): Draw
	return function(parts, share)
		local random = Random.new(wall.Id)
		if next(wall.Gone) then
			drawEdges(wall, parts, random, share)
		end
		if next(wall.Cracks) then
			drawCracks(wall, parts, random, share)
		end
	end
end

------------------------------------------------------------------------------------------------
-- On its way back
------------------------------------------------------------------------------------------------

-- The panel comes flying from beside the wall and slides into its place just when it is solid again.
local function ghost(wall: Walls.Wall, index: number): () -> ()
	local panel = Walls.panel(wall, index)
	local seconds = Config.Place.Walls.WarnSeconds
	local random = Random.new(wall.Id * 91 + index)
	local side = wall.At:VectorToWorldSpace(AXES[wall.Cut.Deep])
	local off = side * random:NextNumber(2, 3.5) * (if random:NextNumber() < 0.5 then 1 else -1)
		+ Vector3.new(0, -random:NextNumber(0.5, 1.5), 0)
	local tilt = CFrame.Angles(random:NextNumber(-0.7, 0.7), random:NextNumber(-0.7, 0.7), random:NextNumber(-0.7, 0.7))
	local kind: Pool.Kind = if wall.Cut.At[2] == nil
			and wall.Size.Y == wall.Size.Z
			and wall.Size.Y > 1.2
		then "Cylinder"
		else "Block"
	local part = Pool.take(kind, panel.Size * 0.98, panel.At, { Color = wall.Color, Material = wall.Material })
	local over = false
	local stop = Timeline.add(60, function(t)
		local s = math.clamp(t * 60 / seconds, 0, 1)
		local left = (1 - s) ^ 2.2
		part.CFrame = (panel.At + off * left) * CFrame.identity:Lerp(tilt, left)
		-- Somebody stands in its way: it waits, and lets itself be seen through.
		part.Transparency = if s >= 1 then 0.6 else 0.85 - 0.75 * s
	end, function()
		over = true
		Pool.give(part)
	end)
	return function()
		if not over then
			stop()
		end
	end
end

local function drawGhosts(wall: Walls.Wall)
	local list: { [number]: () -> () } = ghosts[wall] or {} :: any
	for index, stop in list do
		if not wall.Coming[index] then
			list[index] = nil
			stop()
			if wall.Carrier and not wall.Gone[index] then
				Shards.returned(Walls.panel(wall, index).At.Position, 0.5)
			end
		end
	end
	for index in wall.Coming do
		if not list[index] and wall.Cut.Panels[index] and Quality.at(wall.At.Position) > 0 then
			list[index] = ghost(wall, index)
		end
	end
	ghosts[wall] = if next(list) then list else nil :: any
end

------------------------------------------------------------------------------------------------
-- Which ones are drawn
------------------------------------------------------------------------------------------------

local function look()
	local eye = workspace.CurrentCamera.CFrame.Position
	local order: { Scar } = {}
	for _, scar in scars do
		table.insert(order, scar)
	end
	table.sort(order, function(a, b)
		return (a.Middle - eye).Magnitude < (b.Middle - eye).Magnitude
	end)
	local most, total = Quality.limits().Scars, 0
	local drawn: { Scar } = {}
	for _, scar in order do
		local fits = (scar.Middle - eye).Magnitude < REACH and total + scar.Wanted <= most
		if fits then
			total += scar.Wanted
			table.insert(drawn, scar)
		else
			release(scar)
		end
	end
	for _, scar in drawn do
		if not scar.Parts then
			draw(scar)
			if used > most then
				release(scar)
			end
		end
	end
end

-- Something new to be seen, or the same thing changed. key: whatever tells it from the others.
function Scars.set(key: any, middle: Vector3, how: Draw)
	local scar = scars[key]
	if not scar then
		scar = { Draw = how, Middle = middle, Parts = nil, Wanted = 0 }
		scars[key] = scar
	end
	release(scar)
	if (middle - workspace.CurrentCamera.CFrame.Position).Magnitude < REACH then
		draw(scar)
		if used > Quality.limits().Scars then
			look()
		end
	end
end

function Scars.clear(key: any)
	local scar = scars[key]
	if scar then
		release(scar)
		scars[key] = nil
	end
end

local function changed(wall: Walls.Wall)
	drawGhosts(wall)
	if wall.Carrier and (next(wall.Gone) or next(wall.Cracks)) then
		Scars.set(wall, wall.At.Position, drawWall(wall))
	else
		Scars.clear(wall)
	end
end

function Scars.count(): number
	return used
end

-- Called once, by BreakSystem.
function Scars.start()
	Walls.Changed:Connect(changed)
	task.spawn(function()
		while true do
			task.wait(LOOK_EVERY)
			look()
		end
	end)
end

return Scars
