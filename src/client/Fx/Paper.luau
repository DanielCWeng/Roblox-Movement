--!strict
--[[
	Paper: squares of paper and chips of wood that fly, fall, and lie on the floor for a moment. Owner: CORE_KIT.
	Moved by us and not by the physics engine: hundreds of them cost next to nothing and never push anybody.
]]

local RunService = game:GetService("RunService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Pool = require("./Pool")

export type Throw = {
	At: Vector3,
	Velocity: Vector3,
	Size: Vector3,
	Color: Color3,
	Material: Enum.Material?,
	Flutter: number?, -- 0 falls like a stone, 1 like a sheet of paper
	Rest: number?, -- seconds on the floor
	Floor: number?, -- height; default: looked up once per throw
}

type Piece = {
	Part: BasePart,
	At: Vector3,
	Velocity: Vector3,
	Turn: CFrame,
	Spin: Vector3,
	Flutter: number,
	Floor: number,
	Rest: number,
	Lying: number,
	Age: number,
	Thick: number,
	Phase: number,
}

local GRAVITY = 90
local LIFE = 6
local FADE = 0.35

local Paper = {}

local pieces: { Piece } = {}
local parts: { BasePart } = {}
local frames: { CFrame } = {}
local random = Random.new()

local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Exclude

-- Height and part of the floor under a point. Fighters and effects don't count.
function Paper.floor(at: Vector3, depth: number?): (number?, BasePart?, Vector3?)
	local out: { Instance } = {}
	for _, name in { "Fighters", "Effects", "Scenes" } do
		local folder = workspace:FindFirstChild(name)
		if folder then
			table.insert(out, folder)
		end
	end
	ground.FilterDescendantsInstances = out
	local hit = workspace:Raycast(at + Vector3.new(0, 1.5, 0), Vector3.new(0, -(depth or 30), 0), ground)
	if hit then
		return hit.Position.Y, hit.Instance :: BasePart, hit.Normal
	end
	return nil, nil, nil
end

function Paper.count(): number
	return #pieces
end

function Paper.throw(t: Throw)
	if #pieces >= Config.Art.Limits.High.LooseSquares then
		return
	end
	local part = Pool.take("Block", t.Size, CFrame.new(t.At), { Color = t.Color, Material = t.Material })
	table.insert(pieces, {
		Part = part,
		At = t.At,
		Velocity = t.Velocity,
		Turn = CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), random:NextNumber(0, 6)),
		Spin = random:NextUnitVector() * random:NextNumber(5, 14),
		Flutter = t.Flutter or 0.6,
		Floor = t.Floor or Paper.floor(t.At) or t.At.Y - 40,
		Rest = t.Rest or 1,
		Lying = 0,
		Age = 0,
		Thick = math.min(t.Size.X, t.Size.Y, t.Size.Z),
		Phase = random:NextNumber(0, 6),
	})
end

local function move(piece: Piece, dt: number): CFrame
	piece.Age += dt
	if piece.Lying > 0 then
		piece.Lying += dt
		return CFrame.new(piece.At) * piece.Turn
	end
	local v = piece.Velocity
	local drag = 1 - math.min(1, dt * (0.6 + 4.2 * piece.Flutter))
	v = Vector3.new(v.X * drag, v.Y - GRAVITY * (1 - 0.55 * piece.Flutter) * dt, v.Z * drag)
	if v.Y < 0 then
		v = Vector3.new(v.X, math.max(v.Y, -60 + 48 * piece.Flutter), v.Z)
	end
	piece.Velocity = v
	local sway = math.sin(piece.Age * 7 + piece.Phase) * piece.Flutter * 2.4
	piece.At += (v + Vector3.new(sway, 0, -sway * 0.6)) * dt
	piece.Turn *= CFrame.Angles(piece.Spin.X * dt, piece.Spin.Y * dt, piece.Spin.Z * dt)
	if piece.At.Y <= piece.Floor + piece.Thick then
		if v.Y < -26 and piece.Flutter < 0.4 then
			piece.Velocity = Vector3.new(v.X * 0.5, -v.Y * 0.32, v.Z * 0.5) -- wood jumps once or twice
			piece.At = Vector3.new(piece.At.X, piece.Floor + piece.Thick, piece.At.Z)
		else
			piece.Lying = dt
			piece.At = Vector3.new(piece.At.X, piece.Floor + piece.Thick / 2 + 0.01 * (piece.Phase % 1), piece.At.Z)
			piece.Turn = CFrame.Angles(0, piece.Phase, 0)
				* (if piece.Part.Size.Z < piece.Part.Size.Y then CFrame.Angles(math.pi / 2, 0, 0) else CFrame.identity)
		end
	end
	return CFrame.new(piece.At) * piece.Turn
end

function Paper.step(dt: number)
	table.clear(parts)
	table.clear(frames)
	for i = #pieces, 1, -1 do
		local piece = pieces[i]
		local at = move(piece, dt)
		local gone = math.max(piece.Lying - piece.Rest, piece.Age - LIFE)
		if gone >= FADE then
			Pool.give(piece.Part)
			pieces[i] = pieces[#pieces]
			pieces[#pieces] = nil
		else
			if gone > 0 then
				piece.Part.Transparency = gone / FADE
			end
			table.insert(parts, piece.Part)
			table.insert(frames, at)
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

RunService.RenderStepped:Connect(Paper.step)

return Paper
