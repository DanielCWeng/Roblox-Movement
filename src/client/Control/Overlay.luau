--!strict
--[[
	Overlay: the last touch on a body's joints, after its animation. Owner: CORE_FEEL.
	It never moves a real body, only the picture: somebody else's dash or knockback is drawn before their position arrives,
	corrections are worn off softly, a body in hitstop shakes, and one that is down goes limp and gets up again.
	Anim/AnimatorSystem calls apply for every body right after it has written its pose.
]]

local ClientTypes = require("../ClientTypes")
local Clocks = require("./Clocks")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FlightView = require("@game/ReplicatedStorage/Shared/Core/FlightView")
local LimpBody = require("./LimpBody")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")

type Body = ClientTypes.Body
type Flight = {
	View: FlightView.View,
	Direction: Vector3,
	From: Vector3,
	Room: (Vector3, number) -> number,
}
type Shift = { Left: Vector3, Speed: number } -- what is being worn off, at least this fast
type Look = {
	Root: LimpBody.Joint?,
	Base: CFrame?, -- the animation's own Transform of the root joint
	Written: CFrame?, -- and what we made of it
	Shown: Vector3, -- how far the picture is from the body
	Last: Vector3, -- where the body was a frame ago
	Next: Vector3, -- where it will be when this frame is drawn, as far as one can tell
	Flight: Flight?,
	Shift: Shift?,
	Shake: { Until: number, Seconds: number, Direction: Vector3 }?,
	Limp: LimpBody.LimpBody?,
}

local WEAR_SPEED = 5 -- studs per second at least
local WEAR_SHARE = 0.18 -- of the body's own speed: people don't see that somebody is a fifth faster
local FAR_OFF = 5 -- studs; more than that is worn off quicker, it is wrong anyway
local SHAKE_HERTZ = 30
local FLOOR_REACH = 60
local WALL_REACH = 8
local BODY = 1 -- half a body, seen from the side: it stops this far from a wall
local CHEST = { 1, -0.8 } -- heights that a wall can stop, from the middle of the body
local SLOPE = 0.6 -- the upward part of a floor's normal: what lies flatter is run up, not run into
local ON_GROUND = 1.5

local Overlay = {}

local looks: { [Body]: Look } = {}

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true

local function lookOf(body: Body): Look
	local look = looks[body]
	if not look then
		local at = body.Root.Position
		look = { Shown = Vector3.zero, Last = at, Next = at }
		looks[body] = look
	end
	return look
end

-- Where the body is on this screen.
function Overlay.position(body: Body): Vector3
	local look = looks[body]
	return if look then body.Root.Position + look.Shown else body.Root.Position
end

-- Height of the floor below a place, or nil.
local function floorUnder(at: Vector3): number?
	rays.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	local hit = workspace:Raycast(at, Vector3.new(0, -FLOOR_REACH, 0), rays)
	return if hit then hit.Position.Y else nil
end

-- Studs a body can go from here before it stands at a wall.
local function wallAhead(from: Vector3, direction: Vector3, reach: number): number
	rays.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	local room = math.huge
	for _, height in CHEST do
		local hit = workspace:Raycast(from + Vector3.new(0, height, 0), direction * (reach + BODY), rays)
		if hit and hit.Normal.Y < SLOPE then
			room = math.min(room, math.max(0, hit.Distance - BODY))
		end
	end
	return room
end

local function feetBelow(body: Body): number
	return body.Humanoid.HipHeight + body.Root.Size.Y / 2
end

------------------------------------------------------------------------------------------------
-- What can be asked for
------------------------------------------------------------------------------------------------

-- The body jumps by -offset now; the picture stays and follows within so many seconds.
function Overlay.ease(body: Body, offset: Vector3, seconds: number)
	local look = lookOf(body)
	local left = (if look.Shift then look.Shift.Left else Vector3.zero) + offset
	look.Shift = { Left = left, Speed = left.Magnitude / math.max(seconds, 1 / 60) }
	look.Shown += offset
end

-- Somebody else is carried along this path: draw it from here on. room: how far it may go in a direction.
function Overlay.fly(body: Body, path: Paths.Path, direction: Vector3, room: (Vector3, number) -> number)
	Overlay.land(body)
	local flat = Vector3.new(direction.X, 0, direction.Z)
	if flat.Magnitude > 0.01 then
		lookOf(body).Flight = {
			View = FlightView.new(path),
			Direction = flat.Unit,
			From = body.Root.Position,
			Room = room,
		}
	end
end

-- Ends the drawing of a path where it is; the rest is worn off.
function Overlay.land(body: Body)
	local look = lookOf(body)
	if look.Flight then
		look.Flight = nil
		look.Shift = { Left = look.Shown, Speed = 0 }
	end
end

function Overlay.shake(body: Body, direction: Vector3, seconds: number)
	lookOf(body).Shake = { Until = os.clock() + seconds, Seconds = seconds, Direction = direction }
end

function Overlay.goLimp(body: Body)
	local look = lookOf(body)
	if not look.Limp then
		look.Limp = LimpBody.new(body)
	end
end

function Overlay.kick(body: Body, push: Vector3)
	local limp = lookOf(body).Limp
	if limp then
		limp:kick(push)
	end
end

-- Back into the animation within so many seconds of the body's own time.
function Overlay.getUp(body: Body, seconds: number)
	local limp = lookOf(body).Limp
	if limp then
		limp:getUp(seconds)
	end
end

function Overlay.isLimp(body: Body): boolean
	return looks[body] ~= nil and looks[body].Limp ~= nil
end

function Overlay.forget(body: Body)
	looks[body] = nil
end

------------------------------------------------------------------------------------------------
-- Every frame
------------------------------------------------------------------------------------------------

-- On stairs and slopes the picture runs ahead of the body, so its floor is higher or lower than the body's.
local function overGround(body: Body, now: Vector3, offset: Vector3): number
	local own = floorUnder(now)
	local ahead = floorUnder(now + offset + Vector3.new(0, offset.Magnitude, 0))
	if not own or not ahead or now.Y - feetBelow(body) - own > ON_GROUND then
		return 0
	end
	local most = offset.Magnitude * 1.1
	local rise = ahead - own
	return if math.abs(rise) > most + ON_GROUND then 0 else math.clamp(rise, -most, most)
end

local function flightOffset(body: Body, look: Look, flight: Flight, dt: number): Vector3
	local now = body.Root.Position
	local real = now - flight.From
	local direction = flight.Direction
	local floor = -math.huge
	if flight.View.Path.Mode == "Fall" then
		local below = floorUnder(now + look.Shown + Vector3.new(0, 2, 0))
		floor = if below then below + feetBelow(body) - flight.From.Y else -math.huge
	end
	local stop = flight.View.Path.StopShort
	-- From the real body, at the height of the picture: that one may be a little too far already, and inside a wall sees none.
	local shown = look.Shown:Dot(direction)
	local wall = wallAhead(now + Vector3.new(0, look.Shown.Y, 0), direction, math.max(0, shown) + WALL_REACH)
	local room = wall - shown
	if stop then
		room = math.min(room, flight.Room(direction, stop))
	end
	local ahead, above, arrived =
		FlightView.step(flight.View, dt, Clocks.rate(body.Id), room, floor, real:Dot(direction), real.Y)
	local expected = flight.View.Body
	look.Next = now
		+ direction * (expected.NextAlong - expected.Along)
		+ Vector3.new(0, expected.NextUp - expected.Up, 0)
	local offset = direction * math.min(ahead, wall) + Vector3.new(0, above, 0)
	if flight.View.Path.Mode == "Ground" or flight.View.Path.Mode == "Add" then
		offset += Vector3.new(0, overGround(body, now, offset), 0)
	end
	if arrived then
		look.Flight = nil
		local old = look.Shift
		look.Shift = { Left = offset + (if old then old.Left else Vector3.zero), Speed = 0 }
	end
	return offset
end

local function wearOff(body: Body, look: Look, dt: number): Vector3
	local shift = look.Shift
	if not shift then
		return Vector3.zero
	end
	local far = shift.Left.Magnitude
	local speed = math.max(shift.Speed, WEAR_SPEED, body.Root.AssemblyLinearVelocity.Magnitude * WEAR_SHARE)
	speed += math.max(0, far - FAR_OFF) * 4
	local left = far - speed * dt
	if left <= 0 then
		look.Shift = nil
		return Vector3.zero
	end
	shift.Left *= left / far
	return shift.Left
end

local function shakeOffset(look: Look): Vector3
	local shake = look.Shake
	if not shake then
		return Vector3.zero
	end
	local left = shake.Until - os.clock()
	if left <= 0 then
		look.Shake = nil
		return Vector3.zero
	end
	local size = Config.Feel.Hitstop.ShakeStuds * (left / shake.Seconds)
	return shake.Direction * math.sin(left * SHAKE_HERTZ * 2 * math.pi) * size
end

-- Moves the picture by moving the one joint everything hangs from.
local function moveRoot(body: Body, look: Look, offset: Vector3)
	local joint = look.Root or LimpBody.joint(body.Model, "LowerTorso", "Root")
	if not joint then
		return
	end
	look.Root = joint
	local now = joint.Instance.Transform
	-- If nobody has posed the joint since our last write, start from the pose we found then.
	local base = if look.Written and look.Base and now == look.Written then look.Base else now
	if offset.Magnitude < 1e-3 then
		if base ~= now then
			joint.Instance.Transform = base
		end
		look.Base, look.Written = nil, nil
		return
	end
	local frame = joint.Part0.CFrame * joint.C0
	local moved = CFrame.new(frame:VectorToObjectSpace(offset)) * base
	joint.Instance.Transform = moved
	look.Base, look.Written = base, joint.Instance.Transform
end

function Overlay.apply(body: Body, dt: number)
	local look = looks[body]
	if not look or not body.Root.Parent then
		return
	end
	-- Roblox moves other players' bodies after this step. Without looking one frame ahead the picture would tremble by
	-- as much as the body moves in one frame. How far it came last time tells it better than its speed, which arrives late.
	local now = body.Root.Position
	local came = now - look.Last
	look.Last = now
	if body.IsLocal or came.Magnitude > FAR_OFF then
		look.Next = now
	else
		look.Next = now + came
	end
	local shown = wearOff(body, look, dt)
	if look.Flight then
		shown += flightOffset(body, look, look.Flight, dt)
	end
	look.Shown = shown
	local limp = look.Limp
	if limp then
		local at = look.Next + shown
		local floor = floorUnder(at) or at.Y - FLOOR_REACH
		local flying = at.Y - feetBelow(body) > floor + 1
		if limp:apply(dt * Clocks.rate(body.Id), at, flying, floor, shakeOffset(look)) then
			look.Limp = nil
		end
		return
	end
	moveRoot(body, look, shown + shakeOffset(look))
end

return Overlay
