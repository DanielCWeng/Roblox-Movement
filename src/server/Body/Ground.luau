--!strict
-- Ground: is there floor under it, how far down, and does it rise or fall? Bodies themselves never count as floor.

local Clockwork = require("@game/ReplicatedStorage/Shared/Core/Clockwork")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")

local LATE = 1.5 -- studs that a body on a rising weight may be behind it: it gets here later than the clock says

local Ground = {}

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.RespectCanCollide = true

-- The point on the floor straight below, or nil if there is none within reach.
function Ground.under(position: Vector3, reach: number?): Vector3?
	params.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	local hit = workspace:Raycast(position, Vector3.new(0, -(reach or 200), 0), params)
	return hit and hit.Position
end

-- Studs from the feet to the floor; math.huge without a floor.
function Ground.height(fighter: FightTypes.Fighter): number
	local root = fighter.Root
	local feet = root.Position.Y - fighter.Humanoid.HipHeight - root.Size.Y / 2
	local floor = Ground.under(root.Position)
	-- The weights in the tower are moved by the clients alone; here we know where they are by the clock.
	local weight = Clockwork.weightAt(workspace:GetServerTimeNow(), root.Position.X, root.Position.Z)
	if weight and feet > weight - LATE then
		return math.max(0, feet - weight)
	end
	return if floor then feet - floor.Y else math.huge
end

function Ground.isAirborne(fighter: FightTypes.Fighter): boolean
	return Ground.height(fighter) > Config.Feel.M1.GroundProbeStuds
end

-- Studs per second upwards. A player's body arrives a moment after their button, so by now it falls faster than we see.
function Ground.rise(fighter: FightTypes.Fighter): number
	local seen = fighter.Root.AssemblyLinearVelocity.Y
	return if fighter.Player and Ground.isAirborne(fighter)
		then seen - workspace.Gravity * Config.Feel.Network.BodyDelaySeconds
		else seen
end

return Ground
