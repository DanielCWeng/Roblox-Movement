--!strict
-- Blows: what the hits of a fight do to the map: things, walls, floor. Owner: MAP. Other lanes reach it through Place.

local Bites = require("./Bites")
local Breaks = require("./Breaks")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Craters = require("./Craters")
local FightTypes = require("../Fight/FightTypes")
local Shapes = require("@game/ReplicatedStorage/Shared/Core/Shapes")
local Types = require("@game/ReplicatedStorage/Shared/Types")

local NEAR = 6 -- studs: a blow farther than this from whoever dealt it is seen from its own middle
local CRATER_AHEAD = 7 -- studs: the most a crater lies in front of whoever struck

local Blows = {}

-- How hard the map takes a hit of this fighter: 1, or 2 if it is big or awakened. The power of breakAt and breakIn.
function Blows.powerOf(by: FightTypes.Fighter, hit: Types.Hit?): number
	local big = Config.Place.Walls.BigSkill
	if by.Model:GetAttribute("Awake") then
		return 2
	elseif not hit then
		return 1
	end
	return if hit.Damage >= big.Damage or (hit.Launch and hit.Launch.Distance >= big.Launch) then 2 else 1
end

local function smashNear(at: Vector3, radius: number, power: number, by: FightTypes.Fighter?)
	local found = Breaks.near(at, radius, power)
	if #found > 0 then
		Breaks.smash(found, if by then by.Root.Position else at, power, by)
	end
end

--[[
	Breaks what can break within the radius, and bites into walls. power: see powerOf; 3 is a domain.
	by gets the credit; walls that stand between them and the place protect what is behind.
]]
function Blows.breakAt(at: Vector3, radius: number, power: number, by: FightTypes.Fighter?)
	local eye = if by and (by.Root.Position - at).Magnitude < radius + NEAR then by.Root.Position else at
	smashNear(at, radius, math.min(power, 2), by)
	Breaks.strike(Bites.ball(eye, at, radius, power), eye, power, by)
	if power > 1 then
		Craters.add(at, power)
	end
end

-- The same for the shape of a move, placed at `at`.
function Blows.breakIn(at: CFrame, shape: Types.Shape, power: number, by: FightTypes.Fighter)
	local reach = Shapes.reach(shape)
	local middle = at.Position + at.LookVector * reach / 2
	smashNear(middle, reach / 2 + 1, power, by)
	Breaks.strike(Bites.shape(by.Root.Position, at, shape, power), by.Root.Position, power, by)
	if power > 1 then
		Craters.add(at.Position + at.LookVector * math.min(reach / 2, CRATER_AHEAD), power)
	end
end

return Blows
