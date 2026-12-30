--!strict
--[[
	Motion: the only owner of the local body's velocity: dashes, move motions, knockback, corrections.
	A new motion replaces the old one; there is never more than one. The work is done by shared/Mover.
]]

local Camera = require("../View/Camera")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cords = require("@game/ReplicatedStorage/Shared/Cords")
local Mover = require("@game/ReplicatedStorage/Shared/Mover")
local Neighbours = require("./Neighbours")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Overlay = require("./Overlay")
local Own = require("./Own")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")
local Rope = require("@game/ReplicatedStorage/Shared/Core/Rope")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Body = ClientTypes.Body

local Feel = Config.Feel
local AIM_AGAIN = 8 -- a throw may be bent this many studs to end where the server says it ends

local Motion = {
	Placed = Signal.new() :: Signal.Signal<>, -- the server has put the body somewhere, or let go of it
}

local mover: Mover.Mover?
local owner: number? -- the cast that started what is running

local function room(direction: Vector3, gap: number?): number
	local own = Own.Body
	return if gap and own then Neighbours.room(own, direction, gap) else math.huge
end

local function lookFlat(): Vector3
	local look = Camera.look()
	return Vector3.new(look.X, 0, look.Z)
end

-- Follows a path from now on. options.Ended hears how it ended: "Done", "Landed", "Blocked", "Stopped" or "Replaced".
function Motion.carry(path: Paths.Path, direction: Vector3, options: Mover.Options?)
	if mover then
		local all: Mover.Options = options or {}
		all.Room = all.Room or room
		all.Steer = all.Steer or lookFlat
		owner = all.CastId
		mover:play(path, direction, all)
	end
end

function Motion.play(motion: Types.Motion, direction: Vector3, castId: number?)
	local path = Paths.of(motion)
	if path then
		Motion.carry(path, direction, { CastId = castId })
	end
end

-- Along a cord to that place.
function Motion.zip(motion: Types.Motion, to: Vector3, look: Vector3, castId: number?)
	local own = Own.Body
	if own then
		local path, direction = Cords.zip(motion, own.Root.Position, to, look)
		Motion.carry(path, direction, { CastId = castId })
	end
end

-- On a cord from that place, until Motion.stop. The stick pushes.
function Motion.swing(at: Vector3, rules: Rope.Rules, look: Vector3, castId: number?)
	if mover then
		owner = castId
		mover:swing(at, rules, look, { CastId = castId, Drift = Motion.Wish })
	end
end

-- With a cast: only what that cast has started. jumps: off a cord with a push.
function Motion.stop(castId: number?, jumps: boolean?)
	if mover and (castId == nil or castId == owner) then
		mover:stop("Stopped", jumps)
	end
end

-- The server has given a predicted cast its real number.
function Motion.rename(castId: number, real: number)
	if owner == castId then
		owner = real
	end
end

function Motion.isMoving(): boolean
	return mover ~= nil and mover.Path ~= nil
end

-- What is running, if anything: "DashSide", "Step", "Throw", ... See Core/Paths.
function Motion.kind(): string?
	return if mover and mover.Path then mover.Path.Kind else nil
end

-- Is the body carried, so that the feet have no say? A step forward only adds to them.
function Motion.isCarried(): boolean
	return mover ~= nil and mover.Path ~= nil and mover.Path.Mode ~= "Add"
end

-- Do the feet follow the floor? Over the steps of a staircase as well, where Roblox says "in the air" now and then.
function Motion.isGrounded(): boolean
	return mover ~= nil and mover.Grounded
end

function Motion.jump(power: number)
	if mover then
		mover:jump(power)
	end
end

function Motion.speed(): Vector3
	return if mover then mover:speed() else Vector3.zero
end

function Motion.direction(): Vector3
	return if mover then mover.Direction else Vector3.new(0, 0, -1)
end

------------------------------------------------------------------------------------------------
-- What the server orders
------------------------------------------------------------------------------------------------

-- Holding a direction moves the landing place, by so many studs in all.
local function drift(seconds: number, wish: () -> Vector3): () -> Vector3
	local speed = Feel.Ragdoll.LandingSteerStuds / math.max(seconds, 0.2)
	return function()
		return wish() * speed
	end
end

Motion.Wish = function(): Vector3 -- written by Movement
	return Vector3.zero
end

local function push(order: any)
	local own = Own.Body
	if not own then
		return
	elseif order.Kind == "Stop" then
		-- Only what the server has pushed: an escape has long begun here when this answer to it arrives.
		local kind = Motion.kind()
		if kind == "Throw" or kind == "Slide" then
			Motion.stop()
		end
	elseif order.Kind == "Slide" then
		if Own.Defence then
			return -- the pull of a hit that will be taken back
		end
		Motion.carry(Paths.slide(order.Studs, order.Frames), order.Direction)
	elseif order.Kind == "Launch" then
		-- We may stand a little elsewhere than the server thinks. The landing place is what everybody agrees on.
		local launch: Types.Launch = order.Launch
		local landing = order.From + order.Direction * launch.Distance
		local way = landing - own.Root.Position
		way = Vector3.new(way.X, 0, way.Z)
		local direction = order.Direction
		if math.abs(way.Magnitude - launch.Distance) < AIM_AGAIN and way:Dot(direction) > 0 then
			launch = { Distance = way.Magnitude, Height = launch.Height }
			direction = way
		end
		local path = Paths.throw(launch, workspace.Gravity)
		Motion.carry(path, direction, { Drift = drift(path.Frames / Feel.FPS, Motion.Wish) })
	end
end

-- A few studs aside at once, for a body that nothing else gets out of where it is. On screen it glides there.
function Motion.put(at: CFrame)
	local own = Own.Body
	if own then
		local before = own.Root.Position
		Motion.stop()
		own.Root.CFrame = at
		own.Root.AssemblyLinearVelocity = Vector3.zero
		Overlay.ease(own, before - at.Position, Feel.Network.CorrectionSeconds)
	end
end

local function place(at: CFrame, turned: boolean)
	local own = Own.Body
	if not own then
		return
	end
	Motion.stop()
	local before = own.Root.Position
	own.Root.CFrame = at
	own.Root.AssemblyLinearVelocity = Vector3.zero
	if turned then
		Camera.turn(at.LookVector)
		Motion.Placed:Fire()
	elseif (at.Position - before).Magnitude <= Feel.Network.SnapStuds then
		Overlay.ease(own, before - at.Position, Feel.Network.CorrectionSeconds)
	end
end

-- From one room into its twin. If the body is already nearer to where it should be, it has been moved before.
local function shift(by: Vector3, from: Vector3)
	local own = Own.Body
	if own and (own.Root.Position - from).Magnitude < (own.Root.Position - from - by).Magnitude then
		own.Root.CFrame += by
	end
end

-- Called once, by ControlSystem.
function Motion.listen()
	Net.listen("Body", function(message: any)
		if message.Kind == "Push" then
			push(message.Push)
		elseif message.Kind == "Place" then
			place(message.At, true)
		elseif message.Kind == "Shift" then
			shift(message.By, message.From)
		elseif message.Kind == "Correct" then
			place(message.At, false)
		elseif message.Kind == "Held" then
			Motion.stop()
			if not message.By then
				Motion.Placed:Fire()
			end
		end
	end)
end

function Motion.become(body: Body?)
	if mover then
		mover:destroy()
		mover = nil
	end
	if body then
		mover = Mover.new(body.Root, body.Humanoid)
	end
end

-- Before each physics step. walking: the flat velocity the feet want.
function Motion.step(dt: number, walking: Vector3)
	if mover and Own.Body and Own.Body.Root.Parent and not Own.Held then
		mover:step(dt, Own.rate(), walking)
	end
end

return Motion
