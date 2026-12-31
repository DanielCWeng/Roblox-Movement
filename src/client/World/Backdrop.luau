--!strict
--[[
	Backdrop: the study the table stands in. docs/v3/MAP.md, section 4. Seen from far away through warm dust, so
	it is made of large, plain shapes; nothing collides and nothing throws a shadow. The middle of the table is the origin.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Pieces = require("../Model/Pieces")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local FAR: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.SmoothPlastic }
local WOOD: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Wood }
local CLOTH: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Fabric }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }

-- Everything here is measured for a table of this half size, and stretched with the real one.
local DRAWN_FOR = 204
local LARGEST = 2000 -- studs: Roblox knows no longer part than 2048

local DESK = -21 -- the desk under the table, deep enough for the drawer (Config.Place.Drawer) in between
local HOLE = 206 -- half of the hole in the desk
local FLOOR, CEILING = -430, 500
local X, Z = 760, 700 -- half of the room

local WINDOW = { Low = 40, High = 430, From = -190, To = 330 }

local function room(bench: Bench)
	bench:slab(X * 2, Z * 2, 0, 0, FLOOR, "Walnut-", WOOD)
	bench:slab(X * 1.3, Z * 1.3, 60, 40, FLOOR + 1, "Flag--", CLOTH)
	bench:slab(X * 1.2, Z * 1.2, 60, 40, FLOOR + 2, "Ink", CLOTH)
	bench:slab(X * 1.1, Z * 1.1, 60, 40, FLOOR + 3, "Flag--", CLOTH)
	bench:stand(X * 2, 20, Z * 2, 0, CEILING, 0, "Ivory-", FAR)
	for i = -2, 2 do
		bench:stand(X * 2, 26, 40, 0, CEILING - 26, i * 260, "Walnut-", WOOD)
	end
	local high = CEILING - FLOOR
	-- South wall: panels and a picture of somebody's favourite move.
	bench:stand(X * 2, high, 20, 0, FLOOR, Z, "Felt--", FAR)
	bench:stand(X * 2, 190, 26, 0, FLOOR, Z - 6, "Walnut", WOOD)
	bench:stand(X * 2, 16, 34, 0, FLOOR + 190, Z - 8, "Maple-", WOOD)
	bench:stand(300, 220, 10, -160, 60, Z - 14, "Brass-", WOOD)
	bench:stand(270, 190, 12, -160, 75, Z - 16, "Ivory", FAR)
	for row = 0, 3 do
		for column = 0, 5 do
			if (row + column) % 2 == 0 then
				bench:stand(44, 46, 13, -160 - 112 + column * 45, 77 + row * 47, Z - 17, "Maple", FAR)
			end
		end
	end
end

-- The window in the west is what the light comes through. It is a real hole: behind it is the sky.
local function window(bench: Bench)
	local w = WINDOW
	local high = CEILING - FLOOR
	bench:stand(20, high, w.From + Z, -X, FLOOR, (w.From - Z) / 2, "Felt--", FAR)
	bench:stand(20, high, Z - w.To, -X, FLOOR, (w.To + Z) / 2, "Felt--", FAR)
	local middle, wide = (w.From + w.To) / 2, w.To - w.From
	bench:stand(20, w.Low - FLOOR, wide, -X, FLOOR, middle, "Felt--", FAR)
	bench:stand(20, CEILING - w.High, wide, -X, w.High, middle, "Felt--", FAR)
	for i = 0, 3 do
		local side = i == 0 or i == 3
		bench:stand(24, w.High - w.Low, if side then 20 else 9, -X + 4, w.Low, w.From + wide * i / 3, "Ivory-", WOOD)
	end
	bench:stand(24, 18, wide, -X + 4, w.High - 10, middle, "Ivory-", WOOD)
	bench:stand(20, 8, wide, -X + 4, w.Low + (w.High - w.Low) * 0.62, middle, "Ivory-", WOOD)
	bench:stand(70, 12, wide + 60, -X + 34, w.Low - 12, middle, "Ivory-", WOOD)
	-- Curtains in folds, and something green on the sill.
	for side = -1, 1, 2 do
		local edge = if side < 0 then w.From else w.To
		for i = 0, 4 do
			bench:disc(
				38,
				640,
				CFrame.new(-X + 34 + (i % 2) * 8, w.High + 40 - 320, edge + side * (i * 26 - 8)),
				if i % 2 == 0 then "Felt" else "Felt-",
				CLOTH
			)
		end
	end
	bench:rod(
		12,
		Vector3.new(-X + 38, w.High + 40, w.From - 140),
		Vector3.new(-X + 38, w.High + 40, w.To + 140),
		"Brass",
		FAR
	)
	bench:disc(54, 46, CFrame.new(-X + 40, w.Low + 23, w.To - 90), "Flag--", FAR)
	for i = 0, 10 do
		local a = i * 2.4 -- each leaf turned on by the golden angle, as plants do it
		local out = 34 - i * 1.6
		bench:block(
			Vector3.new(26, 7, 76 - i * 3),
			CFrame.new(-X + 40, w.Low + 58 + i * 7, w.To - 90)
				* CFrame.Angles(0, a, 0)
				* CFrame.Angles(math.rad(24 + i * 4), 0, 0)
				* CFrame.new(0, 0, -out),
			if i % 2 == 0 then "Felt" else "Felt+",
			CLOTH
		)
	end
end

local COVERS = { "Flag--", "Felt-", "Ink", "Brass-", "Walnut", "Sky--", "Ivory--", "Felt", "Ink+", "Flag-" }

-- A wall of shelves that looks to -z. Books stand in groups of one colour: from here nobody could tell more. The desk hides the
-- lowest row; of the wall behind its near edge one sees a little of it from the roofs (glimpse), so there it is one dark row.
local function shelves(bench: Bench, wide: number, glimpse: boolean)
	local rows, each = 5, 178
	bench:stand(wide, rows * each + 30, 16, 0, FLOOR, 60, "Walnut--", WOOD)
	for row = 0, rows do
		bench:stand(wide, 14, 96, 0, FLOOR + row * each, 16, "Walnut", WOOD)
	end
	local columns = 5
	for i = 0, columns do
		bench:stand(16, rows * each, 98, (i / columns - 0.5) * wide, FLOOR, 16, "Walnut", WOOD)
	end
	if glimpse then
		bench:stand(wide, 118, 60, 0, FLOOR + each + 14, 12, "Ink", FAR)
	end
	local random = bench.Random
	for row = 2, rows - 1 do
		for column = 0, columns - 1 do
			local x = (column / columns - 0.5) * wide + 14
			local last = ((column + 1) / columns - 0.5) * wide - 12
			while x < last - 20 do
				local broad = math.min(random:NextNumber(30, 74), last - x)
				local high = random:NextNumber(98, 150)
				local cover = COVERS[random:NextInteger(1, #COVERS)]
				local at = CFrame.new(x + broad / 2, FLOOR + row * each + 14 + high / 2, random:NextNumber(2, 16))
				local leans = random:NextNumber() < 0.12
				bench:block(
					Vector3.new(broad - 2, high, 70),
					if leans then at * CFrame.Angles(0, 0, math.rad(8)) else at,
					cover,
					FAR
				)
				if broad > 50 and not leans then
					bench:block(Vector3.new(broad - 1, 10, 71), at * CFrame.new(0, high * 0.28, 0), "Brass", FAR)
				end
				x += broad + (if random:NextNumber() < 0.16 then random:NextNumber(26, 60) else 1)
			end
		end
	end
end

local function desk(bench: Bench)
	-- With a hole under the table, where the subway is; from the rim nobody can look into it.
	for side = -1, 1, 2 do
		local x = if side < 0 then { -560, -HOLE } else { HOLE, 620 }
		local z = if side < 0 then { -485, -HOLE } else { HOLE, 525 }
		for _, layer in { { 26, 26, "Walnut" }, { 10, 36, "Walnut-" } } :: { { any } } do
			bench:stand(x[2] - x[1], layer[1], 1010, (x[1] + x[2]) / 2, DESK - layer[2], 20, layer[3], WOOD)
			bench:stand(HOLE * 2, layer[1], z[2] - z[1], 0, DESK - layer[2], (z[1] + z[2]) / 2, layer[3], WOOD)
		end
		bench:slab(360 - HOLE, 640, side * (360 + HOLE) / 2, 10, DESK + 1, "Felt--", CLOTH)
		local far = if side < 0 then -310 else 330
		bench:slab(HOLE * 2, math.abs(far) - HOLE, 0, (far + side * HOLE) / 2, DESK + 1, "Felt--", CLOTH)
	end
	for x = -1, 1, 2 do
		bench:stand(220, 380, 900, 30 + x * 460, FLOOR, 20, "Walnut-", WOOD)
	end
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			bench:block(
				Vector3.new(70, 1.4, 70),
				CFrame.new(x * 350, DESK + 1.2, 10 + z * 310) * CFrame.Angles(0, math.rad(45), 0),
				"Brass",
				FAR
			)
		end
	end
	-- Two notebooks and a pencil: the hills in the south.
	Stationery.book(bench:at(-120, DESK, 360, 9), 250, 26, 150, { Cover = "Ink", Spine = Enum.NormalId.Front })
	Stationery.book(bench:at(-100, DESK + 26, 366, -6), 210, 22, 130, { Cover = "Flag--", Spine = Enum.NormalId.Front })
	Stationery.pencil(bench, 15, Vector3.new(-190, DESK + 56, 340), Vector3.new(20, DESK + 56, 396), "Brass")
	Stationery.pencil(bench, 16, Vector3.new(-420, DESK + 8, -160), Vector3.new(-350, DESK + 8, 130), "Felt+")
	Stationery.book(bench:at(330, DESK, 60, 84), 330, 40, 160, { Cover = "Felt-", Spine = Enum.NormalId.Front })
	Stationery.eraser(bench:at(-330, DESK, 250, 24), 70, 30, 110)
end

-- A lamp of 180 studs in the north-east.
local function lamp(bench: Bench)
	local foot = Vector3.new(380, DESK, -330)
	bench:disc(150, 14, CFrame.new(foot + Vector3.new(0, 7, 0)), "Ebony", FAR)
	bench:disc(130, 6, CFrame.new(foot + Vector3.new(0, 17, 0)), "Brass-", FAR)
	local elbow, head = foot + Vector3.new(70, 170, -30), foot + Vector3.new(-120, 236, 60)
	bench:rod(11, foot + Vector3.new(0, 14, 0), elbow, "Brass", FAR)
	bench:rod(11, elbow, head, "Brass", FAR)
	bench:ball(26, CFrame.new(elbow), "Ebony", FAR)
	local shade = CFrame.new(head) * CFrame.Angles(math.rad(-14), 0, math.rad(-22))
	for i, width in { 40, 66, 88, 106, 120 } do
		bench:disc(width, 17, shade * CFrame.new(0, 34 - i * 16, 0), if i == 5 then "Felt-" else "Felt", FAR)
	end
	bench:disc(100, 3, shade * CFrame.new(0, -56, 0), "Lamp", GLOW)
end

local function mug(bench: Bench)
	local at = Vector3.new(330, DESK, 330)
	bench:disc(150, 5, CFrame.new(at + Vector3.new(0, 2.5, 0)), "Maple-", WOOD)
	bench:disc(92, 82, CFrame.new(at + Vector3.new(0, 46, 0)), "Ivory", FAR)
	bench:disc(94, 14, CFrame.new(at + Vector3.new(0, 66, 0)), "Flag-", FAR)
	bench:disc(82, 1, CFrame.new(at + Vector3.new(0, 87, 0)), "Walnut--", FAR)
	local last: Vector3? = nil
	for i = 0, 6 do
		local a = math.rad(-90 + i * 30)
		local p = at + Vector3.new(-44 - math.cos(a) * 30, 46 + math.sin(a) * 26, -20)
		if last then
			bench:rod(11, last, p, "Ivory", FAR)
		end
		last = p
	end
	local steam = bench:stand(40, 1, 40, at.X, at.Y + 90, at.Z, "Ivory", { Drawn = true, Transparency = 1 })
	local puffs = Instance.new("ParticleEmitter")
	puffs.Texture = "rbxasset://textures/particles/smoke_main.dds"
	puffs.Color = ColorSequence.new(Paint.color("Ivory+"))
	puffs.Rate = 3
	puffs.Lifetime = NumberRange.new(7, 10)
	puffs.Speed = NumberRange.new(9, 14)
	puffs.SpreadAngle = Vector2.new(8, 8)
	puffs.RotSpeed = NumberRange.new(-12, 12)
	puffs.EmissionDirection = Enum.NormalId.Top
	puffs.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 14),
		NumberSequenceKeypoint.new(1, 60),
	})
	puffs.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.82),
		NumberSequenceKeypoint.new(1, 1),
	})
	puffs.Parent = steam
end

-- Pieces of the real size, left standing on the desk: next to them one knows how small one is.
local function giants(folder: Instance, origin: CFrame)
	local plans: { { Kind: string, High: number, X: number, Z: number, Turn: number, White: boolean } } = {
		{ Kind = "King", High = 190, X = -210, Z = -372, Turn = 0, White = true },
		{ Kind = "Knight", High = 128, X = -92, Z = -384, Turn = 150, White = false },
		{ Kind = "Pawn", High = 92, X = 60, Z = -368, Turn = 0, White = true },
		{ Kind = "Pawn", High = 92, X = 150, Z = -390, Turn = 0, White = false },
		{ Kind = "Bishop", High = 150, X = 372, Z = -160, Turn = 0, White = false },
	}
	for _, plan in plans do
		local model = Pieces.piece(plan.Kind, plan.High, {
			Color = Paint.color(if plan.White then "Ivory-" else "Ebony"),
			Trim = Paint.color("Brass-"),
			Detail = 0.6,
		})
		model:PivotTo(origin * CFrame.new(plan.X, DESK, plan.Z) * CFrame.Angles(0, math.rad(plan.Turn), 0))
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = true
			end
		end
		model.Parent = folder
	end
end

local Backdrop = {
	Scale = Config.Place.Table.HalfSize / DRAWN_FOR,
}

-- Makes the room as large as its table needs it. What gets too long for one part becomes two.
local function stretch(model: Model, by: number)
	for _, item in model:GetDescendants() do
		if item:IsA("ParticleEmitter") then
			local points = {}
			for _, point in item.Size.Keypoints do
				table.insert(points, NumberSequenceKeypoint.new(point.Time, point.Value * by, point.Envelope * by))
			end
			item.Size = NumberSequence.new(points)
			item.Speed = NumberRange.new(item.Speed.Min * by, item.Speed.Max * by)
		end
		if not item:IsA("BasePart") then
			continue
		end
		local size, at = item.Size * by, item.CFrame.Rotation + item.Position * by
		if size.X > LARGEST then
			local half = Vector3.new(size.X / 2, size.Y, size.Z)
			local other = item:Clone()
			other.Size, other.CFrame = half, at * CFrame.new(half.X / 2, 0, 0)
			other.Parent = item.Parent
			size, at = half, at * CFrame.new(-half.X / 2, 0, 0)
		end
		item.Size, item.CFrame = size, at
	end
end

function Backdrop.build(): Model
	local model = Instance.new("Model")
	model.Name = "Backdrop"
	local bench = Bench.new(model, CFrame.identity, Config.Place.Seed)
	room(bench)
	window(bench)
	shelves(bench:at(0, 0, -Z + 30, 180), X * 2, true)
	shelves(bench:at(X - 30, 0, 0, 90), Z * 2, false)
	desk(bench)
	lamp(bench)
	mug(bench)
	giants(model, CFrame.identity)
	stretch(model, Backdrop.Scale)
	-- Nobody ever gets there.
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
		end
	end
	model.WorldPivot = CFrame.identity
	return model
end

return Backdrop
