--!strict
-- The line of the Rook Express: bed, sleepers and rails level with the street, two stops, the tunnels in the rim. MAP.md, section 3.
-- The tram itself is drawn by the clients (client/World/ExpressSystem).

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench

local PLAN = Config.Place.Express
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local WIDE = 13.6
local SLEEPERS = 6 -- studs from one to the next
local STRIPE = 4.25
local PIECE = 34
local TUNNEL = 40
local GATE, GATE_HIGH = 9, 15.4

-- The edge of the line: from here on it is your own fault.
local function striped(edge: BasePart)
	local gui = Signs.canvas(edge, Enum.NormalId.Top, 4, "Stripes")
	gui.MaxDistance = 200
	for i = 0, PIECE / STRIPE - 1 do
		local stripe = Instance.new("Frame")
		stripe.BorderSizePixel = 0
		stripe.BackgroundColor3 = Paint.color("Flag")
		stripe.Position = UDim2.fromScale(0, i * STRIPE / PIECE)
		stripe.Size = UDim2.fromScale(1, STRIPE / 2 / PIECE)
		stripe.Parent = gui
	end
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
			striped(bench:slab(1, PIECE, side * (WIDE / 2 - 0.5), z, 0.02, "Ivory", { Shadow = false }))
		end
	end
	for z = -half + 3, half - 3, SLEEPERS do
		bench:slab(11, 1.7, 0, z, 0, "Walnut", { Vary = true, Shadow = false })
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

-- Where one waits: a field on the ground. What there is to read hangs across the rails, on the rim. The bench looks at it (+x).
local function stop(bench: Bench)
	bench:slab(9, 20, 0, 0, 0.05, "Maple", { Shadow = false, Material = Enum.Material.WoodPlanks })
	bench:slab(0.8, 20, 4.1, 0, 0.08, "Flag", { Shadow = false })
	local rim = Config.Place.Table.HalfSize + 0.8 - bench.Origin.X
	local times = Signs.board(bench, 9, 6, CFrame.new(rim, 6.4, -5.4) * CFrame.Angles(0, math.rad(90), 0))
	Signs.write(times, Enum.NormalId.Front, "DEPARTURES\nSometimes", { Lines = 2, Fill = 0.76 })
	local seconds = Signs.board(
		bench,
		9,
		6,
		CFrame.new(rim, 6.4, 5.4) * CFrame.Angles(0, math.rad(90), 0),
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
