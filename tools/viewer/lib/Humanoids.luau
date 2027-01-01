--[[
	Humanoids: simplified character and loose-body physics for the assemblies one machine simulates.

	Modelled: walking towards MoveDirection, jumping, gravity, standing at HipHeight on the ground, sliding along
	walls, turning (AutoRotate, or the camera's yaw in shift lock), velocity from LinearVelocity / BodyVelocity /
	AlignOrientation and friends, and a stand-in ragdoll that falls and lies flat. The rates below are tuned to feel
	like the engine's, not taken from it: treat distances travelled while accelerating as approximate.
]]

local roblox = require("@lune/roblox")

local BodyBox = require("./BodyBox")
local ClassDb = require("./ClassDb")
local Instances = require("./Instances")
local Parts = require("./Parts")
local Shapes = require("./Shapes")

local Humanoids = {}

local F = Instances.Fields
local PROPS, CHILDREN, PARENT, MACHINE, ZONE, INFO, DATA =
	F.props, F.children, F.parent, F.machine, F.zone, F.info, F.data
local Vector3, CFrame, Enum = roblox.Vector3, roblox.CFrame, roblox.Enum
local ZERO = Vector3.zero
local State = Enum.HumanoidStateType

local GROUND_RATE = 18 -- how fast ground speed approaches WalkSpeed (1/s)
local AIR_RATE = 5
local TURN_RATE = 16 -- yaw error closed per second, as a rate (1/s)
local MAX_TURN = math.rad(1080) -- per second
local BODY_RADIUS = 0.95
local STEP_UP = 1.1 -- studs of ledge a walking character climbs
local LIE_RATE = 9 -- how fast a ragdoll reaches its lying pose (1/s)
local LIE_HEIGHT = 0.55
local MAX_FALL = 500

------------------------------------------------------------------------------------------------
-- Class behaviour
------------------------------------------------------------------------------------------------

ClassDb.created("Humanoid", function(self)
	self[DATA] = { state = State.Running, disabled = {}, move = ZERO, moveCamera = false }
end)
ClassDb.zone("Humanoid", function(self, zone)
	local inside = zone ~= nil and zone[INFO].name == "Workspace"
	self[MACHINE].humanoids[self] = if inside then true else nil
end)

local function rootOf(self: any): any
	local model = self[PARENT]
	return model and Instances.findChild(model, "HumanoidRootPart")
end
Humanoids.rootOf = rootOf

ClassDb.getter("Humanoid", "RootPart", rootOf)
ClassDb.getter("Humanoid", "FloorMaterial", function(self)
	return self[DATA].floor or Enum.Material.Air
end)
ClassDb.getter("Humanoid", "MoveDirection", function(self)
	return self[DATA].move
end)

local function setState(self: any, state: any)
	local data = self[DATA]
	local old = data.state
	if old == state then
		return
	end
	data.state = state
	data.stateSince = self[MACHINE].clock()
	Instances.fire(self, "StateChanged", old, state)
	if state == State.Jumping then
		Instances.fire(self, "Jumping", true)
	elseif state == State.Freefall then
		Instances.fire(self, "FreeFalling", true)
	elseif old == State.Freefall then
		Instances.fire(self, "FreeFalling", false)
	end
	self[MACHINE].world:humanoidState(self, state)
end
Humanoids.setState = setState

local function health(self: any, value: number)
	value = math.clamp(value, 0, self.MaxHealth)
	if value == self.Health then
		return
	end
	Instances.store(self, "Health", value)
	Instances.fire(self, "HealthChanged", value)
	if value <= 0 and not self[DATA].dead then
		self[DATA].dead = true
		setState(self, State.Dead)
		Instances.fire(self, "Died")
	end
end
ClassDb.setter("Humanoid", "Health", health)
ClassDb.setter("Humanoid", "Jump", function(self, on)
	Instances.store(self, "Jump", on)
	self[DATA].jump = on
end)

ClassDb.methods("Humanoid", {
	Move = function(self, direction, relativeToCamera)
		local data = self[DATA]
		if relativeToCamera then
			local camera = self[MACHINE]:service("Workspace").CurrentCamera
			local _, yaw = camera.CFrame:ToEulerAnglesYXZ()
			direction = CFrame.Angles(0, yaw, 0):VectorToWorldSpace(direction)
		end
		data.move = if direction.Magnitude > 1 then direction.Unit else direction
		data.walkTo = nil
	end,
	MoveTo = function(self, position, part)
		self[DATA].walkTo = { position = position, part = part, untilTime = self[MACHINE].clock() + 8 }
	end,
	ChangeState = function(self, state)
		if type(state) == "number" then
			for _, item in State:GetEnumItems() do
				if item.Value == state then
					state = item
				end
			end
		end
		if self[DATA].disabled[state.Name] then
			return
		end
		if state == State.Jumping then
			self[DATA].jump = true
			return
		end
		setState(self, state)
	end,
	GetState = function(self)
		return self[DATA].state
	end,
	SetStateEnabled = function(self, state, on)
		self[DATA].disabled[state.Name] = if on then nil else true
	end,
	GetStateEnabled = function(self, state)
		return not self[DATA].disabled[state.Name]
	end,
	TakeDamage = function(self, amount)
		local model = self[PARENT]
		if model and model:FindFirstChildOfClass("ForceField") then
			return
		end
		self.Health = self.Health - amount
	end,
	GetAppliedDescription = function(self)
		return self[DATA].description or self[MACHINE].Instance.new("HumanoidDescription")
	end,
	ApplyDescription = function(self, description)
		self[DATA].description = description
	end,
	LoadAnimation = function(self, animation)
		return self:FindFirstChildOfClass("Animator"):LoadAnimation(animation)
	end,
	GetLimb = function()
		return Enum.Limb.Unknown
	end,
	EquipTool = function(self, tool)
		tool.Parent = self[PARENT]
	end,
	UnequipTools = function() end,
	BuildRigFromAttachments = function() end,
	GetAccessories = function(self)
		local out = {}
		for _, c in self[PARENT] and self[PARENT][CHILDREN] or {} do
			if c[INFO].name == "Accessory" then
				table.insert(out, c)
			end
		end
		return out
	end,
	AddAccessory = function(self, accessory)
		accessory.Parent = self[PARENT]
	end,
	GetMoveVelocity = function(self)
		return self[DATA].move * self.WalkSpeed
	end,
})

------------------------------------------------------------------------------------------------
-- Forces
------------------------------------------------------------------------------------------------

local MOVERS = {
	LinearVelocity = true,
	VectorForce = true,
	AlignOrientation = true,
	AlignPosition = true,
	AngularVelocity = true,
	BodyVelocity = true,
	BodyGyro = true,
	BodyPosition = true,
	BodyForce = true,
	BodyAngularVelocity = true,
	LineForce = true,
	Torque = true,
}
for class in MOVERS do
	ClassDb.zone(class, function(self, zone)
		local inside = zone ~= nil and zone[INFO].name == "Workspace"
		self[MACHINE].movers[self] = if inside then true else nil
	end)
end

local function moverRoot(mover: any): any
	local a0 = mover[PROPS].Attachment0
	local part = if a0 then a0[PARENT] else mover[PARENT]
	if part and Instances.isA(part, "BasePart") and part[ZONE] then
		return Parts.assembly(part)
	end
	return nil
end

-- Collects what the movers want from each assembly this step.
local function gather(machine: any): any
	local wanted = {}
	for mover in machine.movers do
		if mover.Enabled ~= false then
			local assembly = moverRoot(mover)
			if assembly then
				wanted[assembly] = wanted[assembly] or {}
				table.insert(wanted[assembly], mover)
			end
		end
	end
	return wanted
end

local function relativeFrame(mover: any, root: any): any
	local mode = mover.RelativeTo.Name
	if mode == "World" then
		return CFrame.identity
	elseif mode == "Attachment1" and mover.Attachment1 then
		return Parts.attachmentWorld(mover.Attachment1).Rotation
	end
	return (if mover.Attachment0 then Parts.attachmentWorld(mover.Attachment0) else root[PROPS].CFrame).Rotation
end

-- Moves `v` towards `target` by at most `limit`.
local function approach(v: any, target: any, limit: number): any
	local d = target - v
	local m = d.Magnitude
	return if m <= limit or m < 1e-6 then target else v + d / m * limit
end

local function applyMovers(
	assembly: any,
	movers: { any },
	dt: number
): { gravity: boolean, horizontal: boolean, vertical: boolean, turn: any }
	local out = { gravity = true, horizontal = false, vertical = false, turn = nil }
	local root = assembly.root
	local mass = Parts.assemblyMass(assembly)
	local velocity = assembly.velocity
	for _, m in movers do
		local class = m[INFO].name
		if class == "LinearVelocity" then
			local frame = relativeFrame(m, root)
			local limit = (if m.ForceLimitsEnabled == false then math.huge else m.MaxForce) / mass * dt
			local mode = m.VelocityConstraintMode.Name
			if mode == "Vector" then
				velocity = approach(velocity, frame:VectorToWorldSpace(m.VectorVelocity), limit)
				out.gravity = limit < 196.2 * dt
				out.horizontal, out.vertical = true, true
			elseif mode == "Plane" then
				local x = frame:VectorToWorldSpace(m.PrimaryTangentAxis)
				local y = frame:VectorToWorldSpace(m.SecondaryTangentAxis)
				local plane = m.PlaneVelocity
				local current = x * velocity:Dot(x) + y * velocity:Dot(y)
				velocity += approach(current, x * plane.X + y * plane.Y, limit) - current
				out.horizontal = true
				out.vertical = math.abs(x.Y) > 0.5 or math.abs(y.Y) > 0.5
			else
				local axis = frame:VectorToWorldSpace(m.LineDirection).Unit
				local current = axis * velocity:Dot(axis)
				velocity += approach(current, axis * m.LineVelocity, limit) - current
				out.horizontal = out.horizontal or math.abs(axis.Y) < 0.7
				out.vertical = out.vertical or math.abs(axis.Y) >= 0.7
			end
		elseif class == "BodyVelocity" then
			local f = m.MaxForce
			local target = m.Velocity
			local v = velocity
			velocity = Vector3.new(
				if f.X > 0 then target.X else v.X,
				if f.Y > mass * 196.2 then target.Y else v.Y,
				if f.Z > 0 then target.Z else v.Z
			)
			out.horizontal = f.X > 0 or f.Z > 0
			if f.Y > mass * 196.2 then
				out.gravity, out.vertical = false, true
			end
		elseif class == "VectorForce" then
			velocity += relativeFrame(m, root):VectorToWorldSpace(m.Force) / mass * dt
		elseif class == "BodyForce" then
			velocity += m.Force / mass * dt
		elseif class == "AlignPosition" or class == "BodyPosition" then
			local goal, here, top, rate
			if class == "BodyPosition" then
				goal, here, top, rate = m.Position, root[PROPS].CFrame.Position, math.huge, 10
			else
				here = if m.Attachment0
					then Parts.attachmentWorld(m.Attachment0).Position
					else root[PROPS].CFrame.Position
				goal = if m.Mode.Name == "TwoAttachment" and m.Attachment1
					then Parts.attachmentWorld(m.Attachment1).Position
					else m.Position
				top, rate = m.MaxVelocity, if m.RigidityEnabled then 1 / dt else m.Responsiveness
			end
			local want = (goal - here) * math.min(rate, 1 / dt)
			velocity = if want.Magnitude > top then want.Unit * top else want
			out.gravity, out.horizontal, out.vertical = false, true, true
		elseif class == "AlignOrientation" or class == "BodyGyro" then
			local goal, rate
			if class == "BodyGyro" then
				goal, rate = m.CFrame.Rotation, 15
			else
				goal = if m.Mode.Name == "TwoAttachment" and m.Attachment1
					then Parts.attachmentWorld(m.Attachment1).Rotation
					else m.CFrame.Rotation
				rate = if m.RigidityEnabled then 1 / dt else m.Responsiveness
				-- It turns the part it sits on; whatever that part is welded to comes along.
				local part = m.Attachment0 and m.Attachment0[PARENT]
				if part and part ~= root and Instances.isA(part, "BasePart") then
					goal = goal * part[PROPS].CFrame.Rotation:Inverse() * root[PROPS].CFrame.Rotation
				end
			end
			out.turn = { goal = goal, alpha = math.min(1, rate * dt) }
		elseif class == "AngularVelocity" or class == "BodyAngularVelocity" then
			assembly.spin = m.AngularVelocity
			out.spinning = true
		end
	end
	assembly.velocity = velocity
	return out
end

------------------------------------------------------------------------------------------------
-- Collision
------------------------------------------------------------------------------------------------

-- Pushes a sphere of the body out of nearby solids. Returns the corrected centre and the contact normal, if any.
local function pushOut(machine: any, self: any, centre: any, radius: number, ignoreFloor: boolean): (any, any)
	local normal = nil
	Parts.near(
		machine.space,
		centre.X - radius,
		centre.Y - radius,
		centre.Z - radius,
		centre.X + radius,
		centre.Y + radius,
		centre.Z + radius,
		function(part)
			if
				part[DATA].model == self
				or not Parts.collide(self, part)
				or Parts.assembly(part) == Parts.assembly(self)
			then
				return
			end
			local cf, half = part[PROPS].CFrame, part[DATA].half
			local l = cf:PointToObjectSpace(centre)
			local x, y, z, inside = Shapes.closest(part[DATA].shape, half.X, half.Y, half.Z, l.X, l.Y, l.Z)
			local offset, depth
			if inside then
				-- Leave through the nearest face.
				local px, py, pz = half.X - math.abs(l.X), half.Y - math.abs(l.Y), half.Z - math.abs(l.Z)
				if px <= py and px <= pz then
					offset, depth = Vector3.new(math.sign(l.X), 0, 0), px + radius
				elseif pz <= py then
					offset, depth = Vector3.new(0, 0, math.sign(l.Z)), pz + radius
				else
					offset, depth = Vector3.new(0, math.sign(l.Y), 0), py + radius
				end
				offset = cf:VectorToWorldSpace(offset)
			else
				local away = centre - cf:PointToWorldSpace(Vector3.new(x, y, z))
				local d = away.Magnitude
				if d >= radius or d < 1e-6 then
					return
				end
				offset, depth = away / d, radius - d
			end
			if ignoreFloor and offset.Y > 0.7 then
				return
			end
			centre += offset * depth
			normal = offset
			machine:touch(self, part)
		end
	)
	return centre, normal
end

local function groundParams(self: any): (any) -> boolean
	return function(part: any): boolean
		return Parts.collide(self, part) and Parts.assembly(part) ~= Parts.assembly(self)
	end
end

-- Height of the floor under a character, or nil. Looks under the centre and four points around it.
local function findFloor(machine: any, root: any, reach: number, isBox: boolean?): (number?, any)
	local accept = groundParams(root)
	local p = root[PROPS].CFrame.Position
	local turned = if isBox then root[PROPS].CFrame.Rotation else CFrame.identity
	local best, material = nil, nil
	for _, o in { { 0, 0 }, { 0.6, 0 }, { -0.6, 0 }, { 0, 0.4 }, { 0, -0.4 } } do
		local from = p + turned:VectorToWorldSpace(Vector3.new(o[1], 0, o[2]))
		local part, t, normal = Parts.cast(machine.space, from, Vector3.new(0, -reach, 0), 0, accept)
		if part and normal.Y > 0.3 then
			local y = p.Y - reach * t
			if not best or y > best then
				best, material = y, part.Material
				machine:touch(root, part)
			end
		end
	end
	return best, material
end

local function yawOf(cf: any): number
	local look = cf.LookVector
	return math.atan2(-look.X, -look.Z)
end

local function angleDelta(a: number, b: number): number
	return (b - a + math.pi) % (2 * math.pi) - math.pi
end

------------------------------------------------------------------------------------------------
-- Character step
------------------------------------------------------------------------------------------------

local function stepLimp(machine: any, humanoid: any, root: any, assembly: any, forces: any, dt: number, gravity: number)
	-- Ragdoll: fall, slide to a stop, and tip over onto the back away from the push.
	local data = humanoid[DATA]
	local velocity = assembly.velocity
	if forces.gravity then
		velocity -= Vector3.new(0, gravity * dt, 0)
	end
	local cf = root[PROPS].CFrame
	if not data.lie then
		local flat = Vector3.new(velocity.X, 0, velocity.Z)
		local away = if flat.Magnitude > 2 then flat.Unit else -cf.LookVector
		away = Vector3.new(away.X, 0, away.Z)
		away = if away.Magnitude > 0.01 then away.Unit else Vector3.new(0, 0, 1)
		local faceUp = cf.LookVector:Dot(away) < 0.2
		-- Head points along `away`; the chest faces the sky (or the floor when hit from behind).
		local up = Vector3.new(0, if faceUp then 1 else -1, 0)
		data.lie = CFrame.fromMatrix(ZERO, away:Cross(-up), away, -up)
	end
	local position = cf.Position + velocity * dt
	local rotation = cf.Rotation:Lerp(data.lie, 1 - math.exp(-LIE_RATE * dt))
	local floor, material = findFloor(machine, root, 4)
	if floor and position.Y <= floor + LIE_HEIGHT then
		position = Vector3.new(position.X, floor + LIE_HEIGHT, position.Z)
		if velocity.Y < -30 then
			velocity = Vector3.new(velocity.X * 0.7, -velocity.Y * 0.15, velocity.Z * 0.7)
		else
			local slow = if forces.horizontal then 1 else math.exp(-5 * dt)
			velocity = Vector3.new(velocity.X * slow, math.max(0, velocity.Y), velocity.Z * slow)
		end
		data.floor = material
	else
		data.floor = nil
	end
	local pushed, normal = pushOut(machine, root, position, 0.5, true)
	if normal then
		velocity -= normal * math.min(0, velocity:Dot(normal))
	end
	assembly.velocity = velocity
	Parts.move(root, rotation + pushed)
end

local function stepUpright(
	machine: any,
	humanoid: any,
	root: any,
	assembly: any,
	forces: any,
	dt: number,
	gravity: number
)
	local data = humanoid[DATA]
	local cf = root[PROPS].CFrame
	local velocity = assembly.velocity
	local stand = root[PROPS].Size.Y / 2 + humanoid.HipHeight
	local grounded = data.grounded == true

	-- Where the character wants to go.
	local move = data.move
	if data.walkTo then
		local goal = if data.walkTo.part
			then data.walkTo.part[PROPS].CFrame:PointToWorldSpace(data.walkTo.position)
			else data.walkTo.position
		local to = goal - cf.Position
		to = Vector3.new(to.X, 0, to.Z)
		if to.Magnitude < 1 or machine.clock() > data.walkTo.untilTime then
			data.walkTo = nil
			data.move = ZERO
			move = ZERO
			Instances.fire(humanoid, "MoveToFinished", to.Magnitude < 1)
		else
			move = to.Unit
			data.move = move
		end
	end
	if data.state == State.Dead then
		move = ZERO
	end

	-- Horizontal speed.
	if not forces.horizontal then
		local want = move * humanoid.WalkSpeed
		local rate = 1 - math.exp(-(if grounded then GROUND_RATE else AIR_RATE) * dt)
		if grounded or move.Magnitude > 0.01 then
			velocity = Vector3.new(
				velocity.X + (want.X - velocity.X) * rate,
				velocity.Y,
				velocity.Z + (want.Z - velocity.Z) * rate
			)
		end
	end
	if forces.gravity and not (grounded and velocity.Y <= 0) then
		velocity -= Vector3.new(0, gravity * dt, 0)
	end

	-- Jump.
	if data.jump then
		data.jump = false
		if grounded and not data.disabled.Jumping then
			local power = if humanoid.UseJumpPower
				then humanoid.JumpPower
				else math.sqrt(2 * gravity * humanoid.JumpHeight)
			if power > 0 then
				velocity = Vector3.new(velocity.X, power, velocity.Z)
				grounded = false
				setState(humanoid, State.Jumping)
			end
		end
	end
	velocity = Vector3.new(velocity.X, math.max(velocity.Y, -MAX_FALL), velocity.Z)

	-- Move in short steps so fast dashes do not pass through walls.
	local travel = velocity * dt
	local steps = math.max(1, math.ceil(travel.Magnitude / 0.8))
	local position = cf.Position
	for _ = 1, steps do
		position += travel / steps
		if data.box then
			local pushed, normals = BodyBox.pushOut(machine, root, position, grounded)
			position = pushed
			for _, normal in normals do
				velocity -= normal * math.min(0, velocity:Dot(normal))
				travel = velocity * dt
			end
			continue
		end
		for _, height in { 1.5, 0, -0.95 } do
			local offset = Vector3.new(0, height, 0)
			local centre, normal = pushOut(machine, root, position + offset, BODY_RADIUS, true)
			position = centre - offset
			if normal then
				local into = velocity:Dot(normal)
				if into < 0 then
					velocity -= normal * into
					travel = velocity * dt
				end
			end
		end
	end

	-- Ground. What stands on it cannot be pushed into it, however hard; down a slope or a step it can go.
	local before = cf.Position
	if grounded and velocity.Y < 0 then
		root[PROPS].CFrame = cf.Rotation + Vector3.new(position.X, before.Y, position.Z)
		local below = findFloor(machine, root, stand + math.max(0, before.Y - position.Y) + 0.05, data.box)
		if below then
			position = Vector3.new(position.X, math.max(position.Y, below + stand), position.Z)
		end
	end
	root[PROPS].CFrame = cf.Rotation + position
	local reach = stand + (if grounded then STEP_UP else math.max(0, before.Y - position.Y) + 0.05)
	local floor, material = findFloor(machine, root, reach, data.box)
	root[PROPS].CFrame = cf
	if floor and velocity.Y <= 0.5 and position.Y - stand <= floor + (if grounded then STEP_UP else 0.05) then
		local target = floor + stand
		-- Rise and sink smoothly over ledges, as the hip spring does.
		local rise = target - position.Y
		position = Vector3.new(
			position.X,
			if math.abs(rise) < 0.05 or not grounded then target else position.Y + rise * math.min(1, 20 * dt),
			position.Z
		)
		velocity = Vector3.new(velocity.X, 0, velocity.Z)
		if not grounded then
			setState(humanoid, State.Landed)
		end
		grounded = true
		data.floor = material
	else
		grounded = false
		data.floor = nil
	end
	data.grounded = grounded

	-- Facing.
	local rotation = cf.Rotation
	if forces.turn then
		rotation = rotation:Lerp(forces.turn.goal, forces.turn.alpha)
	else
		local yaw = yawOf(cf)
		local goal = nil
		if humanoid.AutoRotate and data.state ~= State.Dead then
			if data.cameraYaw then
				goal = data.cameraYaw
			elseif move.Magnitude > 0.05 then
				goal = math.atan2(-move.X, -move.Z)
			end
		end
		if goal then
			local turn = angleDelta(yaw, goal) * (1 - math.exp(-TURN_RATE * dt))
			yaw += math.clamp(turn, -MAX_TURN * dt, MAX_TURN * dt)
		end
		-- Stay upright, or stand back up after a ragdoll.
		local upright = CFrame.Angles(0, yaw, 0)
		rotation = if cf.UpVector.Y > 0.999 then upright else rotation:Lerp(upright, 1 - math.exp(-12 * dt))
	end
	assembly.velocity = velocity
	Parts.move(root, rotation + position)

	-- States.
	local state = data.state
	if state ~= State.Dead then
		if grounded then
			if state == State.GettingUp then
				if machine.clock() - (data.stateSince or 0) > 0.3 then
					setState(humanoid, State.Running)
				end
			elseif state ~= State.Running then
				setState(humanoid, State.Running)
			end
		elseif velocity.Y <= 0 or state == State.Running or state == State.Landed then
			if state ~= State.GettingUp then
				setState(humanoid, State.Freefall)
			end
		end
	end
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	if grounded and math.abs(speed - (data.reported or 0)) > 0.3 then
		data.reported = speed
		Instances.fire(humanoid, "Running", speed)
	end
end

local function stepLoose(machine: any, assembly: any, forces: any, dt: number, gravity: number)
	local root = assembly.root
	local cf = root[PROPS].CFrame
	local velocity = assembly.velocity
	if forces.gravity then
		velocity -= Vector3.new(0, gravity * dt, 0)
	end
	local position = cf.Position + velocity * dt
	if root.CanCollide ~= false then
		local size = root[PROPS].Size
		local radius = math.min(size.X, size.Y, size.Z) / 2
		local part, t, normal = Parts.cast(machine.space, cf.Position, velocity * dt, radius, groundParams(root))
		if part then
			position = cf.Position + velocity * dt * math.max(0, t - 0.01)
			local into = velocity:Dot(normal)
			local bounce = if into < -8 then 0.35 else 0
			velocity = (velocity - normal * into) * math.exp(-4 * dt) - normal * into * bounce
			assembly.spin *= 0.9
			machine:touch(root, part)
		end
	end
	local spin = assembly.spin
	local rotation = cf.Rotation
	if spin.Magnitude > 0.01 then
		rotation = CFrame.fromAxisAngle(spin.Unit, spin.Magnitude * dt) * rotation
	end
	if forces.turn then
		rotation = rotation:Lerp(forces.turn.goal, forces.turn.alpha)
	end
	assembly.velocity = velocity
	Parts.move(root, rotation + position)
	if position.Y < machine:service("Workspace").FallenPartsDestroyHeight then
		root:Destroy()
	end
end

-- One physics step for everything `owns(root)` says this machine simulates.
function Humanoids.step(machine: any, dt: number, owns: (any) -> boolean)
	local wanted = gather(machine)
	local gravity = machine:service("Workspace").Gravity
	local none = { gravity = true, horizontal = false, vertical = false }
	local done = {}
	local roots = {}
	for humanoid in machine.humanoids do
		local root = rootOf(humanoid)
		if root then
			roots[root] = true
		end
	end
	for humanoid in machine.humanoids do
		local root = rootOf(humanoid)
		if root and root[ZONE] then
			local assembly = Parts.assembly(root)
			done[assembly] = true
			-- One body holding another is one assembly: it moves once, by whoever is its root.
			local carried = root ~= assembly.root and roots[assembly.root]
			if owns(root) and not carried then
				local anchored = false
				for _, p in assembly.parts do
					anchored = anchored or p[PROPS].Anchored == true
				end
				if not anchored then
					local forces = if wanted[assembly] then applyMovers(assembly, wanted[assembly], dt) else none
					local state = humanoid[DATA].state
					if
						state == State.Physics
						or state == State.FallingDown
						or state == State.Dead
						or humanoid.PlatformStand
					then
						humanoid[DATA].grounded = false
						stepLimp(machine, humanoid, root, assembly, forces, dt, gravity)
					else
						humanoid[DATA].lie = nil
						stepUpright(machine, humanoid, root, assembly, forces, dt, gravity)
					end
				end
			end
		end
	end
	for part in table.clone(machine.space.loose) do
		if part[ZONE] then
			local assembly = Parts.assembly(part)
			if not done[assembly] then
				done[assembly] = true
				local anchored = false
				for _, p in assembly.parts do
					anchored = anchored or p[PROPS].Anchored == true
				end
				if not anchored and owns(assembly.root) then
					local forces = if wanted[assembly] then applyMovers(assembly, wanted[assembly], dt) else none
					stepLoose(machine, assembly, forces, dt, gravity)
				end
			end
		end
	end
end

return Humanoids
