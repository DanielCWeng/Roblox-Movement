--!native
--!optimize 2
--[[
	Cover: how much of a client's picture the effects take up, and how much of each fighter they hide.
	Counted with rays on a coarse grid instead of a drawn picture: a hundred moments a second and not one. Every effect
	counts as much as it is opaque; what lies flat on the floor is counted by itself, because nobody stands behind it.
]]

local roblox = require("@lune/roblox")

local Instances = require("./Instances")
local Parts = require("./Parts")
local Types = require("./Types")

local F = Instances.Fields
local PROPS, CHILDREN, INFO, DATA = F.props, F.children, F.info, F.data

local Cover = {}

local WIDE, HIGH = 32, 18 -- rays over the whole picture
local ACROSS, DOWN = 11, 18 -- rays over one fighter
local FLAT = 0.45 -- studs over the floor up to which something lies on it
local SOLID = 0.5 -- transparency under which a part of a fighter counts as visible
local COAT_STUDS, COAT_SIZE = 0.4, 1.35 -- how near to a limb and how much larger than it a coat of paint is
local AWAY = 5000 -- studs up: where the pool keeps what nobody uses

local LIMBS = { Head = true, UpperTorso = true, LowerTorso = true }
for _, side in { "Left", "Right" } do
	for _, limb in { "UpperArm", "LowerArm", "Hand", "UpperLeg", "LowerLeg", "Foot" } do
		LIMBS[side .. limb] = true
	end
end

type Solid = {
	Kind: string, -- Box, Round (ball or egg), Drum, Wedge, Sheet
	Alpha: number,
	-- its middle, its axes and half its size, seen from the camera
	P: { number },
	R: { number },
	H: { number },
	Name: string,
	Item: any,
	On: string?, -- the fighter on whose limb it lies like a coat of paint: the white of a hit hides nobody
}

export type Look = {
	Air: number, -- share of the picture behind effects in the air
	Floor: number, -- and behind those on the floor
	Hidden: { [string]: number }, -- by fighter: the share of them that effects take away; none for those who aren't in the picture
	Behind: { [string]: number }, -- share of a fighter that stands behind another one: the camera's fault, not an effect's
	By: { [string]: { [string]: number } }, -- which parts did it, for finding the culprit
}

local function kindOf(part: any): string
	for _, child in part[CHILDREN] do
		if child[INFO].name == "SpecialMesh" then
			return "Round"
		end
	end
	local shape = Parts.shapeOf(part)
	return if shape == "Ball"
		then "Round"
		elseif shape == "Cylinder" then "Drum"
		elseif shape == "Wedge" then "Wedge"
		else "Box"
end

local function opacity(part: any): number
	return (1 - part.Transparency) * (1 - (part[PROPS].LocalTransparencyModifier or 0))
end

local function solid(camera: any, part: any, alpha: number): Solid
	local at = camera:ToObjectSpace(part[PROPS].CFrame)
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = at:GetComponents()
	local size = part.Size
	return {
		Kind = kindOf(part),
		Alpha = alpha,
		P = { x, y, z },
		R = { r00, r01, r02, r10, r11, r12, r20, r21, r22 },
		H = { size.X / 2, size.Y / 2, size.Z / 2 },
		Name = part.Name,
		Item = part,
	}
end

-- How far along the ray (dx, dy, -1) from the eye the solid begins, or nil.
local function enter(s: Solid, dx: number, dy: number): number?
	local p, r, h = s.P, s.R, s.H
	local px, py, pz = p[1], p[2], p[3]
	-- the ray in the part's own space
	local ox = -(r[1] * px + r[4] * py + r[7] * pz)
	local oy = -(r[2] * px + r[5] * py + r[8] * pz)
	local oz = -(r[3] * px + r[6] * py + r[9] * pz)
	local vx = r[1] * dx + r[4] * dy - r[7]
	local vy = r[2] * dx + r[5] * dy - r[8]
	local vz = r[3] * dx + r[6] * dy - r[9]
	local hx, hy, hz = h[1], h[2], h[3]
	if s.Kind == "Round" then
		ox, oy, oz, vx, vy, vz = ox / hx, oy / hy, oz / hz, vx / hx, vy / hy, vz / hz
		local a, b, c = vx * vx + vy * vy + vz * vz, ox * vx + oy * vy + oz * vz, ox * ox + oy * oy + oz * oz - 1
		local under = b * b - a * c
		if under < 0 then
			return nil
		end
		local t = (-b - math.sqrt(under)) / a
		return if t > 0.1 then t else nil
	end
	local near, far = 0.1, math.huge
	local function slab(o: number, v: number, half: number)
		if math.abs(v) < 1e-9 then
			if math.abs(o) > half then
				near = math.huge
			end
			return
		end
		local a, b = (-half - o) / v, (half - o) / v
		if a > b then
			a, b = b, a
		end
		near, far = math.max(near, a), math.min(far, b)
	end
	slab(ox, vx, hx)
	if s.Kind == "Drum" then
		local radius = math.min(hy, hz)
		local a, b, c = vy * vy + vz * vz, oy * vy + oz * vz, oy * oy + oz * oz - radius * radius
		local under = b * b - a * c
		if under < 0 or a < 1e-12 then
			return if a < 1e-12 and c <= 0 and near <= far then near else nil
		end
		local root = math.sqrt(under)
		near, far = math.max(near, (-b - root) / a), math.min(far, (-b + root) / a)
	else
		slab(oy, vy, hy)
		slab(oz, vz, hz)
		if s.Kind == "Wedge" and near <= far then
			-- the slope runs from the lower front edge (-z) to the upper back one
			local v, o = vy * hz - vz * hy, oy * hz - oz * hy
			if math.abs(v) > 1e-9 then
				if v < 0 then
					near = math.max(near, -o / v)
				else
					far = math.min(far, -o / v)
				end
			elseif o > 0 then
				return nil
			end
		end
	end
	return if near <= far and far > 0.1 then near else nil
end

-- The rectangle of the picture a solid can be seen in: from, to, in the units of dx and dy. nil if it is behind the eye.
local function bounds(s: Solid): (number?, number, number, number)
	local p, r, h = s.P, s.R, s.H
	local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
	local behind = 0
	for i = 0, 7 do
		local a = if i % 2 == 0 then -h[1] else h[1]
		local b = if i // 2 % 2 == 0 then -h[2] else h[2]
		local c = if i // 4 == 0 then -h[3] else h[3]
		local x = p[1] + r[1] * a + r[2] * b + r[3] * c
		local y = p[2] + r[4] * a + r[5] * b + r[6] * c
		local z = p[3] + r[7] * a + r[8] * b + r[9] * c
		if z > -0.1 then
			behind += 1
			continue
		end
		x, y = x / -z, y / -z
		x0, x1, y0, y1 = math.min(x0, x), math.max(x1, x), math.min(y0, y), math.max(y1, y)
	end
	if behind == 8 then
		return nil, 0, 0, 0
	elseif behind > 0 then
		return -math.huge, math.huge, -math.huge, math.huge
	end
	return x0, x1, y0, y1
end

-- Trails as flat boxes between their points: close enough for a grid this coarse.
local function sheets(camera: any, trail: any, now: number, into: { Solid })
	local list = trail[DATA].points
	local life = math.max(trail.Lifetime, 1e-3)
	for i = 2, #list do
		local a, b = list[i - 1], list[i]
		if a.gap then
			continue
		end
		local t = math.clamp((now - b.t) / life, 0, 1)
		local alpha = 1 - Types.sampleNumber(trail.Transparency, t)
		local middle, before = (b.a + b.b) / 2, (a.a + a.b) / 2
		local along, side = middle - before, (b.a - b.b) * Types.sampleNumber(trail.WidthScale, t)
		if alpha < 0.03 or along.Magnitude < 0.01 or side.Magnitude < 0.02 then
			continue
		end
		local normal = along:Cross(side)
		if normal.Magnitude < 1e-4 then
			continue
		end
		local x, y = along.Unit, normal.Unit
		local frame = roblox.CFrame.fromMatrix((middle + before) / 2, x, y, x:Cross(y))
		local at = camera:ToObjectSpace(frame)
		local px, py, pz, r00, r01, r02, r10, r11, r12, r20, r21, r22 = at:GetComponents()
		table.insert(into, {
			Kind = "Box",
			Alpha = alpha * (1 - (trail[PROPS].LocalTransparencyModifier or 0)),
			P = { px, py, pz },
			R = { r00, r01, r02, r10, r11, r12, r20, r21, r22 },
			H = { along.Magnitude / 2, 0.01, side.Magnitude / 2 },
			Name = "Trail",
			Item = trail,
		})
	end
end

--[[
	client: a viewer Machine. fighters: { [name] = model on that client }. floor: its height.
	known: the parts of the fighters that are their own; everything else on them counts as an effect. See Cover.own.
]]
function Cover.look(client: any, fighters: { [string]: any }, known: { [any]: boolean }, floor: number): Look
	local workspace = client:service("Workspace")
	local camera = workspace.CurrentCamera
	local eye = camera[PROPS].CFrame
	local tall = math.tan(math.rad(camera.FieldOfView) / 2)
	local size = camera.ViewportSize
	local wide = tall * size.X / size.Y
	local now = client.world.time

	local effects: { Solid } = {}
	local function effect(item: any)
		local class = item[INFO].name
		if class == "Trail" then
			sheets(eye, item, now, effects)
		elseif item:IsA("BasePart") then
			local alpha = opacity(item)
			if alpha > 0.02 and item[PROPS].CFrame.Position.Y < AWAY then
				table.insert(effects, solid(eye, item, alpha))
			end
		end
	end
	local bodies: { [string]: { Solid } } = {}
	for name, model in fighters do
		local own = {}
		Instances.eachDescendant(model, function(item)
			if item[INFO].name == "Trail" then
				effect(item)
			elseif item:IsA("BasePart") then
				if known[item] or LIMBS[item.Name] then
					local alpha = opacity(item)
					if alpha > SOLID then
						table.insert(own, solid(eye, item, 1))
					end
				else
					effect(item)
				end
			end
		end)
		bodies[name] = own
	end
	for _, folder in workspace[CHILDREN] do
		if folder.Name == "Effects" or folder.Name == "Rubble" or folder.Name == "Scenes" then
			Instances.eachDescendant(folder, effect)
		end
	end

	local function coats(s: Solid, limb: Solid): boolean
		local dx, dy, dz = s.P[1] - limb.P[1], s.P[2] - limb.P[2], s.P[3] - limb.P[3]
		if dx * dx + dy * dy + dz * dz > COAT_STUDS * COAT_STUDS then
			return false
		end
		for i = 1, 3 do
			if s.H[i] > limb.H[i] * COAT_SIZE + 0.05 or s.H[i] < limb.H[i] / COAT_SIZE - 0.05 then
				return false
			end
		end
		return true
	end
	for name, own in bodies do
		for _, limb in own do
			if LIMBS[limb.Name] then
				for _, s in effects do
					if not s.On and coats(s, limb) then
						s.On = name
					end
				end
			end
		end
	end

	local seen: { any } = {}
	for _, s in effects do
		local x0, x1, y0, y1 = bounds(s)
		if x0 and x0 < wide and x1 > -wide and y0 < tall and y1 > -tall then
			table.insert(seen, { S = s, X0 = x0, X1 = x1, Y0 = y0, Y1 = y1 })
		end
	end

	-- What the camera's own directions are in the world, for the floor.
	local _, eyeY, _, _, _, _, up0, up1, up2 = eye:GetComponents()
	local function floorAt(dx: number, dy: number, height: number): number
		local down = up0 * dx + up1 * dy - up2
		return if down < -1e-6 then (height - eyeY) / down else math.huge
	end

	-- Nothing under the floor hides anything.
	local function through(
		dx: number,
		dy: number,
		before: number,
		whom: string?,
		by: { [string]: number }?
	): (number, number)
		local bottom = floorAt(dx, dy, floor)
		local flat = floorAt(dx, dy, floor + FLAT)
		local air, low = 1, 1
		local limit = math.min(before, bottom + 0.05)
		for _, e in seen do
			if whom and e.S.On == whom or dx < e.X0 or dx > e.X1 or dy < e.Y0 or dy > e.Y1 then
				continue
			end
			local t = enter(e.S, dx, dy)
			if t and t < limit then
				if t >= flat then
					low *= 1 - e.S.Alpha
				else
					air *= 1 - e.S.Alpha
				end
				if by then
					by[e.S.Name] = (by[e.S.Name] or 0) + e.S.Alpha
				end
			end
		end
		return air, low
	end

	local air, low = 0, 0
	for i = 1, WIDE do
		local dx = ((i - 0.5) / WIDE * 2 - 1) * wide
		for j = 1, HIGH do
			local dy = ((j - 0.5) / HIGH * 2 - 1) * tall
			local a, l = through(dx, dy, math.huge)
			air += 1 - a
			low += a * (1 - l)
		end
	end

	local hidden, behind, by = {}, {}, {}
	local function boxesOf(own: { Solid }): { any }
		local boxes = {}
		for _, s in own do
			local x0, x1, y0, y1 = bounds(s)
			if x0 and x0 > -math.huge then
				table.insert(boxes, { S = s, X0 = x0, X1 = x1, Y0 = y0, Y1 = y1 })
			end
		end
		return boxes
	end
	local function nearest(boxes: { any }, dx: number, dy: number): number
		local depth = math.huge
		for _, box in boxes do
			if dx >= box.X0 and dx <= box.X1 and dy >= box.Y0 and dy <= box.Y1 then
				depth = math.min(depth, enter(box.S, dx, dy) or math.huge)
			end
		end
		return depth
	end
	local all = {}
	for name, own in bodies do
		all[name] = boxesOf(own)
	end
	for name, boxes in all do
		local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
		for _, box in boxes do
			x0, x1, y0, y1 = math.min(x0, box.X0), math.max(x1, box.X1), math.min(y0, box.Y0), math.max(y1, box.Y1)
		end
		x0, x1, y0, y1 = math.max(x0, -wide), math.min(x1, wide), math.max(y0, -tall), math.min(y1, tall)
		if #boxes < 8 or x0 >= x1 or y0 >= y1 then
			continue -- gone, or out of the picture
		end
		local count, lost, covered, culprits = 0, 0, 0, {}
		for i = 1, ACROSS do
			local dx = x0 + (x1 - x0) * (i - 0.5) / ACROSS
			for j = 1, DOWN do
				local dy = y0 + (y1 - y0) * (j - 0.5) / DOWN
				local depth = nearest(boxes, dx, dy)
				if depth < math.huge then
					count += 1
					local before = math.huge
					for other, others in all do
						if other ~= name then
							before = math.min(before, nearest(others, dx, dy))
						end
					end
					if before < depth then
						covered += 1 -- no effect takes away what a body hides already
					else
						local a, l = through(dx, dy, depth, name, culprits)
						lost += 1 - a * l
					end
				end
			end
		end
		if count > 0 then
			hidden[name], behind[name] = lost / count, covered / count
			for part, sum in culprits do
				culprits[part] = sum / count
			end
			by[name] = culprits
		end
	end
	return { Air = air / (WIDE * HIGH), Floor = low / (WIDE * HIGH), Hidden = hidden, Behind = behind, By = by }
end

-- Everything that belongs to a fighter before anything has happened: clothes, hair, what they carry.
function Cover.own(models: { [string]: any }): { [any]: boolean }
	local known = {}
	for _, model in models do
		Instances.eachDescendant(model, function(item)
			if item:IsA("BasePart") then
				known[item] = true
			end
		end)
	end
	return known
end

return Cover
