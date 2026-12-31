--!strict
--[[
	Mover: carries one body along a Path (Core/Paths), or at the speed of its feet when there is none.
	The player's client has one for its own body (Control/Motion), the server has one per dummy (Body/Puppets); nothing
	else in the game sets a velocity.

	The velocity of every step is the difference between two points of the path, so the distance is right at any frame
	rate. In hitstop the body hangs still and gets its speed back afterwards; in slow motion it moves slower and falls slower.
]]

local Config = require("./Config")
local Cords = require("./Cords")
local Footing = require("./Footing")
local Paths = require("./Core/Paths")
local Rope = require("./Core/Rope")
local Turning = require("./Core/Turning")

export type Options = {
	CastId: number?,
	-- Where its owner looks now, flat, for paths that can be steered: when the look turns, the path turns with it.
	Steer: (() -> Vector3)?,
	-- How many studs it may still go in this direction: walls, bodies in front. math.huge = free.
	Room: ((direction: Vector3, stopShort: number?) -> number)?,
	-- A throw: how far the stick has moved the landing place, flat, at most this many studs per second.
	Drift: (() -> Vector3)?,
	GiveUp: number?, -- so many studs behind the path, something is in the way: "Blocked"
	Ended: ((reason: string) -> ())?, -- "Done", "Landed", "Blocked", "Stopped"
}

export type Mover = {
	Path: Paths.Path?,
	Direction: Vector3,
	Frame: number,
	Grounded: boolean, -- the feet follow the floor, over steps and down slopes as well
	step: (Mover, dt: number, rate: number, walking: Vector3) -> (),
	play: (Mover, path: Paths.Path, direction: Vector3, options: Options?) -> (),
	swing: (Mover, at: Vector3, rules: Rope.Rules, direction: Vector3, options: Options?) -> (),
	stop: (Mover, reason: string?, jumps: boolean?) -> (), -- jumps: pushed off a cord, not just let go
	jump: (Mover, power: number, flat: Vector3?) -> (),
	speed: (Mover) -> Vector3,
	destroy: (Mover) -> (),
}

local CARRY_FORCE = 6000 -- per mass: strong enough for any dash
local WALK_FORCE = 1500 -- strong enough for the sharpest turn, weak enough not to stick to walls
local FLOOR_REACH = 0.6
local RIDE_SPEED = 150 -- studs per second: a floor that moves faster than this has been put somewhere else
local STANDS = 0.25 -- studs over the floor that are still standing on it
local LANDS = 0.15 -- studs over the floor that count as landed: more would shorten a throw at a high frame rate

local Mover = {}
Mover.__index = Mover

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
			Grounded = false,
			pulled = false, -- down onto a lower floor in the last step
			floor = nil :: BasePart?, -- what they stand on, and where that was in the last step
			floorAt = CFrame.identity,
			ride = Vector3.zero, -- the speed of a floor that moves; a jump off it keeps it until the next floor
			bearing = 0, -- from the look to the path when it began, in radians: a strafe stays a strafe
			options = {} :: Options,
			held = nil :: Vector3?, -- the speed to give back after a hitstop
			fall = nil :: number?, -- own falling speed in slow motion
			due = nil :: Vector3?, -- where the last step along the path should have brought the body
			behind = Vector3.zero, -- how far it has been kept from there since the path began: X ahead, Y up
			left = nil :: Vector3?, -- what the body keeps when the path is over
			rope = nil :: Rope.Rope?, -- it hangs on a cord
		}, Mover) :: any
	) :: Mover
end

-- What it took to follow the floor is no speed to keep: without this the top of a ramp would be a ski jump.
local function level(self: any)
	local speed = self.root.AssemblyLinearVelocity
	self.root.AssemblyLinearVelocity = Vector3.new(speed.X, 0, speed.Z)
end

-- Walking down steps and slopes: the feet stay on the floor instead of falling after it. Small gaps are left to the
-- Humanoid, and so is everything about standing still: two who hold the same body up would make it tremble.
local function stepDown(self: any, speed: number, dt: number)
	local below, down = Footing.sink(self.root, self.humanoid, speed, dt)
	if not self.Grounded then
		self.Grounded = below ~= nil and below < STANDS and self.root.AssemblyLinearVelocity.Y < 1
	elseif not below then
		self.Grounded = false
	elseif below > STANDS and speed > 1 then
		local now = self.root.AssemblyLinearVelocity
		self.root.AssemblyLinearVelocity = Vector3.new(now.X, -down, now.Z)
		self.pulled = true
	elseif self.pulled then
		level(self)
		self.pulled = false
	end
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
	self.due, self.behind = nil, Vector3.zero
	local look = self.options.Steer and self.options.Steer()
	self.bearing = if look and look.Magnitude > 0.01
		then Turning.delta(Turning.of(look.X, look.Z), Turning.of(self.Direction.X, self.Direction.Z))
		else 0
end

-- Hangs on a cord that is caught at this place, until something else comes or it is stopped.
function Mover.swing(self: any, at: Vector3, rules: Rope.Rules, direction: Vector3, options: Options?)
	local flat, now = self:speed(), self.root.AssemblyLinearVelocity
	local speed = Vector3.new(flat.X, now.Y, flat.Z)
	self:play(Cords.SWING, direction, options)
	self.rope = Cords.catch(self.root, self.humanoid, at, rules, speed, self.Direction)
	self.Grounded = false
end

function Mover.stop(self: any, reason: string?, jumps: boolean?)
	local path = self.Path
	if path then
		if self.rope then
			local x, y, z = Rope.leave(self.rope, jumps == true)
			self.left = Vector3.new(x, y, z)
			self.root.AssemblyLinearVelocity = self.left
			self.rope = nil
		elseif path.Mode ~= "Add" then
			self.left = Vector3.zero -- the feet start from a stand, not from the speed of the dash
		end
		finish(self, reason or "Stopped")
	end
end

-- flat: the speed along the floor from now on; without it that stays as it is.
function Mover.jump(self: any, power: number, flat: Vector3?)
	local root = self.root
	local speed = if flat then flat + self.ride else root.AssemblyLinearVelocity
	root.AssemblyLinearVelocity = Vector3.new(speed.X, power, speed.Z)
	self.Grounded, self.pulled, self.fall = false, false, nil
end

-- The body's speed; right after a path, the speed that is left of it.
function Mover.speed(self: any): Vector3
	return self.left or self.root.AssemblyLinearVelocity - self.ride
end

-- Roblox carries nobody on parts that are moved by a script. We do: whatever is under the feet takes them along.
local function board(self: any, dt: number)
	local floor = Footing.floor(self.root, self.humanoid)
	if not floor then
		self.floor = nil
		return
	end
	local at = floor.CFrame
	if floor == self.floor then
		local here = self.root.Position
		local came = (at * self.floorAt:PointToObjectSpace(here) - here) / dt
		came = Vector3.new(came.X, 0, came.Z)
		self.ride = if came.Magnitude < RIDE_SPEED then came else Vector3.zero
	end
	self.floor, self.floorAt = floor, at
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

-- Has something stopped the body, so that this path leads nowhere? Only ahead and upwards count: on the way down the feet
-- may touch what they go over, and along a corner the body is pushed aside.
local function blocked(self: any): boolean
	local most = self.options.GiveUp
	if most and self.due then
		local short = self.due - self.root.Position
		self.behind += Vector3.new(short:Dot(self.Direction), math.max(short.Y, 0), 0)
		return self.behind.X > most or self.behind.Y > most
	end
	return false
end

-- One step along the path. Returns nothing; may end it.
local function follow(self: any, path: Paths.Path, dt: number, rate: number, walking: Vector3)
	if blocked(self) then
		self:stop("Blocked")
		drive(self, Vector3.zero, true)
		return
	end
	steer(self, path, dt * rate)
	local from = self.Frame
	local to = from + dt * rate * Config.Feel.FPS
	local falls = path.Mode == "Fall"
	local below: number? = nil
	if falls then
		local _, _, down = path.At(to)
		local _, _, before = path.At(from)
		if down < before then
			below = Footing.below(self.root, self.humanoid, before - down + LANDS)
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
	if falls then
		self.ride = Vector3.zero -- the order says where it lands, wherever it began
	end
	velocity += self.ride
	if path.Mode == "Add" then
		velocity += walking
		stepDown(self, velocity.Magnitude, dt)
		drive(self, velocity, true)
	elseif path.Mode == "Ground" then
		local climb = if self.floating then 0 else Footing.follow(self.root, self.humanoid, velocity, dt)
		if climb then
			drive(self, velocity + Vector3.new(0, climb, 0), false)
		else
			if self.Grounded then
				level(self) -- over the edge
			end
			drive(self, velocity, true)
		end
		self.Grounded = not self.floating and climb ~= nil
	else
		self.Grounded = false
		drive(self, velocity + Vector3.new(0, up / dt, 0), false)
	end
	self.Frame = to
	self.due = self.root.Position + self.root.AssemblyLinearVelocity * dt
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
	board(self, dt)

	local path = self.Path
	if path then
		if path.Mode == "Ground" and self.Frame == 0 then
			-- In the air a dash holds its height, on the ground it follows the ground.
			self.floating = (Footing.below(self.root, self.humanoid, 1.5) == nil)
		end
		self.fall = nil
		if self.rope then
			local wish = if self.options.Drift then self.options.Drift() else Vector3.zero
			self.ride = Vector3.zero
			self.Frame += dt * rate * Config.Feel.FPS
			drive(self, Cords.step(self.rope, self.root, self.humanoid, wish, dt * rate) * rate, false)
			return
		end
		follow(self, path, dt, rate, walking)
		return
	end

	local left = self.left
	if left then
		-- The path ended in the last step: hand the body back at the speed it should have now.
		self.left = nil
		root.AssemblyLinearVelocity = Vector3.new(
			left.X,
			if self.Grounded then 0 else root.AssemblyLinearVelocity.Y,
			left.Z
		) + self.ride
	end
	if rate < 1 and not Footing.below(self.root, self.humanoid, FLOOR_REACH) then
		-- Falling in slow motion: our own gravity, at the fighter's own pace.
		local fall = (self.fall or root.AssemblyLinearVelocity.Y) - workspace.Gravity * dt * rate
		self.fall = fall
		drive(self, walking * rate + self.ride + Vector3.new(0, fall * rate, 0), false)
		return
	end
	self.fall = nil
	stepDown(self, walking.Magnitude * rate, dt)
	-- The feet. A Humanoid takes its own time to reach a speed; this is the speed Core/Gait has worked out.
	local force = self.force
	force.MaxForce = self.mass * WALK_FORCE
	force.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	force.PlaneVelocity = Vector2.new(walking.X, walking.Z) * rate + Vector2.new(self.ride.X, self.ride.Z)
	force.Enabled = true
end

function Mover.destroy(self: any)
	self.force:Destroy()
	self.attachment:Destroy()
end

return Mover
