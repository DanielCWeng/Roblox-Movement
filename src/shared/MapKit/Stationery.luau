--!strict
--[[
	Stationery: what lies about on a desk, as big as houses: books, pencils, rulers, dominoes, sugar.
	Every function builds around the origin of the bench it gets, standing on its floor.
]]

local Bench = require("./Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("./Paint")
local Signs = require("./Signs")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }

local Stationery = {}

export type Book = {
	Title: string?,
	Cover: string,
	Ink: string?, -- of the title
	Spine: Enum.NormalId?, -- which side the back of the book is on: Front (default), Back, Left, Right
	Bands: boolean?,
}

-- A closed book lying flat: width along x, depth along z. The covers stand out half a stud over the pages.
function Stationery.book(bench: Bench, width: number, height: number, depth: number, book: Book)
	local spine = book.Spine or Enum.NormalId.Front
	local along = spine == Enum.NormalId.Front or spine == Enum.NormalId.Back
	local side = if spine == Enum.NormalId.Front or spine == Enum.NormalId.Left then -1 else 1
	local board = math.clamp(height * 0.1, 0.35, 0.7)
	bench:stand(width, board, depth, 0, height - board, 0, book.Cover)
	bench:stand(width, board, depth, 0, 0, 0, book.Cover)

	local back = 0.8
	local lip = 0.6
	local pages = Vector3.new(
		if along then width - lip * 2 else width - back - lip,
		height - board * 2,
		if along then depth - back - lip else depth - lip * 2
	)
	local shift = (back - lip) / 2 * -side
	bench:block(
		pages,
		CFrame.new(if along then 0 else shift, height / 2, if along then shift else 0),
		"Ivory",
		{ Shadow = false }
	)
	-- Two dark lines make it a block of paper instead of a brick.
	for i = -1, 1, 2 do
		bench:block(
			pages * Vector3.new(1, 0, 1) + Vector3.new(0.06, 0.08, 0.06),
			CFrame.new(if along then 0 else shift, height / 2 + pages.Y * 0.2 * i, if along then shift else 0),
			"Maple+",
			DRAWN
		)
	end

	local long = if along then width else depth
	local face = if along
		then CFrame.new(0, height / 2, (depth / 2 - back / 2) * side) * CFrame.Angles(
			0,
			if side < 0 then 0 else math.pi,
			0
		)
		else CFrame.new((width / 2 - back / 2) * side, height / 2, 0) * CFrame.Angles(0, math.rad(90) * -side, 0)
	local shell = bench:block(Vector3.new(long, height - 0.02, back), face, Paint.darker(book.Cover))
	if book.Bands ~= false then
		for i = -1, 1, 2 do
			bench:block(
				Vector3.new(0.5, height + 0.04, back + 0.16),
				face * CFrame.new(i * long * 0.42, 0, 0),
				"Brass",
				DRAWN
			)
		end
	end
	if book.Title then
		local plate = bench:block(
			Vector3.new(long * 0.8, height * 0.86, 0.1),
			face * CFrame.new(0, 0, -back / 2 - 0.03),
			Paint.darker(Paint.darker(book.Cover)),
			DRAWN
		)
		Signs.write(plate, Enum.NormalId.Front, book.Title, { Color = book.Ink or "Ivory", Fill = 0.92 })
	end
	shell.Name = "Spine"
end

-- An open book lying flat, as a floor: two sheaves of paper that rise to the fold a little.
function Stationery.openBook(bench: Bench, width: number, height: number, depth: number, cover: string)
	bench:stand(width, height * 0.35, depth, 0, 0, 0, cover)
	for side = -1, 1, 2 do
		local leaf = bench:stand(
			width / 2 - 0.5,
			height * 0.65,
			depth - 1,
			side * (width / 4 - 0.15),
			height * 0.35,
			0,
			if side < 0 then "Ivory" else "Ivory-"
		)
		leaf.Color = Paint.vary(Paint.color("Ivory"), side)
	end
	bench:stand(0.35, 0.06, depth - 1, 0, height - 0.02, 0, "Maple+", DRAWN)
end

-- A pencil from one point to another; the tip is at `to`.
function Stationery.pencil(bench: Bench, width: number, from: Vector3, to: Vector3, paint: string)
	local way = (to - from).Unit
	local long = (to - from).Magnitude
	local function on(a: number, b: number, share: number, color: string, options: Bench.Options?)
		bench:rod(width * share, from + way * a, from + way * b, color, options)
	end
	local tip = width * 2.2
	on(0, width * 0.7, 1, "Flag+", nil)
	on(width * 0.7, width * 1.5, 1.06, "Brass", { Shadow = false })
	on(width * 1.5, long - tip, 1, paint, nil)
	for i = 0, 3 do
		on(long - tip + tip * 0.2 * i, long - tip + tip * 0.2 * (i + 1), 0.92 - 0.2 * i, "Maple++", { Shadow = false })
	end
	on(long - tip * 0.2, long, 0.16, "Ebony", DRAWN)
end

-- The dots of half a domino on a canvas: where its middle is and how much of the canvas' height it takes.
local function pips(gui: SurfaceGui, count: number, middle: number, share: number)
	for _, spot in (Config.Place.Pips :: any)[count] do
		local pip = Instance.new("Frame")
		pip.BorderSizePixel = 0
		pip.BackgroundColor3 = Paint.color("Ivory")
		pip.AnchorPoint = Vector2.new(0.5, 0.5)
		pip.Position = UDim2.fromScale(0.5 + spot[1] * 0.27, middle + spot[2] * 0.27 * share)
		pip.Size = UDim2.fromScale(0.17, 0.17 * share)
		pip.Parent = gui
	end
end

-- A tile standing on its short edge, looking to -z: 3 wide, 6 high, 0.9 thick unless told otherwise.
function Stationery.domino(bench: Bench, high: number, top: number, bottom: number)
	local wide = high * 0.5
	local tile = bench:stand(wide, high, high * 0.15, 0, 0, 0, "Ebony+", { Material = Enum.Material.SmoothPlastic })
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Signs.canvas(tile, face, 12, "Pips")
		local line = Instance.new("Frame")
		line.BorderSizePixel = 0
		line.BackgroundColor3 = Paint.color("Ivory-")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Position = UDim2.fromScale(0.5, 0.5)
		line.Size = UDim2.fromScale(0.8, 0.02)
		line.Parent = gui
		for half, count in { top, bottom } do
			pips(gui, count, (half - 0.5) * 0.5, 0.5)
		end
	end
	return tile
end

-- The same tile as a wall one is thrown through: on a brittle bench its dots go with the piece they are on.
function Stationery.dominoWall(bench: Bench, high: number, top: number, bottom: number)
	local wide, thick = high * 0.5, high * 0.12
	bench:stand(wide - 0.1, high, thick, 0, 0, 0, "Ebony+", { Material = Enum.Material.SmoothPlastic })
	for side = -1, 1, 2 do
		local face = bench:at(0, 0, side * thick / 2, if side > 0 then 180 else 0)
		for half, count in { top, bottom } do
			local plate =
				face:stand(wide * 0.8, wide * 0.8, 0.12, 0, (2 - half) * wide + wide * 0.1, 0, "Ebony+", DRAWN)
			pips(Signs.canvas(plate, Enum.NormalId.Front, 6, "Pips"), count, 0.5, 1)
		end
		face:stand(wide * 0.8, 0.3, 0.14, 0, wide - 0.15, 0, "Ivory-", DRAWN)
	end
end

-- A spool of thread, standing: as wide as it is high.
function Stationery.spool(bench: Bench, high: number, thread: string)
	local rim = high * 0.14
	bench:disc(high, rim, CFrame.new(0, rim / 2, 0), "Maple")
	bench:disc(high, rim, CFrame.new(0, high - rim / 2, 0), "Maple")
	bench:disc(high * 0.82, high - rim * 2, CFrame.new(0, high / 2, 0), thread, { Material = Enum.Material.Fabric })
	bench:disc(high * 0.3, 0.05, CFrame.new(0, high, 0), "Walnut--", DRAWN)
	for i = -1, 1 do
		bench:disc(high * 0.84, high * 0.04, CFrame.new(0, high / 2 + i * high * 0.2, 0), Paint.darker(thread), DRAWN)
	end
end

-- A sewing button lying flat, or leaning when the bench is turned.
function Stationery.button(bench: Bench, width: number, paint: string)
	local thick = math.max(0.5, width * 0.12)
	bench:disc(width, thick, CFrame.new(0, thick / 2, 0), paint, { Material = Enum.Material.SmoothPlastic })
	bench:disc(width * 0.72, 0.06, CFrame.new(0, thick, 0), Paint.darker(paint), DRAWN)
	for i = 0, 3 do
		local turn = CFrame.Angles(0, math.rad(45 + 90 * i), 0)
		bench:disc(width * 0.12, 0.08, turn * CFrame.new(0, thick + 0.02, width * 0.16), "Ebony", DRAWN)
	end
end

-- A matchbox: the crate of this town. Its tray is a little open.
function Stationery.matchbox(bench: Bench, width: number, height: number, depth: number, paint: string, label: string?)
	bench:stand(width, height, depth, 0, 0, 0, paint, { Vary = true, Material = Enum.Material.SmoothPlastic })
	bench:stand(width * 0.86, height * 0.76, 0.5, 0, height * 0.1, -depth / 2 - 0.2, "Maple++", { Shadow = false })
	for side = -1, 1, 2 do
		bench:stand(0.08, height * 0.7, depth * 0.9, side * width / 2, height * 0.15, 0, "Walnut--", DRAWN)
	end
	local lid = bench:stand(width * 0.86, 0.06, depth * 0.86, 0, height - 0.02, 0, "Ivory", DRAWN)
	if label then
		Signs.write(lid, Enum.NormalId.Top, label, { Fill = 0.7, Lines = 2 })
		local front = bench:stand(width * 0.8, height * 0.5, 0.06, 0, height * 0.2, -depth / 2 - 0.46, "Ivory", DRAWN)
		Signs.write(front, Enum.NormalId.Front, label, { Fill = 0.8 })
	end
end

-- A heap of sugar cubes: rows is what each layer holds from below, e.g. { 3, 2, 1 }.
function Stationery.sugar(bench: Bench, side: number, rows: { number })
	for layer, count in rows do
		for i = 1, count do
			local turn = CFrame.Angles(0, math.rad(bench.Random:NextNumber(-7, 7)), 0)
			bench:block(
				Vector3.one * side,
				CFrame.new((i - (count + 1) / 2) * side * 1.04, (layer - 0.5) * side, 0) * turn,
				"Ivory+",
				{ Vary = true }
			)
		end
	end
end

-- A paper clip lying flat, 1 stud of wire.
function Stationery.clip(bench: Bench, long: number, paint: string)
	local wire = long * 0.05
	local y = wire / 2
	local half = long / 2
	local function p(x: number, z: number): Vector3
		return Vector3.new(x * long, y, z * half * 2)
	end
	local bends = {
		{ p(-0.16, 0.3), p(-0.16, -0.5) },
		{ p(-0.16, -0.5), p(0.16, -0.5) },
		{ p(0.16, -0.5), p(0.16, 0.5) },
		{ p(0.16, 0.5), p(-0.08, 0.5) },
		{ p(-0.08, 0.5), p(-0.08, -0.36) },
		{ p(-0.08, -0.36), p(0.08, -0.36) },
		{ p(0.08, -0.36), p(0.08, 0.3) },
	}
	for i, bend in bends do
		local lift = Vector3.new(0, if i > 3 then wire * 0.9 else 0, 0)
		bench:rod(wire, bend[1] + lift, bend[2] + lift, paint, { Material = Enum.Material.Metal, Reflectance = 0.1 })
		bench:ball(wire, CFrame.new(bend[1] + lift), paint, { Drawn = true, Material = Enum.Material.Metal })
	end
end

-- A wooden ruler as a floor or a bridge: depth along z, marks on both edges, every tenth stud with its number. from: which
-- stud it begins with, for a ruler of several pieces.
function Stationery.ruler(bench: Bench, width: number, depth: number, top: number, from: number, paint: string?)
	local slab = bench:slab(
		width,
		depth,
		0,
		0,
		top,
		paint or "Maple+",
		{ Shadow = false, Material = Enum.Material.SmoothPlastic }
	)
	local gui = Signs.canvas(slab, Enum.NormalId.Top, 10, "Marks")
	local share = width / 18 -- the wider the ruler, the larger its marks
	for stud = math.ceil(from / 2) * 2, from + depth, 2 do
		local isTen = stud % 10 == 0
		local y = -(stud - from) * 10
		for side = 0, 1 do
			local mark = Instance.new("Frame")
			mark.BorderSizePixel = 0
			mark.BackgroundColor3 = Paint.color("Walnut")
			mark.AnchorPoint = Vector2.new(side, 0)
			mark.Position = UDim2.new(side, 0, 1, y)
			mark.Size = UDim2.fromOffset((if isTen then 19 else 9) * share, 1 + share)
			mark.Parent = gui
		end
		if isTen and stud > from + 2 and stud < from + depth - 2 then
			Signs.label(
				gui,
				tostring(stud),
				UDim2.new(0, 36 * share, 1, y),
				UDim2.fromOffset(30 * share, 22 * share),
				{ Font = "Clock", Color = "Walnut" }
			)
		end
	end
end

-- An eraser, half worn: white with a paper sleeve.
function Stationery.eraser(bench: Bench, width: number, height: number, depth: number)
	bench:stand(width, height, depth, 0, 0, 0, "Ivory+")
	bench:stand(width + 0.12, height + 0.06, depth * 0.62, 0, 0, depth * 0.17, "Sky-", { Shadow = false })
	local sleeve = bench:stand(width + 0.16, height * 0.5, depth * 0.5, 0, height * 0.25, depth * 0.17, "Ivory", DRAWN)
	Signs.write(sleeve, Enum.NormalId.Left, "Takebacks", { Fill = 0.8 })
	Signs.write(sleeve, Enum.NormalId.Right, "Takebacks", { Fill = 0.8 })
end

return Stationery
