--!strict
-- The Globe on its stand: seen from everywhere, so that one knows where east is. One fights on the stand, around the ball.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local WIDE, DEEP = 54, 74
local STAND = 16
local BALL = 48
local MIDDLE = 48
local TILT = 23

-- Land: large balls inside the ball that look out of it a little. Degrees around, degrees up, how wide.
local LAND = {
	{ 20, 30, 37 },
	{ 62, -4, 40 },
	{ 110, 40, 41 },
	{ 160, -10, 38 },
	{ 215, 25, 40 },
	{ 250, -34, 37 },
	{ 310, 45, 39 },
	{ 330, -20, 40 },
}

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	-- Two steps all around, as wide as a street corner needs them.
	House.step(bench, 0, 0, WIDE, 8, DEEP, "Walnut", "Walnut+")
	House.step(bench, 0, 0, WIDE - 12, STAND, DEEP - 20, "Walnut", "Walnut+")
	House.label(bench, 36, 5, 0, 1.4, DEEP / 2, "HERE BE DRAWS", { Paper = "Walnut--", Text = { Color = "Ivory-" } })
	bench:disc(16, 1.4, CFrame.new(0, STAND + 0.7, 0), "Walnut-")
	bench:disc(6, 9, CFrame.new(0, STAND + 4.5, 0), "Brass-")
	local ball = bench:on(CFrame.new(0, MIDDLE, 0) * CFrame.Angles(0, 0, math.rad(-TILT)))
	ball:ball(BALL, CFrame.identity, "Sky")
	for _, land in LAND do
		local way = CFrame.Angles(0, math.rad(land[1]), 0) * CFrame.Angles(math.rad(land[2]), 0, 0)
		local out = (BALL - land[3]) / 2 + 0.6
		ball:ball(land[3], way * CFrame.new(0, 0, -out), "Felt+", {
			Drawn = true,
			Shadow = false,
			Material = Enum.Material.SmoothPlastic,
		})
	end
	-- The bow that holds it.
	local last: Vector3? = nil
	for i = 0, 10 do
		local a = math.rad(-90 + i * 18)
		local point = Vector3.new(math.cos(a), math.sin(a), 0) * (BALL / 2 + 3)
		if last then
			ball:rod(2.2, last, point, "Brass-", { Drawn = true })
		end
		last = point
	end
end
