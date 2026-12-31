--[[
	Ground: how much room is there to fight? Reads the solid parts of the built map into a raster of one stud and
	answers from it: what is open, how wide every way is, what a dash, a string, a launch or a dive from any place runs into,
	who sees whom. No physics and no rays, so a whole town takes seconds. docs/v3/MAP.md, section 9.

	A cell is Open (flat ground one walks on), Raised (walked up to: a hill, a stage), Pit (stairs down) or Blocked. Blocked cells
	that touch are one thing: a Wall if it is long and high, otherwise a Prop, which only gets in the way.
]]

local roblox = require("@lune/roblox")

local Types = require("./Types")

local Vector3 = roblox.Vector3

local OPEN, RAISED, PIT, PROP, WALL = 0, 1, 2, 3, 4
local STEP = 1.4 -- Feel.Walk.StepUp: what is lower is walked over
local HEAD = 5.2
local LEVEL = 0.6 -- a floor this close to the table is flat ground
local REACH = 40 -- what is higher doesn't matter to anybody down here
local WALL_LONG, WALL_HIGH = 16, 7 -- of a thing one can be thrown against
local UP = 6 -- a floor up to here is walked up to; what is higher, a roof or a terrace, stands in the way of whoever is below
local BODY = 1.2 -- half a body
local WIDTHS = { 14, 20, 28, 36, 44 }

local Ground = { Open = OPEN, Raised = RAISED, Pit = PIT, Prop = PROP, Wall = WALL }
Ground.__index = Ground

-- From where to where a solid reaches along the vertical line through x, z; nil if it misses it.
local function span(solid: any, x: number, z: number): (number?, number?)
	local frame, half, shape = solid.Frame, solid.Half, solid.Shape
	if solid.Upright then
		local own = frame:PointToObjectSpace(Vector3.new(x, frame.Y, z))
		if shape == "Cylinder" then -- it stands on its x axis
			if own.Y * own.Y + own.Z * own.Z > half.Y * half.Y then
				return nil, nil
			end
			return frame.Y - half.X, frame.Y + half.X
		elseif math.abs(own.X) > half.X or math.abs(own.Z) > half.Z then
			return nil, nil
		end
		local top = if shape == "Wedge" then -half.Y + (own.Z + half.Z) * half.Y / half.Z else half.Y
		return frame.Y - half.Y, frame.Y + top
	elseif shape == "Ball" then
		local flat = (x - frame.X) ^ 2 + (z - frame.Z) ^ 2
		if flat > half.X * half.X then
			return nil, nil
		end
		local up = math.sqrt(half.X * half.X - flat)
		return frame.Y - up, frame.Y + up
	end
	-- Anything that leans counts as its box.
	local from = frame:PointToObjectSpace(Vector3.new(x, 0, z))
	local way = frame:VectorToObjectSpace(Vector3.yAxis)
	local low, high = -math.huge, math.huge
	for _, axis in { "X", "Y", "Z" } do
		local o, d, h = from[axis], way[axis], half[axis]
		if math.abs(d) < 1e-6 then
			if math.abs(o) > h then
				return nil, nil
			end
		else
			local a, b = (-h - o) / d, (h - o) / d
			low, high = math.max(low, math.min(a, b)), math.min(high, math.max(a, b))
		end
	end
	if low >= high then
		return nil, nil
	end
	return low, high
end

local function solidOf(part: any): any
	local frame, size = part.CFrame, part.Size
	local shape = if part.ClassName == "WedgePart" or part.ClassName == "CornerWedgePart"
		then "Wedge"
		elseif part.ClassName == "Part" then part.Shape.Name
		else "Block"
	local up = if shape == "Cylinder" then frame.RightVector.Y else frame.UpVector.Y
	return {
		Frame = frame,
		Half = size / 2,
		Shape = shape,
		Upright = shape ~= "Ball" and (if shape == "Wedge" then up else math.abs(up)) > 0.9999,
	}
end

-- place: the model of the town. half: from the middle to the rim.
function Ground.read(place: any, half: number): any
	local wide = half * 2
	local count = wide * wide
	local spans: { [number]: { number } } = {}
	for _, part in place:GetDescendants() do
		if not part:IsA("BasePart") or not part.CanCollide then
			continue
		end
		local solid = solidOf(part)
		local frame, h = solid.Frame, solid.Half
		local right, up, look = frame.RightVector, frame.UpVector, frame.LookVector
		local function extent(axis: string): number
			return math.abs(right[axis]) * h.X + math.abs(up[axis]) * h.Y + math.abs(look[axis]) * h.Z
		end
		local rx, ry, rz = extent("X"), extent("Y"), extent("Z")
		if frame.Y - ry > REACH or frame.Y + ry < -8 then
			continue
		end
		for i = math.max(0, math.ceil(frame.X - rx + half - 0.5)), math.min(wide - 1, math.floor(frame.X + rx + half - 0.5)) do
			for k = math.max(0, math.ceil(frame.Z - rz + half - 0.5)), math.min(wide - 1, math.floor(frame.Z + rz + half - 0.5)) do
				local low, high = span(solid, i - half + 0.5, k - half + 0.5)
				if low then
					local cell = k * wide + i
					local list = spans[cell]
					if not list then
						list = {}
						spans[cell] = list
					end
					table.insert(list, low)
					table.insert(list, high :: number)
				end
			end
		end
	end
	local self = setmetatable({
		Half = half,
		Wide = wide,
		Count = count,
		Spans = spans,
		Kind = buffer.create(count),
		Bump = 0, -- cells with something at foot level that one has to step over
		Things = {},
		ThingAt = {},
	}, Ground)
	self:walk()
	self:things()
	self.Free = self:distances(function(cell)
		local kind = buffer.readu8(self.Kind, cell)
		return kind == OPEN or kind == RAISED
	end, true)
	return self
end

-- Every floor in a cell on which a body has room: from below.
local function floorsOf(list: { number }): { number }
	local floors = {}
	for i = 2, #list, 2 do
		local y = list[i]
		local fits = true
		for k = 1, #list, 2 do
			if list[k] < y + HEAD and list[k + 1] > y + STEP then
				fits = false
				break
			end
		end
		if fits then
			table.insert(floors, y)
		end
	end
	return floors
end

-- Out from the middle over everything one can walk on without a jump.
function Ground:walk()
	local wide = self.Wide
	local floors: { [number]: { number } } = {}
	for cell, list in self.Spans do
		floors[cell] = floorsOf(list)
	end
	local reached: { [number]: { number } } = {}
	local middle = (self.Half + 6) * wide + self.Half + 6
	local queue, heights, head = { middle }, { 0 }, 1
	reached[middle] = { 0 }
	while queue[head] do
		local cell, y = queue[head], heights[head]
		head += 1
		local x, z = cell % wide, cell // wide
		for _, way in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local nx, nz = x + way[1], z + way[2]
			if nx < 0 or nz < 0 or nx >= wide or nz >= wide then
				continue
			end
			local other = nz * wide + nx
			local best: number? = nil
			for _, floor in floors[other] or {} do
				if math.abs(floor - y) <= STEP and (not best or floor > best) then
					best = floor
				end
			end
			if best then
				local been = reached[other]
				if not been then
					been = {}
					reached[other] = been
				end
				local isNew = true
				for _, known in been do
					isNew = isNew and math.abs(known - best) > 0.05
				end
				if isNew then
					table.insert(been, best)
					table.insert(queue, other)
					table.insert(heights, best)
				end
			end
		end
	end
	for cell = 0, self.Count - 1 do
		local flat, raised, pit = false, false, false
		for _, y in reached[cell] or {} do
			flat = flat or math.abs(y) <= LEVEL
			raised = raised or (y > LEVEL and y <= UP)
			pit = pit or y < -LEVEL
		end
		buffer.writeu8(self.Kind, cell, if flat then OPEN elseif raised then RAISED elseif pit then PIT else PROP)
		if flat then
			for _, y in reached[cell] do
				if y > 0.3 and y <= LEVEL then
					self.Bump += 1
				end
			end
		end
	end
end

-- Blocked cells that touch each other are one thing.
function Ground:things()
	local wide = self.Wide
	for start = 0, self.Count - 1 do
		if buffer.readu8(self.Kind, start) ~= PROP or self.ThingAt[start] then
			continue
		end
		local thing = { Cells = { start }, High = 0, Box = { math.huge, math.huge, -math.huge, -math.huge } }
		self.ThingAt[start] = thing
		local head = 1
		while thing.Cells[head] do
			local cell = thing.Cells[head]
			head += 1
			local x, z = cell % wide, cell // wide
			local box = thing.Box
			box[1], box[2] = math.min(box[1], x - self.Half), math.min(box[2], z - self.Half)
			box[3], box[4] = math.max(box[3], x - self.Half + 1), math.max(box[4], z - self.Half + 1)
			local list = self.Spans[cell] or {}
			for i = 1, #list, 2 do
				if list[i] < HEAD then
					thing.High = math.max(thing.High, list[i + 1])
				end
			end
			for dx = -1, 1 do
				for dz = -1, 1 do
					local nx, nz = x + dx, z + dz
					local other = nz * wide + nx
					if
						nx >= 0
						and nz >= 0
						and nx < wide
						and nz < wide
						and not self.ThingAt[other]
						and buffer.readu8(self.Kind, other) == PROP
					then
						self.ThingAt[other] = thing
						table.insert(thing.Cells, other)
					end
				end
			end
		end
		local box = thing.Box
		thing.IsWall = math.max(box[3] - box[1], box[4] - box[2]) >= WALL_LONG and thing.High >= WALL_HIGH
		if thing.IsWall then
			for _, cell in thing.Cells do
				buffer.writeu8(self.Kind, cell, WALL)
			end
		end
		table.insert(self.Things, thing)
	end
end

local function lower(f: { number }, count: number): { number }
	local v, z, k, out = { 0 }, { -math.huge, math.huge }, 1, {}
	for q = 1, count - 1 do
		local s
		repeat
			local p = v[k]
			s = ((f[q] + q * q) - (f[p] + p * p)) / (2 * q - 2 * p)
			if s <= z[k] then
				k -= 1
			else
				break
			end
		until k == 0
		k += 1
		v[k], z[k], z[k + 1] = q, s, math.huge
	end
	k = 1
	for q = 0, count - 1 do
		while z[k + 1] < q do
			k += 1
		end
		out[q] = (q - v[k]) ^ 2 + f[v[k]]
	end
	return out
end

-- From every cell to the nearest one for which `inside` is false, in studs. rimToo: beyond the rim everything is outside.
function Ground:distances(inside: (number) -> boolean, rimToo: boolean?): { [number]: number }
	local wide = self.Wide
	local far = 1e9
	local field: { [number]: number } = {}
	for x = 0, wide - 1 do
		local column = {}
		for z = 0, wide - 1 do
			local rim = if rimToo then math.min(z + 1, wide - z, x + 1, wide - x) ^ 2 else far
			column[z] = if inside(z * wide + x) then rim else 0
		end
		local done = lower(column, wide)
		for z = 0, wide - 1 do
			field[z * wide + x] = math.min(done[z], far)
		end
	end
	for z = 0, wide - 1 do
		local row = {}
		for x = 0, wide - 1 do
			row[x] = field[z * wide + x]
		end
		local done = lower(row, wide)
		for x = 0, wide - 1 do
			field[z * wide + x] = math.sqrt(done[x])
		end
	end
	return field
end

function Ground:cell(x: number, z: number): number?
	local i, k = math.floor(x + self.Half), math.floor(z + self.Half)
	if i < 0 or k < 0 or i >= self.Wide or k >= self.Wide then
		return nil
	end
	return k * self.Wide + i
end

-- Open, Raised, Pit, Prop or Wall. The rim is a wall.
function Ground:kind(x: number, z: number): number
	local cell = self:cell(x, z)
	return if cell then buffer.readu8(self.Kind, cell) else WALL
end

-- For every cell of open ground: how wide the widest way is that it lies in, one of WIDTHS or 0.
function Ground:widths(): { [number]: number }
	local out: { [number]: number } = {}
	for _, width in WIDTHS do
		local radius = width / 2
		local toDisc = self:distances(function(cell)
			return self.Free[cell] < radius
		end)
		for cell = 0, self.Count - 1 do
			if self.Free[cell] > 0 and (self.Free[cell] >= radius or toDisc[cell] <= radius) then
				out[cell] = width
			end
		end
	end
	return out
end

-- What a body on the ground runs into on its way; nil if the way is free. Things at least `over` high count.
function Ground:meets(
	x: number,
	z: number,
	dx: number,
	dz: number,
	length: number,
	height: ((number) -> number)?
): (number?, number?)
	for step = 1, length do
		for side = -1, 1 do
			local px, pz = x + dx * step - dz * side * BODY, z + dz * step + dx * side * BODY
			local kind = self:kind(px, pz)
			if height and kind ~= OPEN and kind ~= RAISED then
				-- In the air only what is as high as the body gets in its way.
				local cell, y, isHit = self:cell(px, pz), height(step / length), false
				for i = 1, if cell then #(self.Spans[cell] or {}) else 0, 2 do
					local list = self.Spans[cell :: number]
					isHit = isHit or (list[i] < y + HEAD and list[i + 1] > y + 0.5)
				end
				if cell and not isHit then
					continue
				end
			end
			if kind == PROP or kind == WALL or kind == PIT then
				return kind, step
			end
		end
	end
	return nil, nil
end

local function arc(share: number): number
	return 12 * 4 * share * (1 - share)
end

--[[
	Everything one wants to know, in numbers. tries: how many random places on open ground. spawns: { { x, z } }; board: half
	of the middle square.
]]
function Ground:measure(tries: number, spawns: { { number } }, board: number): { [string]: any }
	local random = Types.Random.new(64)
	local out: { [string]: any } = {}
	local kinds = { [OPEN] = 0, [RAISED] = 0, [PIT] = 0, [PROP] = 0, [WALL] = 0 }
	local outdoors = 0
	for cell = 0, self.Count - 1 do
		local kind = buffer.readu8(self.Kind, cell)
		kinds[kind] += 1
		if kind == OPEN then
			local covered = false
			for i = 1, #(self.Spans[cell] or {}), 2 do
				covered = covered or self.Spans[cell][i] > HEAD
			end
			outdoors += if covered then 0 else 1
		end
	end
	out.Open, out.Outdoors, out.Raised = kinds[OPEN] / self.Count, outdoors / self.Count, kinds[RAISED] / self.Count
	out.Pit, out.Prop, out.Wall = kinds[PIT] / self.Count, kinds[PROP] / self.Count, kinds[WALL] / self.Count
	out.Bump = self.Bump / self.Count
	out.Props, out.Walls = 0, 0
	for _, thing in self.Things do
		if thing.IsWall then
			out.Walls += 1
		else
			out.Props += 1
		end
	end

	local widths = self:widths()
	out.Ways = {}
	for _, width in WIDTHS do
		local count, all = 0, 0
		for cell = 0, self.Count - 1 do
			if buffer.readu8(self.Kind, cell) == OPEN then
				all += 1
				count += if (widths[cell] or 0) >= width then 1 else 0
			end
		end
		table.insert(out.Ways, { Width = width, Share = count / all })
	end

	local points = {}
	while #points < tries do
		local x, z = random:NextNumber(-self.Half, self.Half), random:NextNumber(-self.Half, self.Half)
		local cell = self:cell(x, z)
		if cell and self.Free[cell] >= 2 and self:kind(x, z) == OPEN then
			table.insert(points, { x, z, cell })
		end
	end
	local circles = {}
	for _, point in points do
		table.insert(circles, self.Free[point[3]])
	end
	table.sort(circles)
	out.Circle = {}
	for _, share in { 0.1, 0.25, 0.5, 0.75 } do
		table.insert(out.Circle, circles[math.max(1, math.floor(#circles * share))])
	end

	-- Sixteen ways from every place.
	out.Runs = {}
	for _, run in
		{
			{ "a front dash, 24", 24 },
			{ "a string with its knockback, 26", 26 },
			{ "a launch, 40 far and 12 high", 40, arc },
		} :: { any }
	do
		local met = { [PROP] = 0, [WALL] = 0, [PIT] = 0 }
		for _, point in points do
			for turn = 0, 15 do
				local angle = turn / 16 * 2 * math.pi
				local kind = self:meets(point[1], point[2], math.cos(angle), math.sin(angle), run[2], run[3])
				if kind then
					met[kind] += 1
				end
			end
		end
		local all = #points * 16
		table.insert(out.Runs, { Name = run[1], Prop = met[PROP] / all, Wall = met[WALL] / all, Pit = met[PIT] / all })
	end
	local rough = 0
	for _, point in points do
		for turn = 0, 15 do
			local angle = turn / 16 * 2 * math.pi
			local cell = self:cell(point[1] + math.cos(angle) * 5, point[2] + math.sin(angle) * 5)
			if not cell or buffer.readu8(self.Kind, cell) ~= OPEN or self.Free[cell] < 3 then
				rough += 1
			end
		end
	end
	out.Dive = rough / (#points * 16)

	-- Two people so far apart on open ground: do they see each other over whatever is lower than their heads?
	out.Sight = {}
	for _, apart in { 25, 45, 80 } do
		local seen, all = 0, 0
		for _, point in points do
			local angle = random:NextNumber(0, 2 * math.pi)
			local dx, dz = math.cos(angle), math.sin(angle)
			if self:kind(point[1] + dx * apart, point[2] + dz * apart) ~= OPEN then
				continue
			end
			all += 1
			local clear = true
			for step = 1, apart - 1 do
				local cell = self:cell(point[1] + dx * step, point[2] + dz * step) :: number
				for i = 1, #(self.Spans[cell] or {}), 2 do
					clear = clear and not (self.Spans[cell][i] < 4.5 and self.Spans[cell][i + 1] > 4.5)
				end
			end
			seen += if clear then 1 else 0
		end
		table.insert(out.Sight, { Apart = apart, Share = seen / math.max(1, all) })
	end
	out.ToBoard = self:waysTo(spawns, board)
	return out
end

-- From every spawn to the edge of the Board on foot, in studs, and how much longer than the straight line that is.
function Ground:waysTo(spawns: { { number } }, board: number): { { Studs: number, Detour: number } }
	local wide = self.Wide
	local far, buckets = {}, {}
	local function put(cell: number, at: number)
		if at < (far[cell] or math.huge) then
			far[cell] = at
			local key = math.floor(at)
			buckets[key] = buckets[key] or {}
			table.insert(buckets[key], cell)
		end
	end
	for x = -board, board - 1 do
		for z = -board, board - 1 do
			put(self:cell(x + 0.5, z + 0.5) :: number, 0)
		end
	end
	for key = 0, 900 do
		local list = buckets[key] or {}
		local i = 1
		while list[i] do
			local cell = list[i]
			i += 1
			local at = far[cell]
			if math.floor(at) ~= key then
				continue
			end
			for dx = -1, 1 do
				for dz = -1, 1 do
					local x, z = cell % wide + dx, cell // wide + dz
					if x >= 0 and z >= 0 and x < wide and z < wide and self.Free[z * wide + x] >= 2 then
						put(z * wide + x, at + math.sqrt(dx * dx + dz * dz))
					end
				end
			end
		end
	end
	local out = {}
	for _, spawn in spawns do
		local dx = math.max(0, math.abs(spawn[1]) - board)
		local dz = math.max(0, math.abs(spawn[2]) - board)
		-- Along and across a raster one goes in eight directions.
		local straight = math.max(dx, dz) + (math.sqrt(2) - 1) * math.min(dx, dz)
		local studs = far[self:cell(spawn[1], spawn[2]) :: number] or math.huge
		table.insert(out, { Studs = studs, Detour = studs / math.max(1, straight) })
	end
	return out
end

-- The same as lines of text.
function Ground.describe(m: { [string]: any }): string
	local lines = {}
	local function line(...)
		table.insert(lines, string.format(...))
	end
	line(
		"open flat ground %.1f %% (under the sky %.1f %%), walked up to %.1f %%, stairs down %.1f %%",
		m.Open * 100,
		m.Outdoors * 100,
		m.Raised * 100,
		m.Pit * 100
	)
	line(
		"in the way: %d big things on %.1f %% of the table, %d small ones on %.1f %%; edges at foot level %.1f %%",
		m.Walls,
		m.Wall * 100,
		m.Props,
		m.Prop * 100,
		m.Bump * 100
	)
	for _, way in m.Ways do
		line("  %3.0f %% of the open ground lies in a way at least %d wide", way.Share * 100, way.Width)
	end
	line(
		"free circle around a place: a tenth under %.0f, a quarter under %.0f, half under %.0f, three quarters under %.0f studs",
		table.unpack(m.Circle)
	)
	for _, run in m.Runs do
		line(
			"%s: caught by a small thing %.1f %%, against something big %.1f %%, down the stairs %.1f %%",
			run.Name,
			run.Prop * 100,
			run.Wall * 100,
			run.Pit * 100
		)
	end
	line("a dive that comes down on or against something: %.1f %%", m.Dive * 100)
	for _, sight in m.Sight do
		line("two people %d apart see each other: %.0f %%", sight.Apart, sight.Share * 100)
	end
	local far, detour = {}, 0
	for i, way in m.ToBoard do
		far[i] = string.format("%.0f", way.Studs)
		detour = math.max(detour, way.Detour)
	end
	line("from the spawns to the Board: %s studs; the longest detour %.2f", table.concat(far, ", "), detour)
	return table.concat(lines, "\n")
end

return Ground
