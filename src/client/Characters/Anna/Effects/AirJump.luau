--!strict
-- Her second jump: a small moon to step on. It gives a little under her foot, and springs back. For four hooves there is a bigger one.

local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")

local SMALL, LARGE = 3.4, 6.4 -- studs from tip to tip
local UNDER = 1.1

local function hop(cue: ClientTypes.Cue)
	local size = if Company.isUp(cue.Body.Model) then LARGE else SMALL
	local at = cue.At * CFrame.new(0, -UNDER * size / SMALL, 0)
	Look.crescent(at, size, 0.55, function(t)
		return Look.pop(t * 7) * math.clamp((1 - t) * 2.6, 0, 1)
	end)
	for i = 1, 3 do
		local angle = i * 2.1
		Fx.star(
			at.Position + Vector3.new(math.cos(angle) * size * 0.6, 0.4 * i, math.sin(angle) * size * 0.6),
			0.9,
			Look.Moon
		)
	end
	Fx.ring(Fx.down(at.Position), size * 1.3, 0.24, Look.Moon)
end

return { AirJump = hop }
