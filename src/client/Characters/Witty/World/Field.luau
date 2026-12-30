--!strict
--[[
	Field: the ground of the Mothership. Silver grass at night, a chessboard pressed into it like a crop circle, tall grass
	round the edge, hills and stars behind. The same builder makes the half of a clash.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Paint = require("../Paint")
local Quality = require("../../../Fx/Quality")
local RunService = game:GetService("RunService")

type Moving = { Part: BasePart, At: CFrame, Phase: number }
export type Field = {
	Center: CFrame,
	Burn: (share: number) -> (), -- 0: only grass. 1: the whole board is there. From the middle outwards
	Cut: (side: number, seam: number) -> (), -- half of a clash: only what lies on its own side
}

local GRASS, PRESSED = Color3.fromRGB(56, 86, 82), Color3.fromRGB(148, 182, 162)
local EARTH = Color3.fromRGB(30, 50, 52)
local BLADES = {
	Color3.fromRGB(62, 96, 88),
	Color3.fromRGB(88, 124, 112),
	Color3.fromRGB(134, 166, 150),
	Color3.fromRGB(48, 78, 78),
}
-- The sky, from the horizon up. Flat colours that carry their own light: a painted backdrop.
local SKY: { { any } } = {
	{ -12, 20, Color3.fromRGB(58, 104, 98) },
	{ 20, 44, Color3.fromRGB(38, 74, 82) },
	{ 44, 84, Color3.fromRGB(26, 48, 68) },
	{ 84, 190, Color3.fromRGB(16, 26, 48) },
}
local SKY_FAR, SKY_SIDES = 250, 16
local HILL = Color3.fromRGB(24, 42, 52)
local CELL, HALF = 10, 4 -- the board: 8 by 8
local RING = 60 -- the circle round the board
local TALL_FROM, TALL_TO = 66, 98 -- where the tall grass stands
local MOTE_TOP = 26
local MANY = 26 -- parts per frame while building
local FEW = 0.6 -- below this detail everything is laid out of fewer, longer parts

local Field = {}

-- Bright and dark squares, lines between them, and the ropework round the outside.
local function board(
	add: any,
	side: number?,
	few: boolean,
	burnt: { { Part: BasePart, Far: number, Clear: number } },
	rest: () -> ()
)
	local function mark(size: Vector3, at: CFrame, color: Color3, clear: number, neon: boolean?, shape: Build.Shape?)
		local part = add(shape or "Block", size, at, color, neon)
		part.Transparency = clear
		local far = (at.Position * Vector3.new(1, 0, 1)).Magnitude / (RING + 8)
		table.insert(burnt, { Part = part, Far = far, Clear = clear })
		rest()
	end
	for x = -HALF, HALF - 1 do
		for z = -HALF, HALF - 1 do
			if (x + z) % 2 == 0 and not (side and (z + 0.5) * side < 0) then
				mark(Vector3.new(CELL, 0.1, CELL), CFrame.new((x + 0.5) * CELL, 0.01, (z + 0.5) * CELL), PRESSED, 0)
			end
		end
	end
	local edge = HALF * CELL
	local step = if few then 2 else 1 -- cells to a piece
	for i = -HALF, HALF do
		local wide = if math.abs(i) == HALF then 0.5 else 0.22
		-- In pieces, so that it can burn outwards.
		for piece = -HALF, HALF - 1, step do
			local along = (piece + step / 2) * CELL
			if not (side and along * side < 0) then
				mark(Vector3.new(wide, 0.1, CELL * step), CFrame.new(i * CELL, 0.04, along), Paint.Green, 0.35, true)
			end
			if not (side and (i * side < 0)) then
				mark(Vector3.new(CELL * step, 0.1, wide), CFrame.new(along, 0.04, i * CELL), Paint.Green, 0.35, true)
			end
		end
	end
	local around = if few then 28 else 48
	for i = 1, around do
		local turn = CFrame.Angles(0, i / around * math.pi * 2, 0)
		if side and turn.LookVector.Z * side < -0.02 then
			continue
		end
		local long = 2 * RING * math.tan(math.pi / around) + 0.2
		mark(Vector3.new(long, 0.1, 1.1), turn * CFrame.new(0, 0.05, -RING), Paint.Green, 0.2, true)
	end
	for i = 0, 3 do
		local turn = CFrame.Angles(0, i * math.pi / 2, 0)
		if side and turn.LookVector.Z * side < -0.02 then
			continue
		end
		local function disc(wide: number, high: number, color: Color3, neon: boolean)
			local at = turn * CFrame.new(0, high, -edge - 10) * CFrame.Angles(0, 0, math.pi / 2)
			mark(Vector3.new(0.1, wide, wide), at, color, if neon then 0.2 else 0, neon, "Cylinder")
		end
		disc(9, 0.05, Paint.Green, true)
		disc(7.4, 0.1, GRASS, false)
		disc(3, 0.15, Paint.Green, true)
	end
end

function Field.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid, side: number?): Field
	local detail = Quality.limits().Detail
	local few = detail < FEW
	local blades = if few then detail * 0.6 else detail
	local sides = if few then SKY_SIDES - 4 else SKY_SIDES
	local random = Random.new(64)
	local made = 0
	local function rest()
		made += 1
		if made >= MANY then
			made = 0
			task.wait()
		end
	end
	local function add(shape: Build.Shape, size: Vector3, at: CFrame, color: Color3, neon: boolean?): BasePart
		local part = Build.part(shape, size, center * at, color, {
			Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		return part
	end
	local function disc(wide: number, top: number, color: Color3)
		add("Cylinder", Vector3.new(1, wide, wide), CFrame.new(0, top - 0.5, 0) * Build.turn(0, 0, 90), color)
	end

	local halfFloor: BasePart? = nil
	if side then
		halfFloor = add("Block", Vector3.new(150, 1, 75), CFrame.new(0, -0.52, side * 37.5), GRASS)
	else
		disc(SKY_FAR * 2 + 10, -0.3, EARTH)
		disc(RING * 2 + 24, -0.02, GRASS)
		for i = 1, sides do
			local turn = CFrame.Angles(0, i / sides * math.pi * 2, 0)
			for _, band in SKY do
				local wide = 2 * SKY_FAR * math.tan(math.pi / sides) + 1
				add(
					"Block",
					Vector3.new(wide, band[2] - band[1], 1),
					turn * CFrame.new(0, (band[1] + band[2]) / 2, -SKY_FAR),
					band[3],
					true
				)
				rest()
			end
		end
		add("Block", Vector3.new(SKY_FAR * 2 + 20, 1, SKY_FAR * 2 + 20), CFrame.new(0, 190, 0), SKY[4][3], true)
		for i = 1, 15 do
			local turn = CFrame.Angles(0, (i + random:NextNumber(-0.3, 0.3)) / 15 * math.pi * 2, 0)
			local size = Vector3.new(random:NextNumber(70, 120), random:NextNumber(16, 38), 40)
			add("Ball", size, turn * CFrame.new(0, -2, -random:NextNumber(190, 225)), HILL)
		end
		for _ = 1, math.ceil(54 * detail) do
			local turn = CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
			local at = turn * CFrame.new(0, random:NextNumber(30, 120), -SKY_FAR + 2) * Build.turn(0, 0, 45)
			add("Block", Vector3.new(1, 1, 0.2) * random:NextNumber(0.6, 1.7), at, Paint.Window, true)
			rest()
		end
	end

	local burnt: { { Part: BasePart, Far: number, Clear: number } } = {}
	board(add, side, few, burnt, rest)

	-- Short tufts everywhere, tall grass all round that leans with the wind.
	local waving: { Moving } = {}
	local function blade(at: CFrame, tall: number, wide: number, waves: boolean)
		local lean = Build.turn(random:NextNumber(-14, 14), 0, random:NextNumber(-14, 14))
		local place = at * CFrame.Angles(0, random:NextNumber(0, 6.3), 0) * lean * CFrame.new(0, tall / 2 - 0.2, 0)
		local part = add("Wedge", Vector3.new(wide, tall, wide * 2.4), place, BLADES[random:NextInteger(1, #BLADES)])
		if waves then
			table.insert(waving, { Part = part, At = place, Phase = at.Position.X * 0.06 + at.Position.Z * 0.03 })
		end
		rest()
	end
	local function spot(from: number, to: number): CFrame
		local turn = random:NextNumber(0, math.pi * 2)
		local far = math.sqrt(random:NextNumber(from * from, to * to))
		local at = Vector3.new(math.cos(turn) * far, 0, math.sin(turn) * far)
		return CFrame.new(at.X, 0, if side then math.abs(at.Z) * side else at.Z)
	end
	for _ = 1, math.ceil((if side then 18 else 46) * blades) do
		local at = spot(8, RING - 3)
		for i = 1, 3 do
			blade(at * CFrame.new(i * 0.3 - 0.6, 0, random:NextNumber(-0.3, 0.3)), 0.9 + 0.3 * i, 0.14, false)
		end
	end
	for _ = 1, math.ceil((if side then 40 else 96) * blades) do
		blade(spot(TALL_FROM, if side then TALL_FROM + 12 else TALL_TO), random:NextNumber(4, 9), 0.6, true)
	end

	-- Small squares that let go of the ground and rise: nothing here weighs much.
	local motes: { Moving } = {}
	for i = 1, math.ceil((if side then 12 else 22) * detail) do
		local at = spot(6, RING)
		local part = add("Block", Vector3.one * random:NextNumber(0.16, 0.42), at, Paint.Green, true)
		table.insert(motes, { Part = part, At = at, Phase = i * 0.618 })
	end
	local link = RunService.Heartbeat:Connect(function()
		local time = os.clock()
		local parts, frames = {}, {}
		for _, one in motes do
			local up = (time * 0.09 + one.Phase) % 1
			table.insert(parts, one.Part)
			table.insert(
				frames,
				center
					* one.At
					* CFrame.new(math.sin(time + one.Phase * 9) * 0.8, up * MOTE_TOP, 0)
					* CFrame.Angles(time * 0.7, one.Phase * 6, time * 0.5)
			)
		end
		for _, one in waving do
			table.insert(parts, one.Part)
			table.insert(
				frames,
				center
					* one.At
					* CFrame.new(0, -3, 0)
					* CFrame.Angles(0.09 * math.sin(time * 1.3 + one.Phase), 0, 0)
					* CFrame.new(0, 3, 0)
			)
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
	maid:Add(link)

	return {
		Center = center,
		Burn = function(share)
			for _, one in burnt do
				local there = math.clamp((share * 1.15 - one.Far) / 0.12, 0, 1)
				one.Part.Transparency = 1 - (1 - one.Clear) * there
			end
		end,
		Cut = function(own, seam)
			for _, one in burnt do
				local z = center:PointToObjectSpace(one.Part.Position).Z
				one.Part.Transparency = if (z - seam) * own > -CELL / 2 then one.Clear else 1
			end
			for _, one in waving do
				one.Part.Transparency = if (one.At.Position.Z - seam) * own > 0 then 0 else 1
			end
			if halfFloor then
				local deep = math.max(0.5, 75 - seam * own)
				halfFloor.Size = Vector3.new(150, 1, deep)
				halfFloor.CFrame = center * CFrame.new(0, -0.52, own * (75 - deep / 2))
			end
		end,
	}
end

return Field
