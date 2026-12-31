--!strict
--[[
	ExpressSystem: draws the Rook Express where the clock says it is, lights the rails before it comes and counts the
	seconds at its stops. Who is run over is decided by the server's system of the same name.
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Camera = require("../View/Camera")
local Clockwork = require("@game/ReplicatedStorage/Shared/Core/Clockwork")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local MapSounds = require("./MapSounds")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Sounds = require("../Sound/Sounds")
local Tram = require("./Tram")

local PLAN = Config.Place.Express
local AWAY = CFrame.new(0, 5000, 0)
local HEARD = 170 -- studs
local RUMBLE_EVERY = 0.45
local BLINKS = 2.5 -- per second

local tram: Model
local rails: Sound
local shown = false
local lit = false
local lastSecond = -1
local rumbled = 0

-- Is this part of the track it takes this time?
local function onItsTrack(part: BasePart, ride: Clockwork.Ride): boolean
	return part.Position.X * ride.X > 0
end

-- Rails and warning lamps. They light up from the end it comes from.
local function light(ride: Clockwork.Ride, now: number)
	if not ride.Warning then
		if lit then
			lit = false
			for _, rail in CollectionService:GetTagged("Rail") do
				(rail :: BasePart).Color = Paint.color("Brass-");
				(rail :: BasePart).Material = Paint.material("Brass-")
			end
			for _, lamp in CollectionService:GetTagged("ExpressLamp") do
				(lamp :: BasePart).Material = Enum.Material.SmoothPlastic
			end
		end
		return
	end
	lit = true
	local share = if ride.Running then 1 else 1 - ride.Until / PLAN.WarnSeconds
	local span = PLAN.ToZ - PLAN.FromZ
	local flag = Paint.color("Flag")
	for _, item in CollectionService:GetTagged("Rail") do
		local rail = item :: BasePart
		local from = if ride.Direction > 0 then rail.Position.Z - PLAN.FromZ else PLAN.ToZ - rail.Position.Z
		if onItsTrack(rail, ride) and from / span <= share * 1.1 and rail.Material ~= Enum.Material.Neon then
			rail.Color, rail.Material = flag, Enum.Material.Neon
		end
	end
	local on = now * BLINKS % 1 < 0.5
	for _, item in CollectionService:GetTagged("ExpressLamp") do
		local lamp = item :: BasePart
		if onItsTrack(lamp, ride) then
			lamp.Color = Paint.color(if on then "Flag" else "Flag--")
			lamp.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
end

local function count(ride: Clockwork.Ride)
	local second = math.ceil(ride.Until)
	if second == lastSecond then
		return
	end
	lastSecond = second
	for _, sign in CollectionService:GetTagged("ExpressSeconds") do
		local label = sign:FindFirstChildWhichIsA("TextLabel", true)
		if label then
			local left = math.ceil(Clockwork.expressUntil(ride, (sign :: BasePart).Position.X))
			label.Text = if left == 0 then "NOW" else tostring(left)
		end
	end
end

local function step()
	local now = workspace:GetServerTimeNow()
	local ride = Clockwork.express(now)
	light(ride, now)
	count(ride)
	if not ride.Running then
		if shown then
			shown = false
			tram:PivotTo(AWAY)
			rails:Stop()
		end
		return
	end
	if not shown then
		shown = true
		rails.SoundGroup = SoundService:FindFirstChild("World") :: SoundGroup?
		rails:Play()
	end
	local at = Vector3.new(ride.X, 0, ride.Z)
	-- It runs towards its own -z, and shakes a little on the rails.
	local sway = math.sin(now * 23) * 0.004
	tram:PivotTo(CFrame.lookAlong(at, Vector3.new(0, 0, ride.Direction)) * CFrame.Angles(0, 0, sway))
	local eye = workspace.CurrentCamera.CFrame.Position
	if now - rumbled > RUMBLE_EVERY and (eye - at).Magnitude < HEARD then
		rumbled = now
		Sounds.play("Rumble", at)
		Camera.shake("Light", at, false)
	end
end

local function whine(): Sound
	local sound = Instance.new("Sound")
	sound.Name = "Rails"
	sound.SoundId = `rbxassetid://{MapSounds.Rails.Id}`
	sound.Volume = MapSounds.Rails.Volume
	sound.RollOffMaxDistance = MapSounds.Rails.Range
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.Looped = true
	return sound
end

return {
	start = function()
		tram = Tram.build()
		rails = whine()
		rails.Parent = tram:FindFirstChild("Roof")
		tram:PivotTo(AWAY)
		tram.Parent = workspace
		RunService.PreSimulation:Connect(step)
	end,
}
