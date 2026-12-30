--!strict
-- Six-Nil, shot by shot. docs/v3/scenes/fischer.md. The press is in the world for everybody; the dark belongs to the scene.

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local Chair = require("../Chair")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Digits = require("../../../Model/Digits")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Lamps = require("../Lamps")
local Look = require("../Look")
local People = require("./People")
local Pool = require("../../../Fx/Pool")
local Props = require("./Props")
local Spot = require("./Spot")

type Stage = ClientTypes.Stage

local PRESS, RING, ARC = 9, 9.5, math.rad(108) -- how many, studs away, and how far round to each side
local BULB = Vector3.new(0.78, 5.35, -1.28)
local FACE = Vector3.new(-3, 7, -8) -- where a little light comes from, so that he has a face
local DARK, DARK_RADIUS = "Awakening", 30

local function placeOf(stage: Stage, i: number): CFrame
	local turn = ((i - 1) / (PRESS - 1) * 2 - 1) * ARC
	return stage.Origin * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, RING + (i % 2) * 0.9)
end

-- Every lamp glows a little and flashes when it likes, but no two at once and none often.
local FLASH_EVERY, FLASH_LASTS = 0.6, 0.09
local function flash(i: number, t: number): number
	local since = (t + i * 0.373) % FLASH_EVERY
	return 0.32 + 0.68 * math.max(0, 1 - since / FLASH_LASTS)
end

local function ring(stage: Stage): { People.Press }
	local press = {}
	for i = 1, PRESS do
		press[i] = People.press(stage.Folder, stage.Maid, i)
	end
	return press
end

local function theHand(stage: Stage)
	Props.dress(stage, 1, true)
	stage:World("Black")
	Spot.fill(stage, FACE, 1)
	stage:Rim(1, Look.White, { Side = 1 })
	stage:Focus(8, 4, 0.35)
	stage:Pose(1, "Enough", { Speed = 1.15 })
	stage:Sound("ScenePress")
	stage:Sound("SceneShutter", 0.08)
	stage:Sound("SceneShutter", 0.21)
	local press = ring(stage)
	stage:Each(function(t)
		for i, one in press do
			one.Place(placeOf(stage, i), flash(i, t))
		end
	end)
end

local FIRST_OUT, LAST_OUT = 0.07, 0.68 -- seconds

local function noCameras(stage: Stage)
	Props.dress(stage, 1, true)
	stage:World("Black")
	Spot.fill(stage, FACE, 0.7)
	stage:Rim(1, Look.White, { Side = -1 })
	stage:Pose(1, "Enough", { From = 0.7, Speed = 0.3 })
	Lamps.off(DARK, function()
		return stage.Origin.Position
	end, DARK_RADIUS)
	stage.SceneMaid:Add(function()
		Lamps.on(DARK)
	end)
	local last = LAST_OUT * stage.Seconds / 0.8
	local press = ring(stage)
	local goes: { number } = {}
	for i = 1, PRESS do
		goes[i] = FIRST_OUT + (last - FIRST_OUT) * (i - 1) / (PRESS - 1)
		stage:Sound("ScenePop", goes[i])
	end
	local gone = 0
	stage:Each(function(t)
		for i, one in press do
			if t < goes[i] then
				-- Once more as bright as it can, and that was it.
				one.Place(placeOf(stage, i), math.max(flash(i, t), 1 - (goes[i] - t) / 0.06))
			else
				one.Hide()
			end
		end
		while gone < PRESS and t >= goes[gone + 1] do
			gone += 1
			Fx.star(placeOf(stage, gone) * BULB, 1.5, Look.White)
		end
	end)
end

local OFF, HANGS_FROM, HANGS_TO = 0.1, 0.3, 0.42 -- seconds: off his shoulders, let go, on the chair

local function jacket(stage: Stage)
	Props.dress(stage, 1, true)
	stage:World("Black")
	Spot.fill(stage, FACE, 0.8)
	stage:Rim(1, Look.White, { Side = 1 })
	Air.motes(
		stage,
		Vector3.new(1.4, 5, 0),
		Vector3.new(9, 9, 7),
		{ Color = Look.White, Size = 0.06, Wind = Vector3.new(0.1, -0.2, 0) }
	)
	stage:Pose(1, "TakesItOff", { Speed = 1.05 })
	stage:Sound("SceneCloth", 0.05)
	stage:Sound("SceneCreak", HANGS_TO)
	local double = stage.Cast[1]
	if not stage.Close or not double then
		return
	end
	local seat = CFrame.new(3, 0, 0.3) * CFrame.Angles(0, math.rad(12), 0)
	Spot.new(stage.Folder, stage.Maid, { Height = 13, Radius = 4.8 })(stage.Origin * CFrame.new(1.4, 0, 0.2), 1)
	Chair.new(stage.Folder, stage.Maid).Place(stage.Origin * seat, 0)
	local cloth = (double.Costume :: any).Cloth.Value :: Color3
	local coat = Props.jacket(stage.Folder, stage.Maid, cloth)
	local rest = stage.Origin * seat * CFrame.new(0, 4.5, 0.58) * Build.turn(-9, 0, 0)
	local hand = double.Model:FindFirstChild("RightHand") :: BasePart
	local wears = true
	stage:Each(function(t)
		if wears and t >= OFF then
			wears = false
			double.Model:SetAttribute("Awake", true)
			Costume.Awaken(double)
		end
		if t < OFF then
			coat(Pool.Away)
			return
		end
		local held = CFrame.new(hand.Position) * stage.Origin.Rotation * Build.turn(12, -30, -14)
		coat(held:Lerp(rest, Look.smooth(Look.share(t, HANGS_FROM, HANGS_TO))))
	end)
end

local POINTS, POINT_EVERY = 6, 0.1
local CLOSER = 0.34 -- studs per point

local function theScore(stage: Stage)
	stage:World("Black")
	Spot.fill(stage, Vector3.new(-3, 7, -6), 0.8)
	Props.dress(stage, 1, false)
	stage:Pose(1, "Stares")
	stage:Impact((POINTS - 1) * POINT_EVERY + 0.03, { Impacts.eyes(1, 0.12) })
	stage:Rim(1, Look.White, { Side = 1, Width = 0.05 })
	for i = 1, POINTS do
		stage:Shake((i - 1) * POINT_EVERY, Vector3.new(0, 0.02, 0), 0.08, if i % 2 == 0 then 0.8 else -0.8)
	end
	for i = 1, POINTS do
		stage:Sound("SceneKnock", (i - 1) * POINT_EVERY)
	end
	if not stage.Close then
		return
	end
	local digits = Digits.new(3, 0.09, Look.White, stage.Folder)
	stage.Maid:Add(digits.Model)
	stage:Each(function(t)
		local point = math.min(POINTS, math.floor(t / POINT_EVERY + 1e-3) + 1)
		stage:Place(1, CFrame.new(0, 0, -CLOSER * (point - 1)))
		digits:Show(`{point}-0`, stage:Lens(t) * CFrame.new(0, -0.385, -1.7) * CFrame.Angles(0, math.pi, 0))
	end)
end

local function handBack(stage: Stage)
	stage:Pose(1, "Waits")
end

return {
	["The hand"] = theHand,
	["No cameras"] = noCameras,
	Jacket = jacket,
	["The score"] = theScore,
	["Hand back"] = handBack,
}
