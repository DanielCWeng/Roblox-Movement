--!strict
-- Festoon: lamps on a string around the bandstand in the park, swaying a little. Owner: MAP.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")

type Lamp = { Part: BasePart, At: Vector3, Phase: number }

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local POSTS, RADIUS, HIGH = 6, 25, 14
local LAMPS = 5 -- between two posts
local SAG = 2.6

local park = Config.Place.Districts.Park.At
local MIDDLE = Vector3.new(park[1] + 6, 0, park[2] + 18) -- the hill: server/World/Districts/Park

return {
	At = MIDDLE,
	Range = 200,
	Make = function(folder: Instance): (number, number) -> ()
		local bench = Bench.new(folder, CFrame.new(MIDDLE), 1)
		local lamps: { Lamp } = {}
		local tops: { Vector3 } = {}
		for i = 1, POSTS do
			local a = (i - 0.5) / POSTS * 2 * math.pi
			-- The posts stand on the slope, so the foot goes down to the table.
			local foot = Vector3.new(math.cos(a) * RADIUS, 0, math.sin(a) * RADIUS)
			tops[i] = foot + Vector3.new(0, HIGH, 0)
			bench:rod(0.5, foot, tops[i], "Walnut-", DRAWN)
			bench:ball(0.9, CFrame.new(tops[i]), "Brass", DRAWN)
		end
		for i = 1, POSTS do
			local from, to = tops[i], tops[i % POSTS + 1]
			local last = from
			for k = 1, LAMPS + 1 do
				local t = k / (LAMPS + 1)
				local at = from:Lerp(to, t) - Vector3.new(0, SAG * 4 * t * (1 - t), 0)
				bench:rod(0.12, last, at, "Ebony", DRAWN)
				if k <= LAMPS then
					local paint = if (i + k) % 5 == 0 then "Flag+" elseif (i + k) % 5 == 2 then "Mint" else "Lamp"
					local lamp = bench:ball(0.8, CFrame.new(at - Vector3.new(0, 0.6, 0)), paint, GLOW)
					local one: Lamp = { Part = lamp, At = MIDDLE + at, Phase = i + k * 0.6 }
					table.insert(lamps, one)
				end
				last = at
			end
		end
		return function(now)
			for _, lamp in lamps do
				local sway = math.sin(now * 1.3 + lamp.Phase) * 0.12
				lamp.Part.CFrame = CFrame.new(lamp.At + Vector3.new(sway, -0.6, sway * 0.5))
			end
		end
	end,
}
