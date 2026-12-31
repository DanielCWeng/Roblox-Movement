--!strict
--[[
	Lamplight: the hall under the table has far more lamps than a phone can light. All of them glow, and a handful of real
	lights goes along with the eye: each hangs on one of the nearest lamps, and fades out before it moves on to another.
]]

local CollectionService = game:GetService("CollectionService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Quality = require("../Fx/Quality")

type Slot = { Light: PointLight, Lamp: BasePart?, Share: number, Height: number } -- Height: see heightOf

local RULE = Config.Place.Subway.Lamps
local LOOK_EVERY = 0.25
local FULL_DETAIL = 0.7 -- of Quality.limits().Detail: from here on it is no phone

local Lamplight = {}

local slots: { Slot } = {}
local wanted: { [BasePart]: true } = {}
local lookedAt = 0

local function newSlot(): Slot
	local light = Instance.new("PointLight")
	light.Color = Paint.color("Lamp")
	light.Range = RULE.Range
	light.Brightness = 0
	light.Shadows = false
	return { Light = light, Lamp = nil, Share = 0, Height = 1 }
end

local function choose(eye: Vector3)
	local most = if Quality.limits().Detail >= FULL_DETAIL then RULE.Most else RULE.MostLow
	while #slots < most do
		table.insert(slots, newSlot())
	end
	local lamps: { { Lamp: BasePart, Away: number } } = {}
	for _, item in CollectionService:GetTagged("SubwayLamp") do
		local lamp = item :: BasePart
		table.insert(lamps, { Lamp = lamp, Away = (lamp.Position - eye).Magnitude })
	end
	table.sort(lamps, function(a, b)
		return a.Away < b.Away
	end)
	table.clear(wanted)
	for i = 1, math.min(most, #lamps) do
		wanted[lamps[i].Lamp] = true
	end
end

local function lit(lamp: BasePart): boolean
	for _, slot in slots do
		if slot.Lamp == lamp then
			return true
		end
	end
	return false
end

-- How high it hangs, as a share of the height the lamps are made for. The walls of a staircase are three times as near as
-- those of the hall: the same light would burn them out to white.
local function heightOf(lamp: BasePart): number
	local hit = workspace:Raycast(lamp.Position, Vector3.new(0, -RULE.FullHeight, 0))
	return if hit then math.max(RULE.LeastShare, hit.Distance / RULE.FullHeight) else 1
end

local function give(slot: Slot)
	for lamp in wanted do
		if not lit(lamp) then
			slot.Lamp = lamp
			slot.Height = heightOf(lamp)
			slot.Light.Range = RULE.Range * math.sqrt(slot.Height)
			slot.Light.Parent = lamp
			return
		end
	end
end

-- Every frame. under: is the eye under the table? If not, all of them go out.
function Lamplight.step(eye: Vector3, under: boolean, dt: number)
	local now = os.clock()
	if not under then
		table.clear(wanted)
	elseif now - lookedAt > LOOK_EVERY then
		lookedAt = now
		choose(eye)
	end
	for _, slot in slots do
		if not slot.Lamp then
			give(slot)
		end
		local lamp = slot.Lamp
		if lamp then
			local way = if wanted[lamp] then 1 else -1
			slot.Share = math.clamp(slot.Share + way * dt / RULE.FadeSeconds, 0, 1)
			slot.Light.Brightness = RULE.Brightness * slot.Share * slot.Height
			if slot.Share == 0 and way < 0 then
				slot.Lamp = nil
				slot.Light.Parent = nil
			end
		end
	end
end

return Lamplight
