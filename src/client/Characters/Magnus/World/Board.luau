--!strict
--[[
	Board: the floor of The Endgame. A bare board in a dark lake; farther out only single squares of it are left. Squares
	fall when the server makes the floor smaller, and all of them when it ends. The same builder makes the half of a clash.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Marble = require("../Marble")
local Quality = require("../../../Fx/Quality")
local Timeline = require("../../../Fx/Timeline")

export type Square = { Part: BasePart, At: CFrame, Dark: boolean, Near: number, Fallen: boolean, Drop: number }
export type Board = { Center: CFrame, Squares: { Square }, Gone: boolean }

local CELL = 10 -- studs
local THICK = 3
local EDGE = Config.Fight.Domain.FloorRadius
local LAST = 124 -- where the last single square lies
local LAKE = -26
local MANY = 26 -- parts per frame while building
local TREMBLES, FALLS = 0.45, 1.1 -- seconds

local BLACK, VEIN = Color3.fromRGB(23, 22, 23), Color3.fromRGB(44, 42, 41)
local SHADE = Color3.fromRGB(14, 14, 16)

local Board = {}

local function put(folder: Instance, size: Vector3, at: CFrame, color: Color3, look: { [string]: any }?): BasePart
	local own: any = look or {}
	own.Anchored, own.Shadow = true, false
	local part = Build.part("Block", size, at, color, own)
	part.Parent = folder
	return part
end

-- The way from the middle to the nearest point of a square: it stays for as long as anybody may stand on it.
local function nearest(x: number, z: number): number
	local dx, dz = math.max(0, math.abs(x) - CELL / 2), math.max(0, math.abs(z) - CELL / 2)
	return math.sqrt(dx * dx + dz * dz)
end

-- Night over a table: lacquer black above, and all round, behind the edge, a dull warm light. One wall is one part: the
-- gradient is painted on it.
local NIGHT = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(13, 14, 18)),
	ColorSequenceKeypoint.new(0.38, Color3.fromRGB(24, 24, 28)),
	ColorSequenceKeypoint.new(0.62, Color3.fromRGB(58, 52, 43)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(126, 106, 68)),
	ColorSequenceKeypoint.new(0.86, Color3.fromRGB(152, 128, 80)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(70, 60, 44)),
})
local AROUND, FAR, WALL = 12, 260, 230

local function night(folder: Instance, center: CFrame)
	local wide = 2 * FAR * math.tan(math.pi / AROUND) + 2
	for i = 1, AROUND do
		local turn = center * CFrame.Angles(0, (i - 0.5) / AROUND * math.pi * 2, 0)
		local wall = put(
			folder,
			Vector3.new(wide, WALL, 4),
			turn * CFrame.new(0, WALL / 2 - 34, -FAR) * CFrame.Angles(0, math.pi, 0),
			SHADE
		)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		gui.CanvasSize = Vector2.new(60, 100)
		gui.LightInfluence = 0
		gui.Parent = wall
		local paint = Instance.new("Frame")
		paint.Size = UDim2.fromScale(1, 1)
		paint.BorderSizePixel = 0
		paint.BackgroundColor3 = Color3.new(1, 1, 1)
		paint.Parent = gui
		local gradient = Instance.new("UIGradient")
		gradient.Color = NIGHT
		gradient.Rotation = 90
		gradient.Parent = paint
	end
	put(folder, Vector3.new(FAR * 2.2, 4, FAR * 2.2), center * CFrame.new(0, WALL - 36, 0), Color3.fromRGB(9, 9, 12), {
		Material = Enum.Material.Neon,
	})
end

function Board.build(folder: Instance, center: CFrame, maid: ClientTypes.Maid, side: number?): Board
	local board: Board = { Center = center, Squares = {}, Gone = false }
	local simple = Quality.limits().Detail < 0.6
	local built = 0
	local function breathe()
		built += 1
		if built % MANY == 0 then
			task.wait()
		end
	end
	if not side then
		night(folder, center)
	end
	put(folder, Vector3.new(560, 2, 560), center * CFrame.new(0, LAKE - 1, 0), SHADE)
	local random = Random.new(1851)
	local many = math.ceil(LAST / CELL)
	-- From the middle outwards: whoever comes early sees a floor.
	local places = {}
	for x = -many, many do
		for z = -many, many do
			table.insert(places, { x, z, x * x + z * z })
		end
	end
	table.sort(places, function(a, b)
		return a[3] < b[3]
	end)
	for _, place in places do
		local x, z = place[1] * CELL, place[2] * CELL
		local near = nearest(x, z)
		local dark = (place[1] + place[2]) % 2 ~= 0
		local out = math.sqrt(x * x + z * z)
		if (side and z * side < -CELL / 2) or out > LAST then
			continue
		end
		local inside = near < EDGE
		-- Outside the board they thin out, sink and tilt.
		local chance = 0.62 * (1 - (out - EDGE) / (LAST - EDGE)) * (if simple or side then 0.5 else 1)
		if not inside and random:NextNumber() > chance then
			continue
		end
		local sunk = if inside then 0 else -1 - (out - EDGE) * random:NextNumber(0.06, 0.24)
		local tilt = if inside
			then CFrame.identity
			else CFrame.Angles(random:NextNumber(-0.14, 0.14), 0, random:NextNumber(-0.14, 0.14))
		local at = CFrame.new(x, sunk - THICK / 2, z) * tilt
		local color = if dark then BLACK else Marble.Ivory
		local part = put(
			folder,
			Vector3.new(CELL - 0.16, THICK, CELL - 0.16),
			center * at,
			color:Lerp(if dark then VEIN else Color3.fromRGB(202, 192, 170), random:NextNumber(0, 0.5)),
			{ Material = Enum.Material.Marble }
		)
		table.insert(board.Squares, {
			Part = part,
			At = at,
			Dark = dark,
			Near = near,
			Fallen = not inside,
			Drop = random:NextNumber(0, 1),
		})
		breathe()
	end
	maid:Add(function()
		board.Gone = true
	end)
	return board
end

local function drop(board: Board, square: Square, now: number)
	local fell = math.max(0, now - TREMBLES)
	local shake = if fell == 0 then math.sin(now * 70 + square.Drop * 9) * 0.12 * now / TREMBLES else 0
	local lean = fell * (0.5 + square.Drop)
	square.Part.CFrame = board.Center
		* square.At
		* CFrame.new(shake, -52 * fell * fell, 0)
		* CFrame.Angles(lean * (square.Drop - 0.5) * 2, 0, lean * 0.7)
end

-- Nobody may stand farther out than this any more: those squares tremble, and go into the lake.
function Board.shrink(board: Board, radius: number)
	local going = {}
	for _, square in board.Squares do
		if not square.Fallen and square.Near >= radius then
			square.Fallen = true
			table.insert(going, square)
		end
	end
	local total = TREMBLES + FALLS + 0.4
	Timeline.add(total, function(t)
		if board.Gone then
			return
		end
		for _, square in going do
			drop(board, square, math.max(0, t * total - square.Drop * 0.4))
		end
	end)
end

-- It ends: first every dark square goes, then the light ones.
function Board.fall(board: Board, seconds: number)
	for _, square in board.Squares do
		local wait = if square.Dark then square.Drop * 0.08 else 0.2 + square.Drop * 0.1
		drop(board, square, math.max(0, seconds - wait) + (if seconds > wait then TREMBLES else 0))
	end
end

-- In a clash: only what lies on this side of the seam is still his.
function Board.cut(board: Board, side: number, seam: number)
	for _, square in board.Squares do
		square.Part.Transparency = if (square.At.Z - seam) * side > -CELL / 2 then 0 else 1
	end
end

return Board
