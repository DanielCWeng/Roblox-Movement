--!strict
--[[
	Facing: the only owner of where the local body points. Owner: CORE_FEEL. AutoRotate is always off.
	The rules and the full table for shift lock on and off are in docs/v3/FEEL.md.
]]

local ClientTypes = require("../ClientTypes")
local Types = require("@game/ReplicatedStorage/Shared/Types")

local Facing = {}

-- What the body does by itself: "Camera" with the lock on, "Travel" with it off. Moves put a rule on top.
function Facing.push(_reason: string, _rule: Types.FacingRule, _target: ClientTypes.Body?) end

function Facing.pop(_reason: string) end

-- Where an attack goes now: the camera, or with the lock off the best enemy near the stick or the camera.
function Facing.attackDirection(_range: number?): (Vector3, ClientTypes.Body?)
	return Vector3.new(0, 0, -1), nil
end

return Facing
