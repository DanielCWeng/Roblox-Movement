--!strict
--[[
	Lamps: he doesn't like them. Switches off every lamp of the map in a circle, one click after the other from him outwards,
	and on again, all at once. Only on this client. A lamp is any light in the map, together with the glowing part it is in.
]]

local RunService = game:GetService("RunService")

local Sounds = require("../../Sound/Sounds")

type Lamp = { Light: Light, Part: BasePart, Color: Color3, Material: Enum.Material, Enabled: boolean, OffAt: number? }
type Dark = { At: () -> Vector3?, Radius: number }

local LOOK_AGAIN = 20 -- seconds until the map is searched for lamps once more
local CHECK_EVERY = 0.15
local STAGGER = 0.006 -- seconds later per stud away from him
local NOT_THE_MAP = { "Fighters", "Effects", "Scenes" }

local Lamps = {}

local lamps: { [Light]: Lamp } = {}
local searchedAt, checkedAt = -math.huge, 0
local dark: { [any]: Dark } = {}
local running: RBXScriptConnection?

local function search()
	searchedAt = os.clock()
	local out: { Instance } = {}
	for _, name in NOT_THE_MAP do
		table.insert(out, workspace:FindFirstChild(name) :: any)
	end
	for _, item in workspace:GetDescendants() do
		if item:IsA("Light") and item.Enabled and not lamps[item] and item.Parent and item.Parent:IsA("BasePart") then
			local isMap = true
			for _, folder in out do
				isMap = isMap and not item:IsDescendantOf(folder)
			end
			if isMap then
				local part = item.Parent :: BasePart
				lamps[item] =
					{ Light = item, Part = part, Color = part.Color, Material = part.Material, Enabled = true }
			end
		end
	end
end

local function switch(lamp: Lamp, on: boolean)
	lamp.Enabled = on
	lamp.Light.Enabled = on
	if lamp.Material == Enum.Material.Neon then
		lamp.Part.Material = if on then lamp.Material else Enum.Material.SmoothPlastic
		lamp.Part.Color = if on then lamp.Color else lamp.Color:Lerp(Color3.new(0, 0, 0), 0.7)
	end
end

local function step()
	local now = os.clock()
	if now - checkedAt < CHECK_EVERY then
		return
	end
	checkedAt = now
	local anyDark = next(dark) ~= nil
	for light, lamp in lamps do
		if not light.Parent then
			lamps[light] = nil
			continue
		end
		local away = math.huge
		for _, one in dark do
			local at = one.At()
			local studs = at and (lamp.Part.Position - at).Magnitude or math.huge
			if studs <= one.Radius then
				away = math.min(away, studs)
			end
		end
		if away == math.huge then
			lamp.OffAt = nil
			if not lamp.Enabled then
				switch(lamp, true)
			end
		elseif lamp.Enabled then
			lamp.OffAt = lamp.OffAt or now + away * STAGGER
			if now >= (lamp.OffAt :: number) then
				switch(lamp, false)
				Sounds.play("LampOff", lamp.Part.Position, { Character = "Fischer" })
			end
		end
	end
	if not anyDark and running then
		running:Disconnect()
		running = nil
	end
end

-- at: called again and again, so that the dark can walk with him. nil: nowhere for now.
function Lamps.off(key: any, at: () -> Vector3?, radius: number)
	if os.clock() - searchedAt > LOOK_AGAIN then
		search()
	end
	dark[key] = { At = at, Radius = radius }
	running = running or RunService.Heartbeat:Connect(step)
end

function Lamps.on(key: any)
	dark[key] = nil
	checkedAt = 0
end

return Lamps
