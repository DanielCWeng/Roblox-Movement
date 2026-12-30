--!strict
--[[
	CraterSystem: where the floor has taken a blow, its tiles stand up around a dark patch. Owner: MAP. The server only
	leaves a note with the tag "Crater" (server/World/Craters); the floor stays as it is, one walks over all of this.
]]

local CollectionService = game:GetService("CollectionService")

local BreakSounds = require("./BreakSounds")
local Build = require("../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../Fx/Fx")
local Paper = require("../Fx/Paper")
local Pool = require("../Fx/Pool")
local Quality = require("../Fx/Quality")
local Rubble = require("./Rubble")
local Scars = require("./Scars")
local Timeline = require("../Fx/Timeline")

type Tile = { Part: BasePart, At: CFrame, Deep: number }

local FRESH = 1 -- seconds: older ones are just there
local RISE = 0.09
local SINK = 0.5
local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local WOODEN = { [Enum.Material.Wood] = true, [Enum.Material.WoodPlanks] = true } :: { [Enum.Material]: boolean }

-- Rings of tiles: how far out, how many for each stud of radius, how large, how steep (degrees), all as shares of radius.
local RINGS = {
	{ Far = 0.3, Count = 0.6, Size = 0.34, Steep = { 5, 13 }, Up = 0.04 },
	{ Far = 0.6, Count = 1.1, Size = 0.3, Steep = { 12, 24 }, Up = 0.05 },
	{ Far = 0.92, Count = 1.7, Size = 0.26, Steep = { 24, 42 }, Up = 0.02 },
}

local function tilesOf(at: Vector3, radius: number, share: number, parts: { BasePart }): { Tile }
	local height, ground = Paper.floor(at, 4)
	if not (height and ground) then
		return {}
	end
	local random = Random.new(math.floor(at.X * 31 + at.Z * 7))
	local middle = CFrame.new(at.X, height, at.Z) * CFrame.Angles(0, random:NextNumber(0, 6), 0)
	local dark = Pool.take(
		"Cylinder",
		Vector3.new(0.05, radius * 1.75, radius * 1.75),
		middle * CFrame.new(0, 0.03, 0) * CFrame.Angles(0, 0, math.pi / 2),
		{ Color = ground.Color:Lerp(EBONY, 0.6), Material = Enum.Material.Slate }
	)
	table.insert(parts, dark)
	local tiles: { Tile } = {}
	for _, ring in RINGS do
		local count = math.max(4, math.round(ring.Count * radius * share))
		for i = 1, count do
			local size = radius * ring.Size * random:NextNumber(0.75, 1.2)
			local thick = math.clamp(size * 0.28, 0.2, 0.6)
			local angle = (i + random:NextNumber(-0.25, 0.25)) / count * math.pi * 2
			local steep = math.rad(random:NextNumber(ring.Steep[1], ring.Steep[2]))
			-- The outer edge stands up; the inner one is stuck in the floor.
			local stand = middle
				* CFrame.Angles(0, angle, 0)
				* CFrame.new(0, 0, -radius * ring.Far)
				* CFrame.Angles(steep, random:NextNumber(-0.5, 0.5), random:NextNumber(-0.12, 0.12))
				* CFrame.new(0, radius * ring.Up - thick * 0.1, 0)
			local part = Pool.take("Block", Vector3.new(size, thick, size * random:NextNumber(0.7, 1.05)), stand, {
				Color = ground.Color:Lerp(EBONY, random:NextNumber(0.04, 0.28)),
				Material = ground.Material,
			})
			table.insert(parts, part)
			table.insert(tiles, { Part = part, At = stand, Deep = size })
		end
	end
	return tiles
end

local function throwUp(at: Vector3, radius: number)
	local height, ground = Paper.floor(at, 4)
	local detail = Quality.at(at)
	if not (height and ground) or detail == 0 then
		return
	end
	local random = Random.new()
	for i = 1, math.round((3 + radius) * detail) do
		local angle = i * 2.4 + random:NextNumber(-0.4, 0.4)
		local way = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local size = random:NextNumber(0.4, 0.6 + radius * 0.14)
		Rubble.throw({
			At = CFrame.new(at.X, height + 0.6, at.Z) * CFrame.new(way * radius * 0.5),
			Size = Vector3.new(size, size * 0.35, size * random:NextNumber(0.6, 1)),
			Color = ground.Color:Lerp(EBONY, random:NextNumber(0.05, 0.25)),
			Material = ground.Material,
			Velocity = way * random:NextNumber(8, 12 + radius * 1.6) + Vector3.new(0, random:NextNumber(18, 34), 0),
			Bounce = 0.25,
			Rest = random:NextNumber(2, 5),
		})
	end
	Fx.dust(at, radius * 1.1)
	BreakSounds(if WOODEN[ground.Material] then "Wood" else "Stone", at, math.clamp(radius / 7, 0.4, 1))
end

local function added(note: Instance)
	local at = note:GetAttribute("At") :: Vector3
	local radius = note:GetAttribute("Radius") :: number
	local fresh = workspace:GetServerTimeNow() - (note:GetAttribute("Since") :: number) < FRESH
	if fresh then
		throwUp(at, radius)
	end
	Scars.set(note, at, function(parts, share)
		local tiles = tilesOf(at, radius, share, parts)
		if not fresh then
			return
		end
		fresh = false
		Timeline.add(RISE, function(t)
			for _, tile in tiles do
				if parts[1] then -- not given back meanwhile
					tile.Part.CFrame = tile.At * CFrame.new(0, (t - 1) * tile.Deep, 0)
				end
			end
		end)
	end)
end

-- The floor closes: what stood up goes down again.
local function removed(note: Instance)
	local at = note:GetAttribute("At") :: Vector3
	local radius = note:GetAttribute("Radius") :: number
	Scars.clear(note)
	if Quality.at(at) == 0 then
		return
	end
	local parts: { BasePart } = {}
	local tiles = tilesOf(at, radius, math.max(0.5, Quality.limits().Detail), parts)
	Timeline.add(SINK, function(t)
		for _, tile in tiles do
			tile.Part.CFrame = tile.At - Vector3.new(0, t * t * tile.Deep * 0.8, 0)
		end
		if parts[1] then
			parts[1].Transparency = t
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end)
end

return {
	Needs = { "BreakSystem" },
	start = function()
		CollectionService:GetInstanceAddedSignal("Crater"):Connect(added)
		CollectionService:GetInstanceRemovedSignal("Crater"):Connect(removed)
		for _, note in CollectionService:GetTagged("Crater") do
			added(note)
		end
	end,
}
