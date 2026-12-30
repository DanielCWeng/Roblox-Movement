--!strict
--[[
	Sky: the night all round his stage. Square stars, two dozen of which can slide together into a crown, with gold lines from
	one to the next. The stage floats in it: there are stars below as well.
]]

local Build = require("../../../Model/Build")
local Glitter = require("../Glitter")
local Pool = require("../../../Fx/Pool")

type Star = { Part: BasePart, From: Vector3, To: Vector3?, Size: number, Order: number }
export type Sky = { Center: CFrame, Stars: { Star }, Lines: { BasePart }, Links: { { number } }, Folder: Instance }

local NIGHT = Color3.fromRGB(20, 12, 44)
local WHITE, WARM = Color3.fromRGB(255, 244, 214), Color3.fromRGB(255, 214, 130)
local COUNT = { Full = 150, Simple = 60 }
local NEAR, FAR = 104, 138 -- studs from the middle
local WALL = 146

-- The crown, seen from inside: a band, and five points with a big star on each. x to the right, y up; `Links` join them.
local CROWN: { { number } } = {
	{ -46, 0 },
	{ -23, -3 },
	{ 0, -4 },
	{ 23, -3 },
	{ 46, 0 },
	{ 50, 11 },
	{ 54, 34 },
	{ 38, 17 },
	{ 28, 41 },
	{ 14, 15 },
	{ 0, 50 },
	{ -14, 15 },
	{ -28, 41 },
	{ -38, 17 },
	{ -54, 34 },
	{ -50, 11 },
}
local CROWN_AT = Vector3.new(0, 50, 60)
local BIG = { [7] = true, [9] = true, [11] = true, [13] = true, [15] = true }

local Sky = {}

-- side: nil for all of it, 1 or -1 for the half behind +z or -z.
function Sky.new(folder: Instance, center: CFrame, simple: boolean, side: number?, rest: (number) -> ()): Sky
	local sky: Sky = { Center = center, Stars = {}, Lines = {}, Links = {}, Folder = folder }
	if not side then
		for _, y in { -90, 150 } do
			local lid = Build.part(
				"Block",
				Vector3.new(WALL * 2.2, 2, WALL * 2.2),
				center * CFrame.new(0, y, 0),
				NIGHT,
				{ Anchored = true, Shadow = false }
			)
			lid.Parent = folder
		end
		for i = 0, 11 do
			local wall = Build.part(
				"Block",
				Vector3.new(84, 244, 2),
				center * CFrame.Angles(0, i / 12 * math.pi * 2, 0) * CFrame.new(0, 30, WALL),
				NIGHT:Lerp(Glitter.Violet, i % 2 * 0.05),
				{ Anchored = true, Shadow = false }
			)
			wall.Parent = folder
		end
	end
	local random = Random.new(16)
	local count = if simple then COUNT.Simple else COUNT.Full
	for i = 1, count do
		local corner = if i <= #CROWN and side ~= -1 then CROWN[i] else nil
		local way = random:NextUnitVector()
		-- Fewer below than above: nobody looks down for long.
		way = Vector3.new(way.X, if way.Y < -0.3 then -way.Y else way.Y, way.Z)
		if side then
			way = Vector3.new(way.X, way.Y, math.abs(way.Z) * side)
		end
		local from = way.Unit * random:NextNumber(NEAR, FAR) + Vector3.new(0, 14, 0)
		if corner then
			-- Not far from their place, so that they slide and don't fly.
			from = CROWN_AT
				+ Vector3.new(-corner[1], corner[2], 0) * 1.1
				+ Vector3.new(random:NextNumber(-22, 22), random:NextNumber(-14, 14), random:NextNumber(0, 20))
		end
		local size = if corner and BIG[i] then 2.6 else random:NextNumber(0.7, 1.7)
		local part = Build.part(
			"Block",
			Vector3.one * size,
			center * CFrame.new(from) * CFrame.Angles(0.6, i, 0.7),
			if i % 3 == 0 then WARM else WHITE,
			{ Material = Enum.Material.Neon, Anchored = true, Shadow = false }
		)
		part.Parent = folder
		table.insert(sky.Stars, {
			Part = part,
			From = from,
			To = if corner then CROWN_AT + Vector3.new(-corner[1], corner[2], 0) else nil,
			Size = size,
			Order = i / #CROWN,
		})
		rest(1)
	end
	if not side then
		for i = 1, #CROWN do
			local line = Build.part("Block", Vector3.one, Pool.Away, Glitter.Gold, {
				Material = Enum.Material.Neon,
				Anchored = true,
				Shadow = false,
			})
			line.Parent = folder
			sky.Lines[i], sky.Links[i] = line, { i, i % #CROWN + 1 }
		end
	end
	return sky
end

-- share: 0 wherever they were, 1 the crown stands and every line is drawn.
function Sky.crown(sky: Sky, share: number)
	local slide = math.clamp(share / 0.6, 0, 1)
	slide = 1 - (1 - slide) ^ 3
	local places = {}
	for i, star in sky.Stars do
		if star.To then
			local place = star.From:Lerp(star.To, slide)
			places[i] = place
			star.Part.Size = Vector3.one * star.Size * (1 + 0.5 * slide)
			star.Part.CFrame = sky.Center * CFrame.new(place) * CFrame.Angles(0, 0, math.pi / 4 * slide)
		end
	end
	for i, line in sky.Lines do
		local link = sky.Links[i]
		local drawn = math.clamp((share - 0.35) / 0.55 * #sky.Lines - (i - 1), 0, 1)
		local a, b = places[link[1]], places[link[2]]
		if drawn <= 0 or not (a and b) then
			line.CFrame = Pool.Away
		else
			local reach = a:Lerp(b, drawn)
			line.Size = Vector3.new(0.7, 0.7, math.max(0.05, (reach - a).Magnitude))
			line.CFrame = sky.Center * CFrame.lookAt(a:Lerp(reach, 0.5), b)
		end
	end
end

function Sky.cut(sky: Sky, side: number, seam: number)
	for _, star in sky.Stars do
		star.Part.Transparency = if (star.From.Z - seam) * side > 0 then 0 else 1
	end
end

return Sky
