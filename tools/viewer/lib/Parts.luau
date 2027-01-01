--[[
	Parts: BasePart, Model, Attachment and joints, plus every spatial query on the Workspace.

	Parts joined by Motor6D, Weld, WeldConstraint or BallSocketConstraint form an assembly, as in the engine: moving
	one part moves them all, and joint transforms are applied once per physics step (`Parts.solve`).
]]

local roblox = require("@lune/roblox")

local ClassDb = require("./ClassDb")
local Instances = require("./Instances")
local Shapes = require("./Shapes")
local Types = require("./Types")

local Parts = {}

local F = Instances.Fields
local PROPS, CHILDREN, PARENT, MACHINE, ZONE, INFO, DATA, SIGNALS =
	F.props, F.children, F.parent, F.machine, F.zone, F.info, F.data, F.signals

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local IDENTITY = CFrame.identity
local ZERO = Vector3.zero

-- Grid used to find parts near a ray or box. Parts bigger than MAX_CELLS cells are kept in a separate list.
local CELL = 16
local MAX_CELLS = 64
local SETTLE_SECONDS = 1
local CORNER = 1.74 -- how far a box grown by 1 on every side reaches at its corners

------------------------------------------------------------------------------------------------
-- Per-machine state
------------------------------------------------------------------------------------------------

function Parts.newSpace(): any
	return {
		parts = {}, -- every BasePart in the Workspace
		loose = {}, -- those that are not anchored
		joints = {}, -- joint instances in the Workspace
		jointed = {}, -- part -> assembly
		assemblies = {},
		jointsDirty = false,
		grid = {},
		big = {},
		moving = {}, -- parts whose CFrame changed recently, and when: not in the grid
		flocks = {}, -- the same parts, those of one model together: { parts, stale, box around them all }
		groups = { Default = {} }, -- collision group -> { other = false }
		touchers = {},
	}
end

local function shapeOf(part: any): string
	local class = part[INFO].name
	if class == "Part" or class == "SpawnLocation" or class == "Seat" then
		local shape = part.Shape and part.Shape.Name or "Block"
		return if class == "Part" then shape else "Block"
	elseif class == "WedgePart" then
		return "Wedge"
	end
	return "Block"
end
Parts.shapeOf = shapeOf

local function bounds(part: any): any
	local data = part[DATA]
	if data.bounds then
		return data.bounds
	end
	local props = part[PROPS]
	local half = props.Size / 2
	local x, y, z, m00, m01, m02, m10, m11, m12, m20, m21, m22 = props.CFrame:GetComponents()
	local hx, hy, hz = half.X, half.Y, half.Z
	local ex = math.abs(m00) * hx + math.abs(m01) * hy + math.abs(m02) * hz
	local ey = math.abs(m10) * hx + math.abs(m11) * hy + math.abs(m12) * hz
	local ez = math.abs(m20) * hx + math.abs(m21) * hy + math.abs(m22) * hz
	data.bounds = { x - ex, y - ey, z - ez, x + ex, y + ey, z + ez }
	data.half = half
	data.shape = shapeOf(part)
	return data.bounds
end
Parts.bounds = bounds

local function key(x: number, y: number, z: number): number
	return (x + 4096) * 67108864 + (y + 4096) * 8192 + (z + 4096)
end

local function joinFlock(space: any, part: any)
	local key = part[PARENT]
	while key and key[INFO].name ~= "Model" and key[PARENT] do
		key = key[PARENT]
	end
	key = key or part
	local flock = space.flocks[key]
	if not flock then
		flock = { key = key, parts = {}, stale = true, box = nil }
		space.flocks[key] = flock
	end
	flock.parts[part] = true
	flock.stale = true
	part[DATA].flock = flock
end

local function leaveFlock(space: any, part: any)
	local flock = part[DATA].flock
	if flock then
		part[DATA].flock = nil
		flock.parts[part] = nil -- the box may be too large now, which does no harm
		if next(flock.parts) == nil then
			space.flocks[flock.key] = nil
		end
	end
end

-- Calls test for the moving parts of every model that comes near this box.
local function eachMoving(space: any, x0, y0, z0, x1, y1, z1, test: (any) -> ())
	for _, flock in space.flocks do
		if flock.stale then
			local ax, ay, az, bx, by, bz = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
			for part in flock.parts do
				local b = part[DATA].bounds or bounds(part)
				ax, ay, az = math.min(ax, b[1]), math.min(ay, b[2]), math.min(az, b[3])
				bx, by, bz = math.max(bx, b[4]), math.max(by, b[5]), math.max(bz, b[6])
			end
			flock.box = { ax, ay, az, bx, by, bz }
			flock.stale = false
		end
		local b = flock.box
		if b[1] <= x1 and b[4] >= x0 and b[2] <= y1 and b[5] >= y0 and b[3] <= z1 and b[6] >= z0 then
			for part in flock.parts do
				test(part)
			end
		end
	end
end

local function unindex(space: any, part: any)
	local data = part[DATA]
	if data.cells then
		for _, k in data.cells do
			local cell = space.grid[k]
			if cell then
				cell[part] = nil
			end
		end
		data.cells = nil
	end
	space.big[part] = nil
	space.moving[part] = nil
	leaveFlock(space, part)
end

local function index(space: any, part: any)
	unindex(space, part)
	local data = part[DATA]
	local b = bounds(part)
	local x0, y0, z0 = b[1] // CELL, b[2] // CELL, b[3] // CELL
	local x1, y1, z1 = b[4] // CELL, b[5] // CELL, b[6] // CELL
	if (x1 - x0 + 1) * (y1 - y0 + 1) * (z1 - z0 + 1) > MAX_CELLS then
		space.big[part] = true
		return
	end
	local cells = {}
	for x = x0, x1 do
		for y = y0, y1 do
			for z = z0, z1 do
				local k = key(x, y, z)
				local cell = space.grid[k]
				if not cell then
					cell = {}
					space.grid[k] = cell
				end
				cell[part] = true
				table.insert(cells, k)
			end
		end
	end
	data.cells = cells
end

-- Out of the grid for as long as it moves.
local function markMoving(space: any, part: any, now: number)
	local flock = part[DATA].flock
	if flock then
		flock.stale = true
	else
		unindex(space, part)
		joinFlock(space, part)
	end
	space.moving[part] = now
end

local function touchGeometry(part: any)
	local data = part[DATA]
	data.bounds = nil
	if part[ZONE] and data.space then
		markMoving(data.space, part, part[MACHINE].clock())
	end
end

-- No ray and no box finds this part any more, until it moves again.
Parts.leaveOut = unindex

-- Puts parts that have stopped moving back in the grid: anchored ones at once, as most are placed once and stay (a town that
-- has just been built would otherwise be tested part by part for a second), the others once they have come to rest.
function Parts.settle(machine: any)
	local space = machine.space
	local now = machine.clock()
	for part, at in space.moving do
		if now - at > (if part[PROPS].Anchored then 0 else SETTLE_SECONDS) then
			index(space, part)
		end
	end
end

------------------------------------------------------------------------------------------------
-- Assemblies
------------------------------------------------------------------------------------------------

local RIGID = {
	AnimationConstraint = true,
	Motor6D = true,
	Motor = true,
	Weld = true,
	WeldConstraint = true,
	RigidConstraint = true,
	BallSocketConstraint = true,
	Snap = true,
}

local LIMP_TORQUE = 200 -- a force-based joint weaker than this cannot hold a limb up

-- Avatars carry a ball socket beside every AnimationConstraint: it only matters once that one lets go.
local function letsGo(joint: any): boolean
	local p = joint[PROPS]
	return p.IsKinematic == false and (p.MaxTorque or math.huge) < LIMP_TORQUE
end

local function jointParts(joint: any): (any, any)
	local p = joint[PROPS]
	if p.Enabled == false or letsGo(joint) then
		return nil, nil
	end
	if p.Part0 or p.Part1 then
		return p.Part0, p.Part1
	end
	local a0, a1 = p.Attachment0, p.Attachment1
	return a0 and a0[PARENT], a1 and a1[PARENT]
end

-- How a limb hangs once a ragdoll has replaced its motor: arms and legs splayed, in degrees.
local LIMP = {
	UpperTorso = { -6, 8, 0 },
	Head = { 12, 25, 0 },
	LeftUpperArm = { 20, 0, -65 },
	RightUpperArm = { -15, 0, 80 },
	LeftLowerArm = { 25, 0, 0 },
	RightLowerArm = { 40, 0, 0 },
	LeftUpperLeg = { 12, 0, -14 },
	RightUpperLeg = { 30, 0, 18 },
	LeftLowerLeg = { -20, 0, 0 },
	RightLowerLeg = { -45, 0, 0 },
}
local LIMP_RATE = 7

local function limpTarget(limb: any): any
	local r = LIMP[limb[PROPS].Name]
	return if r then CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3])) else IDENTITY
end

-- Offset of Part1 in Part0's space.
local function jointOffset(joint: any): any
	local p = joint[PROPS]
	local class = joint[INFO].name
	if class == "WeldConstraint" then
		return joint[DATA].offset
	elseif class == "Motor6D" or class == "Motor" then
		return (p.C0 or IDENTITY) * (p.Transform or IDENTITY) * (p.C1 or IDENTITY):Inverse()
	elseif class == "RigidConstraint" or class == "BallSocketConstraint" or class == "AnimationConstraint" then
		local a0 = p.Attachment0[PROPS].CFrame or IDENTITY
		local a1 = p.Attachment1[PROPS].CFrame or IDENTITY
		if class == "AnimationConstraint" then
			return a0 * (p.Transform or IDENTITY) * a1:Inverse()
		end
		if class == "BallSocketConstraint" then
			return a0 * joint[DATA].limp * a1:Inverse()
		end
		return a0 * a1:Inverse()
	end
	return (p.C0 or IDENTITY) * (p.C1 or IDENTITY):Inverse()
end

-- A ball socket takes over a limb where it is now, then lets it sag to its limp pose.
local function startHanging(joint: any)
	local data = joint[DATA]
	if data.limp then
		return
	end
	local a0, a1 = joint[PROPS].Attachment0, joint[PROPS].Attachment1
	local w0 = a0[PARENT][PROPS].CFrame * (a0[PROPS].CFrame or IDENTITY)
	local w1 = a1[PARENT][PROPS].CFrame * (a1[PROPS].CFrame or IDENTITY)
	data.limp = w0:ToObjectSpace(w1).Rotation
	data.target = limpTarget(a1[PARENT])
end

local function rootRank(part: any): number
	local p = part[PROPS]
	local size = p.Size
	return (if p.Anchored then 1e12 else 0)
		+ (p.RootPriority or 0) * 1e9
		+ (if p.Name == "HumanoidRootPart" then 1e8 else 0)
		+ (if p.Massless then 0 else size.X * size.Y * size.Z)
end

local function rebuild(space: any)
	space.jointsDirty = false
	local links: { [any]: { any } } = {}
	local function link(a: any, b: any, joint: any, forward: boolean)
		links[a] = links[a] or {}
		table.insert(links[a], { other = b, joint = joint, forward = forward })
	end
	for joint in space.joints do
		local a, b = jointParts(joint)
		if a and b and a ~= b and a[ZONE] and a[ZONE] == b[ZONE] then
			local data = joint[DATA]
			if joint[INFO].name == "WeldConstraint" and not data.offset then
				data.offset = a[PROPS].CFrame:ToObjectSpace(b[PROPS].CFrame)
			end
			link(a, b, joint, true)
			link(b, a, joint, false)
		end
	end
	-- A stiff joint wins over the ball socket next to it; the id keeps runs identical.
	for _, list in links do
		table.sort(list, function(x, y)
			local bx, by = x.joint[INFO].name == "BallSocketConstraint", y.joint[INFO].name == "BallSocketConstraint"
			if bx ~= by then
				return by
			end
			return x.joint[F.id] < y.joint[F.id]
		end)
	end
	local hanging = {}
	local old = space.jointed
	space.jointed, space.assemblies = {}, {}
	local ordered = {}
	for part in links do
		table.insert(ordered, part)
	end
	table.sort(ordered, function(a, b)
		local ra, rb = rootRank(a), rootRank(b)
		if ra ~= rb then
			return ra > rb
		end
		return a[F.id] < b[F.id]
	end)
	for _, root in ordered do
		if not space.jointed[root] then
			local assembly = { root = root, parts = { root }, steps = {}, velocity = ZERO, spin = ZERO }
			local before = old[root]
			if before and before.root == root then
				assembly.velocity, assembly.spin = before.velocity, before.spin
				assembly.body = before.body
			end
			space.jointed[root] = assembly
			local queue, head = { root }, 1
			while head <= #queue do
				local part = queue[head]
				head += 1
				for _, l in links[part] or {} do
					if not space.jointed[l.other] then
						space.jointed[l.other] = assembly
						table.insert(assembly.parts, l.other)
						table.insert(
							assembly.steps,
							{ parent = part, child = l.other, joint = l.joint, forward = l.forward }
						)
						table.insert(queue, l.other)
						if l.joint[INFO].name == "BallSocketConstraint" then
							hanging[l.joint] = true
							startHanging(l.joint)
						end
					end
				end
			end
			table.insert(space.assemblies, assembly)
		end
	end
	for joint in space.joints do
		if not hanging[joint] then
			joint[DATA].limp = nil
		end
	end
end

-- The assembly a part belongs to (single parts get one on demand).
function Parts.assembly(part: any): any
	local space = part[DATA].space
	if not space then
		local data = part[DATA]
		data.single = data.single or { root = part, parts = { part }, steps = {}, velocity = ZERO, spin = ZERO }
		return data.single
	end
	if space.jointsDirty then
		rebuild(space)
	end
	local assembly = space.jointed[part]
	if not assembly then
		local data = part[DATA]
		data.single = data.single or { root = part, parts = { part }, steps = {}, velocity = ZERO, spin = ZERO }
		return data.single
	end
	return assembly
end

local function rawSetCFrame(part: any, cf: any)
	part[PROPS].CFrame = cf
	touchGeometry(part)
end
Parts.rawSetCFrame = rawSetCFrame

-- Moves a whole assembly so that `part` ends up at `cf`, without telling anyone (physics, replication).
function Parts.move(part: any, cf: any)
	local assembly = Parts.assembly(part)
	if #assembly.parts == 1 then
		rawSetCFrame(part, cf)
		return
	end
	local delta = cf * part[PROPS].CFrame:Inverse()
	for _, p in assembly.parts do
		rawSetCFrame(p, if p == part then cf else delta * p[PROPS].CFrame)
	end
end

local function firePlaced(part: any)
	if next(part[SIGNALS]) then
		Instances.fire(part, "\1prop:CFrame")
		Instances.fire(part, "\1prop:Position")
		Instances.fire(part, "Changed", "CFrame")
	end
end

-- Applies joint transforms: every part follows its parent joint from the assembly root outwards.
function Parts.solve(machine: any, dt: number)
	local space = machine.space
	if space.jointsDirty then
		rebuild(space)
	end
	for _, assembly in space.assemblies do
		for _, step in assembly.steps do
			local joint = step.joint
			local data = joint[DATA]
			if data.limp and data.target then
				data.limp = data.limp:Lerp(data.target, 1 - math.exp(-LIMP_RATE * dt))
			end
			local offset = jointOffset(joint)
			local parent = step.parent[PROPS].CFrame
			local cf = if step.forward then parent * offset else parent * offset:Inverse()
			local child = step.child
			child[PROPS].CFrame = cf
			touchGeometry(child)
		end
	end
end

------------------------------------------------------------------------------------------------
-- BasePart
------------------------------------------------------------------------------------------------

ClassDb.created("BasePart", function(self)
	local props = self[PROPS]
	props.CFrame = IDENTITY
	props.Size = self[INFO].defaults.Size or Vector3.new(4, 1.2, 2)
	self[DATA] = { order = self[MACHINE].nextId }
end)

ClassDb.zone("BasePart", function(self, zone, old)
	local machine = self[MACHINE]
	local data = self[DATA]
	local inside = zone ~= nil and zone[INFO].name == "Workspace"
	local space = machine.space
	if inside and not data.space then
		data.space = space
		space.parts[self] = true
		if not self[PROPS].Anchored then
			space.loose[self] = true
		end
		markMoving(space, self, machine.clock())
	elseif not inside and data.space then
		unindex(space, self)
		space.parts[self] = nil
		space.loose[self] = nil
		if space.jointed[self] then
			space.jointsDirty = true
		end
		data.space = nil
	end
end)

ClassDb.onChange("BasePart", "Anchored", function(self, on)
	local data = self[DATA]
	if data.space then
		data.space.loose[self] = if on then nil else true
		if data.space.jointed[self] then
			data.space.jointsDirty = true
		end
		if on then
			local assembly = Parts.assembly(self)
			assembly.velocity, assembly.spin = ZERO, ZERO
		end
	end
end)
ClassDb.onChange("BasePart", "Size", touchGeometry)
ClassDb.onChange("Part", "Shape", touchGeometry)

local function placed(self: any, cf: any)
	local x = cf.X
	if x ~= x then
		self[MACHINE]:log("warn", `{Instances.fullName(self)}.CFrame was set to NaN`)
		return
	end
	Parts.move(self, cf)
	local machine = self[MACHINE]
	if machine.onProperty and self[ZONE] then
		machine.onProperty(self, "CFrame", cf)
	end
	firePlaced(self)
end

ClassDb.setter("BasePart", "CFrame", placed)
ClassDb.getter("BasePart", "Position", function(self)
	return self[PROPS].CFrame.Position
end)
ClassDb.setter("BasePart", "Position", function(self, position)
	placed(self, self[PROPS].CFrame.Rotation + position)
end)

local function degrees(cf: any, order: string): any
	local x, y, z
	if order == "YXZ" then
		x, y, z = cf:ToEulerAnglesYXZ()
	else
		x, y, z = cf:ToEulerAnglesXYZ()
	end
	return Vector3.new(math.deg(x), math.deg(y), math.deg(z))
end

local function rotated(self: any, v: any, order: string)
	local position = self[PROPS].CFrame.Position
	local x, y, z = math.rad(v.X), math.rad(v.Y), math.rad(v.Z)
	local rotation = if order == "YXZ" then CFrame.fromEulerAnglesYXZ(x, y, z) else CFrame.fromEulerAnglesXYZ(x, y, z)
	placed(self, rotation + position)
end

ClassDb.getter("BasePart", "Orientation", function(self)
	return degrees(self[PROPS].CFrame, "YXZ")
end)
ClassDb.setter("BasePart", "Orientation", function(self, v)
	rotated(self, v, "YXZ")
end)
ClassDb.getter("BasePart", "Rotation", function(self)
	return degrees(self[PROPS].CFrame, "XYZ")
end)
ClassDb.setter("BasePart", "Rotation", function(self, v)
	rotated(self, v, "XYZ")
end)
ClassDb.setter("BasePart", "BrickColor", function(self, value)
	self.Color = value.Color
end)
ClassDb.getter("BasePart", "BrickColor", function(self)
	local c = self.Color
	return (roblox :: any).BrickColor.new(c.R, c.G, c.B)
end)

local DENSITY = { Neon = 0.7, Metal = 7.85, Wood = 0.35, Glass = 2.4, Ice = 0.919 }

local function partMass(self: any): number
	if self.Massless then
		return 0
	end
	local s = self[PROPS].Size
	return s.X * s.Y * s.Z * (DENSITY[self.Material.Name] or 0.7)
end

local function assemblyMass(assembly: any): number
	local total = 0
	for _, p in assembly.parts do
		total += partMass(p)
	end
	return math.max(total, 0.01)
end
Parts.assemblyMass = assemblyMass

ClassDb.getter("BasePart", "Mass", partMass)
ClassDb.getter("BasePart", "AssemblyMass", function(self)
	return assemblyMass(Parts.assembly(self))
end)
ClassDb.getter("BasePart", "AssemblyRootPart", function(self)
	return Parts.assembly(self).root
end)
ClassDb.getter("BasePart", "AssemblyCenterOfMass", function(self)
	return Parts.assembly(self).root[PROPS].CFrame.Position
end)
for _, name in { "AssemblyLinearVelocity", "Velocity" } do
	ClassDb.getter("BasePart", name, function(self)
		return Parts.assembly(self).velocity
	end)
	ClassDb.setter("BasePart", name, function(self, v)
		Parts.assembly(self).velocity = v
	end)
end
for _, name in { "AssemblyAngularVelocity", "RotVelocity" } do
	ClassDb.getter("BasePart", name, function(self)
		return Parts.assembly(self).spin
	end)
	ClassDb.setter("BasePart", name, function(self, v)
		Parts.assembly(self).spin = v
	end)
end

ClassDb.methods("BasePart", {
	GetMass = partMass,
	getMass = partMass,
	GetRootPart = function(self)
		return Parts.assembly(self).root
	end,
	GetConnectedParts = function(self)
		return table.clone(Parts.assembly(self).parts)
	end,
	IsGrounded = function(self)
		return Parts.assembly(self).root[PROPS].Anchored == true
	end,
	ApplyImpulse = function(self, impulse)
		local assembly = Parts.assembly(self)
		assembly.velocity += impulse / assemblyMass(assembly)
	end,
	ApplyImpulseAtPosition = function(self, impulse, _position)
		local assembly = Parts.assembly(self)
		assembly.velocity += impulse / assemblyMass(assembly)
	end,
	ApplyAngularImpulse = function(self, impulse)
		local assembly = Parts.assembly(self)
		assembly.spin += impulse / assemblyMass(assembly)
	end,
	GetVelocityAtPosition = function(self, position)
		local assembly = Parts.assembly(self)
		return assembly.velocity + assembly.spin:Cross(position - assembly.root[PROPS].CFrame.Position)
	end,
	GetRenderCFrame = function(self)
		return self[PROPS].CFrame
	end,
	GetJoints = function(self)
		local out = {}
		for joint in self[DATA].space and self[DATA].space.joints or {} do
			local a, b = jointParts(joint)
			if a == self or b == self then
				table.insert(out, joint)
			end
		end
		return out
	end,
	SetNetworkOwner = function(self, player)
		local machine = self[MACHINE]
		if machine.kind ~= "server" then
			error("Network Ownership API can only be called from the Server", 2)
		end
		for _, p in Parts.assembly(self).parts do
			p[DATA].owner = player or false
		end
		machine.world:ownership(Parts.assembly(self).root, player)
	end,
	GetNetworkOwner = function(self)
		return Parts.assembly(self).root[DATA].owner or nil
	end,
	GetNetworkOwnershipAuto = function(self)
		return self[DATA].owner == nil
	end,
	SetNetworkOwnershipAuto = function(self)
		self[DATA].owner = nil
	end,
	CanSetNetworkOwnership = function(self)
		return self[PROPS].Anchored ~= true
	end,
	CanCollideWith = function(self, other)
		return Parts.collide(self, other)
	end,
	GetTouchingParts = function(self)
		return self[MACHINE]:service("Workspace"):GetPartsInPart(self)
	end,
	GetClosestPointOnSurface = function(self, position)
		bounds(self)
		local cf, half = self[PROPS].CFrame, self[DATA].half
		local l = cf:PointToObjectSpace(position)
		local x, y, z = Shapes.closest(self[DATA].shape, half.X, half.Y, half.Z, l.X, l.Y, l.Z)
		return cf:PointToWorldSpace(Vector3.new(x, y, z))
	end,
	BreakJoints = function(self)
		for _, joint in self:GetJoints() do
			joint:Destroy()
		end
	end,
	MakeJoints = function() end,
})

------------------------------------------------------------------------------------------------
-- Pivots, models, attachments, joints
------------------------------------------------------------------------------------------------

local function eachPart(model: any, fn: (any) -> ())
	if Instances.isA(model, "BasePart") then
		fn(model)
	end
	Instances.eachDescendant(model, function(d)
		if Instances.isA(d, "BasePart") then
			fn(d)
		end
	end)
end

-- Bounding box of a model in the orientation of `frame`.
local function modelBox(model: any): (any, any)
	local primary = model[PROPS].PrimaryPart
	local frame = if primary then primary[PROPS].CFrame else (model[PROPS].WorldPivot or IDENTITY)
	frame = frame.Rotation
	local lo, hi = nil, nil
	eachPart(model, function(p)
		local half = p[PROPS].Size / 2
		local cf = frame:ToObjectSpace(p[PROPS].CFrame)
		local x, y, z, m00, m01, m02, m10, m11, m12, m20, m21, m22 = cf:GetComponents()
		local e = Vector3.new(
			math.abs(m00) * half.X + math.abs(m01) * half.Y + math.abs(m02) * half.Z,
			math.abs(m10) * half.X + math.abs(m11) * half.Y + math.abs(m12) * half.Z,
			math.abs(m20) * half.X + math.abs(m21) * half.Y + math.abs(m22) * half.Z
		)
		local c = Vector3.new(x, y, z)
		lo = if lo then lo:Min(c - e) else c - e
		hi = if hi then hi:Max(c + e) else c + e
	end)
	if not lo then
		return frame, ZERO
	end
	return frame * CFrame.new((lo + hi) / 2), hi - lo
end

local function modelPivot(self: any): any
	local primary = self[PROPS].PrimaryPart
	if primary and primary[PARENT] then
		return primary[PROPS].CFrame * (primary[PROPS].PivotOffset or IDENTITY)
	end
	if not self[PROPS].WorldPivot then
		local cf = modelBox(self)
		self[PROPS].WorldPivot = CFrame.new(cf.Position)
	end
	return self[PROPS].WorldPivot
end

local function pivotTo(self: any, target: any)
	local delta = target * self:GetPivot():Inverse()
	local machine = self[MACHINE]
	local function shift(p: any)
		local cf = delta * p[PROPS].CFrame
		rawSetCFrame(p, cf)
		if machine.onProperty and p[ZONE] then
			machine.onProperty(p, "CFrame", cf, true)
		end
		firePlaced(p)
	end
	eachPart(self, shift)
	if not Instances.isA(self, "BasePart") then
		local function pivots(node: any)
			if node[PROPS].WorldPivot then
				node[PROPS].WorldPivot = delta * node[PROPS].WorldPivot
			end
			for _, c in node[CHILDREN] do
				pivots(c)
			end
		end
		pivots(self)
	end
end

ClassDb.methods("PVInstance", {
	GetPivot = function(self)
		if Instances.isA(self, "BasePart") then
			return self[PROPS].CFrame * (self[PROPS].PivotOffset or IDENTITY)
		end
		return modelPivot(self)
	end,
	PivotTo = pivotTo,
})
ClassDb.getter("Model", "WorldPivot", modelPivot)
ClassDb.setter("Model", "WorldPivot", function(self, cf)
	self[PROPS].WorldPivot = cf
end)
ClassDb.methods("Model", {
	GetBoundingBox = modelBox,
	GetExtentsSize = function(self)
		local _, size = modelBox(self)
		return size
	end,
	MoveTo = function(self, position)
		pivotTo(self, self:GetPivot().Rotation + position)
	end,
	TranslateBy = function(self, by)
		pivotTo(self, self:GetPivot() + by)
	end,
	GetPrimaryPartCFrame = function(self)
		return self:GetPivot()
	end,
	SetPrimaryPartCFrame = pivotTo,
	GetScale = function(self)
		return self[PROPS].Scale or 1
	end,
	ScaleTo = function(self, scale)
		local factor = scale / (self[PROPS].Scale or 1)
		self[PROPS].Scale = scale
		local pivot = self:GetPivot()
		local function scaled(cf: any): any
			return cf.Rotation + cf.Position * factor
		end
		Instances.eachDescendant(self, function(d)
			local p = d[PROPS]
			if Instances.isA(d, "BasePart") then
				rawSetCFrame(d, pivot * scaled(pivot:ToObjectSpace(p.CFrame)))
				d.Size = p.Size * factor
			elseif d[INFO].name == "Attachment" then
				d.CFrame = scaled(p.CFrame or IDENTITY)
			elseif Instances.isA(d, "JointInstance") then
				d.C0, d.C1 = scaled(p.C0 or IDENTITY), scaled(p.C1 or IDENTITY)
			elseif Instances.isA(d, "Light") then
				d.Range *= factor
			end
		end)
	end,
	BreakJoints = function(self)
		Instances.eachDescendant(self, function(d)
			if RIGID[d[INFO].name] then
				d:Destroy()
			end
		end)
	end,
	MakeJoints = function() end,
	GetPersistentPlayers = function()
		return {}
	end,
})

local function attachmentWorld(self: any): any
	local parent = self[PARENT]
	local cf = self[PROPS].CFrame or IDENTITY
	if not parent then
		return cf
	elseif Instances.isA(parent, "BasePart") then
		return parent[PROPS].CFrame * cf
	elseif parent[INFO].name == "Attachment" or parent[INFO].name == "Bone" then
		return attachmentWorld(parent) * cf
	end
	return cf
end
Parts.attachmentWorld = attachmentWorld

ClassDb.getter("Attachment", "WorldCFrame", attachmentWorld)
ClassDb.setter("Attachment", "WorldCFrame", function(self, cf)
	local parent = self[PARENT]
	self.CFrame = if parent then attachmentWorld(self) * (self[PROPS].CFrame or IDENTITY):Inverse() * IDENTITY else cf
	if parent and Instances.isA(parent, "BasePart") then
		self.CFrame = parent[PROPS].CFrame:ToObjectSpace(cf)
	end
end)
ClassDb.getter("Attachment", "WorldPosition", function(self)
	return attachmentWorld(self).Position
end)
ClassDb.setter("Attachment", "WorldPosition", function(self, v)
	self.WorldCFrame = attachmentWorld(self).Rotation + v
end)
ClassDb.getter("Attachment", "Position", function(self)
	return (self[PROPS].CFrame or IDENTITY).Position
end)
ClassDb.setter("Attachment", "Position", function(self, v)
	self.CFrame = (self[PROPS].CFrame or IDENTITY).Rotation + v
end)
ClassDb.getter("Attachment", "Orientation", function(self)
	return degrees(self[PROPS].CFrame or IDENTITY, "YXZ")
end)
ClassDb.setter("Attachment", "Orientation", function(self, v)
	local position = (self[PROPS].CFrame or IDENTITY).Position
	self.CFrame = CFrame.fromEulerAnglesYXZ(math.rad(v.X), math.rad(v.Y), math.rad(v.Z)) + position
end)
ClassDb.getter("Attachment", "WorldAxis", function(self)
	return attachmentWorld(self).XVector
end)
ClassDb.getter("Attachment", "WorldSecondaryAxis", function(self)
	return attachmentWorld(self).YVector
end)

for _, class in { "JointInstance", "WeldConstraint", "RigidConstraint", "BallSocketConstraint", "AnimationConstraint" } do
	ClassDb.created(class, function(self)
		self[DATA] = {}
	end)
	ClassDb.zone(class, function(self, zone)
		local space = self[MACHINE].space
		local inside = zone ~= nil and zone[INFO].name == "Workspace"
		if (space.joints[self] == true) ~= inside then
			space.joints[self] = if inside then true else nil
			space.jointsDirty = true
		end
	end)
	local function dirty(self: any)
		self[MACHINE].space.jointsDirty = true
		self[DATA].offset = nil
	end
	for _, name in { "Part0", "Part1", "Enabled", "Attachment0", "Attachment1", "IsKinematic", "MaxTorque" } do
		ClassDb.onChange(class, name, dirty)
	end
end
for _, class in { "Motor6D", "AnimationConstraint" } do
	ClassDb.getter(class, "Transform", function(self)
		return self[PROPS].Transform or IDENTITY
	end)
	-- Transform never replicates and never fires Changed.
	ClassDb.setter(class, "Transform", function(self, cf)
		self[PROPS].Transform = cf
	end)
end
-- The Motor6D names still read on the new avatar joints, but only the attachments can be changed.
for name, read in
	{
		Part0 = function(a0: any)
			return a0 and a0[PARENT]
		end,
		C0 = function(a0: any)
			return if a0 then a0.CFrame else IDENTITY
		end,
	}
do
	for i, alias in { name, (string.gsub(name, "0", "1")) } do
		ClassDb.getter("AnimationConstraint", alias, function(self)
			return read(self[PROPS]["Attachment" .. i - 1])
		end)
		ClassDb.setter("AnimationConstraint", alias, function()
			error(`Unable to assign property {alias}. Property is read only`, 3)
		end)
	end
end
ClassDb.getter("WeldConstraint", "Active", function(self)
	local a, b = jointParts(self)
	return a ~= nil and b ~= nil
end)

------------------------------------------------------------------------------------------------
-- Queries
------------------------------------------------------------------------------------------------

function Parts.groupsCollide(space: any, a: string, b: string): boolean
	local g = space.groups[a]
	return not (g and g[b] == false)
end

-- Whether two parts would push each other.
function Parts.collide(a: any, b: any): boolean
	if a.CanCollide == false or b.CanCollide == false then
		return false
	end
	return Parts.groupsCollide(
		a[MACHINE].space,
		a[PROPS].CollisionGroup or "Default",
		b[PROPS].CollisionGroup or "Default"
	)
end

-- Builds a test for the parts a query may return.
local function filter(params: any): (any) -> boolean
	local include = false
	local listed: { [any]: boolean } = {}
	local respect, group = false, "Default"
	if params then
		include = params.FilterType.Name == "Include" or params.FilterType.Name == "Whitelist"
		for _, item in params.FilterDescendantsInstances do
			listed[item] = true
		end
		respect = params.RespectCanCollide
		group = params.CollisionGroup
	end
	local any = next(listed) ~= nil
	return function(part: any): boolean
		if respect then
			if part.CanCollide == false then
				return false
			end
		elseif part.CanQuery == false then
			return false
		end
		if any or include then
			local node, found = part, false
			while node do
				if listed[node] then
					found = true
					break
				end
				node = node[PARENT]
			end
			if found ~= include then
				return false
			end
		end
		return Parts.groupsCollide(part[MACHINE].space, group, part[PROPS].CollisionGroup or "Default")
	end
end

-- Calls fn for every part whose bounds overlap the given world box.
function Parts.near(space: any, x0, y0, z0, x1, y1, z1, fn: (any) -> ())
	local function test(part: any)
		local b = bounds(part)
		if b[1] <= x1 and b[4] >= x0 and b[2] <= y1 and b[5] >= y0 and b[3] <= z1 and b[6] >= z0 then
			fn(part)
		end
	end
	eachMoving(space, x0, y0, z0, x1, y1, z1, test)
	for part in space.big do
		test(part)
	end
	local cx0, cy0, cz0 = x0 // CELL, y0 // CELL, z0 // CELL
	local cx1, cy1, cz1 = x1 // CELL, y1 // CELL, z1 // CELL
	if (cx1 - cx0 + 1) * (cy1 - cy0 + 1) * (cz1 - cz0 + 1) > 4096 then
		for part in space.parts do
			if part[DATA].cells then
				test(part)
			end
		end
		return
	end
	local seen = {}
	for x = cx0, cx1 do
		for y = cy0, cy1 do
			for z = cz0, cz1 do
				local cell = space.grid[key(x, y, z)]
				if cell then
					for part in cell do
						if not seen[part] then
							seen[part] = true
							test(part)
						end
					end
				end
			end
		end
	end
end

-- Casts a ray, or a sphere when radius > 0. Returns part, fraction, world normal.
function Parts.cast(
	space: any,
	origin: any,
	direction: any,
	radius: number,
	accept: (any) -> boolean
): (any, number, any)
	local ox, oy, oz = origin.X, origin.Y, origin.Z
	local dx, dy, dz = direction.X, direction.Y, direction.Z
	local best, bestT, bnx, bny, bnz = nil, 1, 0, 0, 0
	-- The box around the whole ray: most parts are outside it.
	local x0, x1 = math.min(ox, ox + dx) - radius, math.max(ox, ox + dx) + radius
	local y0, y1 = math.min(oy, oy + dy) - radius, math.max(oy, oy + dy) + radius
	local z0, z1 = math.min(oz, oz + dz) - radius, math.max(oz, oz + dz) + radius
	local function test(part: any)
		local b = part[DATA].bounds or bounds(part)
		if b[1] > x1 or b[4] < x0 or b[2] > y1 or b[5] < y0 or b[3] > z1 or b[6] < z0 then
			return
		end
		local cx, cy, cz = (b[1] + b[4]) / 2, (b[2] + b[5]) / 2, (b[3] + b[6]) / 2
		local ex, ey, ez = (b[4] - b[1]) / 2 + radius, (b[5] - b[2]) / 2 + radius, (b[6] - b[3]) / 2 + radius
		local rx, ry, rz = ox - cx, oy - cy, oz - cz
		local inside = math.abs(rx) <= ex and math.abs(ry) <= ey and math.abs(rz) <= ez
		if not inside then
			local t = Shapes.ray("Block", ex, ey, ez, 0, rx, ry, rz, dx, dy, dz)
			if not t or t > bestT then
				return
			end
		end
		if not accept(part) then
			return
		end
		local cf, half, shape = part[PROPS].CFrame, part[DATA].half, part[DATA].shape
		local o, d = cf:PointToObjectSpace(origin), cf:VectorToObjectSpace(direction)
		local t, nx, ny, nz = Shapes.ray(shape, half.X, half.Y, half.Z, radius, o.X, o.Y, o.Z, d.X, d.Y, d.Z)
		if t and t <= bestT and (t < bestT or best == nil) then
			best, bestT = part, t
			bnx, bny, bnz = nx :: number, ny :: number, nz :: number
		end
	end
	eachMoving(space, x0, y0, z0, x1, y1, z1, test)
	for part in space.big do
		test(part)
	end
	-- Walk along the ray half a cell at a time, through the cells each stretch of it touches.
	local length = direction.Magnitude
	local steps = math.max(1, math.ceil(length / (CELL / 2)))
	local reach = radius * CORNER
	local lastFrom, lastTo = nil, nil
	local seen = {} -- a part may lie in several cells
	for i = 0, steps - 1 do
		local f, g = i / steps, (i + 1) / steps
		if best and bestT < f then
			break
		end
		local ax, ay, az = ox + dx * f, oy + dy * f, oz + dz * f
		local bx, by, bz = ox + dx * g, oy + dy * g, oz + dz * g
		local cx0, cx1 = (math.min(ax, bx) - reach) // CELL, (math.max(ax, bx) + reach) // CELL
		local cy0, cy1 = (math.min(ay, by) - reach) // CELL, (math.max(ay, by) + reach) // CELL
		local cz0, cz1 = (math.min(az, bz) - reach) // CELL, (math.max(az, bz) + reach) // CELL
		local from, to = key(cx0, cy0, cz0), key(cx1, cy1, cz1)
		if from ~= lastFrom or to ~= lastTo then
			lastFrom, lastTo = from, to
			for x = cx0, cx1 do
				for y = cy0, cy1 do
					for z = cz0, cz1 do
						local cell = space.grid[key(x, y, z)]
						if cell then
							for part in cell do
								if not seen[part] then
									seen[part] = true
									test(part)
								end
							end
						end
					end
				end
			end
		end
	end
	if not best then
		return nil, 1, nil
	end
	return best, bestT, best[PROPS].CFrame:VectorToWorldSpace(Vector3.new(bnx, bny, bnz))
end

local function result(origin: any, direction: any, part: any, t: number, normal: any, radius: number): any
	if not part then
		return nil
	end
	local centre = origin + direction * t
	return Types.record("RaycastResult", {
		Instance = part,
		Position = centre - normal * radius,
		Normal = normal,
		Distance = direction.Magnitude * t,
		Material = part.Material,
	})
end

local function overlapping(self: any, cf: any, half: any, params: any, precise: ((any) -> boolean)?): { any }
	local space = self[MACHINE].space
	local accept = filter(params)
	local x, y, z, m00, m01, m02, m10, m11, m12, m20, m21, m22 = cf:GetComponents()
	local ex = math.abs(m00) * half.X + math.abs(m01) * half.Y + math.abs(m02) * half.Z
	local ey = math.abs(m10) * half.X + math.abs(m11) * half.Y + math.abs(m12) * half.Z
	local ez = math.abs(m20) * half.X + math.abs(m21) * half.Y + math.abs(m22) * half.Z
	local out = {}
	local limit = if params and params.MaxParts > 0 then params.MaxParts else math.huge
	Parts.near(space, x - ex, y - ey, z - ez, x + ex, y + ey, z + ez, function(part)
		if accept(part) then
			local hit = if precise
				then precise(part)
				else Shapes.boxesOverlap(cf, half, part[PROPS].CFrame, part[DATA].half)
			if hit then
				table.insert(out, part)
			end
		end
	end)
	-- The grid hands parts over in memory order, which differs from run to run.
	table.sort(out, function(a, b)
		return a[DATA].order < b[DATA].order
	end)
	for i = #out, limit + 1, -1 do
		out[i] = nil
	end
	return out
end

local Queries = {
	Raycast = function(self, origin, direction, params)
		local part, t, normal = Parts.cast(self[MACHINE].space, origin, direction, 0, filter(params))
		return result(origin, direction, part, t, normal, 0)
	end,
	Spherecast = function(self, origin, radius, direction, params)
		local part, t, normal = Parts.cast(self[MACHINE].space, origin, direction, radius, filter(params))
		return result(origin, direction, part, t, normal, radius)
	end,
	Blockcast = function(self, cf, size, direction, params)
		local radius = math.min(size.X, size.Y, size.Z) / 2
		local part, t, normal = Parts.cast(self[MACHINE].space, cf.Position, direction, radius, filter(params))
		return result(cf.Position, direction, part, t, normal, radius)
	end,
	Shapecast = function(self, shape, direction, params)
		local size = shape.Size
		local part, t, normal = Parts.cast(
			self[MACHINE].space,
			shape.Position,
			direction,
			math.min(size.X, size.Y, size.Z) / 2,
			filter(params)
		)
		return result(shape.Position, direction, part, t, normal, 0)
	end,
	GetPartBoundsInBox = function(self, cf, size, params)
		return overlapping(self, cf, size / 2, params)
	end,
	GetPartBoundsInRadius = function(self, position, radius, params)
		return overlapping(self, CFrame.new(position), Vector3.one * radius, params, function(part)
			local half = part[DATA].half
			local l = part[PROPS].CFrame:PointToObjectSpace(position)
			local x, y, z = Shapes.closest("Block", half.X, half.Y, half.Z, l.X, l.Y, l.Z)
			return (Vector3.new(x, y, z) - l).Magnitude <= radius
		end)
	end,
	GetPartsInPart = function(self, other, params)
		local found = overlapping(self, other[PROPS].CFrame, other[PROPS].Size / 2, params)
		local i = table.find(found, other)
		if i then
			table.remove(found, i)
		end
		return found
	end,
	ArePartsTouchingOthers = function(self, parts, _tolerance)
		for _, p in parts do
			if #self:GetPartsInPart(p) > 0 then
				return true
			end
		end
		return false
	end,
	BulkMoveTo = function(_, parts, cframes, _mode)
		for i, p in parts do
			placed(p, cframes[i])
		end
	end,
}
ClassDb.methods("WorldRoot", Queries)

-- Legacy ray functions.
ClassDb.method("WorldRoot", "FindPartOnRayWithIgnoreList", function(self, ray, ignore)
	local params = Types.RaycastParams.new()
	params.FilterDescendantsInstances = ignore
	local hit = Queries.Raycast(self, ray.Origin, ray.Direction, params)
	if hit then
		return hit.Instance, hit.Position, hit.Normal, hit.Material
	end
	return nil, ray.Origin + ray.Direction, ZERO, roblox.Enum.Material.Air
end)

return Parts
