--!strict
--[[
	Mothership: field, ship and herd as one place, found again by its folder or by a point inside it. The beam is here too: it
	follows the way the server has told and lights the squares it is about to cross.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Field = require("./Field")
local Glow = require("../Glow")
local Herd = require("./Herd")
local Paint = require("../Paint")
local Pool = require("../../../Fx/Pool")
local Quality = require("../../../Fx/Quality")
local RunService = game:GetService("RunService")
local Ship = require("./Ship")
local Timeline = require("../../../Fx/Timeline")

type Leg = { From: Vector3, To: Vector3, Starts: number, Seconds: number, Radius: number }
export type Mothership = {
	Center: CFrame,
	Field: Field.Field,
	Ship: Ship.Ship,
	Herd: Herd.Herd,
	Legs: { Leg },
	Gone: boolean,
}

local CELL = 10
local NEAR = 90 -- studs from the middle that still belong to it
local AFTER = 0.35 -- seconds a square glows on once the beam has left it

local Mothership = {}

local all: { [Instance]: Mothership } = {}

local function steer(place: Mothership, maid: ClientTypes.Maid)
	local beam: Glow.Beam? = nil
	local circle: Glow.Circle? = nil
	maid:Add(function()
		if beam and circle then
			beam.Release()
			circle.Release()
		end
	end)
	maid:Add(RunService.Heartbeat:Connect(function()
		local time, legs = os.clock(), place.Legs
		while #legs > 1 and time >= legs[2].Starts do
			table.remove(legs, 1)
		end
		local leg = legs[1]
		if not leg or time < leg.Starts or place.Gone then
			if place.Gone and beam and circle then
				beam.Release()
				circle.Release()
				beam, circle = nil, nil
			end
			return
		end
		if not beam then
			beam = Glow.beam(Quality.limits().Detail)
			circle = Glow.circle(20, Paint.Window)
		end
		local at = leg.From:Lerp(leg.To, math.clamp((time - leg.Starts) / leg.Seconds, 0, 1))
		if beam and circle then
			-- Whoever is in it must be seen, and must see.
			local eye = (workspace.CurrentCamera.CFrame.Position - at) * Vector3.new(1, 0, 1)
			beam.Place(at, leg.Radius, if eye.Magnitude < leg.Radius + 1 then 0.86 else 0.35)
			circle.Place(CFrame.new(at) * CFrame.Angles(0, time, 0), leg.Radius, 0.5, 0.05)
		end
		place.Ship.Over(at)
	end))
end

function Mothership.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid): Mothership
	local ship = Ship.build(folder, center)
	ship.Light(8)
	local place: Mothership = {
		Center = center,
		Field = Field.build(folder, center, maid),
		Ship = ship,
		Herd = Herd.build(folder, center, maid),
		Legs = {},
		Gone = false,
	}
	all[folder] = place
	maid:Add(function()
		if all[folder] == place then
			all[folder] = nil
		end
	end)
	steer(place, maid)
	return place
end

function Mothership.of(folder: Instance): Mothership?
	return all[folder]
end

function Mothership.at(point: Vector3): Mothership?
	for _, place in all do
		if (place.Center.Position - point).Magnitude < NEAR then
			return place
		end
	end
	return nil
end

-- Which squares a leg will cross, and when each of them does.
local function crossed(center: CFrame, leg: Leg): { { At: Vector3, When: number } }
	local list = {}
	local way = leg.To - leg.From
	local long = math.max(0.1, way.Magnitude)
	for x = -5, 4 do
		for z = -5, 4 do
			local at = center * Vector3.new((x + 0.5) * CELL, 0.1, (z + 0.5) * CELL)
			local along = math.clamp((at - leg.From):Dot(way / long), 0, long)
			local off = (leg.From + way / long * along - at) * Vector3.new(1, 0, 1)
			if off.Magnitude < leg.Radius - 1 then
				table.insert(list, { At = at, When = along / long })
			end
		end
	end
	return list
end

-- begins: seconds from now until the beam sets off; warn: the squares light up that much earlier.
function Mothership.sendBeam(
	place: Mothership,
	from: Vector3,
	to: Vector3,
	begins: number,
	seconds: number,
	warn: number,
	radius: number
)
	local leg: Leg = { From = from, To = to, Starts = os.clock() + begins, Seconds = seconds, Radius = radius }
	table.insert(place.Legs, leg)
	for _, square in crossed(place.Center, leg) do
		local crosses = begins + seconds * square.When
		local total = warn + seconds * square.When + AFTER
		local part = Pool.take("Block", Vector3.new(CELL - 1, 0.08, CELL - 1), Pool.Away, {
			Color = Paint.Green,
			Material = Enum.Material.Neon,
			Transparency = 1,
		})
		Timeline.add(total, function(t)
			local now = t * total
			local near = math.clamp(now / math.max(0.05, total - AFTER), 0, 1)
			local gone = math.clamp((now - (total - AFTER)) / AFTER, 0, 1)
			-- Fills from the middle: a full square means now.
			local wide = (CELL - 1) * (0.3 + 0.7 * near)
			part.Size = Vector3.new(wide, 0.08, wide)
			part.CFrame = CFrame.new(square.At) * place.Center.Rotation
			part.Transparency = if place.Gone then 1 else 1 - (0.12 + 0.4 * near) * (1 - gone)
		end, function()
			Pool.give(part)
		end, math.max(0, crosses - (total - AFTER)))
	end
end

-- seconds: how long ago it began to fall. The windows go out row by row, it tips over and comes down behind the hills.
function Mothership.fall(place: Mothership, seconds: number)
	place.Gone = true
	place.Ship.Light(8 - seconds * 24)
	local own = math.max(0, seconds - 0.1)
	place.Ship.Place(CFrame.new(0, -70 * own * own, -150 * own * own) * Build.turn(-46 * own * own, 0, 9 * own))
	place.Field.Burn(math.max(0, 1 - seconds * 2.2))
end

return Mothership
