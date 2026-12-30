--!strict
--[[
	SubwaySystem: draws the train of the Bishop Line where the clock says it is, and what announces it: a light that comes
	nearer in the tunnel, red rails, lamps, bell, rumble, the clocks on the end walls. Who is run over is decided by the
	server's system of the same name. Only for whoever is under the table.
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Camera = require("../View/Camera")
local Clockwork = require("@game/ReplicatedStorage/Shared/Core/Clockwork")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../Fx/Fx")
local Lamplight = require("./Lamplight")
local MapSounds = require("./MapSounds")
local MapVoice = require("./MapVoice")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Sounds = require("../Sound/Sounds")
local SubwayCar = require("./SubwayCar")

type Train = Clockwork.Train

local PLAN = Config.Place.Subway
local LINE, HALL = PLAN.Line, PLAN.Hall
local UNDER = -Config.Place.Table.Depth
local BLINKS = 2.5 -- per second
local BELLS = 3
local RUMBLE_EVERY = 0.4
local HEARD = 200 -- studs
local LIGHT = 3.4 -- studs: how large the two lights in the tunnel are just before the train is there
local FAR = 9 -- so many times farther away it is when they are first seen

local car: SubwayCar.Car
local hum: Sound
local lights: { [number]: { BasePart } } = {} -- in the tunnels, by the way the train goes when it comes out of there
local lastSecond = -1
local belled = 0
local rumbled = 0
local wasLit = false
local shown = false

-- Rails and lamps. The rails light up from the end it comes from.
local function warn(train: Train, now: number)
	local lit = train.Warning
	if not lit and not wasLit then
		return
	end
	wasLit = lit
	local on = lit and now * BLINKS % 1 < 0.6
	for _, item in CollectionService:GetTagged("SubwaySignal") do
		(item :: BasePart).Color = Paint.color(if on then "Flag" elseif lit then "Flag--" else "Mint")
	end
	local share = if train.Running then 1 else 1 - train.Until / PLAN.WarnSeconds
	local reach = HALL[3] + PLAN.Tunnel.Deep
	for _, item in CollectionService:GetTagged("SubwayRail") do
		local rail = item :: BasePart
		local red = lit and (rail.Position.X * train.Direction + reach) / (reach * 2) <= share * 1.6
		local material = if red then Enum.Material.Neon else Paint.material("Brass-")
		if rail.Material ~= material then
			rail.Material = material
			rail.Color = Paint.color(if red then "Flag" else "Brass-")
		end
	end
end

local function clocks(train: Train)
	local second = if train.Running then 0 else math.ceil(train.Until)
	if second == lastSecond then
		return
	end
	lastSecond = second
	local time = if train.Running then "NOW" else string.format("%d:%02d", second // 60, second % 60)
	local words = if train.Running
		then "that was the warning"
		elseif train.Warning then "stand back, it won't"
		else "next train. it doesn't stop"
	for _, item in CollectionService:GetTagged("SubwayClock") do
		for _, label in item:GetDescendants() do
			if label:IsA("TextLabel") then
				label.Text = if label.Name == "Time" then time else words
				label.TextColor3 =
					Paint.color(if train.Warning then "Flag" elseif label.Name == "Time" then "Lamp" else "Ivory")
			end
		end
	end
end

-- Two lights at the end of the tunnel, as large as they would be from so far away.
local function approach(train: Train)
	local coming = train.Warning and not train.Running
	for direction, pair in lights do
		local away = 1 + (FAR - 1) * train.Until / PLAN.WarnSeconds
		local size = if coming and direction == train.Direction then LIGHT / away else 0
		for i, one in pair do
			one.Transparency = if size > 0 then 0 else 1
			if size > 0 then
				one.Size = Vector3.new(0.2, size, size)
				local x = -direction * (HALL[3] + PLAN.Tunnel.Deep)
				one.Position = Vector3.new(x, PLAN.Floor + 1.6, LINE.Z + (i * 2 - 3) * 5 / away)
			end
		end
	end
end

local function announce(train: Train, eye: Vector3)
	if train.Warning and belled ~= train.Number then
		belled = train.Number
		-- At the point of the line that is nearest to us.
		local at = Vector3.new(math.clamp(eye.X, HALL[1], HALL[3]), PLAN.Floor + 10, LINE.Z)
		for i = 0, BELLS - 1 do
			task.delay(i * 0.8, MapVoice.once, "SubwayBell", at)
		end
	end
end

-- The rails hum before there is anything to see, the floor shakes when it is there.
local function sing(train: Train, eye: Vector3, now: number)
	local share = if train.Running then 1 elseif train.Warning then 1 - train.Until / PLAN.WarnSeconds else 0
	hum.Volume = MapSounds.Subway.Volume * share * share
	hum.PlaybackSpeed = 0.5 + share * 0.45
	if share > 0 and not hum.IsPlaying then
		hum.SoundGroup = SoundService:FindFirstChild("World") :: SoundGroup?
		hum:Play()
	elseif share == 0 and hum.IsPlaying then
		hum:Stop()
	end
	if share < 0.4 or now - rumbled < RUMBLE_EVERY then
		return
	end
	rumbled = now
	local at = Vector3.new(math.clamp(train.X, HALL[1], HALL[3]), PLAN.Floor, LINE.Z)
	if not train.Running then
		Camera.shake("Tiny", eye, false)
	elseif (eye - at).Magnitude < HEARD then
		Sounds.play("Rumble", at)
		Camera.shake("Light", at, false)
		Fx.dust(at - Vector3.new(train.Direction * PLAN.Train.Length / 2, 0, 0), 6)
	end
end

local function step(dt: number)
	local now = workspace:GetServerTimeNow()
	local train = Clockwork.subway(now)
	local eye = workspace.CurrentCamera.CFrame.Position
	local under = eye.Y < UNDER
	Lamplight.step(eye, under, dt)
	local there = under and train.Warning
	if there ~= shown then
		shown = there
		car.Model.Parent = if there then workspace else nil
	end
	if there then
		car.Lead(train.Direction)
		-- It rolls a little on the rails.
		local sway = math.sin(now * 19) * 0.004
		car.Model:PivotTo(CFrame.new(train.X, PLAN.Floor, LINE.Z) * CFrame.Angles(sway, 0, 0))
	end
	if under then
		warn(train, now)
		clocks(train)
		approach(train)
		announce(train, eye)
		sing(train, eye, now)
	elseif hum.IsPlaying then
		hum:Stop()
	end
end

local function humming(): Sound
	local plan = MapSounds.Subway
	local sound = Instance.new("Sound")
	sound.Name = "Hum"
	sound.SoundId = `rbxassetid://{plan.Id}`
	sound.Volume = 0
	sound.RollOffMaxDistance = plan.Range
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.Looped = true
	return sound
end

return {
	Needs = { "BodiesSystem" },
	start = function()
		if Config.Place.Empty then
			return
		end
		car = SubwayCar.build()
		hum = humming()
		hum.Parent = car.Model:FindFirstChild("Roof")
		local bench = Bench.new(workspace, CFrame.identity, 1)
		for _, direction in { -1, 1 } do
			local pair: { BasePart } = {}
			for i = 1, 2 do
				pair[i] = bench:disc(1, 0.2, CFrame.new(0, PLAN.Floor, 0) * CFrame.Angles(0, 0, math.pi / 2), "Lamp+", {
					Drawn = true,
					Shadow = false,
					Material = Enum.Material.Neon,
					Transparency = 1,
					Name = "TunnelLight",
				})
			end
			lights[direction] = pair
		end
		RunService.PreSimulation:Connect(step)
	end,
}
