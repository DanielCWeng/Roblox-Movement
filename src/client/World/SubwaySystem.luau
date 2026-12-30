--!strict
--[[
	SubwaySystem: draws the train of the Bishop Line where the clock says it is, for its riders the line that goes by, and
	what announces it: lamps, clocks, hum, bell. Owner: MAP. Who rides is decided by the server's system of the same name.
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Bodies = require("../Bodies")
local Camera = require("../View/Camera")
local Carriage = require("@game/ReplicatedStorage/Shared/MapKit/Carriage")
local Clockwork = require("@game/ReplicatedStorage/Shared/Core/Clockwork")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local MapSounds = require("./MapSounds")
local MapVoice = require("./MapVoice")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Passing = require("./Passing")
local SubwayCar = require("./SubwayCar")

type Train = Clockwork.Train

local PLAN = Config.Place.Subway
local TRAIN, LINE, TIME = PLAN.Train, PLAN.Line, PLAN.Timetable
local CARRIAGE = Vector3.new(PLAN.Carriage[1], PLAN.Floor, PLAN.Carriage[2])
local FROM_WALL = 1.2 -- studs between the camera and the walls of the train
local ROOM = Vector3.new(TRAIN.Length / 2 - FROM_WALL, TRAIN.Room / 2 - 0.5, TRAIN.Width / 2 - FROM_WALL)
local TOP_SPEED = math.abs(PLAN.Stations[2].X - PLAN.Stations[1].X) / (TIME.RideSeconds - TIME.RampSeconds)
local BLINKS = 2.5 -- per second
local BELLS = 2
local JOLT_EVERY = 0.62

local car: SubwayCar.Car
local hum: Sound
local lastSecond = -1
local heard = "" -- the last bell or door we have played
local jolted = 0
local wasLit = false

local function signals(train: Train, now: number)
	local lit = train.Warning
	if not lit and not wasLit then
		return
	end
	wasLit = lit
	local on = lit and now * BLINKS % 1 < 0.6
	for _, item in CollectionService:GetTagged("SubwaySignal") do
		(item :: BasePart).Color = Paint.color(if on then "Flag" elseif lit then "Flag--" else "Mint")
	end
end

-- The clocks on the platforms: seconds to the next train, and what it is about to do.
local function clocks(train: Train, now: number)
	local second = math.floor(now)
	if second == lastSecond then
		return
	end
	lastSecond = second
	for _, item in CollectionService:GetTagged("SubwayClock") do
		local index = item:GetAttribute("Station") :: number
		local other = PLAN.Stations[3 - index].Name
		local wait = math.ceil(Clockwork.nextTrain(now, index))
		local here = train.Stands and train.Station == index
		local time = if here then math.ceil(train.Until) else wait
		local words = if here
			then `leaves for\n{other}`
			elseif train.Warning and train.Station == index then "stand back,\nit won't"
			else `next train to\n{other}`
		for _, label in item:GetDescendants() do
			if label:IsA("TextLabel") then
				label.Text = if label.Name == "Time" then string.format("%d:%02d", time // 60, time % 60) else words
			end
		end
	end
end

-- Each once: the bell before it comes, the doors.
local function announce(train: Train, at: Vector3)
	local what = if train.Warning
		then "Bell"
		elseif train.Stands and train.Until < TIME.CloseBefore + 0.7 then "Shut"
		elseif train.Stands and train.Until < TIME.StandSeconds - TIME.OpenAfter then "Open"
		else ""
	local key = `{train.Leg} {what}`
	if what == "" or key == heard then
		return
	end
	heard = key
	if what == "Bell" then
		local station = Vector3.new(PLAN.Stations[train.Station].X, PLAN.Floor + 8, LINE.Z)
		for i = 0, BELLS - 1 do
			task.delay(i * 0.8, MapVoice.once, "SubwayBell", station)
		end
	else
		MapVoice.once("SubwayDoors", at + Vector3.new(0, 5, 0), 1, if what == "Open" then 1.1 else 0.9)
	end
end

local function sing(train: Train, at: Vector3, riding: boolean)
	local share = math.abs(train.Speed) / TOP_SPEED
	hum.Volume = MapSounds.Subway.Volume * math.sqrt(share)
	hum.PlaybackSpeed = 0.55 + share * 0.35
	if share > 0.02 and not hum.IsPlaying then
		hum.SoundGroup = SoundService:FindFirstChild("World") :: SoundGroup?
		hum:Play()
	elseif share <= 0.02 and hum.IsPlaying then
		hum:Stop()
	end
	local now = os.clock()
	if share > 0.3 and now - jolted > JOLT_EVERY / share then
		jolted = now
		local eye = workspace.CurrentCamera.CFrame.Position
		if riding or (eye - at).Magnitude < 60 then
			Camera.shake("Tiny", at, riding)
		end
	end
end

local function step()
	local now = workspace:GetServerTimeNow()
	local train = Clockwork.subway(now)
	local real = Vector3.new(train.X, PLAN.Floor, LINE.Z)
	local body = Bodies.mine()
	local where = if body then body.Root.Position else workspace.CurrentCamera.CFrame.Position
	local under = where.Y < -2
	local riding = under and Carriage.holds(CARRIAGE, where)
	local onRoof = where.Y > PLAN.Floor + TRAIN.Room
	local aboard = riding or (under and not onRoof and train.Stands and Carriage.holds(real, where))

	local at = if riding then CARRIAGE else real
	-- Nobody on the table can see it.
	car.Model.Parent = if workspace.CurrentCamera.CFrame.Position.Y < -Config.Place.Table.Depth then workspace else nil
	local platforms = PLAN.Stations[train.Station].Platforms
	local function open(side: number): number
		return if not riding and table.find(platforms, side) then train.Doors else 0
	end
	car.Place(at, open(-1), open(1))
	car.Lead(if train.Stands then PLAN.Stations[3 - train.Station].X - train.X else train.Speed)
	car.Solid(riding or train.Stands)
	car.Inside(aboard)
	Camera.within(if aboard then CFrame.new(at + Vector3.new(0, TRAIN.Room / 2, 0)) else nil, ROOM)

	if aboard then
		Passing.prepare(riding)
	else
		Passing.forget()
	end
	if riding then
		Passing.show(train.X)
	else
		Passing.hide()
	end
	signals(train, now)
	clocks(train, now)
	if under then
		announce(train, at)
	end
	if car.Model.Parent then
		sing(train, at, riding)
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
		hum.Parent = car.Model:FindFirstChildWhichIsA("BasePart")
		car.Model.Parent = workspace
		RunService.PreSimulation:Connect(step)
	end,
}
