--!strict
--[[
	Walls: what the houses are made of can be broken where it is hit, and grows back. Owner: MAP. docs/v3/MAP.md, section 5.

	A wall is any solid part on a brittle bench (MapKit/Bench): a wall, a column, a piece of roof, a rail. Core/Panels says
	how it is cut. While all of it stands it is that one part. Once panels are missing, the part leaves the world and a
	model with the tag "Holes" stands in for it: a few blocks that fill what is left. The model carries the whole truth as
	attributes, so whoever comes later or gets it streamed in sees the same. What only decorates a wall goes with it.
]]

local CollectionService = game:GetService("CollectionService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Nearby = require("./Nearby")
local Panels = require("@game/ReplicatedStorage/Shared/Core/Panels")
local People = require("./People")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

type Trim = {
	Part: BasePart,
	Home: Instance,
	Panels: { number }, -- of its wall, that it hangs on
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
-- Firm: something there won't break, so this is no way through.
export type Struck = { Wall: Wall, Panels: { number }, Firm: boolean? }

local RULES = Config.Place.Walls
local FIRM = { "Board", "Screen", "Dial", "Interest", "Weight" } -- what must keep the wall it hangs on
local TOUCH = 0.35 -- studs between a wall and what still belongs to it
local STRIP = 6 -- a decoration longer than this is cut, not taken away
local SCRAP = 0.7
local OVERLAP = 0.3 -- a panel only counts as touched when this much of it is inside

local Walls = {
	Extra = 0, -- parts there are now beyond those of the whole town
	Grown = Signal.new() :: Signal.Signal<Wall>, -- whole again
}

local walls: { Wall } = {}
local byPart: { [BasePart]: Wall } = {}
local index = Nearby.new()
local broken: { [Wall]: true } = {}
local cracked: { [Wall]: true } = {}

------------------------------------------------------------------------------------------------
-- Finding them
------------------------------------------------------------------------------------------------

-- The box of a panel in the world.
local function placeOf(wall: Wall, panel: number): (CFrame, Vector3)
	local box = wall.Cut.Panels[panel].Box
	return wall.At * CFrame.new(box.X, box.Y, box.Z), Vector3.new(box.SizeX, box.SizeY, box.SizeZ) / 2
end
Walls.placeOf = placeOf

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
		Strength = (group:GetAttribute("Strength") :: number?) or RULES.Strength,
		Section = group:GetAttribute("Section") :: string?,
		Role = group:GetAttribute("Role") :: string?,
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

-- What only decorates hangs on the wall it touches most.
local function hang(part: BasePart)
	local best: Wall?, own = nil, {}
	local half = part.Size / 2 + Vector3.one * TOUCH
	for _, wall: Wall in index:find(part.Position, half.Magnitude) do
		local list = reached(wall, part.CFrame, half, 0)
		if #list > #own then
			best, own = wall, list
		end
	end
	if best then
		table.insert(best.Trims, {
			Part = part,
			Home = part.Parent :: Instance,
			Panels = own,
			Long = longAxis(part),
			Pieces = {},
			Whole = true,
		})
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
function Walls.gather(place: Instance)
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

function Walls.of(part: Instance): Wall?
	return byPart[part :: BasePart]
end

function Walls.all(): { Wall }
	return walls
end

-- The parts it consists of just now.
function Walls.parts(wall: Wall): { BasePart }
	return if wall.Holes then wall.Pieces else { wall.Part }
end

local function standing(wall: Wall, panels: { number }): { number }
	local list = {}
	for _, panel in panels do
		if not wall.Gone[panel] and not wall.Firm[panel] then
			table.insert(list, panel)
		end
	end
	return list
end

-- What a turned box reaches into.
function Walls.inBox(at: CFrame, half: Vector3): { Struck }
	local found = {}
	for _, wall: Wall in index:find(at.Position, half.Magnitude) do
		local all = reached(wall, at, half, OVERLAP)
		local panels = standing(wall, all)
		if #panels > 0 then
			local firm = false
			for _, panel in all do
				firm = firm or wall.Firm[panel] == true
			end
			table.insert(found, { Wall = wall, Panels = panels, Firm = firm })
		end
	end
	return found
end

-- How far a point is from what is left of a wall, and the nearest place on it.
function Walls.nearest(wall: Wall, point: Vector3): (number, Vector3)
	local own = wall.At:PointToObjectSpace(point)
	local panel, gap = Panels.nearest(wall.Cut, wall.Gone, own.X, own.Y, own.Z)
	if not panel then
		return math.huge, point
	end
	local at, half = placeOf(wall, panel)
	local inside = at:PointToObjectSpace(point):Max(-half):Min(half)
	return gap, at:PointToWorldSpace(inside)
end

function Walls.around(at: Vector3, radius: number): { Wall }
	return index:find(at, radius)
end

-- The panels whose middle lies in a ball, and in any case the one nearest to its middle.
function Walls.inBall(wall: Wall, at: Vector3, radius: number): { number }
	local own = wall.At:PointToObjectSpace(at)
	local list = {}
	local nearest = Panels.nearest(wall.Cut, wall.Gone, own.X, own.Y, own.Z)
	for i, panel in wall.Cut.Panels do
		local box = panel.Box
		if i == nearest or (Vector3.new(box.X, box.Y, box.Z) - own).Magnitude <= radius then
			table.insert(list, i)
		end
	end
	return standing(wall, list)
end

------------------------------------------------------------------------------------------------
-- How they stand in the world
------------------------------------------------------------------------------------------------

local function copy(part: BasePart, at: CFrame, size: Vector3): BasePart
	local piece = part:Clone()
	piece:ClearAllChildren()
	for _, tag in CollectionService:GetTags(piece) do
		CollectionService:RemoveTag(piece, tag)
	end
	piece.Size = size
	piece.CFrame = at
	return piece
end

local function dressTrim(trim: Trim, wall: Wall)
	local lost = 0
	for _, panel in trim.Panels do
		lost += if wall.Gone[panel] then 1 else 0
	end
	for _, piece in trim.Pieces do
		piece:Destroy()
	end
	Walls.Extra -= #trim.Pieces
	table.clear(trim.Pieces)
	local whole = lost == 0 or (trim.Long == nil and lost * 2 < #trim.Panels)
	if whole ~= trim.Whole then
		trim.Whole = whole
		trim.Part.Parent = if whole then trim.Home else nil
		Walls.Extra += if whole then 1 else -1
	end
	local long = trim.Long
	if whole or not long or lost == #trim.Panels then
		return
	end
	-- The holes as seen along the strip.
	local part = trim.Part
	local holes = {}
	for _, panel in trim.Panels do
		if wall.Gone[panel] then
			local at, half = placeOf(wall, panel)
			local own = part.CFrame:ToObjectSpace(at)
			local middle, reach = own.Position:Dot(long), Nearby.reach(own, half):Dot(long)
			table.insert(holes, { middle - reach, middle + reach })
		end
	end
	local length = part.Size:Dot(long)
	for _, rest in Panels.rest(-length / 2, length / 2, holes, SCRAP) do
		local size = part.Size + long * (rest[2] - rest[1] - length)
		local piece = copy(part, part.CFrame * CFrame.new(long * (rest[1] + rest[2]) / 2), size)
		piece.Parent = wall.Holes or wall.Home
		table.insert(trim.Pieces, piece)
	end
	Walls.Extra += #trim.Pieces
end

local function tellState(wall: Wall)
	local coming: Panels.Set = {}
	for panel in wall.Coming do
		coming[panel] = true
	end
	local holes = wall.Holes
	if holes then
		holes:SetAttribute("Coming", Panels.write(coming))
		holes:SetAttribute("Gone", Panels.write(wall.Gone))
	end
	local cracks = Panels.write(wall.Hurt)
	local carrier: Instance = holes or wall.Part
	carrier:SetAttribute("Cracks", if cracks ~= "" then cracks else nil)
end

local function same(piece: BasePart, at: CFrame, size: Vector3): boolean
	return (piece.Size - size).Magnitude < 0.001 and (piece.Position - at.Position).Magnitude < 0.001
end

local function makeHoles(wall: Wall): Model
	local made = Instance.new("Model")
	made.Name = `Holes{wall.Id}`
	made:SetAttribute("Wall", wall.Id)
	made:SetAttribute("At", wall.At)
	made:SetAttribute("Size", wall.Half * 2)
	made:SetAttribute("Shape", if wall.Part:IsA("Part") then wall.Part.Shape.Name else "Other")
	made:SetAttribute("Color", wall.Part.Color)
	made:SetAttribute("Material", wall.Part.Material.Name)
	CollectionService:AddTag(made, "Holes")
	return made
end

local function becomeWhole(wall: Wall, holes: Model)
	Walls.Extra -= #wall.Pieces - 1
	for _, piece in wall.Pieces do
		byPart[piece] = nil
	end
	table.clear(wall.Pieces)
	for _, trim in wall.Trims do
		dressTrim(trim, wall)
	end
	wall.Part.Parent = wall.Home
	holes:Destroy()
	wall.Holes = nil
	broken[wall] = nil
	tellState(wall)
	Walls.Grown:Fire(wall)
end

-- Puts into the world what `Gone` says. Pieces that stay as they are aren't touched.
local function dress(wall: Wall)
	if next(wall.Gone) == nil then
		if wall.Holes then
			becomeWhole(wall, wall.Holes)
		end
		return
	end
	local holes: Model = wall.Holes or makeHoles(wall)
	if not wall.Holes then
		wall.Holes = holes
		broken[wall] = true
		Walls.Extra -= 1
	end
	local old = wall.Pieces
	local fresh: { BasePart } = {}
	Walls.Extra -= #old
	for _, box in Panels.left(wall.Cut, wall.Gone) do
		local at = wall.At * CFrame.new(box.X, box.Y, box.Z)
		local size = Vector3.new(box.SizeX, box.SizeY, box.SizeZ)
		local kept: BasePart? = nil
		for i, one in old do
			if same(one, at, size) then
				kept = table.remove(old, i)
				break
			end
		end
		local piece = kept or copy(wall.Part, at, size)
		if not kept then
			byPart[piece] = wall
			piece.Parent = holes
		end
		table.insert(fresh, piece)
	end
	for _, piece in old do
		byPart[piece] = nil
		piece:Destroy()
	end
	wall.Pieces = fresh
	Walls.Extra += #fresh
	for _, trim in wall.Trims do
		dressTrim(trim, wall)
	end
	tellState(wall)
	if not holes.Parent then
		holes.Parent = wall.Home
		wall.Part.Parent = nil
	end
end

------------------------------------------------------------------------------------------------
-- Breaking
------------------------------------------------------------------------------------------------

-- Would a blow of this force go through these panels?
function Walls.yields(struck: Struck, force: number): boolean
	local wall = struck.Wall
	for _, panel in struck.Panels do
		if wall.Hurt[panel] then
			return force + 1 >= wall.Strength
		end
	end
	return force >= wall.Strength
end

-- Does this leave a way through the whole block, or only a dent in something thick?
function Walls.opens(struck: Struck): boolean
	local cut = struck.Wall.Cut
	if #cut.Layers <= 2 then
		return true
	end
	local layers = {}
	for _, panel in struck.Panels do
		layers[cut.Panels[panel].Layer] = true
	end
	for panel in struck.Wall.Gone do
		layers[cut.Panels[panel].Layer] = true
	end
	for layer = 1, #cut.Layers - 1 do
		if not layers[layer] then
			return false
		end
	end
	return true
end

local function crack(wall: Wall, panels: { number }, now: number)
	for _, panel in panels do
		wall.Hurt[panel] = true
	end
	wall.HurtUntil = now + RULES.CrackSeconds
	cracked[wall] = true
	tellState(wall)
end

-- Makes room by closing the oldest hole nobody stands in. False: there is none.
local function closeOldest(but: Wall): boolean
	local oldest: Wall? = nil
	for wall in broken do
		if wall ~= but and wall.Holes and wall.Section == nil and (not oldest or wall.BrokenAt < oldest.BrokenAt) then
			local clear = true
			for panel in wall.Gone do
				local at, half = placeOf(wall, panel)
				if not People.clear(at, half + Vector3.one * RULES.Margin, RULES.Foresee) then
					clear = false
					break
				end
			end
			oldest = if clear then wall else oldest
		end
	end
	if not oldest then
		return false
	end
	Walls.heal(oldest)
	return true
end

--[[
	Strikes panels with a force. Those that give way are gone from now on, as far as the rules are concerned, and are
	returned; Walls.settle puts it into the world. The rest cracks. nil: nothing broke.
]]
function Walls.strike(struck: Struck, force: number): Struck?
	local wall, now = struck.Wall, os.clock()
	local list = standing(wall, struck.Panels)
	if #list == 0 then
		return nil
	end
	local one: Struck = { Wall = wall, Panels = list }
	if not Walls.yields(one, force) then
		crack(wall, list, now)
		return nil
	end
	local most = RULES.MostExtraParts
	local missing = #list
	for _ in wall.Gone do
		missing += 1
	end
	local more = if missing == #wall.Cut.Panels then 0 else 3 + 2 * #list + #wall.Trims
	while Walls.Extra + more > most do
		if not closeOldest(wall) then
			crack(wall, list, now)
			return nil
		end
	end
	for _, panel in list do
		wall.Gone[panel] = true
		wall.Hurt[panel] = nil
		wall.Coming[panel] = nil
	end
	for _, panel in Panels.loose(wall.Cut, wall.Gone) do
		if not wall.Firm[panel] then
			wall.Gone[panel] = true
			table.insert(list, panel)
		end
	end
	wall.BrokenAt = now
	wall.BackAt = now + RULES.ReturnSeconds
	return one
end

-- Everything in the world as the rules have it.
function Walls.settle(wall: Wall)
	dress(wall)
end

function Walls.heal(wall: Wall)
	table.clear(wall.Gone)
	table.clear(wall.Hurt)
	table.clear(wall.Coming)
	dress(wall)
end

-- Does it still carry something? A column does as long as no piece of it is missing, a wall while half of it stands.
function Walls.holds(wall: Wall): boolean
	local gone = 0
	for _ in wall.Gone do
		gone += 1
	end
	if wall.Cut.At[2] == nil then
		return gone == 0
	end
	return gone * 2 < #wall.Cut.Panels
end

function Walls.isStanding(wall: Wall): boolean
	return wall.Part.Parent ~= nil or wall.Holes ~= nil
end

function Walls.isWhole(wall: Wall): boolean
	return next(wall.Gone) == nil
end

------------------------------------------------------------------------------------------------
-- Growing back
------------------------------------------------------------------------------------------------

-- The next one: from below, and only where it finds something to hold on to.
local function nextPanel(wall: Wall): number?
	local best: number?, bestScore = nil, math.huge
	for panel in wall.Gone do
		if wall.Coming[panel] then
			continue
		end
		local plan = wall.Cut.Panels[panel]
		local held = plan.Edge
		for _, other in Panels.neighbours(wall.Cut, panel) do
			held = held or not wall.Gone[other]
		end
		local score = plan.Row * 10 + plan.Column * 0.1 + plan.Layer * 0.01 + (if held then 0 else 1000)
		if score < bestScore then
			best, bestScore = panel, score
		end
	end
	return best
end

local function grow(wall: Wall, now: number)
	local changed = false
	for panel, at in wall.Coming do
		if now >= at then
			local where, half = placeOf(wall, panel)
			if People.clear(where, half + Vector3.one * RULES.Margin, RULES.Foresee) then
				wall.Coming[panel] = nil
				wall.Gone[panel] = nil
				changed = true
			end
		end
	end
	if now >= wall.NextGrowth then
		local due = wall.BackAt
		if
			now < due
			and now >= wall.BrokenAt + RULES.QuietSeconds
			and not People.near(wall.At.Position, RULES.Quiet)
		then
			wall.BackAt = now -- once begun it goes on, whoever comes
			due = now
		end
		local panel = if now >= due then nextPanel(wall) else nil
		if panel then
			wall.Coming[panel] = now + RULES.WarnSeconds
			wall.NextGrowth = now + RULES.GrowEvery
			if not changed then
				tellState(wall)
			end
		end
	end
	if changed then
		dress(wall)
	end
end

-- mayGrow: a roof waits for what carries it.
function Walls.step(now: number, mayGrow: (Wall) -> boolean)
	for wall in table.clone(broken) do
		if mayGrow(wall) then
			grow(wall, now)
		end
	end
	for wall in cracked do
		if now >= wall.HurtUntil then
			table.clear(wall.Hurt)
			cracked[wall] = nil
			tellState(wall)
		end
	end
end

return Walls
