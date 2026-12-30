--!strict
--[[
	Rubble: pieces of the map with some weight: they fly, jump once, lie flat and sink away. Owner: MAP.
	Moved by us and not by the physics engine, so they never touch anybody. There are never more than Art.Limits.Rubble
	of them: a new one takes the place of the oldest.
]]

local RunService = game:GetService("RunService")

local Pool = require("../Fx/Pool")
local Quality = require("../Fx/Quality")

export type Throw = {
	Kind: Pool.Kind?, -- default: Block
	At: CFrame,
	Size: Vector3,
	Color: Color3,
	Material: Enum.Material?,
	Transparency: number?,
	Velocity: Vector3,
	Spin: number?, -- how wildly it turns: about 1 for something as large as a chair
	Flutter: number?, -- 0 falls like a stone, 1 like cardboard
	Bounce: number?, -- share of its speed
	Rest: number?, -- seconds on the floor
	Wait: number?, -- seconds before it comes loose
}

type Piece = {
	Part: BasePart,
	Size: Vector3,
	At: Vector3,
	Turn: CFrame,
	Velocity: Vector3,
	Axis: Vector3,
	Rate: number, -- radians a second
	Flutter: number,
	Bounce: number,
	Rest: number,
	Wait: number,
	Clear: number,
	Floor: number,
	Lying: number?, -- seconds since it came to rest
	From: CFrame, -- how it was turned then
	Flat: CFrame, -- how it wants to lie
}

local GRAVITY = 105
local SETTLE = 0.13 -- seconds from the last touch to lying flat
local SINK = 0.7
local STILL = 15 -- studs per second: whatever meets the floor slower than this stays there
local DEEP = 70 -- studs down to which a floor is looked for
local LONGEST = 9 -- seconds in the air, then it has fallen off the world

local Rubble = {
	Leaving = {} :: { Instance }, -- what is about to go is still there, but nothing comes to rest on it
}

local pieces: { Piece } = {} -- oldest first
local parts: { BasePart } = {}
local frames: { CFrame } = {}
local random = Random.new()

local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Exclude
ground.RespectCanCollide = true

local function ignore()
	local out = table.clone(Rubble.Leaving)
	for _, name in { "Fighters", "Effects", "Scenes" } do
		local folder = workspace:FindFirstChild(name)
		if folder then
			table.insert(out, folder)
		end
	end
	ground.FilterDescendantsInstances = out
end

-- The floor where a throw will come down. A wall on the way takes most of its speed.
local function plan(at: Vector3, velocity: Vector3): (number, Vector3)
	ignore()
	local flat = Vector3.new(velocity.X, 0, velocity.Z)
	local seconds = (velocity.Y + math.sqrt(velocity.Y * velocity.Y + 2 * GRAVITY * 8)) / GRAVITY
	local way = flat * seconds
	if way.Magnitude > 1 then
		local wall = workspace:Raycast(at, way, ground)
		if wall and wall.Distance > 0.5 then
			local share = math.max(0, wall.Distance - 1) / way.Magnitude
			velocity = Vector3.new(flat.X * share, velocity.Y, flat.Z * share)
			way *= share
		end
	end
	local floor = workspace:Raycast(at + way * 0.8 + Vector3.new(0, 0.5, 0), Vector3.new(0, -DEEP, 0), ground)
	return if floor then floor.Position.Y else at.Y - DEEP, velocity
end

-- Turned so that its thinnest side points up, keeping where it looks.
local function flat(size: Vector3, turn: CFrame): (CFrame, number)
	local thin = math.min(size.X, size.Y, size.Z)
	local _, yaw = turn:ToOrientation()
	local lie = CFrame.identity
	if size.X == thin then
		lie = CFrame.Angles(0, 0, math.pi / 2)
	elseif size.Z == thin then
		lie = CFrame.Angles(math.pi / 2, 0, 0)
	end
	return CFrame.Angles(0, yaw, 0) * lie, thin
end

function Rubble.count(): number
	return #pieces
end

-- How many more may come before old ones have to go.
function Rubble.room(): number
	return Quality.limits().Rubble - #pieces
end

-- The oldest go until there are no more than this.
local function keep(most: number)
	while #pieces > most do
		Pool.give((table.remove(pieces, 1) :: Piece).Part)
	end
end

function Rubble.throw(t: Throw)
	keep(Quality.limits().Rubble - 1)
	local floor, velocity = plan(t.At.Position, t.Velocity)
	local lie, _ = flat(t.Size, t.At.Rotation)
	table.insert(pieces, {
		Part = Pool.take(
			t.Kind or "Block",
			t.Size,
			t.At,
			{ Color = t.Color, Material = t.Material, Transparency = t.Transparency }
		),
		Size = t.Size,
		At = t.At.Position,
		Turn = t.At.Rotation,
		Velocity = velocity,
		Axis = random:NextUnitVector(),
		Rate = (t.Spin or 1) * random:NextNumber(2.5, 6),
		Flutter = t.Flutter or 0,
		Bounce = t.Bounce or 0.3,
		Rest = t.Rest or 4,
		Wait = t.Wait or 0,
		Clear = t.Transparency or 0,
		Floor = floor,
		Lying = nil,
		From = CFrame.identity,
		Flat = lie,
	})
end

local function fly(piece: Piece, dt: number)
	if piece.Wait > 0 then
		piece.Wait -= dt
		return
	end
	local v = piece.Velocity
	local drag = 1 - math.min(1, dt * (0.25 + 3 * piece.Flutter))
	v = Vector3.new(v.X * drag, v.Y - GRAVITY * (1 - 0.6 * piece.Flutter) * dt, v.Z * drag)
	piece.At += v * dt
	piece.Turn = CFrame.fromAxisAngle(piece.Axis, piece.Rate * dt) * piece.Turn
	-- How far it reaches down as it is turned now.
	local size, turn = piece.Size, piece.Turn
	local low = (
		math.abs(turn.RightVector.Y) * size.X
		+ math.abs(turn.UpVector.Y) * size.Y
		+ math.abs(turn.LookVector.Y) * size.Z
	) / 2
	if v.Y < 0 and piece.At.Y - low * 0.85 <= piece.Floor then
		piece.At = Vector3.new(piece.At.X, piece.Floor + low * 0.85, piece.At.Z)
		if -v.Y * piece.Bounce > STILL * 0.35 then
			v = Vector3.new(v.X * 0.55, -v.Y * piece.Bounce, v.Z * 0.55)
			piece.Rate *= 0.6
			piece.Axis = (piece.Axis + random:NextUnitVector() * 0.5).Unit
		else
			piece.Lying = 0
			piece.From = piece.Turn
			piece.Flat = flat(size, piece.Turn)
		end
	end
	piece.Velocity = v
end

local function lie(piece: Piece, dt: number): boolean
	local lying = (piece.Lying :: number) + dt
	piece.Lying = lying
	local settled = math.clamp(lying / SETTLE, 0, 1)
	local thin = math.min(piece.Size.X, piece.Size.Y, piece.Size.Z)
	local sink = math.clamp((lying - piece.Rest) / SINK, 0, 1)
	piece.Turn = piece.From:Lerp(piece.Flat, settled * settled)
	local height = piece.Floor + thin / 2 + 0.02
	local y = piece.At.Y + (height - piece.At.Y) * settled - sink * sink * thin * 1.1
	piece.At = Vector3.new(piece.At.X, if settled < 1 then y else height - sink * sink * thin * 1.1, piece.At.Z)
	if sink > 0 then
		piece.Part.Transparency = math.max(piece.Clear, sink * sink)
	end
	return sink >= 1
end

function Rubble.step(dt: number)
	table.clear(parts)
	table.clear(frames)
	keep(Quality.limits().Rubble)
	local kept = 0
	for i, piece in pieces do
		local over = false
		if piece.Lying then
			over = lie(piece, dt)
		else
			fly(piece, dt)
			over = piece.Velocity.Y < -GRAVITY * LONGEST
		end
		if over then
			Pool.give(piece.Part)
		else
			kept += 1
			pieces[kept] = piece
			table.insert(parts, piece.Part)
			table.insert(frames, CFrame.new(piece.At) * piece.Turn)
		end
	end
	for i = #pieces, kept + 1, -1 do
		pieces[i] = nil
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

RunService.RenderStepped:Connect(Rubble.step)

return Rubble
