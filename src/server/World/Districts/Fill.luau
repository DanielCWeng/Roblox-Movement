--!strict
--[[
	Fill: what lies between the districts, so that no corner of the table is empty and there is always something to hit
	somebody into. Owner: MAP. Also the pawns one can throw (ThrowSystem) and the signposts.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Standing = require("../Standing")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local BOARD, TOWER, HALL, ROW = "The Board", "Flagfall", "Playing Hall", "Studio Row"
local CUP, BOOKS, COLD, PARK, BAYS = "Rotunda", "Opening Theory", "Cold Room", "Park", "Practice"

-- x, z, then the arrows: words and the direction they point in, 0 north, 90 west.
local POSTS: { { X: number, Z: number, Arrows: { Signs.Arrow } } } = {
	{
		X = -57.6,
		Z = -60,
		Arrows = { { Words = TOWER, Degrees = -60 }, { Words = HALL, Degrees = 60 }, { Words = BOOKS, Degrees = 120 } },
	},
	{
		X = 82.6,
		Z = -56,
		Arrows = { { Words = ROW, Degrees = -40 }, { Words = CUP, Degrees = -120 }, { Words = TOWER, Degrees = 60 } },
	},
	{
		X = -80,
		Z = 56,
		Arrows = { { Words = BOOKS, Degrees = 60 }, { Words = COLD, Degrees = 135 }, { Words = BOARD, Degrees = -70 } },
	},
	{
		X = 84,
		Z = 55,
		Arrows = { { Words = BAYS, Degrees = -135 }, { Words = CUP, Degrees = -45 }, { Words = BOARD, Degrees = 60 } },
	},
	{
		X = 11.6,
		Z = 82,
		Arrows = { { Words = PARK, Degrees = 180 }, { Words = BAYS, Degrees = -110 }, { Words = BOARD, Degrees = 0 } },
	},
	{
		X = -11.6,
		Z = -150,
		Arrows = { { Words = HALL, Degrees = 100 }, { Words = ROW, Degrees = -100 }, { Words = TOWER, Degrees = 180 } },
	},
}

local SUGAR: { { any } } = {
	{ -30, -70, 0, { 3, 2, 1 } },
	{ 34, -72, 25, { 3, 2 } },
	{ -96, -20, 70, { 3, 2, 1 } },
	{ -182, 38, 100, { 2, 1 } },
	{ 112, -70, 15, { 3, 2, 1 } },
	{ 176, 22, 60, { 3, 2 } },
	{ -140, 86, 10, { 3, 2, 1 } },
	{ -185, 120, 85, { 3, 2 } },
	{ 62, -189, 5, { 3, 2, 1 } },
	{ -120, -186, -10, { 2, 1 } },
	{ 150, -186, 12, { 3, 2, 1 } },
	{ 120, 182, -8, { 3, 2, 1 } },
	{ -184, -110, 80, { 3, 2, 1 } },
	{ -92, 184, 30, { 2, 1 } },
}

-- Rows that fall one after the other: x, z, degrees, how many.
local DOMINOES = {
	{ -36, -128, 90, 8 },
	{ 38, -112, 70, 8 },
	{ 160, 34, 90, 9 },
	{ -150, 96, 90, 6 },
	{ -176, -190, 90, 8 },
	{ 24, 194, 90, 8 },
	{ 200, 100, 0, 7 },
}

local CRATES: { { any } } = {
	{ -104, -34, 14, 6, 4, 5, "Felt", "TACKS" },
	{ -88, 48, -20, 6, 4, 5, "Flag--", "TACKS" },
	{ 48, -90, 8, 7, 4, 5, "Ink+", "STAPLES" },
	{ 26, -138, 30, 6, 4, 5, "Maple", "CLIPS" },
	{ 170, -76, -12, 7, 4, 5, "Felt+", "LABELS" },
	{ 152, 22, 22, 6, 4, 5, "Maple-", "TWINE" },
	{ 108, 190, 40, 7, 4, 5, "Sky--", "CHALK" },
	{ 178, 176, -15, 7, 4, 5, "Felt", "CORKS" },
	{ -193, 106, 12, 6, 4, 5, "Ink", "WAX" },
	{ -146, 158, 28, 7, 4, 5, "Flag--", "STAMPS" },
	{ -40, -192, 10, 7, 4, 5, "Walnut+", "KEYS" },
	{ 190, -178, 25, 7, 4, 5, "Brass-", "BRASS" },
}

local function breakables(bench: Bench)
	for i, plan in SUGAR do
		local own = bench
			:at(plan[1], 0, plan[2], plan[3])
			:breakable({ Id = `Sugar{i}`, Strength = 1, Flimsy = true, Look = "Sugar" })
		Stationery.sugar(own, 2.6, plan[4])
	end
	for i, plan in DOMINOES do
		local own = bench
			:at(plan[1], 0, plan[2], plan[3])
			:breakable({ Id = `Dominoes{i}`, Strength = 1, Flimsy = true, Look = "Dominoes" })
		for k = 1, plan[4] do
			local z = (k - (plan[4] + 1) / 2) * 3.4
			Stationery.domino(own:at(0, 0, z), 6, (k * 3 + i) % 7, (k * 5 + i * 2) % 7)
		end
	end
	for i, plan in CRATES do
		local own = bench
			:at(plan[1], 0, plan[2], plan[3])
			:breakable({ Id = `Crate{i}`, Strength = 1, Flimsy = true, Look = "Wood" })
		Stationery.matchbox(own, plan[4], plan[5], plan[6], plan[7], plan[8])
	end
end

local function pencils(bench: Bench)
	local v = Vector3.new
	Stationery.pencil(bench, 3.2, v(-196, 1.6, -150), v(-192, 1.6, -92), "Brass")
	Stationery.pencil(bench, 3, v(110, 1.5, -52), v(164, 1.5, -56), "Felt+")
	Stationery.pencil(bench, 3, v(-186, 1.5, 150), v(-158, 1.5, 196), "Flag-")
	Stationery.pencil(bench, 3.4, v(14, 1.7, -200), v(58, 1.7, -194), "Sky-")
	Stationery.pencil(bench, 3, v(92, 1.5, 164), v(150, 1.5, 168), "Brass")
	Stationery.pencil(bench, 2.6, v(-46, 1.3, -148), v(-20, 1.3, -122), "Flag--")
	-- One is stuck in the table, as if somebody had thrown it.
	Stationery.pencil(bench, 3, v(-186, 30, -40), v(-196, -0.6, -34), "Felt")
end

-- Things nobody breaks: they give a place its shape.
local function furniture(bench: Bench)
	Stationery.spool(bench:at(-188, 0, 66), 8, "Flag-")
	Stationery.spool(bench:at(-196, 0, 74), 4, "Brass")
	Stationery.spool(bench:at(194, 0, -88), 8, "Sky-")
	Stationery.spool(bench:at(186, 0, -84), 4, "Felt")
	Stationery.spool(bench:at(190, 0, 186), 8, "Felt+")
	Stationery.spool(bench:at(180, 0, 192), 4, "Flag--")
	Stationery.spool(bench:at(-66, 0, 178), 4, "Sky")
	Stationery.spool(bench:at(-186, 0, -186), 8, "Brass-")

	Stationery.button(bench:at(-128, 0, -66), 9, "Flag-")
	Stationery.button(bench:at(-142, 0, -60), 6, "Ivory-")
	Stationery.button(bench:at(36, 0, -170), 8, "Sky-")
	Stationery.button(bench:at(184, 0, -40), 9, "Felt+")
	Stationery.button(bench:at(146, 0, 50), 7, "Brass-")
	Stationery.button(bench:at(-190, 0, 24), 8, "Felt-")

	Stationery.clip(bench:at(-22, 0, -94, 30), 12, "Brass")
	Stationery.clip(bench:at(168, 0, 50, 75), 13, "Sky-")
	Stationery.clip(bench:at(-190, 0, 176, 10), 12, "Brass")
	Stationery.clip(bench:at(116, 0, -186, 60), 13, "Flag-")
	Stationery.clip(bench:at(-154, 0, -180, 100), 14, "Brass")

	Stationery.eraser(bench:at(-109, 0, -17, 12), 7, 4, 13)

	-- A pack of index cards by the northern street, a tower of coins would be money: tokens of wood instead.
	for i = 0, 3 do
		bench:disc(
			9,
			1,
			CFrame.new(60 - 4 * (i % 2) * 0.2, 0.5 + i, -186),
			if i % 2 == 0 then "Walnut" else "Ivory",
			{ Material = Enum.Material.Wood }
		)
	end
	for i = 0, 7 do
		bench:disc(
			6,
			1,
			CFrame.new(-60 + (i % 3) * 0.3, 0.5 + i, -186 + (i % 2) * 0.4),
			if i % 2 == 0 then "Ebony" else "Ivory",
			{ Material = Enum.Material.Wood }
		)
	end
	Stationery.book(
		bench:at(170, 0, -192),
		26,
		4,
		14,
		{ Title = "Rules (Unread)", Cover = "Felt", Spine = Enum.NormalId.Back }
	)
	Stationery.book(
		bench:at(-196, 0, -12, 90),
		22,
		4,
		12,
		{ Title = "Excuses, A to K", Cover = "Ink+", Spine = Enum.NormalId.Back }
	)
	Stationery.book(
		bench:at(156, 0, 192, 4),
		24,
		4,
		14,
		{ Title = "Excuses, L to Z", Cover = "Flag--", Spine = Enum.NormalId.Front }
	)
	Stationery.book(
		bench:at(-146, 0, 192, -4),
		24,
		4,
		14,
		{ Title = "Lost on Purpose", Cover = "Sky--", Spine = Enum.NormalId.Front }
	)

	-- Captured pieces wait at the edge, in two rows, as beside any board.
	local lost = { "Pawn", "Pawn", "Knight", "Pawn", "Bishop", "Pawn" }
	for i, kind in lost do
		local at = CFrame.new(197, 0, -32 + i * 9) * CFrame.Angles(0, math.rad(90 + (i * 37) % 30), 0)
		Standing.piece(bench, kind, if kind == "Pawn" then 7 else 9, at, "Ivory", { Detail = 0.3 })
	end
	for i, kind in { "Rook", "Pawn", "Pawn", "Knight", "Queen" } do
		local at = CFrame.new(-16 + i * 9, 0, 197) * CFrame.Angles(0, math.rad((i * 53) % 40), 0)
		Standing.piece(bench, kind, if kind == "Pawn" then 7 else 9.5, at, "Ebony", { Detail = 0.3 })
	end
	for i, at in
		{
			{ -48, -84, 20 },
			{ 28, -92, -30 },
			{ 112, 48, 0 },
			{ -104, 48, 90 },
			{ -86, -30, 90 },
			{ 186, 18, 90 },
			{ -26, 78, 0 },
			{ 40, 78, 0 },
		}
	do
		Carpentry.seat(bench:at(at[1], 0, at[2], at[3]), if i % 2 == 0 then 8 else 10)
	end
end

local function throwables(bench: Bench)
	for i, at in Config.Place.Throwables.At do
		local own = bench:at(at[1], at[3] or 0, at[2]):model(`Throwable{i}`)
		Standing.piece(
			own,
			"Pawn",
			Config.Place.Throwables.Height,
			CFrame.identity,
			if i % 2 == 0 then "Ivory" else "Ebony"
		)
		own.Folder:AddTag("Throwable")
		own.Folder:SetAttribute("White", i % 2 == 0)
	end
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	for _, plan in POSTS do
		Signs.post(bench:at(plan.X, 0, plan.Z), plan.Arrows)
	end
	breakables(bench)
	pencils(bench)
	furniture(bench)
	throwables(bench)
end
