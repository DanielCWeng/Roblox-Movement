--!strict
--[[
	Walls: what the houses are made of can be broken where it is hit, and grows back. Owner: MAP. docs/v3/MAP.md, section 5.
	Here are the rules: what a blow does, what still holds, when it returns. WallBook knows the walls, WallDress puts them
	into the world.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Panels = require("@game/ReplicatedStorage/Shared/Core/Panels")
local People = require("./People")
local WallBook = require("./WallBook")
local WallDress = require("./WallDress")

export type Wall = WallBook.Wall
export type Struck = WallBook.Struck

local RULES = Config.Place.Walls

local Walls = {
	Grown = WallDress.Grown,
	gather = WallBook.gather,
	of = WallBook.of,
	all = WallBook.all,
	parts = WallBook.parts,
	inBox = WallBook.inBox,
	inBall = WallBook.inBall,
	nearest = WallBook.nearest,
	around = WallBook.around,
	-- Everything in the world as the rules have it.
	settle = WallDress.dress,
}

local cracked: { [Wall]: true } = {}

-- Parts there are now beyond those of the whole town.
function Walls.extra(): number
	return WallDress.Extra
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
	WallDress.tellState(wall)
end

-- Makes room by closing the oldest hole nobody stands in. False: there is none.
local function closeOldest(but: Wall): boolean
	local oldest: Wall? = nil
	for wall in WallDress.Broken do
		if wall ~= but and wall.Holes and wall.Section == nil and (not oldest or wall.BrokenAt < oldest.BrokenAt) then
			local clear = true
			for panel in wall.Gone do
				local at, half = WallBook.placeOf(wall, panel)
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
	local list = WallBook.standing(wall, struck.Panels)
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
	while WallDress.Extra + more > most do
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

function Walls.heal(wall: Wall)
	table.clear(wall.Gone)
	table.clear(wall.Hurt)
	table.clear(wall.Coming)
	WallDress.dress(wall)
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
			local where, half = WallBook.placeOf(wall, panel)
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
				WallDress.tellState(wall)
			end
		end
	end
	if changed then
		WallDress.dress(wall)
	end
end

-- mayGrow: a roof waits for what carries it.
function Walls.step(now: number, mayGrow: (Wall) -> boolean)
	for wall in table.clone(WallDress.Broken) do
		if mayGrow(wall) then
			grow(wall, now)
		end
	end
	for wall in cracked do
		if now >= wall.HurtUntil then
			table.clear(wall.Hurt)
			cracked[wall] = nil
			WallDress.tellState(wall)
		end
	end
end

return Walls
