--!strict
--[[
	Hall: the inside of the Hall of Kings. A board of giant squares in the dark, seven kings on it as high as houses, and red
	thread from crown to crown. The squares and the kings are really there one by one, because one by one they go: a king
	topples, his threads with him, and the outer squares fall into the dark. Where they stand: Core/KingRing, as on the server.
]]

local Build = require("../../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local KingRing = require("@game/ReplicatedStorage/Shared/Core/KingRing")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Pieces = require("../../../Model/Pieces")
local Quality = require("../../../Fx/Quality")
local Timeline = require("../../../Fx/Timeline")

type King = { Model: Model, Foot: CFrame, Crown: Vector3, Up: boolean, Stop: (() -> ())? }
type Tile = { Part: BasePart, At: CFrame, Away: number, Up: boolean, Spin: Vector3, Late: number }
type Thread = { From: number, To: number, Main: BasePart, Edge: BasePart }
export type Hall = {
	Center: CFrame,
	Kings: { King },
	Tiles: { Tile },
	Threads: { Thread },
	Radius: number,
	Side: number?,
}

local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local RULES: any = (Characters.get("Polgar").Domain :: any).Params
local NIGHT = Color3.fromRGB(24, 12, 18)
local DARK, LIGHT = Color3.fromRGB(70, 34, 42), Color3.fromRGB(196, 170, 146)
local IVORY, WINE = Color3.fromRGB(236, 224, 202), Color3.fromRGB(122, 40, 50)
local BEHIND, GLOW = Color3.fromRGB(52, 26, 34), Color3.fromRGB(150, 74, 66)
local CELL, DEEP = 8, 3
local FAR, HIGH = 190, 150
local MANY = 22 -- parts per frame while building
local FALLS, RISES = 1.15, 0.7 -- seconds
local DROP, DROP_SECONDS = 90, 1.3
local CROWN = RULES.CrownShare * RULES.KingHeight
local TIED = Vector3.new(0, 0.79 * RULES.KingHeight - CROWN, 0) -- the net hangs under the crowns, so that she stands over it
local AWAY = CFrame.new(0, -900, 0)

local Hall = {}

local all: { [Instance]: Hall } = {}

local function upTo(kings: { King }, a: number, b: number): boolean
	return kings[a] ~= nil and kings[b] ~= nil and kings[a].Up and kings[b].Up
end

local function threadsOf(hall: Hall)
	for _, thread in hall.Threads do
		local shows = upTo(hall.Kings, thread.From, thread.To)
		thread.Main.Transparency = if shows then 0 else 1
		thread.Edge.Transparency = thread.Main.Transparency
	end
end

-- side: nil for all of it, 1 or -1 for the half behind +z or -z (a clash).
function Hall.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid, side: number?): Hall
	local detailed = Quality.limits().Detail >= 0.6
	local random = Random.new(1993)
	local made = 0
	local function rest(parts: number)
		made += parts
		if made >= MANY then
			made = 0
			task.wait()
		end
	end
	local function plain(size: Vector3, at: CFrame, color: Color3, glows: boolean?): BasePart
		local part = Build.part("Block", size, at, color, {
			Material = if glows then NEON else SMOOTH,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		rest(1)
		return part
	end
	local hall: Hall = { Center = center, Kings = {}, Tiles = {}, Threads = {}, Radius = RULES.FloorFrom, Side = side }
	all[folder] = hall
	-- The ground one really stands on is the server's, grey and out of sight: rubble takes its colour from it.
	local _, ground = Paper.floor(center.Position)
	local grey = ground and ground.Color
	if ground then
		ground.Color = LIGHT
	end
	maid:Add(function()
		all[folder] = nil
		if ground and grey then
			ground.Color = grey
		end
	end)

	-- The board
	local reach = math.ceil(RULES.FloorFrom / CELL)
	for x = -reach, reach - 1 do
		for z = -reach, reach - 1 do
			local at = Vector3.new((x + 0.5) * CELL, 0, (z + 0.5) * CELL)
			if at.Magnitude > RULES.FloorFrom + 1 or (side and at.Z * side < 0) then
				continue
			end
			local where = center * CFrame.new(at.X, -DEEP / 2, at.Z)
			local part = Build.part(
				"Block",
				Vector3.new(CELL - 0.12, DEEP, CELL - 0.12),
				where,
				if (x + z) % 2 == 0 then DARK else LIGHT,
				{ Anchored = true, Shadow = false, Material = SMOOTH, Reflectance = 0.04 }
			)
			part.Parent = folder
			table.insert(hall.Tiles, {
				Part = part,
				At = where,
				Away = at.Magnitude,
				Up = true,
				Spin = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-0.4, 0.4), random:NextNumber(-1, 1)),
				Late = random:NextNumber(0, 0.35),
			})
			rest(1)
		end
	end

	-- The seven
	for i = 1, RULES.Kings do
		local x, z = KingRing.place(RULES, i)
		if side and z * side < 4 then
			continue
		end
		local foot = center * CFrame.new(x, 0, z)
		local king = Pieces.piece("King", RULES.KingHeight, {
			Color = if i % 2 == 1 then IVORY else WINE,
			Trim = Look.Brass,
			Detail = if detailed then 1 else 0.4,
		})
		for _, part in king:GetChildren() do
			if part:IsA("BasePart") then
				part.Anchored = true
			end
		end
		king:PivotTo(foot)
		king.Parent = folder
		hall.Kings[i] = { Model = king, Foot = foot, Crown = (foot * CFrame.new(0, CROWN, 0)).Position, Up = true }
		rest(12)
	end

	-- From crown to crown, every one to the next three: a net, with her in it.
	for a = 1, RULES.Kings do
		for b = a + 1, RULES.Kings do
			if hall.Kings[a] and hall.Kings[b] and (a + b) % 4 ~= 0 then
				local from, to = hall.Kings[a].Crown + TIED, hall.Kings[b].Crown + TIED
				local way = to - from
				local at = CFrame.lookAlong(from + way / 2, way.Unit)
				table.insert(hall.Threads, {
					From = a,
					To = b,
					Main = plain(Vector3.new(0.34, 0.34, way.Magnitude), at, Look.Red, true),
					Edge = plain(Vector3.new(0.12, 0.12, way.Magnitude), at * CFrame.new(0, 0.2, 0), Look.Thread, true),
				})
			end
		end
	end

	if side then
		return hall
	end
	-- Night all round, a band of light low on it, and the outlines of all the other kings.
	plain(Vector3.new(FAR * 2.2, 2, FAR * 2.2), center * CFrame.new(0, HIGH, 0), NIGHT, true)
	plain(Vector3.new(FAR * 2.2, 2, FAR * 2.2), center * CFrame.new(0, -DROP, 0), NIGHT, true)
	local wide = 2 * FAR * math.tan(math.pi / 12) + 2
	local around = if detailed then 24 else 12
	for i = 0, 11 do
		local at = center * CFrame.Angles(0, i / 12 * math.pi * 2, 0) * CFrame.new(0, 0, -FAR)
		plain(Vector3.new(wide, HIGH + DROP, 2), at * CFrame.new(0, (HIGH - DROP) / 2, 0), NIGHT, true)
		plain(Vector3.new(wide, 15, 1), at * CFrame.new(0, -2, 2), BEHIND, true)
		plain(Vector3.new(wide, 1, 1), at * CFrame.new(0, 5.6, 2.6), GLOW, true)
	end
	for i = 0, around - 1 do
		local tall = random:NextNumber(46, 78)
		local at = center
			* CFrame.Angles(0, (i + random:NextNumber(-0.2, 0.2)) / around * math.pi * 2, 0)
			* CFrame.new(0, -14, -FAR + 14 + random:NextNumber(0, 12))
		local color = NIGHT:Lerp(BEHIND, random:NextNumber(0.35, 0.75))
		-- Flat, like cut out of card: foot, body, collar, head, cross.
		for _, bit in
			{
				{ 0.3, 0.12, 0.06 },
				{ 0.17, 0.56, 0.36 },
				{ 0.25, 0.05, 0.68 },
				{ 0.21, 0.16, 0.79 },
				{ 0.045, 0.14, 0.94 },
				{ 0.13, 0.04, 0.95 },
			}
		do
			plain(Vector3.new(bit[1] * tall, bit[2] * tall, 0.6), at * CFrame.new(0, bit[3] * tall, 0), color, true)
		end
	end
	return hall
end

function Hall.of(folder: Instance): Hall?
	return all[folder]
end

------------------------------------------------------------------------------------------------
-- What happens to it
------------------------------------------------------------------------------------------------

-- way: where he falls to. seconds: until he lies there.
function Hall.topple(hall: Hall, index: number, way: Vector3, seconds: number?)
	local king = hall.Kings[index]
	if not king or not king.Up then
		return
	end
	king.Up = false
	threadsOf(hall)
	if king.Stop then
		king.Stop()
	end
	local axis = Vector3.yAxis:Cross(way).Unit
	local long = seconds or FALLS
	local lands = false
	-- He goes over his edge, slowly at first; then the floor under him goes too.
	king.Stop = Timeline.add(long + DROP_SECONDS, function(t)
		local s = t * (long + DROP_SECONDS)
		local over = math.min(1, s / long) ^ 2.6 * math.rad(93)
		local sinks = math.max(0, s - long)
		local edge = king.Foot.Position + way * RULES.KingHeight * 0.19
		local at = CFrame.new(edge) * CFrame.fromAxisAngle(axis, over) * CFrame.new(king.Foot.Position - edge)
		king.Model:PivotTo(CFrame.new(0, -DROP * sinks * sinks, 0) * at * king.Foot.Rotation)
		if s >= long and not lands then
			lands = true
			local head = king.Foot.Position + way * RULES.KingHeight * 0.8
			Look.lands(head)
		end
	end, function()
		if not king.Up then
			king.Model:PivotTo(AWAY)
		end
	end)
end

function Hall.raise(hall: Hall, index: number)
	local king = hall.Kings[index]
	if not king or king.Up then
		return
	end
	king.Up = true
	if king.Stop then
		king.Stop()
	end
	king.Stop = Timeline.add(RISES, function(t)
		local up = 1 - (1 - t) ^ 3
		king.Model:PivotTo(king.Foot * CFrame.new(0, -RULES.KingHeight * (1 - up), 0))
	end, function()
		if king.Up then
			king.Model:PivotTo(king.Foot)
			threadsOf(hall)
		end
	end)
end

-- What is further out than this falls, and what isn't comes back.
function Hall.floor(hall: Hall, radius: number, atOnce: boolean?)
	hall.Radius = radius
	for _, tile in hall.Tiles do
		local stays = tile.Away <= radius + CELL * 0.4
		if stays == tile.Up then
			continue
		end
		tile.Up = stays
		if atOnce then
			tile.Part.CFrame = if stays then tile.At else AWAY
			continue
		end
		Timeline.add(DROP_SECONDS, function(t)
			if tile.Up ~= stays then
				return
			elseif stays then
				tile.Part.CFrame = tile.At * CFrame.new(0, -30 * (1 - t) ^ 3, 0)
			else
				local spin = tile.Spin * t * t * 3
				tile.Part.CFrame = tile.At * CFrame.new(0, -DROP * t * t, 0) * CFrame.Angles(spin.X, spin.Y, spin.Z)
			end
		end, function()
			if tile.Up == stays then
				tile.Part.CFrame = if stays then tile.At else AWAY
			end
		end, if stays then 0 else tile.Late)
	end
end

-- For who comes in later, and for scenes: this many have fallen, and nothing moves.
function Hall.set(hall: Hall, fallen: number)
	for i, king in hall.Kings do
		king.Up = i > fallen
		king.Model:PivotTo(if king.Up then king.Foot else AWAY)
	end
	threadsOf(hall)
	Hall.floor(hall, KingRing.floor(RULES, fallen), true)
end

-- Everything at once.
function Hall.fall(hall: Hall)
	for i, king in hall.Kings do
		local out = king.Foot.Position - hall.Center.Position
		Hall.topple(hall, i, Look.flat(out + Vector3.new(i % 3 - 1, 0, i % 2) * 8), 0.5)
	end
	Hall.floor(hall, 0)
end

-- Half of a clash: only what lies on its own side of the seam.
function Hall.cut(hall: Hall, seam: number)
	local side = hall.Side or 1
	for _, tile in hall.Tiles do
		local z = hall.Center:PointToObjectSpace(tile.At.Position).Z
		tile.Part.Transparency = if (z - seam) * side > -CELL / 2 then 0 else 1
	end
	for i, king in hall.Kings do
		local z = hall.Center:PointToObjectSpace(king.Foot.Position).Z
		if king.Up and (z - seam) * side < 3 then
			Hall.topple(
				hall,
				i,
				Look.flat((hall.Center * CFrame.Angles(0, if side > 0 then math.pi else 0, 0)).LookVector),
				0.7
			)
		elseif not king.Up and (z - seam) * side > 6 then
			Hall.raise(hall, i)
		end
	end
end

return Hall
