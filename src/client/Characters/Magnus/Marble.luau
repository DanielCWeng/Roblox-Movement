--!strict
--[[
	Marble: what Magnus's effects are made of: the table, a board that comes up out of the floor in one running wave, straight
	cracks as thin as a hair, and small carved pieces that fall over. Three colours, no glow. Nothing, and then all at once.
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Paper = require("../../Fx/Paper")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")
local Timeline = require("../../Fx/Timeline")
local Wave = require("@game/ReplicatedStorage/Shared/Core/Wave")

type Body = ClientTypes.Body

local Marble = {}

Marble.Ivory = Color3.fromRGB(226, 218, 200)
Marble.Gold = Color3.fromRGB(190, 160, 84)
Marble.Lacquer = Color3.fromRGB(24, 26, 32)

local WALNUT, WALNUT_DARK = Color3.fromRGB(84, 54, 40), Color3.fromRGB(58, 38, 30)
local TILE = 4 -- studs: a square of the board that comes up
local TILE_SECONDS = 0.5
local LINE_LIFT = 0.07

local random = Random.new()

local function out(t: number): number
	return 1 - (1 - t) ^ 3
end

function Marble.flat(v: Vector3): Vector3
	local level = Vector3.new(v.X, 0, v.Z)
	return if level.Magnitude > 0.01 then level.Unit else -Vector3.zAxis
end

-- The place on the floor under a point, looking the way `look` does.
function Marble.floor(at: Vector3, look: Vector3): CFrame
	local height = Paper.floor(at, 14)
	return CFrame.lookAlong(Vector3.new(at.X, height or at.Y, at.Z), Marble.flat(look))
end

-- Where somebody stands.
function Marble.stand(body: Body): CFrame
	return Marble.floor(Hands.feet(body) + Vector3.new(0, 1, 0), body.Root.CFrame.LookVector)
end

function Marble.effects(): Instance?
	return workspace:FindFirstChild("Effects")
end

-- Out of sight until somebody places it, and gone with the effect.
function Marble.put(model: Model, cue: ClientTypes.Cue): Model
	model:PivotTo(Pool.Away)
	model.Parent = Marble.effects()
	cue.Maid:Add(model)
	return model
end

------------------------------------------------------------------------------------------------
-- Pieces
------------------------------------------------------------------------------------------------

function Marble.piece(kind: string, height: number, color: Color3, detail: number?): Model
	local piece = Pieces.piece(kind :: any, height, {
		Color = color,
		Trim = if color == Marble.Gold then Marble.Ivory else Marble.Gold,
		Detail = detail,
	})
	piece:PivotTo(Pool.Away)
	piece.Parent = Marble.effects()
	return piece
end

-- Tips over its own edge, lies there, sinks away. `foot` is where it stands; it falls the way that looks.
function Marble.topple(piece: Model, foot: CFrame, height: number, waits: number, lies: number)
	local edge = height * 0.22
	local falls, sinks = 0.34, 0.3
	local total = waits + falls + lies + sinks
	Timeline.add(total, function(t)
		local now = t * total - waits
		local u = math.clamp(now / falls, 0, 1)
		local bounce = if now > falls
			then math.exp(-(now - falls) * 14) * math.abs(math.sin((now - falls) * 26)) * 9
			else 0
		local angle = math.rad(90 * u * u - bounce)
		local gone = math.clamp((now - falls - lies) / sinks, 0, 1)
		piece:PivotTo(
			foot * CFrame.new(0, -gone * height * 0.5, -edge) * CFrame.Angles(-angle, 0, 0) * CFrame.new(0, 0, edge)
		)
	end, function()
		piece:Destroy()
	end)
end

------------------------------------------------------------------------------------------------
-- The table
------------------------------------------------------------------------------------------------

export type Table = { Halves: { Model }, Height: number, Place: (CFrame) -> (), Split: (CFrame, number) -> () }

local WIDE, THICK = 4.8, 0.42

-- Heavy, square, one leg. Two halves that hold together until he hits it. Its middle on the floor is where it's placed.
function Marble.table(height: number, maid: ClientTypes.Maid?): Table
	local halves = {}
	for side = -1, 1, 2 do
		local x = side * WIDE / 4
		local parts = {
			Build.part(
				"Block",
				Vector3.new(WIDE / 2, THICK, WIDE),
				CFrame.new(x, height - THICK / 2, 0),
				WALNUT,
				{ Material = Enum.Material.Wood }
			),
			Build.part(
				"Block",
				Vector3.new(WIDE / 2 - 0.3, 0.1, WIDE - 0.6),
				CFrame.new(x - side * 0.15, height + 0.01, 0),
				Marble.Ivory
			),
			Build.part(
				"Block",
				Vector3.new(0.4, height - THICK, 0.8),
				CFrame.new(side * 0.2, (height - THICK) / 2, 0),
				WALNUT_DARK,
				{ Material = Enum.Material.Wood }
			),
			Build.part(
				"Block",
				Vector3.new(1.2, 0.24, 2.2),
				CFrame.new(side * 0.6, 0.12, 0),
				WALNUT_DARK,
				{ Material = Enum.Material.Wood }
			),
			Build.part(
				"Block",
				Vector3.new(0.12, 0.14, WIDE),
				CFrame.new(side * (WIDE / 2 + 0.02), height - 0.1, 0),
				Marble.Gold,
				{ Material = Enum.Material.Metal }
			),
		}
		local square = (WIDE - 0.6) / 6
		for row = 0, 5 do
			for column = 0, 2 do
				if (row + column) % 2 == (if side > 0 then 0 else 1) then
					table.insert(
						parts,
						Build.part(
							"Block",
							Vector3.new(square, 0.12, square),
							CFrame.new(side * square * (column + 0.5), height + 0.02, (row - 2.5) * square),
							Marble.Lacquer
						)
					)
				end
			end
		end
		local half = Build.model("TableHalf", parts)
		half:PivotTo(Pool.Away)
		half.Parent = Marble.effects()
		if maid then
			maid:Add(half)
		end
		table.insert(halves, half)
	end
	return {
		Halves = halves,
		Height = height,
		Place = function(at)
			for _, half in halves do
				half:PivotTo(at)
			end
		end,
		-- share 0: whole; 1: both halves have fallen inwards.
		Split = function(at, share)
			for i, half in halves do
				local side = if i == 1 then -1 else 1
				local u = math.clamp(share, 0, 1)
				half:PivotTo(
					at
						* CFrame.new(side * (WIDE / 2 + 0.5 * u), 0, 0)
						* CFrame.Angles(0, 0, math.rad(30 * u * u) * side)
						* CFrame.new(-side * WIDE / 2, -0.7 * u, 0)
				)
			end
		end,
	}
end

------------------------------------------------------------------------------------------------
-- Lines and the wave
------------------------------------------------------------------------------------------------

-- A crack as straight as a ruler. Nothing for `waits` seconds, then the whole of it within two frames.
function Marble.line(from: Vector3, to: Vector3, wide: number, seconds: number, color: Color3, waits: number?): () -> ()
	local way = to - from
	if way.Magnitude < 0.1 then
		return function() end
	end
	local part = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = color })
	local frame = CFrame.lookAlong(from, way.Unit)
	return Timeline.add(seconds, function(t)
		local now = t * seconds
		local drawn = math.clamp(now / 0.05, 0.05, 1)
		local thin = 1 - math.clamp((now - seconds * 0.6) / (seconds * 0.4), 0, 1)
		part.Size = Vector3.new(math.max(0.01, wide * thin), 0.06, way.Magnitude * drawn)
		part.CFrame = frame * CFrame.new(0, LINE_LIFT, -way.Magnitude * drawn / 2)
	end, function()
		Pool.give(part)
	end, waits)
end

type Tile = { Part: BasePart, Foot: CFrame, Begin: number }

--[[
	The board comes up: square after square tips away from him as the front passes under it, exactly where Core/Wave says
	it is. `at` is the slam on the floor, degrees the opening of the fan (360: all around).
]]
function Marble.wave(at: CFrame, radius: number, degrees: number, params: Wave.Params, detail: number)
	local tiles: { Tile } = {}
	local side = TILE / math.sqrt(math.clamp(detail, 0.3, 1))
	local half = math.rad(degrees / 2)
	local steps = math.ceil(radius / side)
	local origin = at.Position
	for x = -steps, steps do
		for z = -steps, steps do
			local offset = Vector3.new(x * side, 0, (z + 0.5) * side)
			local distance = offset.Magnitude
			local angle = math.abs(math.atan2(offset.X, -offset.Z))
			if distance > radius - side * 0.3 or distance < 2.5 or angle > half + 0.06 then
				continue
			end
			local place = at * offset
			local height = Paper.floor(place + Vector3.new(0, 2, 0), 9)
			if height then
				local thick = 0.5
				table.insert(tiles, {
					Part = Pool.take("Block", Vector3.new(side - 0.24, thick, side - 0.24), Pool.Away, {
						Color = if (x + z) % 2 == 0 then Marble.Ivory else Marble.Lacquer,
						Material = Enum.Material.Marble,
					}),
					Foot = CFrame.lookAt(
						Vector3.new(place.X, height, place.Z),
						Vector3.new(origin.X, height, origin.Z) + at.LookVector * 0.01
					) * CFrame.Angles(0, math.pi, 0),
					Begin = math.max(0, distance - params.StartsAt) / params.WaveSpeed,
				})
			end
		end
	end
	local total = Wave.frames(radius, params) / 60 + TILE_SECONDS
	local reach = side / 2
	Timeline.add(total, function(t)
		for _, tile in tiles do
			local u = (t * total - tile.Begin) / TILE_SECONDS
			if u <= 0 or u >= 1 then
				tile.Part.CFrame = Pool.Away
				continue
			end
			-- Up within three frames, a moment at the top, and down.
			local up = if u < 0.16 then out(u / 0.16) else 1 - ((u - 0.16) / 0.84) ^ 2.4
			tile.Part.CFrame = tile.Foot
				* CFrame.new(0, 1.7 * up - 0.3, -reach)
				* CFrame.Angles(math.rad(-40 * up), 0, 0)
				* CFrame.new(0, 0, reach)
			tile.Part.Transparency = math.clamp((u - 0.8) / 0.2, 0, 1)
		end
	end, function()
		for _, tile in tiles do
			Pool.give(tile.Part)
		end
	end)
	-- Straight cracks along the edges of the fan and between.
	local rays = if degrees >= 360 then 8 else 5
	for i = 1, rays do
		local share = if degrees >= 360 then (i - 1) / rays else (i - 1) / (rays - 1)
		local angle = half - 2 * half * share
		local way = (at.Rotation * CFrame.Angles(0, angle, 0)).LookVector
		local far = radius * random:NextNumber(0.82, 1)
		Marble.line(origin + way * 2, origin + way * far, 0.32, 1.6, Marble.Lacquer, 0.02 + 0.02 * i)
	end
end

-- Dust that falls and doesn't fly: a few squares, straight down.
function Marble.dust(at: Vector3, count: number, spread: number)
	for _ = 1, count do
		Paper.throw({
			At = at + Vector3.new(
				random:NextNumber(-spread, spread),
				random:NextNumber(0, 1),
				random:NextNumber(-spread, spread)
			),
			Velocity = Vector3.new(0, 0, 0),
			Size = Vector3.new(0.2, 0.2, 0.05) * random:NextNumber(0.6, 1.6),
			Color = if random:NextNumber() < 0.7 then Marble.Ivory else Marble.Gold,
			Flutter = 0.7,
			Rest = 0.8,
		})
	end
end

-- A thin square that lies on the floor and is suddenly there; it doesn't grow.
function Marble.square(at: CFrame, side: number, seconds: number, color: Color3, wide: number?): () -> ()
	local corners = { Vector3.new(-1, 0, -1), Vector3.new(1, 0, -1), Vector3.new(1, 0, 1), Vector3.new(-1, 0, 1) }
	local stops = {}
	for i, corner in corners do
		local from, to = at * (corner * side / 2), at * (corners[i % 4 + 1] * side / 2)
		table.insert(stops, Marble.line(from, to, wide or 0.16, seconds, color))
	end
	return function()
		for _, stop in stops do
			stop()
		end
	end
end

-- One square of a real board, a hand high, that is there while he needs it: up at once, and down again.
function Marble.tile(at: CFrame, side: number, seconds: number, color: Color3)
	local part = Pool.take("Block", Vector3.new(side, 0.3, side), Pool.Away, {
		Color = color,
		Material = Enum.Material.Marble,
	})
	Timeline.add(seconds, function(t)
		local now = t * seconds
		local up = math.min(out(math.clamp(now / 0.06, 0, 1)), math.clamp((seconds - now) / 0.25, 0, 1))
		part.CFrame = at * CFrame.new(0, 0.26 * up - 0.16, 0)
	end, function()
		Pool.give(part)
	end)
	Marble.square(at, side + 0.3, seconds, Marble.Gold, 0.12)
end

-- Something heavy was set down on this square.
function Marble.thud(at: CFrame, side: number)
	Fx.dust(at.Position, side)
	Marble.square(at, side, 1.1, Marble.Lacquer, 0.3)
	for i = 0, 3 do
		local way = (at.Rotation * CFrame.Angles(0, math.rad(90 * i + 45), 0)).LookVector
		Marble.line(
			at.Position + way * side * 0.7,
			at.Position + way * side * random:NextNumber(1.1, 1.6),
			0.24,
			1.4,
			Marble.Lacquer,
			0.03
		)
	end
end

return Marble
