--!strict
-- The First Board: what its rules look like, and the well turned inside out that it is from outside. docs/v3/scenes/gukesh.md

local Ahead = require("@self/Ahead")
local Arms = require("@self/Arms")
local Bodies = require("../../Bodies")
local Build = require("../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../ClientTypes")
local Court = require("@self/Court")
local FourArms = require("@game/ReplicatedStorage/Shared/Core/FourArms")
local Fx = require("../../Fx/Fx")
local Look = require("./Look")
local RunService = game:GetService("RunService")
local Sets = require("@self/Sets")

type Maid = ClientTypes.Maid

local RULES: any = (Characters.get("Gukesh").Domain :: any).Params
local NEON = Enum.Material.Neon
local COMES =
	{ Foot = "FootMarch", Horse = "HorseComes", Elephant = "ElephantComes", Chariot = "ChariotComes" } :: { [string]: string }

local arms: { [Instance]: Arms.Arms } = {}
local ahead: { [Instance]: () -> () } = {}
local warned: { [Instance]: { () -> () } } = {}

local function clearAhead(folder: Instance)
	if ahead[folder] then
		ahead[folder]()
		ahead[folder] = nil
	end
end

local function clearWarning(folder: Instance)
	for _, stop in warned[folder] or ({} :: { () -> () }) do
		stop()
	end
	warned[folder] = nil
end

local function build(folder: Folder, center: CFrame, maid: Maid)
	maid:Add(function()
		arms[folder] = nil
		clearAhead(folder)
		clearWarning(folder)
	end)
	Court.build(folder, center, maid)
	if folder.Parent then
		arms[folder] = Arms.build(folder, center, maid)
	end
end

local Cues: { [string]: (CFrame, Folder, { [string]: any }) -> () } = {
	Ahead = function(center, folder, data)
		clearAhead(folder)
		ahead[folder] = Ahead.show(folder, center, data.Turns)
	end,
	ArmWarns = function(center, folder, data)
		clearWarning(folder)
		local turn: FourArms.Turn, seconds: number = data.Turn, data.Seconds
		local mine = Bodies.mine()
		local isTheirs = mine ~= nil and mine.Character.Id ~= "Gukesh"
		local stops = {}
		for i, area in FourArms.rects(RULES, turn) do
			local at = CFrame.lookAlong((center * CFrame.new(area.X, 0.3, area.Z)).Position, center.LookVector)
			stops[i] =
				Fx.square(at, area.Width - 0.8, seconds, Look.Gold, { Depth = area.Depth - 0.8, Danger = isTheirs })
		end
		warned[folder] = stops
		Look.sound(COMES[FourArms.Names[turn.Arm]], center.Position)
		if arms[folder] then
			Arms.warn(arms[folder], turn, seconds)
		end
	end,
	ArmStrikes = function(_, folder, data)
		clearWarning(folder)
		if arms[folder] then
			Arms.strike(arms[folder], data.Turn)
		end
	end,
	ArmStays = function(_, folder, data)
		clearWarning(folder)
		if arms[folder] then
			Arms.stay(arms[folder], data.Turn)
		end
	end,
}

--[[
	From outside: the same steps, going up instead of down. Square storeys of sandstone with a line of marble round each, lamps on their
	corners, and a pavilion on top. They come out of the ground one after the other.
]]
local STOREYS = 6
local RISES = 0.5 -- seconds
local function shell(folder: Folder, at: CFrame, radius: number, maid: Maid): (number) -> ()
	local storeys: { { { Part: BasePart, At: CFrame } } } = {}
	local high = radius * 0.86 / STOREYS
	local floor = at * CFrame.new(0, -1, 0)
	local function add(storey: number, shape: Build.Shape, size: Vector3, where: CFrame, color: Color3, glows: boolean?)
		local part = Build.part(shape, size, floor, color, {
			Material = if glows then NEON else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		storeys[storey] = storeys[storey] or {}
		table.insert(storeys[storey], { Part = part, At = where })
	end
	for i = 1, STOREYS do
		-- As wide as the ball it has to stand for, square, so that nobody inside looks out of a corner.
		local y = (i - 1) * high
		local half = math.max(3, radius * 0.99 * math.sqrt(math.max(0.02, 1 - (y / radius) ^ 2)) * (1 - 0.045 * i))
		add(
			i,
			"Block",
			Vector3.new(half * 2, high, half * 2),
			CFrame.new(0, y + high / 2, 0),
			Court.Shade:Lerp(Court.Sandstone, i / STOREYS)
		)
		add(
			i,
			"Block",
			Vector3.new(half * 2 + 0.6, high * 0.12, half * 2 + 0.6),
			CFrame.new(0, y + high * 0.94, 0),
			Court.Marble
		)
		for corner = 0, 3 do
			local turned = CFrame.Angles(0, math.rad(90 * corner), 0)
			add(
				i,
				"Block",
				Vector3.one * 1.1,
				turned * CFrame.new(half - 0.8, y + high + 0.5, half - 0.8),
				Court.Lamp,
				true
			)
			-- An opening with light in it, in the middle of each side.
			local wide = high * 0.62
			local opening = turned * CFrame.new(0, y, -half - 0.05)
			add(
				i,
				"Block",
				Vector3.new(wide, high * 0.5, 0.3),
				opening * CFrame.new(0, high * 0.27, 0),
				Court.Lamp,
				i % 2 == 1
			)
			add(
				i,
				"Block",
				Vector3.new(wide * 0.71, wide * 0.71, 0.3),
				opening * CFrame.new(0, high * 0.52, 0) * Build.turn(0, 0, 45),
				Court.Lamp,
				i % 2 == 1
			)
		end
	end
	local top = STOREYS * high
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			add(STOREYS, "Block", Vector3.new(0.8, 5, 0.8), CFrame.new(x * 2.4, top + 2.5, z * 2.4), Court.Marble)
		end
	end
	add(STOREYS, "Block", Vector3.new(7.4, 0.6, 7.4), CFrame.new(0, top + 5.2, 0), Court.Sandstone)
	add(STOREYS, "Ball", Vector3.new(5.6, 5, 5.6), CFrame.new(0, top + 5.8, 0), Court.Marble)
	Look.sound("CourtOpens", at.Position)
	Fx.ring(Fx.down(at.Position + Vector3.new(0, 1, 0)), radius * 3, 0.3, Look.Gold)
	Fx.dust(at.Position, radius)
	local sunk = 0 -- storeys that have gone down again because the board is nearly over
	local began = os.clock()
	maid:Connect(RunService.RenderStepped, function()
		local t = os.clock() - began
		for i, storey in storeys do
			local up = math.clamp((t - (i - 1) * 0.05) / RISES, 0, 1)
			local down = if i > STOREYS - sunk then 0.5 else 0
			local under = (1 - up) ^ 3 * (i * high + 4)
			for _, bit in storey do
				bit.Part.CFrame = floor * CFrame.new(0, -under - down, 0) * bit.At
			end
		end
	end)
	maid:Add(function()
		local up = CFrame.lookAlong(at.Position + Vector3.new(0, radius * 0.6, 0), Vector3.yAxis)
		Fx.squares(up, 24, 28, Court.Sandstone)
		Fx.star(at.Position + Vector3.new(0, radius * 0.5, 0), radius * 0.8, Look.Paper)
		Fx.ring(Fx.down(at.Position + Vector3.new(0, 0.4, 0)), radius * 2.6, 0.35, Look.Gold)
		Fx.dust(at.Position, radius)
	end)
	return function(share)
		sunk = math.floor((1 - share) * STOREYS)
		Fx.squares(
			CFrame.lookAlong(at.Position + Vector3.new(0, radius * 0.6, 0), Vector3.yAxis),
			6,
			16,
			Court.Sandstone
		)
	end
end

-- The seam on his side is a row of marble with a lamp on every square.
local function half(folder: Folder, origin: CFrame, side: number, maid: Maid): (number) -> ()
	local court = Court.build(folder, origin, maid, side)
	local seamParts: { { Part: BasePart, X: number, Y: number } } = {}
	local function add(size: Vector3, x: number, y: number, color: Color3, glows: boolean)
		local part = Build.part("Block", size, origin, color, {
			Material = if glows then NEON else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		table.insert(seamParts, { Part = part, X = x, Y = y })
	end
	add(Vector3.new(120, 0.5, 0.8), 0, 0.2, Court.Marble, false)
	for i = -7, 7 do
		add(Vector3.new(0.7, 0.8, 0.7), i * 7.5, 0.8, Court.Lamp, true)
	end
	return function(seam)
		Court.cut(court, seam)
		for _, one in seamParts do
			one.Part.CFrame = origin * CFrame.new(one.X, one.Y, seam + side * 0.4)
		end
	end
end

return {
	Build = build,
	Lighting = {
		Ambient = Color3.fromRGB(150, 126, 134),
		OutdoorAmbient = Color3.fromRGB(150, 126, 134),
		Brightness = 2,
		ClockTime = 16.2,
		EnvironmentDiffuseScale = 0.1,
		EnvironmentSpecularScale = 0.1,
		Atmosphere = false,
		Bloom = { Intensity = 0.4, Size = 22, Threshold = 1.5 },
		ColorCorrection = { Contrast = 0.1, Saturation = 0.06, TintColor = Color3.fromRGB(255, 240, 224) },
	},
	Cues = Cues,
	Shell = shell,
	Break = function(folder: Folder)
		local court = Court.of(folder)
		if court then
			Court.fall(court)
			Look.sound("ElephantStrikes", court.Center.Position)
		end
		if arms[folder] then
			Arms.sink(arms[folder], 0.6)
		end
		clearAhead(folder)
		clearWarning(folder)
	end,
	Side = half,
	Sets = Sets,
}
