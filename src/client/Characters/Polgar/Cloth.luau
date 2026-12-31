--!strict
--[[
	Cloth: strips that hang from her and blow about: the two ends of the scarf and the lower part of her hair. No physics: each
	plate follows the wind of a moment ago, the later the further down it is, so the same speed always gives the same picture.
	That is how the scarf tells how fast she is: down when she stands, straight out behind her when she flies on a cord.
	`wear` keeps them moving on a body; `lay` puts them somewhere for scenes, whose copies of a body have nobody to move them.
]]

local ClientTypes = require("../../ClientTypes")
local Quality = require("../../Fx/Quality")
local RunService = game:GetService("RunService")

export type Strip = {
	Name: string, -- plates are called Name1, Name2, ...
	Limb: string,
	At: Vector3, -- where it begins, seen from the limb
	Side: number, -- degrees it leans outwards
	Weight: number, -- studs per second of wind that lift it half-way
	Back: number, -- how far from her back it keeps, as a share of its length
}

local FAST = 18 -- studs per second: from here on it flutters less and less, until it stands straight
local BLINKS = 200 -- faster than this she has been put somewhere else
local PULL = 60 -- of the wind that is left after a stop: how quickly the first plate hears of it
local LAG = 0.045 -- seconds each plate is later than the one before
local BREEZE = Vector3.new(1.4, 0, 0.9) -- also when nothing moves

local Cloth = {}

Cloth.Strips = {
	{
		Name = "ScarfLeft",
		Limb = "UpperTorso",
		At = Vector3.new(-0.42, 0.54, 0.74),
		Side = -7,
		Weight = 15,
		Back = 0.12,
	},
	{ Name = "ScarfRight", Limb = "UpperTorso", At = Vector3.new(0.3, 0.54, 0.76), Side = 6, Weight = 12, Back = 0.12 },
	{ Name = "Hair", Limb = "Head", At = Vector3.new(0, -0.3, 0.66), Side = 0, Weight = 34, Back = 0.16 },
} :: { Strip }

local function platesOf(model: Instance, strip: Strip): { BasePart }
	local list, index = {}, 1
	while true do
		local plate = model:FindFirstChild(strip.Name .. index)
		if not plate then
			return list
		end
		list[index] = plate :: BasePart
		index += 1
	end
end

-- wind(i): what blows on plate i, in the world. t: seconds, for the flutter.
local function hang(model: Model, strip: Strip, plates: { BasePart }, wind: (index: number) -> Vector3, t: number)
	local limb = model:FindFirstChild(strip.Limb) :: BasePart?
	if not limb then
		return
	end
	local frame = limb.CFrame
	local from = strip.At
	for i, plate in plates do
		local blows = wind(i) + BREEZE * (0.6 + 0.4 * math.sin(t * 1.3 + i))
		local speed = blows.Magnitude
		local flutter = math.min(1, speed / FAST) * (1 - 0.7 * math.clamp((speed - FAST) / 50, 0, 1))
		local down = Vector3.new(0, -strip.Weight, 0)
		local way = frame:VectorToObjectSpace((down + blows).Unit)
		local wave = math.sin(t * (7 + speed * 0.12) - i * 1.1 + strip.At.X * 5)
		way += Vector3.new(math.sin(math.rad(strip.Side)) + wave * 0.16 * flutter * i * 0.5, wave * 0.1 * flutter, 0)
		-- Never through her back.
		way = Vector3.new(way.X, way.Y, math.max(way.Z, strip.Back)).Unit
		local long = plate.Size.Y
		local across = Vector3.xAxis - way * way.X
		across = if across.Magnitude > 0.05 then across.Unit else Vector3.zAxis
		local up = -way
		local middle = from + way * long / 2
		local weld = plate:FindFirstChildOfClass("Weld")
		if weld then
			weld.C0 = CFrame.fromMatrix(middle, across, up, across:Cross(up))
		end
		from += way * long * 0.92
	end
end

-- For copies in scenes: with this wind, at this time. gusts: 0 = steady.
function Cloth.lay(model: Model, wind: Vector3, t: number)
	for _, strip in Cloth.Strips do
		hang(model, strip, platesOf(model, strip), function()
			return wind
		end, t)
	end
end

function Cloth.wear(model: Model, maid: ClientTypes.Maid)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local strips = {}
	for i, strip in Cloth.Strips do
		strips[i] = platesOf(model, strip)
	end
	local most = 0
	for _, plates in strips do
		most = math.max(most, #plates)
	end
	local winds: { Vector3 } = table.create(most, Vector3.zero)
	local now, due = 0, 0
	maid:Connect(RunService.Heartbeat, function(dt: number)
		now += dt
		local speed = root.AssemblyLinearVelocity
		local wind = if speed.Magnitude < BLINKS then -speed else Vector3.zero
		winds[1] = winds[1]:Lerp(wind, 1 - math.exp(-PULL * dt / 4))
		for i = 2, most do
			winds[i] = winds[i]:Lerp(winds[i - 1], 1 - math.exp(-dt / LAG))
		end
		-- Far away a few pictures a second are enough.
		local rate = Quality.at(root.Position)
		if now < due then
			return
		end
		due = now + (if rate > 0.6 then 0 elseif rate > 0 then 1 / 20 else 1 / 5)
		for i, strip in Cloth.Strips do
			hang(model, strip, strips[i], function(index)
				return winds[index]
			end, now)
		end
	end)
end

return Cloth
