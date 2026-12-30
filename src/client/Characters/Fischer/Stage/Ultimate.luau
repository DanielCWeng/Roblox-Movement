--!strict
--[[
	The Empty Chair, shot by shot. docs/v3/scenes/fischer.md
	The chair turns on one clock through the shots it is in, so that a cut away from it doesn't stop it.
]]

local Chair = require("../Chair")
local ClientTypes = require("../../../ClientTypes")
local Cut = require("../Cut")
local Furniture = require("../Furniture")
local Fx = require("../../../Fx/Fx")
local Lamps = require("../Lamps")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Build = require("../../../Model/Build")
local Props = require("./Props")
local Spot = require("./Spot")
local Vanish = require("../Vanish")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local CHAIR = CFrame.new(0, 0, -4)
local VICTIM = CFrame.new(0, 0, -16)
local CHAIR_LIGHT = { Height = 13, Radius = 4.4 }
local DARK_RADIUS = 30 -- studs in which the lamps of the map go off
local DARK = "Ultimate"
local CHEST = Vector3.new(0, 3.4, 0)

local function ticks(stage: Stage, name: string, every: number)
	for i = 0, math.floor(stage.Seconds / every) do
		stage:Sound(name, i * every)
	end
end

-- For everybody around, and for himself when he plays without scenes: the chair stands where he stood, and he is gone.
local function seenFromOutside(stage: Stage)
	local body = stage.Cast[1]
	if stage.Close or not body or stage.Memory.Chair then
		return
	end
	stage.Memory.Chair = true
	local chair = Chair.new(stage.Folder, stage.SceneMaid)
	local floor = stage.Origin * CHAIR
	local began = os.clock()
	local connection = game:GetService("RunService").RenderStepped:Connect(function()
		local now = os.clock() - began
		chair.Place(floor * CFrame.new(0, -4 * (1 - Look.smooth(now / 0.2)), 0), now * 2.2)
	end)
	stage.SceneMaid:Add(function()
		connection:Disconnect()
	end)
	Vanish.add(body, DARK, function()
		return Look.smooth((os.clock() - began) / 0.25)
	end)
	stage.SceneMaid:Add(function()
		Vanish.remove(body, DARK)
	end)
end

local function heLeaves(stage: Stage)
	Props.dress(stage, 1, false)
	stage:Pose(1, "LooksAtWatch", { From = 0.1, Speed = 1.2 })
	stage:Pose(1, "Walk", { At = stage.Seconds * 0.55, Fade = 0.08 })
	for i = 0, 1 do
		stage:Sound("SceneStep", stage.Seconds * 0.6 + i * 0.2)
	end
end

local ROW = 5
local NIGHT = Color3.fromRGB(10, 12, 18)
local FIRST_OFF, NEXT_OFF = 0.08, 0.11 -- seconds

-- A row of lamps over the two of them; the dark walks along it towards the victim.
local function lights(stage: Stage)
	Lamps.off(DARK, function()
		return stage.Origin.Position
	end, DARK_RADIUS)
	stage.SceneMaid:Add(function()
		Lamps.on(DARK)
	end)
	stage:Pose(2, "LookUp")
	stage:Pose(1, "Walk")
	for i = 1, ROW do
		stage:Sound("SceneLamp", FIRST_OFF + (i - 1) * NEXT_OFF)
	end
	if not stage.Close then
		seenFromOutside(stage)
		return
	end
	stage.Maid:Add(function()
		Fx.tint(DARK, nil, 0.02)
	end)
	local lamps = {}
	for i = 1, ROW do
		local lamp = Furniture.hangingLamp(stage.Folder, 12, 2.6)
		lamp:PivotTo(stage.Origin * CFrame.new(0, 22.6, 3 - i * 4))
		stage.Maid:Add(lamp)
		lamps[i] = lamp
	end
	local off = 0
	stage:Each(function(t)
		while off < ROW and t >= FIRST_OFF + off * NEXT_OFF do
			off += 1
			Furniture.switch(lamps[off], "Bulb", false)
			local gone = off / ROW
			Fx.tint(DARK, { TintColor = Color3.new(1, 1, 1):Lerp(NIGHT, gone ^ 0.7), Saturation = -0.6 * gone }, 0.03)
		end
	end)
end

-- Seconds of the chair's own clock at which each shot begins.
local CHAIR_AT = { Chair = 0, Stops = 1.35 }
local STANDS_STILL = 1.55

local function chairAngle(now: number): number
	local left = math.max(0, 1 - now / STANDS_STILL)
	return math.rad(430) * left ^ 1.5
end

local function chairInLight(stage: Stage): Chair.Chair
	stage:World("Black")
	local spot = Spot.new(stage.Folder, stage.Maid, CHAIR_LIGHT)
	spot(stage.Origin * CHAIR, 1)
	Props.clock(stage.Folder, stage.Maid, stage.Origin * CFrame.new(-2.9, 0, -3.4) * CFrame.Angles(0, 0.35, 0))
	return Chair.new(stage.Folder, stage.Maid)
end

local function theChair(stage: Stage)
	seenFromOutside(stage)
	if not stage.Close then
		return
	end
	ticks(stage, "SceneTick", 0.45)
	stage:Sound("SceneCreak", 0.1)
	stage:Sound("SceneCreak", 0.6)
	local chair = chairInLight(stage)
	stage:Each(function(t)
		chair.Place(stage.Origin * CHAIR, chairAngle(CHAIR_AT.Chair + t))
	end)
end

-- One face in the dark. The room beside it is left empty on purpose.
local function faceInTheDark(stage: Stage)
	stage:World("Black")
	Spot.new(stage.Folder, stage.Maid, { Height = 13, Radius = 3, NoShaft = true })(stage.Origin * VICTIM, 0.9)
	Spot.fill(stage, Vector3.new(-3, 6.5, -10), 0.7)
end

local function where(stage: Stage)
	seenFromOutside(stage)
	stage:Pose(2, "LookAround", { Speed = 1.35 })
	if stage.Close then
		ticks(stage, "SceneTickNear", 0.35)
		faceInTheDark(stage)
	end
end

local function itStops(stage: Stage)
	seenFromOutside(stage)
	if not stage.Close then
		return
	end
	stage:Sound("SceneTickNear", 0.02)
	stage:Sound("SceneTickNear", 0.3)
	local chair = chairInLight(stage)
	stage:Each(function(t)
		chair.Place(stage.Origin * CHAIR, chairAngle(CHAIR_AT.Stops + t))
	end)
end

local function behindYou(stage: Stage)
	seenFromOutside(stage)
	Props.dress(stage, 1, false)
	stage:Pose(1, "Looms", { Speed = 2 })
	stage:Pose(2, "LookAround", { From = 0.95, Speed = 0.1 })
	stage:Sound("SceneFlag")
	if stage.Close then
		faceInTheDark(stage)
	end
end

local INVERTED = 3 / 60 -- seconds in which black is white

-- Paper behind them, and both of them cut out of black.
local function silhouettes(stage: Stage): (on: boolean) -> ()
	local sheets = {}
	for _, one in
		{
			{ Size = Vector3.new(0.4, 60, 90), At = CFrame.new(-7, 10, -14) },
			{ Size = Vector3.new(60, 0.4, 90), At = CFrame.new(20, -0.05, -14) },
		}
	do
		local sheet = Build.part("Block", one.Size, Pool.Away, Look.White, {
			Material = Enum.Material.Neon,
			Anchored = true,
			Shadow = false,
		})
		sheet.Parent = stage.Folder
		stage.Maid:Add(sheet)
		table.insert(sheets, { Part = sheet, At = stage.Origin * one.At })
	end
	local painted: { { Part: BasePart, Color: Color3, Material: Enum.Material } } = {}
	for _, body in stage.Cast :: { [number]: Body } do
		for _, part in body.Model:GetDescendants() do
			if part:IsA("BasePart") then
				table.insert(painted, { Part = part, Color = part.Color, Material = part.Material })
			end
		end
	end
	local was: boolean?
	return function(on)
		if on == was then
			return
		end
		was = on
		for _, sheet in sheets do
			sheet.Part.CFrame = if on then sheet.At else Pool.Away
		end
		for _, one in painted do
			one.Part.Color = if on then Color3.new() else one.Color
			one.Part.Material = if on then Enum.Material.SmoothPlastic else one.Material
		end
	end
end

local function theHit(stage: Stage)
	stage:Sound("SceneOneCrack")
	stage:Pose(2, "Struck", { Fade = 0 })
	if not stage.Close then
		-- He was never where they looked: one line through them, and nobody at either end of it.
		local victim = stage.Cast[2]
		if victim then
			local at = victim.Root.Position
			local way = Look.flat(stage.Origin.LookVector) * 9
			Cut.open(at - way, at + way, 0.9, 0.3)
			Fx.impact(CFrame.lookAlong(at, way), "Heavy", Look.White)
		end
		return
	end
	local fischer = stage.Cast[1]
	if fischer then
		fischer.Model:SetAttribute("Style", "Bishop")
	end
	stage:World("Black")
	stage:Pose(1, "BestByTest", { From = 15 / 60, Speed = 0.25, Fade = 0 })
	Spot.new(stage.Folder, stage.Maid, { Height = 13, Radius = 5, NoShaft = true })(stage.Origin * VICTIM, 1)
	Spot.fill(stage, Vector3.new(9, 7, -13), 0.8)
	local invert = silhouettes(stage)
	local line = Cut.line()
	stage.Maid:Add(line.Release)
	local from, to = stage.Origin * (Vector3.new(0, 0, -30) + CHEST), stage.Origin * (Vector3.new(0, 0, 6) + CHEST)
	stage:Each(function(t)
		invert(t < INVERTED)
		line.Draw(from, to, 1.1 * (1 - Look.smooth((t - INVERTED) / 0.26)))
	end)
	stage.Maid:Add(function()
		invert(false)
	end)
end

local FALLS, LANDS = 0.12, 0.5

local function seated(stage: Stage)
	seenFromOutside(stage)
	stage:Pose(1, "Seated", { From = 0.05, Speed = 1.2 })
	stage:Sound("SceneCreak", 0.02)
	stage:Sound("SceneFalls", LANDS - 0.06)
	if not stage.Close then
		return
	end
	Props.dress(stage, 1, false)
	stage:World("Black")
	stage:Pose(2, "Stagger", { From = 0.1, Speed = 0.35 })
	Spot.new(stage.Folder, stage.Maid, CHAIR_LIGHT)(stage.Origin * CHAIR * CFrame.Angles(0, math.pi, 0), 1)
	Spot.new(stage.Folder, stage.Maid, { Height = 13, Radius = 4.4, NoLamp = true, NoShaft = true })(
		stage.Origin * CFrame.new(5.4, 0, -13),
		0.7
	)
	Spot.fill(stage, Vector3.new(4, 6, 3), 0.8)
	local chair = Chair.new(stage.Folder, stage.Maid)
	chair.Place(stage.Origin * CHAIR, math.pi)
	Props.clock(
		stage.Folder,
		stage.Maid,
		stage.Origin * CFrame.new(-2.9, 0, -3.4) * CFrame.Angles(0, math.pi + 0.35, 0)
	)
	stage:Each(function(t)
		local down = Look.share(t, FALLS, LANDS) ^ 2.2
		stage:Place(
			2,
			CFrame.new(5.4, 0.5 * down, -13)
				* CFrame.Angles(0, math.rad(200), 0)
				* CFrame.Angles(math.rad(84) * down, 0, 0)
		)
	end)
end

local function handBack(stage: Stage)
	Props.cutHome(stage)
	stage:Sound("SceneLampsBack")
	stage:Pose(1, "StandsUp")
	Lamps.on(DARK)
end

return {
	["He leaves"] = heLeaves,
	Lights = lights,
	["The chair"] = theChair,
	["Where?"] = where,
	["It stops"] = itStops,
	["Behind you"] = behindYou,
	["The hit"] = theHit,
	Seated = seated,
	["Hand back"] = handBack,
}
