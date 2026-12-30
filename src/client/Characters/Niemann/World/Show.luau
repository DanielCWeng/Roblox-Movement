--!strict
--[[
	Show: his stage in the stars as one thing: floor, seats, results board, round lamps, coaster, spotlights and the sky. It
	reads the lamps from him and keeps everything moving; the server's cues and the scenes tell it the rest.
]]

local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Crowd = require("./Crowd")
local Floor = require("./Floor")
local Lamps = require("./Lamps")
local Quality = require("../../../Fx/Quality")
local Results = require("./Results")
local Ride = require("./Ride")
local RunService = game:GetService("RunService")
local Sky = require("./Sky")
local Spots = require("./Spots")

export type Show = {
	Center: CFrame,
	Floor: Floor.Floor,
	Crowd: Crowd.Crowd,
	Results: Results.Results,
	Ride: Ride.Ride,
	Sky: Sky.Sky,
	Spots: Spots.Spots?,
	Lit: number,
	Loud: number, -- how excited the seats are; dies down by itself
	Held: boolean, -- a scene has the lamps and the spotlights
	Gone: boolean,
}

local MANY = 26 -- parts per frame while building
local STEP = 0.16 -- seconds between two pictures of the running light
local BLINK = 0.5
local CALMS = 0.8 -- how much of the excitement is lost per second
local FOLLOW = 0.12 -- how fast the spotlight goes over to somebody else
local FAR_ABOVE = 30

local Show = {}

local all: { [Instance]: Show } = {}

local function healthOf(body: ClientTypes.Body): number
	return body.Humanoid.Health / math.max(1, body.Humanoid.MaxHealth)
end

-- Whoever has most of their health left. The owner of the show, if it is a tie: he reads the rules that way.
local function leader(show: Show): Vector3?
	local best: ClientTypes.Body?, most = nil, 0
	for _, body in Bodies.all() do
		if (body.Root.Position - show.Center.Position).Magnitude < 90 and body.Model.Parent then
			local health = healthOf(body) + (if body.Model:GetAttribute("ShowLamps") then 0.02 else 0)
			if health > most then
				best, most = body, health
			end
		end
	end
	if not best then
		return nil
	end
	local at = best.Root.Position
	return if at.Y - show.Center.Y < FAR_ABOVE then Vector3.new(at.X, show.Center.Y, at.Z) else nil
end

local function step(show: Show, now: number, delta: number)
	show.Loud = math.max(0, show.Loud - CALMS * delta)
	Ride.step(show.Ride)
	Crowd.move(show.Crowd, now, show.Loud)
	if show.Held then
		return
	end
	local shows = Lamps.read(show.Center.Position)
	if shows then
		Lamps.show(show.Results.Lamps, shows, now % BLINK < BLINK * 0.6)
	end
	local count = math.floor(now / STEP)
	if count ~= math.floor((now - delta) / STEP) then
		Floor.run(show.Floor, count)
		Results.run(show.Results, count)
		if count % 9 == 0 then
			Crowd.flash(show.Crowd, 1)
		end
	end
	local spots = show.Spots
	if spots then
		local goal = leader(show)
		local on = spots.On
		Spots.point(spots, if goal and on then on:Lerp(goal, 1 - (1 - FOLLOW) ^ (delta * 60)) else goal)
	end
end

-- side: nil for the whole stage, 1 or -1 for the half behind +z or -z.
function Show.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid, side: number?): Show
	local made = 0
	local function rest(parts: number)
		made += parts
		if made >= MANY then
			made = 0
			task.wait()
		end
	end
	local simple = Quality.limits().Detail < 0.6
	local show: Show = {
		Center = center,
		Floor = Floor.new(folder, center, simple, side, rest),
		Results = Results.new(folder, center, simple, side, rest),
		Ride = Ride.new(folder, center, simple, side, rest),
		Sky = Sky.new(folder, center, simple, side, rest),
		Crowd = Crowd.new(folder, center, simple, side, rest),
		Spots = if side then nil else Spots.new(folder, center),
		Lit = 1,
		Loud = 0,
		Held = false,
		Gone = false,
	}
	all[folder] = show
	local link = RunService.Heartbeat:Connect(function(delta)
		if not show.Gone then
			step(show, os.clock(), delta)
		end
	end)
	maid:Add(function()
		link:Disconnect()
		if all[folder] == show then
			all[folder] = nil
		end
	end)
	return show
end

function Show.of(folder: Instance): Show?
	return all[folder]
end

-- The one this place in the world is part of.
function Show.at(place: Vector3): Show?
	for _, show in all do
		if (show.Center.Position - place).Magnitude < 90 then
			return show
		end
	end
	return nil
end

-- All the lights, 0 to 1. The stars stay.
function Show.light(show: Show, share: number)
	if show.Lit ~= share then
		show.Lit = share
		Floor.light(show.Floor, share)
		Results.light(show.Results, share)
		Ride.glow(show.Ride, if share < 0.5 then math.huge else nil)
	end
end

-- A scene takes over: the lamps, the spotlights and the car do only what it says until it gives them back.
function Show.hold(show: Show)
	show.Held = true
	show.Ride.Held = true
end

function Show.release(show: Show)
	show.Held = false
	show.Ride.Held = false
	Show.light(show, 1)
	Results.light(show.Results, 1)
	Ride.glow(show.Ride)
end

function Show.cheer(show: Show, loud: number, flashes: number?)
	show.Loud = math.max(show.Loud, loud)
	if flashes then
		Crowd.flash(show.Crowd, flashes)
	end
end

-- seconds: how long ago it came apart.
function Show.fall(show: Show, seconds: number)
	show.Gone = true
	Floor.fall(show.Floor, seconds)
	Ride.fall(show.Ride, seconds)
	Crowd.fall(show.Crowd, seconds)
	Results.move(show.Results, CFrame.new(0, -60 * seconds * seconds, 0))
	if show.Spots then
		Spots.point(show.Spots, nil)
	end
end

-- Half of a clash: only what lies on its own side of the seam. When the seam comes close his board begins to sink.
function Show.cut(show: Show, side: number, seam: number)
	Floor.cut(show.Floor, side, seam)
	Ride.cut(show.Ride, side, seam)
	Sky.cut(show.Sky, side, seam)
	Crowd.cut(show.Crowd, side, seam)
	local lost = math.clamp((seam * side - 24) / 30, 0, 1)
	Results.move(show.Results, CFrame.new(0, -14 * lost, 0))
end

return Show
