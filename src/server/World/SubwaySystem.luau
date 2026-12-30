--!strict
--[[
	SubwaySystem: who is on the train, and who is under it. Owner: MAP. docs/v3/MAP.md, section 10.

	Where the train is comes from Core/Clockwork; every client draws it from the same function. Its riders don't travel. When
	the doors are shut, everybody inside is shifted into a carriage that stands still and looks the same, and their clients draw
	the tunnel going by; when the train has stopped, they are shifted back into it. So a fight, a fall, a grab or a bad line on
	board is the same as anywhere else, and nobody can be left behind, squeezed or carried away.
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Carriage = require("@game/ReplicatedStorage/Shared/MapKit/Carriage")
local Clockwork = require("@game/ReplicatedStorage/Shared/Core/Clockwork")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Grabs = require("../Fight/Grabs")
local Place = require("./Place")
local RunOver = require("./RunOver")
local Scenes = require("../Fight/Scenes")
local Underground = require("@game/ReplicatedStorage/Shared/Core/Underground")

type Fighter = FightTypes.Fighter
type Train = Clockwork.Train

local PLAN = Config.Place.Subway
local FLOOR, LINE, TIME = PLAN.Floor, PLAN.Line, PLAN.Timetable
local RUN_OVER = { Source = "Subway", Damage = PLAN.Damage, Launch = PLAN.Launch }
local FEET = 3
local ARRIVES = 1 -- seconds a shift may take to come back from the player's client
local LEFT_BEHIND = 4.4 -- studs: when the train has gone from under somebody, they stand on the bed
local FROM_WALL = 1.4 -- studs: a body in the door when it shuts is taken in
local SLOW = 5 -- studs per second at which it only nudges

local CARRIAGE = Vector3.new(PLAN.Carriage[1], FLOOR, PLAN.Carriage[2])
local docks: { Vector3 } = {}
for index, station in PLAN.Stations do
	docks[index] = Vector3.new(station.X, FLOOR, LINE.Z)
end

type Hull = { Solid: { BasePart }, Doors: { BasePart }, There: boolean?, Open: boolean? }
local hulls: { [string]: Hull } = {}

local shifted: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any -- until when their client may still be at it
-- Who was aboard at which station when the doors shut. A cutscene holds its fighters where they are, and a very bad line takes
-- its time: whoever is still found there follows.
local missed: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any

------------------------------------------------------------------------------------------------
-- The hulls
------------------------------------------------------------------------------------------------

local function gather()
	for _, model in CollectionService:GetTagged("SubwayHull") do
		local hull: Hull = { Solid = {}, Doors = {} }
		local index = tonumber((string.match(model.Name, "^Dock(%d)$")))
		local platforms = if index then PLAN.Stations[index].Platforms else {}
		for _, item in model:GetChildren() do
			local part = item :: BasePart
			local opens = part.Name == "Door" and table.find(platforms, part:GetAttribute("Side") :: number)
			table.insert(if opens then hull.Doors else hull.Solid, part)
		end
		hulls[model.Name] = hull
	end
end

local function solid(parts: { BasePart }, on: boolean)
	for _, part in parts do
		part.CanCollide, part.CanQuery = on, on
	end
end

local function moveHulls(train: Train)
	for index in docks do
		local hull = hulls[`Dock{index}`]
		local there = train.Stands and train.Station == index
		local open = there and train.Doors > 0.3
		if hull.There ~= there then
			hull.There = there
			solid(hull.Solid, there)
		end
		local shut = there and not open
		if hull.Open ~= shut then
			hull.Open = shut
			solid(hull.Doors, shut)
		end
	end
end

------------------------------------------------------------------------------------------------
-- The people
------------------------------------------------------------------------------------------------

-- From one train into its twin. Whoever stands in a door is taken in.
local function shift(fighter: Fighter, from: Vector3, to: Vector3)
	local own = fighter.Root.Position - from
	local wide = PLAN.Train.Width / 2 - PLAN.Train.Wall - FROM_WALL
	local long = PLAN.Train.Length / 2 - PLAN.Train.Wall - FROM_WALL
	local high = math.clamp(own.Y, FEET, PLAN.Train.Room - FEET) -- somebody lay on the bed or stood on the roof
	local into = Vector3.new(math.clamp(own.X, -long, long), high, math.clamp(own.Z, -wide, wide))
	shifted[fighter] = os.clock() + ARRIVES
	Fighters.shift(fighter, to - from + into - own)
end

local function isTravelling(fighter: Fighter): boolean
	local till = shifted[fighter]
	return till ~= nil and os.clock() < till
end

-- Under the train that has just stopped: up to the platform with them.
local function clear(fighter: Fighter, dock: Vector3, platforms: { number })
	local own = fighter.Root.Position - dock
	local under = math.abs(own.X) < PLAN.Train.Length / 2 + 1
		and math.abs(own.Z) < LINE.HalfWidth
		and own.Y < FEET - 1.2
	if under and own.Y > LINE.Bed - FLOOR - 2 then
		local side = if table.find(platforms, math.sign(own.Z)) then math.sign(own.Z) else platforms[1]
		local at = Vector3.new(fighter.Root.Position.X, FLOOR, LINE.Z + side * (LINE.HalfWidth + 4))
		Fighters.place(fighter, Place.freeSpot(CFrame.new(at) * fighter.Root.CFrame.Rotation))
	end
end

local function runOver(fighter: Fighter, train: Train)
	local at = fighter.Root.Position
	local onTrack = Underground.onTrack(at - Vector3.new(0, FEET, 0), 0)
	local own = at - Vector3.new(train.X, FLOOR, LINE.Z)
	local wide = PLAN.Train.Width / 2 - (if onTrack then 0 else 0.8)
	local inWay = math.abs(own.X) < PLAN.Train.Length / 2 + 1
		and math.abs(own.Z) < wide
		and own.Y > LINE.Bed - FLOOR
		and own.Y < PLAN.Train.Height + FEET
	if not inWay or math.abs(train.Speed) < SLOW then
		return
	end
	local ahead = Vector3.new(math.sign(train.Speed), 0, 0)
	local room = Underground.at(at)
	if room and room.Kind == "Station" then
		local platforms = PLAN.Stations[room.Station :: number].Platforms
		local side = if table.find(platforms, math.sign(own.Z)) then math.sign(own.Z) else platforms[1]
		RunOver.hit(fighter, RUN_OVER, train.Leg, ahead * 0.5 + Vector3.new(0, 0, side))
	else
		RunOver.hit(fighter, RUN_OVER, train.Leg, ahead + Vector3.new(0, 0, own.Z * 0.04))
	end
end

local function look(fighter: Fighter, train: Train, boarding: boolean)
	local at = fighter.Root.Position
	local dock = docks[train.Station]
	if Scenes.isLocked(fighter) then
		if train.Stands and not boarding and Carriage.holds(dock, at) then
			missed[fighter] = train.Station
		end
		return
	elseif isTravelling(fighter) or Grabs.isHeld(fighter) then
		return -- whoever is held goes along with their holder
	elseif boarding then
		missed[fighter] = nil
		if Carriage.holds(CARRIAGE, at) then
			shift(fighter, CARRIAGE, dock)
		else
			clear(fighter, dock, PLAN.Stations[train.Station].Platforms)
		end
		return
	end
	local from = if train.Stands then dock else nil
	local late = missed[fighter]
	if late then
		missed[fighter] = nil
		from = docks[late]
	end
	if from and Carriage.holds(from, at, if late then LEFT_BEHIND else 0) then
		missed[fighter] = train.Stands and train.Station or late
		shift(fighter, from, CARRIAGE)
	elseif not train.Stands then
		runOver(fighter, train)
	end
end

return {
	Needs = { "PlaceSystem" },
	start = function()
		if Config.Place.Empty then
			return
		end
		gather()
		RunService.Heartbeat:Connect(function()
			local train = Clockwork.subway(workspace:GetServerTimeNow())
			moveHulls(train)
			-- From stopping until the doors shut again.
			local boarding = train.Stands and train.Until > TIME.CloseBefore
			for _, fighter in Fighters.all() do
				if fighter.Arena == "Town" and fighter.Root.Position.Y < 0 then
					look(fighter, train, boarding)
				end
			end
		end)
	end,
}
