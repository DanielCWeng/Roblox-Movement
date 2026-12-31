--!strict
--[[
	AmbienceSystem: what a place sounds like when nobody does anything, and dust in the light.
	docs/v3/MAP.md, section 2 names the sound of each district; the numbers are in MapSounds. Tells everybody else which
	district we are in: Events.RegionEntered.
]]

local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Bodies = require("../Bodies")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local Gloom = require("./Gloom")
local MapSounds = require("./MapSounds")
local MapVoice = require("./MapVoice")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Quality = require("../Fx/Quality")
local Regions = require("@game/ReplicatedStorage/Shared/Core/Regions")
local Speakers = require("../Sound/Speakers")
local Underground = require("@game/ReplicatedStorage/Shared/Core/Underground")

local LOOK_EVERY = 0.25
local FADE = TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local BORDER = 4 -- studs one has to be outside a district before it counts as left
local TOWN = Config.Place.Table.HalfSize + 60 -- farther out there is no town: duel boards, domains
local DUST_BOX = Vector3.new(70, 30, 70)

local TOWER = Config.Place.Districts.ClockTower.At
local DIAL = Vector3.new(TOWER[1], Config.Place.Tower.Roof - 8, TOWER[2])

local beds: { [string]: { Plan: MapSounds.Bed, Sound: Sound, Wanted: number } } = {}
local region = ""
local dust: Part
local motes: ParticleEmitter
local lastTick = 0

local function bed(name: string, plan: MapSounds.Bed)
	local sound = Instance.new("Sound")
	sound.Name = "Bed" .. name
	sound.SoundId = `rbxassetid://{plan.Id}`
	sound.Looped = true
	sound.Volume = 0
	sound.PlaybackSpeed = plan.Pitch or 1
	sound.SoundGroup = Speakers.group("World")
	sound.Parent = SoundService
	beds[name] = { Plan = plan, Sound = sound, Wanted = 0 }
end

local function listen(at: Vector3, inTown: boolean)
	local height = math.clamp((at.Y - MapSounds.LowAt) / (MapSounds.HighAt - MapSounds.LowAt), 0, 1)
	for _, one in beds do
		local plan = one.Plan
		local low = plan.In[region] or plan.Usual
		local wanted = if inTown then low + ((plan.High or low) - low) * height else 0
		if math.abs(wanted - one.Wanted) < 0.01 and (wanted > 0) == (one.Wanted > 0) then
			continue
		end
		one.Wanted = wanted
		if wanted > 0 and not one.Sound.IsPlaying then
			one.Sound:Play()
		end
		local fade = TweenService:Create(one.Sound, FADE, { Volume = wanted })
		fade.Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed and one.Wanted == 0 then
				one.Sound:Stop()
			end
		end)
		fade:Play()
	end
end

-- Dust that hangs in the evening light around the eye.
local function makeDust()
	dust = Instance.new("Part")
	dust.Name = "Dust"
	dust.Size = DUST_BOX
	dust.Transparency = 1
	dust.Anchored = true
	dust.CanCollide, dust.CanQuery, dust.CanTouch, dust.CastShadow = false, false, false, false
	motes = Instance.new("ParticleEmitter")
	motes.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	motes.Color = ColorSequence.new(Paint.color("Lamp"))
	motes.Shape = Enum.ParticleEmitterShape.Box
	motes.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	motes.Lifetime = NumberRange.new(6, 10)
	motes.Speed = NumberRange.new(0.2, 0.9)
	motes.SpreadAngle = Vector2.new(180, 180)
	motes.Drag = 0.2
	motes.Size = NumberSequence.new(0.09, 0.13)
	motes.LightEmission = 0.6
	motes.LightInfluence = 0.4
	motes.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.35),
		NumberSequenceKeypoint.new(0.7, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	motes.Rate = 0
	motes.Parent = dust
	dust.Parent = workspace
end

-- The clock of the tower: one tick a second, tock a little lower.
local function tick(now: number)
	local second = math.floor(now)
	if second ~= lastTick then
		lastTick = second
		MapVoice.once("Tick", DIAL, 1, if second % 2 == 0 then 1 else 0.86)
	end
end

local function echo(on: boolean)
	SoundService.AmbientReverb = if on then (Enum.ReverbType :: any)[MapSounds.Echo] else Enum.ReverbType.NoReverb
end

local function look()
	local camera = workspace.CurrentCamera
	local eye = camera.CFrame.Position
	local body = Bodies.mine()
	local at = if body then body.Root.Position else eye
	local inTown = math.abs(at.X) < TOWN and math.abs(at.Z) < TOWN and at.Y < 400
	if inTown then
		local now = if Underground.at(at, BORDER) then "Subway" else Regions.at(at.X, at.Z)
		if
			now == "Outside"
			and region ~= "Subway"
			and region ~= "Outside"
			and Regions.at(at.X, at.Z, BORDER) == region
		then
			now = region
		end
		if now ~= region then
			if (now == "Subway") ~= (region == "Subway") then
				echo(now == "Subway")
			end
			region = now
			Events.RegionEntered:Fire(now)
		end
	else
		if region == "Subway" then
			echo(false) -- into a domain or a duel, straight from down there
		end
		region = "" -- coming back counts as entering
	end
	Gloom.step(eye)
	listen(at, inTown)
	motes.Rate = if inTown and region ~= "ColdHall" then 14 * Quality.limits().Detail else 0
	dust.CFrame = CFrame.new(eye + camera.CFrame.LookVector * Vector3.new(24, 0, 24))
	if inTown and (eye - DIAL).Magnitude < MapSounds.Once.Tick.Range * 1.4 then
		tick(workspace:GetServerTimeNow())
	end
end

return {
	Needs = { "BodiesSystem" },
	start = function()
		for name, plan in MapSounds.Beds do
			bed(name, plan)
		end
		makeDust()
		local waited = 0
		RunService.Heartbeat:Connect(function(dt)
			waited += dt
			if waited >= LOOK_EVERY then
				waited = 0
				look()
			end
		end)
	end,
}
