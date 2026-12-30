--!strict
--[[
	WallBook: every wall that can break, and where it is. Owner: MAP. A wall is any solid part on a brittle bench
	(MapKit/Bench). Core/Panels says how it is cut; what only decorates it hangs on some of its panels.
]]

local CollectionService = game:GetService("CollectionService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Nearby = require("./Nearby")
local Panels = require("@game/ReplicatedStorage/Shared/Core/Panels")

export type Trim = {
	Part: BasePart,
	Home: Instance,
	On: { { Wall: Wall, Panels: { number } } }, -- what it hangs on: a strip often runs along several walls
	Long: Vector3?, -- a strip: its long axis. It loses only the piece in front of the hole
	Pieces: { BasePart },
	Whole: boolean,
}

export type Wall = {
	Id: number,
	Part: BasePart,
	Home: Instance,
	At: CFrame,
	Half: Vector3,
	Cut: Panels.Cut,
	Strength: number,
	Section: string?,
	Role: string?, -- in its section: "Support" or "Load"
	Backed: boolean, -- something firm stands right behind it: it breaks, but nobody gets through
	Trims: { Trim },
	Firm: Panels.Set, -- these never break: something hangs there that must stay
	Gone: Panels.Set,
	Hurt: Panels.Set, -- cracked
	Coming: { [number]: number }, -- panels on their way back, and when they arrive
	HurtUntil: number,
	BackAt: number, -- when it begins to grow, if somebody is near
	BrokenAt: number,
	NextGrowth: number,
	Holes: Model?,
	Pieces: { BasePart },
}
-- Firm: something there, or right behind it, won't break, so this is no way through.
export type Struck = { Wall: Wall, Panels: { number }, Firm: boolean? }

local FIRM = { "Board", "Screen", "Dial", "Interest", "Weight" } -- what must keep the wall it hangs on
local TOUCH = 0.35 -- studs between a wall and one of those
local HANGS = 0.6 -- studs between a wall and what decorates it
local STRIP = 6 -- a decoration longer than this is cut, not taken away
local OVERLAP = 0.3 -- a panel only counts as touched when this much of it is inside

local WallBook = {}

local walls: { Wall } = {}
local byPart: { [BasePart]: Wall } = {}
local index = Nearby.new()

-- The box of a panel in the world.
local function placeOf(wall: Wall, panel: number): (CFrame, Vector3)
	local box = wall.Cut.Panels[panel].Box
	return wall.At * CFrame.new(box.X, box.Y, box.Z), Vector3.new(box.SizeX, box.SizeY, box.SizeZ) / 2
end
WallBook.placeOf = placeOf

-- Which panels a box in the world reaches into, by at least `deep`.
local function reached(wall: Wall, at: CFrame, half: Vector3, deep: number): { number }
	local own = wall.At:ToObjectSpace(at)
	local reach = Nearby.reach(own, half)
	local list = {}
	for i, panel in wall.Cut.Panels do
		local box = panel.Box
		if
			math.abs(own.X - box.X) < reach.X + box.SizeX / 2 - math.min(deep, box.SizeX / 3)
			and math.abs(own.Y - box.Y) < reach.Y + box.SizeY / 2 - math.min(deep, box.SizeY / 3)
			and math.abs(own.Z - box.Z) < reach.Z + box.SizeZ / 2 - math.min(deep, box.SizeZ / 3)
		then
			table.insert(list, i)
		end
	end
	return list
end

local function longAxis(part: BasePart): Vector3?
	if not part:IsA("Part") or #part:GetChildren() > 0 or part.Shape == Enum.PartType.Ball then
		return nil
	end
	local size = part.Size
	local most = math.max(size.X, size.Y, size.Z)
	if most < STRIP or (part.Shape == Enum.PartType.Cylinder and most ~= size.X) then
		return nil
	end
	return if most == size.X then Vector3.xAxis elseif most == size.Y then Vector3.yAxis else Vector3.zAxis
end

local function enter(part: BasePart, group: Instance)
	local shape = if part:IsA("Part") then part.Shape else nil
	local round = shape == Enum.PartType.Cylinder
	local id = #walls + 1
	local size = part.Size
	local wall: Wall = {
		Id = id,
		Part = part,
		Home = part.Parent :: Instance,
		At = part.CFrame,
		Half = size / 2,
		Cut = Panels.cut(size.X, size.Y, size.Z, id, round, not round and shape ~= Enum.PartType.Block),
		Strength = (group:GetAttribute("Strength") :: number?) or Config.Place.Walls.Strength,
		Section = group:GetAttribute("Section") :: string?,
		Role = group:GetAttribute("Role") :: string?,
		Backed = group:GetAttribute("Backed") == true,
		Trims = {},
		Firm = {},
		Gone = {},
		Hurt = {},
		Coming = {},
		HurtUntil = 0,
		BackAt = 0,
		BrokenAt = 0,
		NextGrowth = 0,
		Holes = nil,
		Pieces = {},
	}
	part:SetAttribute("Wall", id)
	CollectionService:AddTag(part, "Wall")
	walls[id] = wall
	byPart[part] = wall
	index:add(wall, wall.At, wall.Half)
end

-- What only decorates hangs on the wall it touches most, a strip on all that it touches.
local function hang(part: BasePart)
	local half = part.Size / 2 + Vector3.one * HANGS
	local on: { { Wall: Wall, Panels: { number } } } = {}
	for _, wall: Wall in index:find(part.Position, half.Magnitude) do
		local list = reached(wall, part.CFrame, half, 0)
		if #list > 0 then
			table.insert(on, { Wall = wall, Panels = list })
		end
	end
	if #on == 0 then
		return
	end
	table.sort(on, function(a, b)
		return if #a.Panels == #b.Panels then a.Wall.Id < b.Wall.Id else #a.Panels > #b.Panels
	end)
	local long = longAxis(part)
	local trim: Trim = {
		Part = part,
		Home = part.Parent :: Instance,
		On = if long then on else { on[1] },
		Long = long,
		Pieces = {},
		Whole = true,
	}
	for _, one in trim.On do
		table.insert(one.Wall.Trims, trim)
	end
end

-- Signs, lamps and frames of a district hang on its walls, too, wherever they were made. Not what can go on its own.
local function mayHang(part: BasePart): boolean
	if part.CanCollide or part.Transparency >= 1 then
		return false
	end
	for _, tag in FIRM do
		if CollectionService:HasTag(part, tag) then
			return false
		end
	end
	local model = part:FindFirstAncestorWhichIsA("Model")
	return not (
		model and (CollectionService:HasTag(model, "Breakable") or CollectionService:HasTag(model, "Throwable"))
	)
end

-- Looks for everything brittle in the place. Called once it is built.
function WallBook.gather(place: Instance)
	for _, group in CollectionService:GetTagged("Brittle") do
		for _, part in group:GetDescendants() do
			if part:IsA("BasePart") and part.CanCollide then
				enter(part, group)
			end
		end
	end
	for _, part in place:GetDescendants() do
		if part:IsA("BasePart") and mayHang(part) then
			hang(part)
		end
	end
	for _, tag in FIRM do
		for _, item in CollectionService:GetTagged(tag) do
			if item:IsA("BasePart") then
				local half = item.Size / 2 + Vector3.one * TOUCH
				for _, wall: Wall in index:find(item.Position, half.Magnitude) do
					for _, panel in reached(wall, item.CFrame, half, 0) do
						wall.Firm[panel] = true
					end
				end
			end
		end
	end
end

function WallBook.of(part: Instance): Wall?
	return byPart[part :: BasePart]
end

function WallBook.all(): { Wall }
	return walls
end

-- The parts it consists of just now.
function WallBook.parts(wall: Wall): { BasePart }
	return if wall.Holes then wall.Pieces else { wall.Part }
end

function WallBook.standing(wall: Wall, panels: { number }): { number }
	local list = {}
	for _, panel in panels do
		if not wall.Gone[panel] and not wall.Firm[panel] then
			table.insert(list, panel)
		end
	end
	return list
end

-- What a turned box reaches into.
function WallBook.inBox(at: CFrame, half: Vector3): { Struck }
	local found = {}
	for _, wall: Wall in index:find(at.Position, half.Magnitude) do
		local all = reached(wall, at, half, OVERLAP)
		local panels = WallBook.standing(wall, all)
		if #panels > 0 then
			local firm = wall.Backed
			for _, panel in all do
				firm = firm or wall.Firm[panel] == true
			end
			table.insert(found, { Wall = wall, Panels = panels, Firm = firm })
		end
	end
	return found
end

-- How far a point is from what is left of a wall, and the nearest place on it.
function WallBook.nearest(wall: Wall, point: Vector3): (number, Vector3)
	local own = wall.At:PointToObjectSpace(point)
	local panel, gap = Panels.nearest(wall.Cut, wall.Gone, own.X, own.Y, own.Z)
	if not panel then
		return math.huge, point
	end
	local at, half = placeOf(wall, panel)
	local inside = at:PointToObjectSpace(point):Max(-half):Min(half)
	return gap, at:PointToWorldSpace(inside)
end

-- Every wall whose block, whole or not, is within the radius.
function WallBook.around(at: Vector3, radius: number): { Wall }
	local near = {}
	for _, wall: Wall in index:find(at, radius) do
		local own = wall.At:PointToObjectSpace(at)
		if (own - own:Max(-wall.Half):Min(wall.Half)).Magnitude <= radius then
			table.insert(near, wall)
		end
	end
	return near
end

-- The panels whose middle lies in a ball, and in any case the one nearest to its middle.
function WallBook.inBall(wall: Wall, at: Vector3, radius: number): { number }
	local own = wall.At:PointToObjectSpace(at)
	local list = {}
	local nearest = Panels.nearest(wall.Cut, wall.Gone, own.X, own.Y, own.Z)
	for i, panel in wall.Cut.Panels do
		local box = panel.Box
		if i == nearest or (Vector3.new(box.X, box.Y, box.Z) - own).Magnitude <= radius then
			table.insert(list, i)
		end
	end
	return WallBook.standing(wall, list)
end

-- From now on this part is a piece of that wall; nil: of none.
function WallBook.belongs(part: BasePart, wall: Wall?)
	byPart[part] = wall :: any
end

return WallBook
