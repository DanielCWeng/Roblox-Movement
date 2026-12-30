--!strict
--[[
	RescueSystem: whoever falls off the table after all is put back on it, without a K.O. Owner: MAP. Under the table there are
	rooms (Core/Underground); whoever gets out of one of them through a wall or a floor comes back into it.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fighters = require("../Fight/Fighters")
local FightTypes = require("../Fight/FightTypes")
local Place = require("./Place")
local Underground = require("@game/ReplicatedStorage/Shared/Core/Underground")

type Fighter = FightTypes.Fighter

local RULE = Config.Place.Rescue
local TABLE = Config.Place.Table

local lost: { [Fighter]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- in no room the last time we looked

-- Where somebody belongs who has fallen to this point: the room beside it, or the table above.
local function home(at: Vector3): CFrame
	local _, inside = Underground.wayBack(at, RULE.FromWall)
	local away = (inside - at) * Vector3.new(1, 0, 1)
	return Place.freeSpot(CFrame.new(if away.Magnitude < RULE.RoomWithin then inside else Vector3.new(at.X, 0, at.Z)))
end

return {
	Needs = { "PlaceSystem" },
	start = function()
		while true do
			task.wait(RULE.EverySeconds)
			for _, fighter in Fighters.all() do
				local at = fighter.Root.Position
				if fighter.Arena ~= "Town" then
					continue
				end
				local astray = at.Y < -TABLE.Depth and Underground.at(at, RULE.Slack) == nil
				if at.Y < TABLE.FallY or (astray and lost[fighter] == true) then
					Fighters.place(fighter, home(at))
					astray = false
				end
				lost[fighter] = astray
			end
		end
	end,
}
