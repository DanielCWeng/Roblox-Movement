--!strict
--[[
	RescueSystem: whoever is off the map after all: under the table, or outside the wall nobody sees. A player is knocked out
	at once and comes back like after any K.O.; whoever pushed them gets it. A dummy or partner is put back. Owner: MAP.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Health = require("../Fight/Health")
local Place = require("./Place")
local Scenes = require("../Fight/Scenes")

local TABLE, DRAWER, RULES = Config.Place.Table, Config.Place.Drawer, Config.Place.Rescue
local OUTSIDE = TABLE.HalfSize + TABLE.RimWidth + RULES.OutsideStuds

-- The secret room is under the table, and one may be there.
local function inDrawer(at: Vector3): boolean
	local middle, size, slack = DRAWER.At, DRAWER.Size, RULES.DrawerSlack
	return math.abs(at.X - middle[1]) < size[1] / 2 + slack
		and math.abs(at.Z - middle[3]) < size[3] / 2 + slack
		and at.Y > middle[2] - slack
end

local function isOff(at: Vector3): boolean
	if math.abs(at.X) > OUTSIDE or math.abs(at.Z) > OUTSIDE then
		return true
	end
	return at.Y < TABLE.FallY and not inDrawer(at)
end

return {
	Needs = { "PlaceSystem", "FightSystem" },
	start = function()
		while true do
			task.wait(RULES.EverySeconds)
			for _, fighter in table.clone(Fighters.all()) do
				local at = fighter.Root.Position
				if fighter.Arena ~= "Town" or fighter.State.dead or Scenes.isLocked(fighter) or not isOff(at) then
					continue
				elseif fighter.Player then
					Fighters.endProtection(fighter)
					Health.take(fighter, math.huge, "OffTheMap", true)
					Health.fall(fighter, nil, "OffTheMap")
				else
					Fighters.place(fighter, Place.freeSpot(CFrame.new(at.X, 0, at.Z)))
				end
			end
		end
	end,
}
