--!strict
--[[
	RescueSystem: whoever is off the map after all: under the table, or outside the wall nobody sees. A player is knocked out
	at once and comes back like after any K.O.; whoever pushed them gets it. A dummy or partner is put back. Owner: MAP.
	Under the table there are rooms (Core/Underground), where one may be; whoever gets out of one of them through a wall or a
	floor can't help it and is put back into it.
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

local function isOff(at: Vector3): boolean
	if math.abs(at.X) > OUTSIDE or math.abs(at.Z) > OUTSIDE then
		return true
	end
	return at.Y < TABLE.FallY and Underground.at(at, RULES.Slack) == nil
end

-- The place in the room beside this point, if there is one so near.
local function backInside(at: Vector3): Vector3?
	local _, inside = Underground.wayBack(at, RULES.FromWall)
	return if ((inside - at) * Vector3.new(1, 0, 1)).Magnitude < RULES.RoomWithin then inside else nil
end

local function rescue(fighter: Fighter)
	local at = fighter.Root.Position
	local inside = if at.Y < TABLE.FallY then backInside(at) else nil
	if inside then
		Fighters.place(fighter, Place.freeSpot(CFrame.new(inside)))
	elseif fighter.Player then
		Fighters.endProtection(fighter)
		Health.take(fighter, math.huge, "OffTheMap", true)
		Health.fall(fighter, nil, "OffTheMap")
	else
		Fighters.place(fighter, Place.freeSpot(CFrame.new(at.X, 0, at.Z)))
	end
end

return {
	Needs = { "PlaceSystem", "FightSystem" },
	start = function()
		while true do
			task.wait(RULES.EverySeconds)
			for _, fighter in table.clone(Fighters.all()) do
				local at = fighter.Root.Position
				if
					fighter.Arena == "Town"
					and not fighter.State.dead
					and not Scenes.isLocked(fighter)
					and isOff(at)
				then
					rescue(fighter)
				end
			end
		end
	end,
}
