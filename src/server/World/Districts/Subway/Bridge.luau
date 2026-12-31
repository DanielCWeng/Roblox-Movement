--!strict
--[[
	Bridge: over the track, from platform to platform or from a landing of the stairs. Flat enough to fight on; its rails
	give way, and under it is the roof of the train, when it comes. y = 0 is the platform.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cut = require("@game/ReplicatedStorage/Shared/MapKit/Cut")

type Bench = Bench.Bench

local PLAN = Config.Place.Subway
local BRIDGE, STAIRS = PLAN.Bridges, PLAN.Stairs
local HALF = BRIDGE.Width / 2
local STEPS = math.round(BRIDGE.Height / STAIRS.Rise)
local DECK = 1.2
local RAIL = 3
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAIN: Bench.Options = { Shadow = false, Material = Enum.Material.SmoothPlastic }
local FALL = math.atan(STAIRS.Rise / STAIRS.Tread)

local Bridge = {}

local function rail(bench: Bench, x: number, from: number, to: number)
	Cut.even(from, to, 20, function(z, long)
		local own = bench:brittle({ Look = "Wood", Strength = 1 })
		own:stand(0.6, RAIL, long, x, BRIDGE.Height, z, "Felt", { Shadow = false })
	end)
	bench:stand(1, 0.4, to - from, x, BRIDGE.Height + RAIL, (from + to) / 2, "Brass", DRAWN)
end

-- Down to a platform; the bench stands under the edge of the deck and looks away from the track.
local function steps(bench: Bench)
	for i = 1, STEPS - 1 do
		bench:stand(
			BRIDGE.Width,
			STAIRS.Rise * 1.5,
			STAIRS.Tread + 0.1,
			0,
			BRIDGE.Height - STAIRS.Rise * (i + 1.5),
			-(i - 0.5) * STAIRS.Tread,
			"Maple",
			{ Vary = true, Shadow = false }
		)
	end
	local run = STEPS * STAIRS.Tread
	for side = -1, 1, 2 do
		bench:block(
			Vector3.new(0.8, 4.4, run / math.cos(FALL)),
			CFrame.new(side * HALF, BRIDGE.Height / 2 - 0.2, -run / 2) * CFrame.Angles(-FALL, 0, 0),
			"Walnut-",
			PLAIN
		)
	end
end

-- The deck from one z to another. posts: where it stands on the platforms.
local function deck(bench: Bench, x: number, from: number, to: number, posts: { number })
	local own = bench:at(x, 0, 0)
	own:stand(
		BRIDGE.Width,
		DECK,
		to - from,
		0,
		BRIDGE.Height - DECK,
		(from + to) / 2,
		"Maple",
		{ Shadow = true, Material = Enum.Material.WoodPlanks }
	)
	for side = -1, 1, 2 do
		rail(own, side * (HALF - 0.3), from, to)
	end
	for _, z in posts do
		own:stand(BRIDGE.Width - 1, BRIDGE.Height - DECK, 1.6, 0, 0, z, "Walnut-", { Shadow = false })
	end
end

-- From platform to platform.
function Bridge.over(bench: Bench, x: number)
	local half = BRIDGE.Half
	deck(bench, x, -half, half, { -half + 1.4, half - 1.4 })
	steps(bench:at(x, 0, -half))
	steps(bench:at(x, 0, half, 180))
end

-- From a landing of the stairs on one side of the track to the platform on the other.
function Bridge.from(bench: Bench, x: number, side: number, landing: Cut.Box)
	local near = if side > 0 then landing[2] else landing[4]
	local far = -side * BRIDGE.Half
	deck(bench, x, math.min(near, far), math.max(near, far), { -side * (BRIDGE.Half - 1.4) })
	steps(bench:at(x, 0, far, if side > 0 then 0 else 180))
	-- Behind whoever comes over it, the landing has a rail as well.
	local back = if side > 0 then landing[4] else landing[2]
	bench:stand(landing[3] - landing[1], RAIL, 1, x, BRIDGE.Height, back + side * 0.5, "Ivory", PLAIN)
end

return Bridge
