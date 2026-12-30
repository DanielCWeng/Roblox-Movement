--!strict
--[[
	RescueSystem: whoever is off the map after all: under the table, or outside the wall nobody sees. A player is knocked out
	after half a second there and comes back like after any K.O.; whoever pushed them gets it. A dummy or partner is put back. Owner: MAP.
	Under the table there are rooms (Core/Underground): whoever slips through a wall of one comes back into it.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Health = require("../Fight/Health")
local Place = require("./Place")
local Scenes = require("../Fight/Scenes")
local Underground = require("@game/ReplicatedStorage/Shared/Core/Underground")

type Fighter = FightTypes.Fighter

local TABLE, RULES = Config.Place.Table, Config.Place.Rescue
local OUTSIDE = TABLE.HalfSize + TABLE.RimWidth + RULES.OutsideStuds

local astray: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any -- since when they are in no room

local gone: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any -- since when they are off the map

-- Not at the first sight of it: whoever comes home from a domain is in town already, while their own client still says that
-- they stand in its room far outside.
local function lost(fighter: Fighter): boolean
	local since = gone[fighter] or os.clock()
	gone[fighter] = since
	return os.clock() - since >= RULES.GoneSeconds
end

-- The floor of the room beside this point, if there is one near, however deep somebody has fallen.
local function roomBeside(at: Vector3): Vector3?
	local _, inside = Underground.wayBack(at, RULES.FromWall)
	local away = (inside - at) * Vector3.new(1, 0, 1)
	return if away.Magnitude < RULES.RoomWithin then inside else nil
end

local function knockOut(fighter: Fighter, at: Vector3)
	if fighter.Player then
		Fighters.endProtection(fighter)
		Health.take(fighter, math.huge, "OffTheMap", true)
		Health.fall(fighter, nil, "OffTheMap")
	else
		Fighters.place(fighter, Place.freeSpot(CFrame.new(at.X, 0, at.Z)))
	end
end

local function look(fighter: Fighter)
	local at = fighter.Root.Position
	if fighter.Arena ~= "Town" or fighter.State.dead or Scenes.isLocked(fighter) then
		astray[fighter], gone[fighter] = nil, nil
	elseif math.abs(at.X) > OUTSIDE or math.abs(at.Z) > OUTSIDE then
		if lost(fighter) then
			knockOut(fighter, at)
		end
	elseif at.Y > -TABLE.Depth or Underground.at(at, RULES.Slack) then
		astray[fighter], gone[fighter] = nil, nil
	else
		local room = roomBeside(at)
		local since = astray[fighter] or os.clock()
		astray[fighter] = since
		if room and os.clock() - since >= RULES.AstraySeconds then
			astray[fighter] = nil
			Fighters.place(fighter, Place.freeSpot(CFrame.new(room)))
		elseif not room and at.Y < TABLE.FallY and lost(fighter) then
			knockOut(fighter, at)
		end
	end
end

return {
	Needs = { "PlaceSystem", "FightSystem" },
	start = function()
		while true do
			task.wait(RULES.EverySeconds)
			for _, fighter in table.clone(Fighters.all()) do
				look(fighter)
			end
		end
	end,
}
