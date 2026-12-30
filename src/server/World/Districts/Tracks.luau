--!strict
-- The line of the Rook Express: bed, sleepers, rails, two stops and the tunnels in the rim. Owner: MAP. MAP.md, section 3.
-- The tram itself is drawn by the clients (client/World/ExpressSystem).

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench

local PLAN = Config.Place.Express
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local WIDE = 13.6
local SLEEPERS = 6 -- studs from one to the next
local PIECE = 34
local CROSSINGS = { { -168, -152 }, { -9, 9 }, { 58, 72 } }
local TUNNEL = 40
local GATE, GATE_HIGH = 9, 15.4

local function crosses(z: number): boolean
	for _, crossing in CROSSINGS do
		if z > crossing[1] and z < crossing[2] then
			return true
		end
	end
	return false
end

local function line(bench: Bench)
	local half = Config.Place.Table.HalfSize
	local count = half * 2 / PIECE
	for i = 1, count do
		local z = -half + (i - 0.5) * PIECE
		bench:slab(WIDE, PIECE, 0, z, -0.08, "Ink+", { Shadow = false, Material = Enum.Material.Fabric })
		for side = -1, 1, 2 do
			local rail = bench:slab(0.6, PIECE - 0.1, side * 3.4, z, 0.16, "Brass-", { Shadow = false })
			rail.Name = "Rail"
			rail:AddTag("Rail")
		end
	end
	for z = -half + 3, half - 3, SLEEPERS do
		if not crosses(z) then
			bench:slab(11, 1.7, 0, z, 0, "Walnut", { Vary = true, Shadow = false })
		end
	end
	for _, crossing in CROSSINGS do
		local z, deep = (crossing[1] + crossing[2]) / 2, crossing[2] - crossing[1]
		for _, plank in { { 0, 6 }, { -5.2, 3 }, { 5.2, 3 } } do
			bench:slab(
				plank[2],
				deep - 0.6,
				plank[1],
				z,
				0.02,
				"Maple-",
				{ Vary = true, Shadow = false, Material = Enum.Material.WoodPlanks }
			)
		end
		-- Striped edges: from here on it is your own fault.
		for side = -1, 1, 2 do
			for i = 0, math.floor(deep / 2) - 1 do
				bench:slab(
					1,
					1.9,
					side * (WIDE / 2 - 0.4),
					crossing[1] + 1 + i * 2,
					0.07,
					if i % 2 == 0 then "Flag" else "Ivory",
					{ Shadow = false }
				)
			end
		end
	end
end

-- A mouse hole in the rim, as grand as a mouse would build it. It opens to -z.
local function tunnel(bench: Bench)
	for side = -1, 1, 2 do
		bench:stand(2.4, GATE_HIGH + 4, TUNNEL, side * (GATE + 1.2), -0.1, TUNNEL / 2 + 0.4, "Walnut-")
		bench:stand(3, 2.6, 3, side * (GATE + 1.4), GATE_HIGH + 3.8, 1.2, "Ivory")
	end
	bench:stand(GATE * 2 + 4.8, 4, TUNNEL, 0, GATE_HIGH, TUNNEL / 2 + 0.2, "Walnut-")
	bench:stand(GATE * 2 + 6, 0.8, 3, 0, GATE_HIGH + 3.8, 1, "Maple", { Shadow = false })
	for i = -1, 1 do
		bench:stand(2.6, 1.8, 3, i * 4.6, GATE_HIGH + 4.6, 1.2, "Ivory", { Shadow = false })
	end
	bench:slab(GATE * 2, TUNNEL, 0, TUNNEL / 2, -0.08, "Ink--", { Shadow = false })
	bench:stand(GATE * 2, GATE_HIGH, 1, 0, 0, TUNNEL - 1, "Ebony", { Shadow = false })
	local name = bench:stand(15, 2.4, 0.3, 0, GATE_HIGH + 0.8, -0.1, "Ivory", DRAWN)
	Signs.write(name, Enum.NormalId.Front, "ROOK EXPRESS", { Fill = 0.8 })
	for side = -1, 1, 2 do
		bench:stand(0.5, GATE_HIGH, 0.5, side * (GATE - 0.1), 0, 0.2, "Brass", DRAWN)
	end
	local warning = bench:block(
		Vector3.new(1.6, 1.6, 0.4),
		CFrame.new(0, GATE_HIGH + 6.6, 0.4) * CFrame.Angles(0, 0, math.rad(45)),
		"Flag--",
		DRAWN
	)
	warning.Name = "Warning"
	warning:AddTag("ExpressLamp")
end

local function stop(bench: Bench)
	bench:slab(7.4, 14, 0, 0, 0.1, "Maple", { Shadow = false, Material = Enum.Material.WoodPlanks })
	bench:slab(0.8, 14, 3.2, 0, 0.16, "Flag", { Shadow = false })
	-- A shelter: half a matchbox.
	local shelter = bench:brittle({ Look = "Wood" })
	for side = -1, 1, 2 do
		shelter:stand(0.5, 9, 0.5, -3, 0, side * 6, "Walnut-", { Shadow = false })
	end
	shelter:stand(5.4, 0.5, 14, -1.4, 9, 0, "Felt-")
	shelter:stand(5.8, 0.3, 14.4, -1.4, 9.4, 0, "Ivory", { Shadow = false })
	bench:stand(1.8, 0.5, 8, -2.4, 1.5, 0, "Maple-", { Shadow = false })
	bench:stand(1.2, 1.5, 0.6, -2.4, 0, -3, "Walnut", DRAWN)
	bench:stand(1.2, 1.5, 0.6, -2.4, 0, 3, "Walnut", DRAWN)
	local times = Signs.board(bench, 4, 3, CFrame.new(-2.8, 5.6, -3.4) * CFrame.Angles(0, math.rad(-90), 0))
	Signs.write(times, Enum.NormalId.Front, "DEPARTURES\nSometimes", { Lines = 2, Fill = 0.76 })
	local seconds = Signs.board(
		bench,
		4,
		3,
		CFrame.new(-2.8, 5.6, 3.4) * CFrame.Angles(0, math.rad(-90), 0),
		nil,
		{ Paper = "Ebony", Frame = "Brass" }
	)
	seconds.Name = "Seconds"
	seconds:AddTag("ExpressSeconds")
	Signs.write(seconds, Enum.NormalId.Front, "45", { Font = "Clock", Color = "Lamp", Glow = true, Fill = 0.76 })
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	local half = Config.Place.Table.HalfSize
	line(bench:at(PLAN.X, 0, 0))
	tunnel(bench:at(PLAN.X, 0, half))
	tunnel(bench:at(PLAN.X, 0, -half, 180))
	for _, station in PLAN.Stations do
		stop(bench:at(station[1], 0, station[2]))
	end
end
