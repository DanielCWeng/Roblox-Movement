--!strict
--[[
	Collapse: a part of a building that has lost what carries it comes down, once and as a whole. Owner: MAP. No statics:
	a section has supports and a load (Bench.brittle says which is which), and Config.Place.Sections says how many supports
	it takes. The load comes back after its supports.
]]

local Breaks = require("./Breaks")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local WallBook = require("./WallBook")
local Walls = require("./Walls")

type Section = { Name: string, Least: number, Supports: { Walls.Wall }, Load: { Walls.Wall }, FallsAt: number? }

local FALL = 4 -- the power of a blow by which clients know that it only falls

local Collapse = {}

local sections: { [string]: Section } = {}

function Collapse.gather()
	for _, wall in Walls.all() do
		local name = wall.Section
		if not name then
			continue
		end
		local section = sections[name]
		if not section then
			local plan = assert(Config.Place.Sections[name], `Config.Place.Sections doesn't know {name}`)
			section = { Name = name, Least = plan.Least, Supports = {}, Load = {}, FallsAt = nil }
			sections[name] = section
		end
		local isFoot = wall.Role == "Support" and #wall.Cut.Panels == 1 -- under a column: carries nothing by itself
		if not isFoot then
			table.insert(if wall.Role == "Support" then section.Supports else section.Load, wall)
		end
	end
end

local function carried(section: Section): boolean
	local stand = 0
	for _, wall in section.Supports do
		stand += if Walls.holds(wall) then 1 else 0
	end
	return stand >= section.Least
end

function Collapse.mayGrow(wall: Walls.Wall): boolean
	return wall.Role ~= "Load" or carried(sections[wall.Section :: string])
end

-- What only the load above still held: the upper end of a broken column.
local function hanging(wall: Walls.Wall): { number }
	local lowest = math.huge
	for panel in wall.Gone do
		lowest = math.min(lowest, WallBook.placeOf(wall, panel).Position.Y)
	end
	local list = {}
	for panel in wall.Cut.Panels do
		if not wall.Gone[panel] and WallBook.placeOf(wall, panel).Position.Y > lowest + 0.5 then
			table.insert(list, panel)
		end
	end
	return if Walls.holds(wall) then {} else list
end

local function fall(section: Section)
	local struck: { Walls.Struck } = {}
	local from = Vector3.zero
	for _, wall in section.Supports do
		local panels = hanging(wall)
		if #panels > 0 then
			table.insert(struck, { Wall = wall, Panels = panels })
		end
	end
	for _, wall in section.Load do
		local panels = {}
		for panel in wall.Cut.Panels do
			table.insert(panels, panel)
		end
		table.insert(struck, { Wall = wall, Panels = panels })
		from += wall.At.Position / #section.Load
	end
	Breaks.strike(struck, from + Vector3.yAxis, FALL, nil)
end

function Collapse.step(now: number)
	for _, section in sections do
		if section.FallsAt then
			if now >= section.FallsAt then
				section.FallsAt = nil
				fall(section)
			end
		elseif not carried(section) and Walls.isWhole(section.Load[1]) then
			section.FallsAt = now + Config.Place.Sections.CreakSeconds
			Net.tell("World", nil, { Kind = "Creak", Wall = section.Load[1].Id })
		end
	end
end

return Collapse
