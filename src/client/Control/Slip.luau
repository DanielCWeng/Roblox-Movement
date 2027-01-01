--!strict
--[[
	Slip: nobody runs into an edge with one shoulder and stands there. Whoever runs against something and has room right
	beside it is moved over as far as it takes and runs on: past the post, through the doorway, along the corner.
	It only ever adds steps to the side, and walls stop those like any others. Numbers: Config.Feel.Slip.
]]

local Clearance = require("./Clearance")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")

local Rules = Config.Feel.Slip
local STEP = 0.25 -- studs between two places that are looked at

local Slip = {}

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true

-- Studs to this side until the body fits past what is ahead; nil if it doesn't within reach.
local function room(feet: Vector3, ahead: Vector3, side: Vector3): number?
	for studs = STEP, Rules.Reach, STEP do
		if not Clearance.open(feet, side * (studs + Rules.Shoulder), rays) then
			return nil
		elseif Clearance.past(feet + side * studs, ahead * Rules.Ahead, rays) then
			return studs
		end
	end
	return nil
end

-- What to add to the walking speed. wish: where the stick points, in the world; speed: what the body does.
function Slip.aside(body: ClientTypes.Body, wish: Vector3, speed: Vector3): Vector3
	if speed:Dot(wish.Unit) > Rules.StoppedSpeed then
		return Vector3.zero
	end
	rays.FilterDescendantsInstances = { body.Model.Parent :: Instance }
	local ahead = wish.Unit
	local feet = body.Root.Position - Vector3.new(0, body.Humanoid.HipHeight + body.Root.Size.Y / 2, 0)
	if Clearance.past(feet, ahead * Rules.Ahead, rays) then
		return Vector3.zero -- only just setting off
	end
	local left = Vector3.new(ahead.Z, 0, -ahead.X)
	local toLeft, toRight = room(feet, ahead, left), room(feet, ahead, -left)
	if not toLeft and not toRight then
		return Vector3.zero
	end
	return left * (if (toLeft or math.huge) <= (toRight or math.huge) then Rules.Speed else -Rules.Speed)
end

return Slip
