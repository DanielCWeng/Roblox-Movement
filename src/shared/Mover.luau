--!strict
--[[
	Mover: carries one body along a Path (Core/Paths), or at the speed of its feet when there is none. Owner: CORE_FEEL.
	The player's client has one for its own body (Control/Motion), the server has one per dummy (Body/Puppets); nothing
	else in the game sets a velocity.

	The velocity of every step is the difference between two points of the path, so the distance is right at any frame
	rate. In hitstop the body hangs still and gets its speed back afterwards; in slow motion it moves slower and falls slower.
]]

local Config = require("./Config")
local Paths = require("./Core/Paths")
local Turning = require("./Core/Turning")

export type Options = {
	CastId: number?,
	-- Where its owner looks now, flat, for paths that can be steered: when the look turns, the path turns with it.
	Steer: (() -> Vector3)?,
	-- How many studs it may still go in this direction: walls, bodies in front. math.huge = free.
	Room: ((direction: Vector3, stopShort: number?) -> number)?,
	-- A throw: how far the stick has moved the landing place, flat, at most this many studs per second.
	Drift: (() -> Vector3)?,
	Ended: ((reason: string) -> ())?, -- "Done", "Landed", "Blocked", "Stopped"
}

export type Mover = {
	Path: Paths.Path?,
	Direction: Vector3,
	Frame: number,
	step: (Mover, dt: number, rate: number, walking: Vector3) -> (),
	play: (Mover, path: Paths.Path, direction: Vector3, options: Options?) -> (),
	stop: (Mover, reason: string?) -> (),
	speed: (Mover) -> Vector3,
	destroy: (Mover) -> (),
}

local CARRY_FORCE = 6000 -- per mass: strong enough for any dash
local WALK_FORCE = 1500 -- strong enough for the sharpest turn, weak enough not to stick to walls
local FLOOR_REACH = 0.6
local LANDS = 0.15 -- studs over the floor that count as landed: more would shorten a throw at a high frame rate

local Mover = {}
Mover.__index = Mover

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true

function Mover.new(root: BasePart, humanoid: Humanoid): Mover
	local attachment = Instance.new("Attachment")
	attachment.Name = "MoverAttachment"
	attachment.Parent = root
	local force = Instance.new("LinearVelocity")
	force.Name = "Mover"
	force.Attachment0 = attachment
	force.RelativeTo = Enum.ActuatorRelativeTo.World
	force.PrimaryTangentAxis = Vector3.xAxis
	force.SecondaryTangentAxis = Vector3.zAxis
	force.Enabled = false
	force.Parent = root
	return (
		setmetatable({
			root = root,
			humanoid = humanoid,
			attachment = attachment,
			force = force,
			mass = root.AssemblyMass,
			Path = nil,
			Direction = Vector3.new(0, 0, -1),
			Frame = 0,
			bearing = 0, -- from the look to the path when it began, in radians: a strafe stays a strafe
			options = {} :: Options,
			held = nil :: Vector3?, -- the speed to give back after a hitstop
			fall = nil :: number?, -- own falling speed in slow motion
			left = nil :: Vector3?, -- what the body keeps when the path is over
		}, Mover) :: any
	) :: Mover
end

-- Studs from the feet to the floor, or nil if there is none that near.
local function floorBelow(self: any, reach: number): number?
	rays.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	local root = self.root
	local feet = self.humanoid.HipHeight + root.Size.Y / 2
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -(feet + reach), 0), rays)
	return if hit then root.Position.Y - hit.Position.Y - feet else nil
end

local function finish(self: any, reason: string)
	local options = self.options
	self.Path, self.options = nil, {}
	if options.Ended then
		options.Ended(reason)
	end
end

-- Replaces whatever is running: there is never more than one.
function Mover.play(self: any, path: Paths.Path, direction: Vector3, options: Options?)
	self:stop("Replaced")
	local flat = Vector3.new(direction.X, 0, direction.Z)
	self.Direction = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(0, 0, -1)
	self.Path, self.options = path, options or {}
	self.Frame, self.left = 0, nil
	local look = self.options.Steer and self.options.Steer()
	self.bearing = if look and look.Magnitude > 0.01
		then Turning.delta(Turning.of(look.X, look.Z), Turning.of(self.Direction.X, self.Direction.Z))
		else 0
end

function Mover.stop(self: any, reason: string?)
	local path = self.Path
	if path then
		if path.Mode ~= "Add" then
			self.left = Vector3.zero -- the feet start from a stand, not from the speed of the dash
		end
		finish(self, reason or "Stopped")
	end
end

-- The body's speed; right after a path, the speed that is left of it.
function Mover.speed(self: any): Vector3
	return self.left or self.root.AssemblyLinearVelocity
end

local function drive(self: any, velocity: Vector3, flatOnly: boolean)
	local force = self.force
	force.MaxForce = self.mass * CARRY_FORCE
	force.VelocityConstraintMode = if flatOnly
		then Enum.VelocityConstraintMode.Plane
		else Enum.VelocityConstraintMode.Vector
	if flatOnly then
		force.PlaneVelocity = Vector2.new(velocity.X, velocity.Z)
	else
		force.VectorVelocity = velocity
	end
	force.Enabled = true
	-- The first instant should not depend on how quickly the constraint gets there.
	local now = self.root.AssemblyLinearVelocity
	self.root.AssemblyLinearVelocity = Vector3.new(velocity.X, if flatOnly then now.Y else velocity.Y, velocity.Z)
end

local function steer(self: any, path: Paths.Path, seconds: number)
	local look = path.Steer > 0 and self.options.Steer and self.options.Steer()
	if look and self.Frame < path.Frames * path.SteerUntil and look.Magnitude > 0.01 then
		local yaw = Turning.of(self.Direction.X, self.Direction.Z)
		local limit = math.rad(path.Steer) * seconds
		yaw += math.clamp(Turning.delta(yaw, Turning.of(look.X, look.Z) + self.bearing), -limit, limit)
		local x, z = Turning.direction(yaw)
		self.Direction = Vector3.new(x, 0, z)
	end
end

-- One step along the path. Returns nothing; may end it.
local function follow(self: any, path: Paths.Path, dt: number, rate: number, walking: Vector3)
	steer(self, path, dt * rate)
	local from = self.Frame
	local to = from + dt * rate * Config.Feel.FPS
	local falls = path.Mode == "Fall"
	local below: number? = nil
	if falls then
		local _, _, down = path.At(to)
		local _, _, before = path.At(from)
		if down < before then
			below = floorBelow(self, before - down + LANDS)
		end
	end
	-- A blow into the floor starts on it: that one slides a little before it counts as landed.
	local over = if falls then below ~= nil and to >= math.min(path.Frames, 3) else to >= path.Frames
	local till = if falls and over and path.Kind == "Throw" then math.max(from, math.min(to, path.Frames)) else to
	local a1, s1, u1 = path.At(from)
	local a2, s2, u2 = path.At(if falls then till else math.min(to, path.Frames))
	local along, side, up = a2 - a1, s2 - s1, u2 - u1
	if below then
		up = math.max(up, -below) -- onto the floor and no further
	end
	local reason = if falls then "Landed" else "Done"
	if not falls and to > path.Frames then
		-- The rest of this step belongs to the walk after it.
		along += path.Exit * (to - path.Frames) / Config.Feel.FPS
	end
	local direction = self.Direction
	if self.options.Room and along > 0 then
		local room = self.options.Room(direction, path.StopShort)
		if along > room then
			along = math.max(0, room)
			if path.StopShort and path.Mode == "Ground" then
				over, reason = true, "Blocked"
			end
		end
	end
	local right = Vector3.new(-direction.Z, 0, direction.X)
	local velocity = (direction * along + right * side) / dt
	if self.options.Drift then
		velocity += self.options.Drift() * rate
	end
	if path.Mode == "Add" then
		velocity += walking
		drive(self, velocity, true)
	elseif path.Mode == "Ground" then
		drive(self, velocity, not self.floating)
	else
		drive(self, velocity + Vector3.new(0, up / dt, 0), false)
	end
	self.Frame = to
	if over then
		self.left = if reason == "Done" then direction * path.Exit * rate else Vector3.zero
		if path.Mode == "Add" then
			self.left = walking
		end
		finish(self, reason)
	end
end

-- Before each physics step. walking: the flat velocity the feet want.
function Mover.step(self: any, dt: number, rate: number, walking: Vector3)
	local root = self.root
	if rate == 0 then
		if not self.held then
			self.held = root.AssemblyLinearVelocity
		end
		drive(self, Vector3.zero, false)
		return
	end
	local held = self.held
	if held then
		self.held = nil
		root.AssemblyLinearVelocity = held
	end

	local path = self.Path
	if path then
		if path.Mode == "Ground" and self.Frame == 0 then
			-- In the air a dash holds its height, on the ground it follows the ground.
			self.floating = (floorBelow(self, 1.5) == nil)
		end
		self.fall = nil
		follow(self, path, dt, rate, walking)
		return
	end

	local left = self.left
	if left then
		-- The path ended in the last step: hand the body back at the speed it should have now.
		self.left = nil
		root.AssemblyLinearVelocity = Vector3.new(left.X, root.AssemblyLinearVelocity.Y, left.Z)
	end
	if rate < 1 and not floorBelow(self, FLOOR_REACH) then
		-- Falling in slow motion: our own gravity, at the fighter's own pace.
		local fall = (self.fall or root.AssemblyLinearVelocity.Y) - workspace.Gravity * dt * rate
		self.fall = fall
		drive(self, walking * rate + Vector3.new(0, fall * rate, 0), false)
		return
	end
	self.fall = nil
	-- The feet. A Humanoid takes its own time to reach a speed; this is the speed Core/Gait has worked out.
	local force = self.force
	force.MaxForce = self.mass * WALK_FORCE
	force.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	force.PlaneVelocity = Vector2.new(walking.X, walking.Z) * rate
	force.Enabled = true
end

function Mover.destroy(self: any)
	self.force:Destroy()
	self.attachment:Destroy()
end

return Mover
