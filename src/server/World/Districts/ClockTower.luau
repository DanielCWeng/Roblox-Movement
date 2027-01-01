--!strict
--[[
	Flagfall Tower: a chess clock as big as a church. docs/v3/MAP.md, section 2.
	Its hands, flag, pendulum and gears are moved by the clients (client/World/ClockworkSystem); the weight inside belongs to
	server/World/SecretSystem. The way up is a flight of books, each 8 studs above the last, so that a sprint carries on
	from one to the next: west side, north side, east side, terrace, the back of the clock, roof.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Standing = require("../Standing")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local PLAN = Config.Place.Tower
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local HALF = 13 -- half the width of the shaft
local ARCH = 7 -- half the width of the gate
local ARCH_TOP = 14
local BASE = 18
local HATCH_X, HATCH_Z = 4, 8 -- half the opening between gate and shaft
local TERRACE = PLAN.Terrace
local ROOF = PLAN.Roof
local WIDE, DEEP = 36, 14 -- of the clock on top
local BALCONY = 15 -- from the middle to its edge: eight studs to stand on before and behind the clock

-- A triangle in the upper corner of the gate, so that it looks like an arch.
local function haunch(bench: Bench, side: number, size: number, depth: number)
	local x = Vector3.zAxis * side
	local at = Vector3.new(side * (ARCH - size / 2), ARCH_TOP - size / 2, 0)
	bench:wedge(
		Vector3.new(depth, size, size),
		CFrame.fromMatrix(at, x, -Vector3.yAxis, Vector3.xAxis * side),
		"Walnut-",
		DRAWN
	)
end

-- A band around a block that is as good as flush with it: what one sees is what one runs along.
local function band(bench: Bench, wide: number, high: number, deep: number, y: number, paint: string)
	bench:stand(wide + 0.2, high, deep + 0.2, 0, y, 0, paint, DRAWN)
end

local function foot(bench: Bench)
	for side = -1, 1, 2 do
		bench:stand(HALF - ARCH, BASE, HALF * 2, side * (HALF + ARCH) / 2, 0, 0, "Walnut")
		bench:stand(HALF - ARCH + 0.2, 1.2, HALF * 2 + 0.2, side * (HALF + ARCH) / 2, 0, 0, "Walnut-", DRAWN)
		haunch(bench, side, 3.4, HALF * 2 - 0.2)
		-- The gate goes on upwards in the middle: there hangs the pendulum, and there comes the weight.
		bench:stand(3, BASE - ARCH_TOP, 16, side * 5.5, ARCH_TOP, 0, "Walnut-")
		bench:stand(ARCH * 2, BASE - ARCH_TOP, 5, 0, ARCH_TOP, side * 10.5, "Walnut-")
		-- A brass edge around the gate, front and back.
		for x = -1, 1, 2 do
			bench:stand(0.5, ARCH_TOP - 3, 0.3, x * (ARCH + 0.4), 1.2, side * (HALF + 0.15), "Brass", DRAWN)
		end
	end
	-- The floor of the shaft, open in the middle.
	for side = -1, 1, 2 do
		bench:stand(
			HALF - HATCH_X,
			1,
			HALF * 2,
			side * (HALF + HATCH_X) / 2,
			BASE - 0.5,
			0,
			"Maple",
			{ Shadow = false }
		)
		bench:stand(
			HATCH_X * 2,
			1,
			HALF - HATCH_Z,
			0,
			BASE - 0.5,
			side * (HALF + HATCH_Z) / 2,
			"Maple",
			{ Shadow = false }
		)
	end
end

-- Up there is what drives the clock, a lamp, and what the weights are really made of. Only the weight gets one up here.
local function chamber(bench: Bench)
	bench:stand(20, 0.6, 20, 0, TERRACE - 2.2, 0, "Walnut--", { Shadow = false })
	local lamp = bench:ball(
		1.6,
		CFrame.new(7, TERRACE - 5, 7),
		"Lamp",
		{ Drawn = true, Shadow = false, Material = Enum.Material.Neon }
	)
	Carpentry.light(lamp, "Lamp", 1.8, 26)
	bench:disc(
		3.4,
		4,
		CFrame.new(-7.6, BASE + 2.5, 7.6),
		"Sky+",
		{ Drawn = true, Material = Enum.Material.Glass, Transparency = 0.4 }
	)
	bench:disc(3.6, 0.6, CFrame.new(-7.6, BASE + 4.8, 7.6), "Brass", DRAWN)
	bench:disc(3, 2, CFrame.new(-7.6, BASE + 1.6, 7.6), "Brass+", DRAWN)
	local label = bench:stand(2.6, 1.3, 0.1, -7.6, BASE + 2, 5.84, "Ivory", DRAWN)
	Signs.write(label, Enum.NormalId.Front, "SPARE\nMINUTES", { Lines = 2 })
	Signs.board(
		bench,
		9,
		3,
		CFrame.new(0, BASE + 7, -HALF + 3.2) * CFrame.Angles(0, math.pi, 0),
		"Somebody has to wind it.",
		{ Text = { Lines = 2 } }
	)
end

-- Two weights on their chains. Every Express sets one of them going (Core/Clockwork, client/World/ClockworkSystem).
local function weights(bench: Bench)
	local plan = Config.Place.TowerWeights
	for side = -1, 1, 2 do
		local own =
			bench:at(plan.At[1], plan.Low, side * plan.At[2]):model(if side > 0 then "Weight" else "CounterWeight")
		own:stand(
			plan.Size[1],
			plan.Size[2],
			plan.Size[3],
			0,
			-plan.Size[2] / 2,
			0,
			"Brass",
			{ Material = Enum.Material.Metal }
		)
		for x = -1, 1, 2 do
			own:stand(0.3, 34, 0.3, x * 2.4, 0.4, 0, "Brass-", DRAWN)
		end
		own.Folder:AddTag("TowerWeight")
		own.Folder:SetAttribute("Side", side)
	end
end

local function shaft(bench: Bench)
	local high = TERRACE - BASE - 0.5
	for side = -1, 1, 2 do
		bench:stand(HALF * 2, high, 3, 0, BASE + 0.5, side * (HALF - 1.5), "Walnut")
		bench:stand(3, high, HALF * 2 - 6, side * (HALF - 1.5), BASE + 0.5, 0, "Walnut")
		-- Three tall windows with light behind them, and the name under them.
		local face = bench:at(0, 0, side * HALF, if side > 0 then 180 else 0)
		for i = -1, 1 do
			face:stand(3.4, 9, 0.3, i * 6, 27.5, -0.1, "Walnut--", DRAWN)
			face:stand(
				2.6,
				8.2,
				0.3,
				i * 6,
				27.9,
				-0.2,
				"Lamp",
				{ Drawn = true, Shadow = false, Material = Enum.Material.Neon }
			)
			face:stand(0.3, 8.2, 0.3, i * 6, 27.9, -0.34, "Walnut--", DRAWN)
			face:stand(2.6, 0.3, 0.3, i * 6, 32.4, -0.34, "Walnut--", DRAWN)
		end
		local plate = face:stand(17, 4, 0.4, 0, 21, -0.2, "Ivory", DRAWN)
		face:stand(17.8, 4.8, 0.3, 0, 20.6, -0.1, "Brass", DRAWN)
		Signs.write(plate, Enum.NormalId.Front, "FLAGFALL", { Fill = 0.8 })
	end
	bench:stand(HALF * 2, 1.5, BALCONY * 2, 0, TERRACE - 1.5, 0, "Maple")
end

-- A dial that looks to -z. The hands are not here: the clients turn them.
local function dial(bench: Bench, name: string)
	local size = PLAN.DialWidth
	local ring =
		bench:rod(size + 1.4, Vector3.new(0, 0, 0.3), Vector3.new(0, 0, -0.35), "Brass", { Drawn = true, Name = name })
	ring:AddTag("Dial")
	bench:rod(size, Vector3.new(0, 0, 0.3), Vector3.new(0, 0, -0.45), "Ivory", DRAWN)
	for i = 1, 12 do
		local quarter = i % 3 == 0
		local turn = CFrame.Angles(0, 0, math.rad(i * 30))
		bench:block(
			Vector3.new(if quarter then 0.7 else 0.35, if quarter then 1.8 else 1, 0.12),
			turn * CFrame.new(0, size / 2 - 1.3, -0.5),
			"Ebony",
			DRAWN
		)
	end
end

local function clock(bench: Bench)
	local high = ROOF - TERRACE
	bench:stand(WIDE, high, DEEP, 0, TERRACE, 0, "Walnut")
	band(bench, WIDE, 1.2, DEEP, TERRACE, "Maple-")
	bench:stand(WIDE + 0.2, 1.38, DEEP + 0.2, 0, ROOF - 1.4, 0, "Maple", DRAWN) -- a hair under the roof
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			bench:stand(
				1.4,
				high - 2.6,
				1.4,
				x * (WIDE / 2 - 0.62),
				TERRACE + 1.2,
				z * (DEEP / 2 - 0.62),
				"Brass",
				DRAWN
			)
		end
	end
	for side = -1, 1, 2 do
		local face = bench:at(0, TERRACE + high / 2 - 0.1, side * DEEP / 2, if side > 0 then 180 else 0)
		dial(face:at(8.6, 0, 0), "Time")
		dial(face:at(-8.6, 0, 0), "Express")
		face:block(Vector3.new(0.6, 12, 0.3), CFrame.new(0, 0, -0.1), "Brass", DRAWN)
	end
end

-- The way up. Every step is a pile of two books; its front meets the runner head-on.
local function steps(bench: Bench)
	local function pile(
		x: number,
		z: number,
		wide: number,
		deep: number,
		y: number,
		spine: Enum.NormalId,
		titles: { any }
	)
		for i, title in titles do
			Stationery.book(
				bench:at(x, y + (i - 1) * 4, z),
				wide,
				4,
				deep,
				{ Title = title[1], Cover = title[2], Spine = spine }
			)
		end
		if y > 0 then
			-- Brass brackets hold it to the wall, flat under its cover.
			for i = -1, 1, 2 do
				local along = if wide > deep
					then Vector3.new(i * wide * 0.32, 0, 0)
					else Vector3.new(0, 0, i * deep * 0.32)
				bench:block(
					if wide > deep then Vector3.new(0.8, 0.8, deep) else Vector3.new(wide, 0.8, 0.8),
					CFrame.new(Vector3.new(x, y - 0.4, z) + along),
					"Brass",
					DRAWN
				)
			end
		end
	end
	local west, north, east = Enum.NormalId.Left, Enum.NormalId.Front, Enum.NormalId.Right
	pile(-17, 7, 8, 14, 0, west, { { "Losing on Time, Vol. I", "Felt" }, { "Losing on Time, Vol. II", "Felt-" } })
	pile(-17, -6.5, 8, 13, 8, west, { { "Only Moves", "Flag--" }, { "Even More Only Moves", "Flag-" } })
	bench:stand(7.5, 8, 12.5, -17, 0, -6.5, "Walnut-")
	pile(-3.5, -17, 35, 8, 16, north, { { "The Long Endgame", "Ink+" }, { "The Longer Endgame", "Ink" } })
	pile(17, -1.6, 8, 28.8, 24, east, { { "Tea Between Moves", "Brass-" }, { "Second Cup", "Sky--" } })
	-- The next one begins well south of the clock overhead: whoever climbs it needs air above.
	pile(17, 17, 8, 8.4, 32, east, { { "Blitz for the Patient", "Felt+" }, { "Hurry Up and Wait", "Walnut+" } })

	-- Beside it an open book reaches out, so that one can take a run at the last two.
	Stationery.openBook(bench:at(25.4, TERRACE - 1.2, 17), 9, 1.2, 14, "Flag--")
	bench:rod(0.8, Vector3.new(27, TERRACE - 1, 18), Vector3.new(20.5, TERRACE - 7, 17), "Brass", DRAWN)
	local up = TERRACE
	pile(22, 0, 8, DEEP, up, east, { { "Zwischenzug and Other Rude Words", "Felt--" }, { "Almost Winning", "Flag--" } })
	pile(20.5, -DEEP / 2 - 4, 11, 8, up + 8, north, { { "On the Roof", "Ink+" }, { "And Now?", "Ink" } })
	bench:stand(11 - 0.5, 8, 8 - 0.5, 20.5, up, -DEEP / 2 - 4, "Walnut-")
end

local function roof(bench: Bench)
	local y = ROOF
	-- A line of brass along the edge, not a rail: whoever is thrown over it goes over it.
	for side = -1, 1, 2 do
		bench:stand(WIDE, 0.1, 0.6, 0, y, side * (DEEP / 2 - 0.3), "Brass", DRAWN)
		bench:stand(0.6, 0.1, DEEP - 1.2, side * (WIDE / 2 - 0.3), y, 0, "Brass", DRAWN)
	end
	-- The two buttons of the clock, no higher than a step: one is always pressed.
	bench:disc(6, 0.5, CFrame.new(-10, y + 0.25, 0), "Brass")
	bench:disc(5.2, 0.2, CFrame.new(-10, y + 0.5, 0), "Brass+", DRAWN)
	bench:disc(6, 1.3, CFrame.new(10, y + 0.65, 0), "Brass")
	bench:disc(5.2, 0.2, CFrame.new(10, y + 1.3, 0), "Brass+", DRAWN)

	-- The bell: one runs through under it.
	for side = -1, 1, 2 do
		bench:stand(1, 9, 1, side * 3.6, y, 0, "Walnut-", { Drawn = true })
	end
	bench:stand(9.4, 1, 1.6, 0, y + 9, 0, "Maple", { Drawn = true })
	local bell = bench:model("Bell")
	for i, width in { 1.4, 2.6, 3.1, 3.5, 4.3 } do
		bell:disc(width, 0.75, CFrame.new(0, y + 8.6 - i * 0.74, 0), "Brass", { Drawn = true })
	end
	bell:ball(0.9, CFrame.new(0, y + 4.4, 0), "Brass-", DRAWN)
	local rope = bell:stand(0.25, 2.4, 0.25, 0, y + 2, 0, "Flag", DRAWN)
	rope:AddTag("Interest")
	rope:SetAttribute("Kind", "Bell")
	-- Higher than everything in the town, so that one always knows where the middle is.
	Standing.piece(bench, "King", PLAN.King, CFrame.new(0, y + 10, 0), "Ivory", { Solid = false, Trim = "Brass" })

	-- The telescope.
	bench:stand(0.6, 3, 0.6, -15, y, 4, "Walnut-", DRAWN)
	local tube =
		bench:rod(1.1, Vector3.new(-14.6, y + 2.8, 2), Vector3.new(-15.6, y + 4, 6.6), "Brass", { Drawn = true })
	bench:rod(1.5, Vector3.new(-15.4, y + 3.8, 5.8), Vector3.new(-15.7, y + 4.1, 7), "Brass+", DRAWN)
	tube:AddTag("Interest")
	tube:SetAttribute("Kind", "Telescope")
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	bench:slab(ARCH * 2, HALF * 2 + 4, 0, 0, 0, "Street", { Shadow = false, Material = Enum.Material.SmoothPlastic })
	foot(bench)
	shaft(bench)
	chamber(bench)
	weights(bench)
	clock(bench)
	steps(bench)
	roof(bench)
	local lamp = bench:stand(
		1.4,
		1.4,
		1.4,
		0,
		TERRACE + 1.6,
		DEEP / 2 + 0.8,
		"Lamp",
		{ Drawn = true, Material = Enum.Material.Neon }
	)
	Carpentry.light(lamp, "Lamp", 1.6, 34)
end
