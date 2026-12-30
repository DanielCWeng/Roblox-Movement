--!strict
--[[
	Company: helpers go where their owner goes. Whoever stays outside a domain hears nothing more about the owner's helpers, not
	even that they are gone, and would see them stand about for good. So a helper whose owner is out of reach isn't drawn until
	it moves again.
]]

local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")

local REACH = 260 -- studs: further than anybody in one arena is from their helpers
local MOVED = 1
local OWN_CAMERA = 40 -- further off the camera is in a scene, not behind the player

local Company = {}

-- Ask every frame with the helper's place; it takes the model off the screen and puts it back.
function Company.keep(owner: ClientTypes.Body, model: Model): (at: Vector3) -> boolean
	local home = model.Parent
	local left: Vector3?
	return function(at)
		if (owner.Root.Position - at).Magnitude > REACH then
			left = at
		elseif left and (at - left).Magnitude > MOVED then
			left = nil
		end
		model.Parent = if left then nil else home
		return left == nil
	end
end

-- The king is as wide as a door and stands next to his friend. Whoever has somebody that stout between the camera and their
-- own fighter looks through him.
function Company.isInFront(at: Vector3, stout: number): boolean
	local own = Bodies.mine()
	if not own then
		return false
	end
	local flat = Vector3.new(1, 0, 1)
	local eye = workspace.CurrentCamera.CFrame.Position * flat
	local way = own.Root.Position * flat - eye
	local far = way.Magnitude
	if far < 0.1 or far > OWN_CAMERA then
		return false
	end
	local along = math.clamp((at * flat - eye):Dot(way.Unit), 0, far)
	return along < far and (eye + way.Unit * along - at * flat).Magnitude < stout
end

return Company
