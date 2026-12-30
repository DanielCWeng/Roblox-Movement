--!strict
-- Ground: is there floor under it, how far down, and does it rise or fall? Owner: CORE_FEEL. Bodies themselves never count as floor.

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")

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
	local floor = Ground.under(root.Position)
	if not floor then
		return math.huge
	end
	return root.Position.Y - floor.Y - fighter.Humanoid.HipHeight - root.Size.Y / 2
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
