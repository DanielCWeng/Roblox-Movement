--!strict
-- The Mothership, shot by shot. docs/v3/scenes/witty.md

local Build = require("../../../Model/Build")
local Carried = require("../Carried")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local HeroHand = require("../../../Model/HeroHand")
local Mothership = require("../World/Mothership")
local Paint = require("../Paint")
local Props = require("./Props")
local Steed = require("../Steed")

type Stage = ClientTypes.Stage

local SLEEVE = Color3.fromRGB(132, 148, 190)
local LET_GO, FALLS_UP = 0.14, 30 -- seconds; studs per second, every second
local FALLS_UP_IN = 0.7 -- seconds of the full shot
local ROWS_DONE = 0.72 -- share of the shot in which the windows go on
local LIFT = 3.2 -- studs

local function hidesKnight(stage: Stage)
	local body = stage.Cast[1]
	if body then
		stage.Maid:Add(Carried.hide(body))
	end
end

local function laughing(stage: Stage)
	stage:Pose(1, "HeLaughs")
	stage:Sound("SceneGiggle")
	if stage.Close then
		Fx.tint("Scene", { Brightness = -0.06, Saturation = -0.2 }, 0.5)
		stage.SceneMaid:Add(function()
			Fx.tint("Scene", nil, 0.2)
		end)
	end
end

-- Straight at us: a hand, and on it a present.
local function aGift(stage: Stage)
	stage:World("Night")
	stage:Pose(1, "HeLaughs", { From = 0.56 })
	stage:Face(1, "Grin")
	stage:Sound("SceneGift", 0.08)
	if not stage.Close then
		return
	end
	hidesKnight(stage)
	local skin = stage.Cast[1] and (stage.Cast[1] :: ClientTypes.Body).Model:FindFirstChild("RightHand") :: BasePart?
	local hand = HeroHand.new(if skin then skin.Color else Color3.fromRGB(226, 172, 128), SLEEVE)
	hand.Model.Parent = stage.Folder
	stage.Maid:Add(hand.Model)
	hand:Pose("Open", 1)
	local knight = Props.knight(stage, 1.2)
	-- Palm up, fingers towards the lens.
	local palmUp = CFrame.Angles(math.pi, 0, 0)
	stage:Each(function(t)
		local lens = stage:Lens(t)
		local out = Paint.over(t / 0.3)
		local wobble = 0.03 * math.sin(t * 20) * math.max(0, 1 - t * 2.4)
		local at = lens * CFrame.new(0.95, -1.7 + 0.95 * out, -4.9 + 1.5 * out) * Build.turn(16, -14, 0)
		hand.Model:PivotTo(at * palmUp)
		knight:PivotTo(at * CFrame.new(-0.02, 0.15, 0.62) * CFrame.Angles(0, math.pi + 0.55, wobble))
	end)
end

local function itFallsUp(stage: Stage)
	stage:World("Night")
	stage:Pose(1, "LetsGo", { From = 0.1 })
	stage:Sound("SceneRises", LET_GO + 0.1)
	if not stage.Close then
		return
	end
	hidesKnight(stage)
	local body = stage.Cast[1]
	if not body then
		return
	end
	local knight, thread = Props.knight(stage, 2.1), Props.thread(stage)
	local start: Vector3? = nil
	local pace = FALLS_UP_IN / stage.Seconds -- the short version tells it faster
	stage:Each(function(t)
		local hand = body.Model:FindFirstChild("LeftHand") :: BasePart?
		if not start and hand then
			start = hand.Position
		end
		local from = if t * pace < LET_GO and hand then hand.Position else start
		if not from then
			return
		end
		start = from
		local now = math.max(0, t * pace - LET_GO)
		-- Drops a thumb's width. Thinks about it. Goes up.
		local high = -0.5 * math.sin(math.min(1, now / 0.16) * math.pi) + FALLS_UP * math.max(0, now - 0.1) ^ 2
		knight:PivotTo(
			CFrame.new(from + Vector3.new(0, 0.15 + high, 0))
				* stage.Origin.Rotation
				* CFrame.Angles(now * 1.6, 0.5 + now * 5, 0)
		)
		thread(from + Vector3.new(0, 0.2, 0), high, 0.05)
	end)
	Props.floats(stage, Vector3.new(0, 0, -1), 5, 24, 6, LET_GO)
end

-- Seen from the hill: two small people, and a round edge that comes over the field.
local function theShadow(stage: Stage)
	stage:World("Field")
	stage:Pose(1, "Admires", { From = 0.2 })
	Props.victims(stage, "LookUp")
	stage:Sound("ScenePressure")
	if not stage.Close then
		return
	end
	local shade = Build.part("Cylinder", Vector3.one, CFrame.identity, Paint.Night, {
		Transparency = 0.32,
		Anchored = true,
		Shadow = false,
	})
	shade.Parent = stage.Folder
	stage.Maid:Add(shade)
	stage.Maid:Add(function()
		Fx.tint("Scene", nil, 0.1)
	end)
	Props.floats(stage, Vector3.new(0, 0, -8), 26, 60, 7, 0.25)
	local dark = false
	stage:Each(function(t)
		local u = Paint.smooth(t / (stage.Seconds * 0.8))
		shade.Size = Vector3.new(0.1, 150, 150)
		shade.CFrame = stage.Origin * CFrame.new(-150 + 146 * u, 0.12, -50 + 42 * u) * Build.turn(0, 0, 90)
		if u > 0.55 and not dark then
			dark = true
			Fx.tint("Scene", { Brightness = -0.16, Contrast = 0.1, Saturation = -0.1 }, 0.25)
		end
	end)
end

-- The scale shot. One row of windows after another, and with each of them the light on the ground.
local function theShip(stage: Stage)
	stage:Pose(1, "Admires", { From = 0.3 })
	Props.victims(stage, "LookUp", { From = 0.2 })
	Fx.tint("Scene", nil, 0.1)
	local rows = stage.Seconds * ROWS_DONE
	for row = 0, 7 do
		stage:Sound("SceneLamps", 0.06 + rows * row / 8)
	end
	local place = Mothership.at(stage.Origin.Position)
	if not (stage.Close and place) then
		return
	end
	stage.SceneMaid:Add(function()
		place.Ship.Light(8)
		place.Field.Burn(1)
	end)
	stage:Each(function(t)
		place.Ship.Light(8 * math.clamp((t - 0.06) / rows, 0, 1))
		place.Field.Burn(0)
	end)
end

-- The board, from the middle outwards.
local function burns(stage: Stage, seconds: number)
	stage:Sound("SceneBurns")
	stage.Memory.Burnt = true
	local place = Mothership.at(stage.Origin.Position)
	if stage.Close and place then
		stage:Each(function(t)
			place.Field.Burn(math.clamp(t / seconds, 0, 1) ^ 0.8)
		end)
	end
end

local function cropCircle(stage: Stage)
	stage:Pose(1, "OpensArms")
	Props.victims(stage, "LookAround")
	stage:Sound("SceneBurns", 0.4)
	burns(stage, stage.Seconds * 0.85)
end

local function handBack(stage: Stage)
	Props.handsBack(stage)
	-- The short version has no shot of the board being made: it burns in ahead of him while the camera comes down.
	if not stage.Memory.Burnt then
		burns(stage, stage.Seconds)
	end
end

-- It snaps on round everybody but him.
local function lifted(stage: Stage)
	Props.victims(stage, "Held")
	stage:Pose(1, "OpensArms", { From = 0.5 })
	stage:Sound("SceneBeam")
	if not stage.Close then
		return
	end
	local list = {}
	Props.eachVictim(stage, function(index)
		local turn = if index == 2 then 0 else math.ceil((index - 2) / 2) * (if index % 2 == 1 then 1 else -1)
		local beam, circle = Glow.beam(1), Glow.circle(20, Paint.Window)
		stage.Maid:Add(beam.Release)
		stage.Maid:Add(circle.Release)
		table.insert(list, {
			Index = index,
			Feet = CFrame.Angles(0, turn * math.rad(26), 0) * CFrame.new(0, 0, -16) * CFrame.Angles(0, math.pi, 0),
			Beam = beam,
			Circle = circle,
		})
	end)
	-- Whoever is in the light is the picture; the more lights, the thinner each of them.
	local clear = math.min(0.86, 0.6 + 0.07 * #list)
	-- Fins in the grass round the first of them.
	local fins = {}
	for i = 1, 3 do
		local fin = Steed.new(4.6, stage.Folder, true)
		stage.Maid:Add(fin.Model)
		fins[i] = fin
	end
	Props.floats(stage, Vector3.new(0, 0, -16), 4, 26, 12)
	stage:Each(function(t)
		local open = Paint.over(t / 0.12)
		for _, one in list do
			local up = LIFT * Paint.smooth((t - 0.08) / 0.7) + 0.2 * math.sin(t * 5)
			stage:Place(
				one.Index,
				one.Feet * CFrame.new(0, math.max(0, up), 0) * CFrame.Angles(0, t * 0.9, 0.16 * math.sin(t * 4))
			)
			local floor = (stage.Origin * one.Feet).Position
			one.Beam.Place(floor, 4.4 * open, clear)
			one.Circle.Place(CFrame.new(floor), 4.4 * open + 0.5, 0.4, 0.05)
		end
		for i, fin in fins do
			local angle = i / #fins * math.pi * 2 - t * 1.9
			fin:Pose(
				stage.Origin
					* CFrame.new(0, -2.3 + 0.5 * math.sin(t * 6 + i * 2), -16)
					* CFrame.Angles(0, angle, 0)
					* CFrame.new(0, 0, -6.8)
					* CFrame.Angles(0, -math.pi / 2, 0),
				{ Gallop = t * 9, Pitch = 8 * math.sin(t * 6 + i) }
			)
		end
	end)
end

-- Up out of the grass, on the neck of the biggest of them.
local function perfect(stage: Stage)
	stage:Pose(1, "Rides")
	Props.victims(stage, "Stagger")
	stage:Sound("SceneHoof", 0.1)
	stage:Sound("SceneGiggle", 0.2)
	if not stage.Close then
		return
	end
	local steed = Steed.new(9, stage.Folder)
	stage.Maid:Add(steed.Model)
	local burst = false
	stage:Each(function(t)
		local up = Paint.over(t / 0.4)
		local feet = CFrame.new(0, -8 + 7.6 * up, 1)
		local pitch = 24 * (1 - math.min(1, t / 0.5)) + 4
		steed:Pose(stage.Origin * feet, { Pitch = pitch, Gallop = t * 7, Reach = 30, Tuck = 0.7 * (1 - up) })
		-- On its back, just behind the neck.
		stage:Place(1, feet * CFrame.new(0, 4.9, 1.8) * Build.turn(pitch * 0.6, 0, 0))
		if not burst then
			burst = true
			Fx.dust(stage.Origin.Position, 6)
			Fx.squares(CFrame.lookAlong(stage.Origin.Position, Vector3.yAxis), 16, 20, Paint.Green)
		end
	end)
end

return {
	["Hand back"] = handBack,
	["He's laughing"] = laughing,
	["A gift"] = aGift,
	["It falls up"] = itFallsUp,
	["The shadow"] = theShadow,
	["Mothership"] = theShip,
	["Crop circle"] = cropCircle,
	["Lifted"] = lifted,
	["Perfect"] = perfect,
}
