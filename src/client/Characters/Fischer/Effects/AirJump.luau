--!strict
-- A corner of a board that is there only for him: the square he steps on is lit, its neighbours are dark. Then somebody
-- turns the lamp off.

local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Timeline = require("../../../Fx/Timeline")

local SIDE, THICK = 2.6, 0.14 -- studs
local LIT, SECONDS = 0.13, 0.36 -- the lamp is on for so long; the whole of it
local NEIGHBOURS = { Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) }

local function airJump(cue: ClientTypes.Cue)
	local at = cue.At * CFrame.new(0, -THICK / 2, 0)
	local lit = Pool.take("Block", Vector3.new(SIDE, THICK, SIDE), at, {
		Color = Look.White,
		Material = Enum.Material.Neon,
	})
	local dark = {}
	if cue.Detail > 0.3 then
		for i, side in NEIGHBOURS do
			dark[i] = Pool.take("Block", Vector3.new(SIDE, THICK, SIDE), at * CFrame.new(side * SIDE), {
				Color = Look.Ink,
				Transparency = 0.2,
			})
		end
	end
	Timeline.add(SECONDS, function(t)
		local out = math.clamp((t * SECONDS - LIT) / (SECONDS - LIT), 0, 1)
		-- The light doesn't fade, it snaps to a thin line.
		local left = (1 - out) ^ 3
		lit.Size = Vector3.new(SIDE * math.max(0.02, 1 - out), THICK, math.max(0.04, SIDE * left))
		for i, part in dark do
			part.Transparency = 0.2 + 0.8 * out
			part.CFrame = at * CFrame.new(NEIGHBOURS[i] * SIDE * (1 + 0.12 * out)) * CFrame.new(0, -0.8 * out, 0)
		end
	end, function()
		Pool.give(lit)
		for _, part in dark do
			Pool.give(part)
		end
	end)
end

return { AirJump = airJump }
