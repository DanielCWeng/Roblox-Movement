--!strict
-- The Mothership, shot by shot. docs/v3/scenes/witty.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local Carried = require("../Carried")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local Impacts = require("./Impacts")
local HeroHand = require("../../../Model/HeroHand")
local Mothership = require("../World/Mothership")
local Paint = require("../Paint")
local Props = require("./Props")
local Steed = require("../Steed")

type Stage = ClientTypes.Stage

local SLEEVE = Color3.fromRGB(132, 148, 190)
local LET_GO, FALLS_UP = 0.42, 34 -- seconds; studs per second, every second
local ROWS_DONE = 0.62 -- share of the shot in which the windows go on
local LIFT = 3.2 -- studs
local LAUGHS_FROM = 0.16 -- into his pose: he looks up when the hand is there
local SNAPS_ON = 0.5 -- the beam in "Lifted"; the guaranteed hit

local function hidesKnight(stage: Stage)
	local body = stage.Cast[1]
	if body then
		stage.Maid:Add(Carried.hide(body))
	end
end

-- He is hurt and he laughs. Then a hand, straight at us, and on it a present; and the laughing stops.
local function aGift(stage: Stage)
	stage:World("Night")
	stage:Pose(1, "HeLaughs", { From = LAUGHS_FROM, Speed = 0.7 })
	stage:Rim(1, Paint.Green, { Side = 1 })
	stage:Focus(3.4, 1.4, 0.5)
	stage:Sound("SceneGiggle")
	stage:Sound("SceneGift", 0.42)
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
		local out = Paint.over((t - 0.36) / 0.36)
		local wobble = 0.03 * math.sin(t * 20) * math.max(0, 1.6 - t * 1.5)
		local at = lens * CFrame.new(0.95, -3.4 + 2.65 * out, -5.6 + 2.2 * out) * Build.turn(16, -14, 0)
		hand.Model:PivotTo(at * palmUp)
		knight:PivotTo(at * CFrame.new(-0.02, 0.15, 0.62) * CFrame.Angles(0, math.pi + 0.55, wobble))
	end)
end

local function itFallsUp(stage: Stage)
	stage:World("Night")
	stage:Pose(1, "LetsGo", { Speed = 0.7 })
	stage:Rim(1, Paint.Green, { Side = -1 })
	stage:Sound("SceneRises", LET_GO + 0.1)
	stage:Whip(0.86, 0.2, 90)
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
	stage:Each(function(t)
		local hand = body.Model:FindFirstChild("LeftHand") :: BasePart?
		if not start and hand then
			start = hand.Position
		end
		local from = if t < LET_GO and hand then hand.Position else start
		if not from then
			return
		end
		start = from
		local now = math.max(0, t - LET_GO)
		-- Drops a thumb's width. Thinks about it. Goes up.
		local high = -0.5 * math.sin(math.min(1, now / 0.3) * math.pi) + FALLS_UP * math.max(0, now - 0.24) ^ 2
		knight:PivotTo(
			CFrame.new(from + Vector3.new(0, 0.15 + high, 0))
				* stage.Origin.Rotation
				* CFrame.Angles(now * 1.6, 0.5 + now * 5, 0)
		)
		thread(from + Vector3.new(0, 0.2, 0), high, 0.05)
	end)
	Props.floats(stage, Vector3.new(0, 0, -1), 5, 24, 6, LET_GO)
end

-- A round edge comes over the field, and over whoever stands in it.
local function theShadow(stage: Stage)
	stage:World("Field")
	Props.victims(stage, "LookUp", { Speed = 0.7 })
	Props.eachVictim(stage, function(index)
		stage:Face(index, "Shock", 0.8)
		stage:Rim(index, Paint.Green, { Side = 1, At = 0.8 })
	end)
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
	-- What throws it: the dark underside of something, with a green edge, sliding over the sky behind the victim.
	local hull = Build.part("Cylinder", Vector3.new(4, 150, 150), CFrame.identity, Paint.Night, {
		Anchored = true,
		Shadow = false,
	})
	local edge = Build.part("Cylinder", Vector3.new(0.8, 153, 153), CFrame.identity, Paint.Green, {
		Material = Enum.Material.Neon,
		Anchored = true,
		Shadow = false,
	})
	for _, part in { hull, edge } do
		part.Parent = stage.Folder
		stage.Maid:Add(part)
	end
	stage.Maid:Add(function()
		Fx.tint("Scene", nil, 0.1)
	end)
	Props.floats(stage, Vector3.new(0, 0, -8), 26, 60, 7, 0.25)
	local dark = false
	stage:Each(function(t)
		local u = Paint.smooth((t + 0.2) / 1.5)
		shade.Size = Vector3.new(0.1, 150, 150)
		shade.CFrame = stage.Origin * CFrame.new(-150 + 146 * u, 0.12, -50 + 42 * u) * Build.turn(0, 0, 90)
		local over = Paint.smooth(t / stage.Seconds)
		hull.CFrame = stage.Origin * CFrame.new(-120 + 70 * over, 46, -120 + 40 * over) * Build.turn(0, 0, 90)
		edge.CFrame = hull.CFrame * CFrame.new(1.8, 0, 0)
		if u > 0.55 and not dark then
			dark = true
			Fx.tint("Scene", { Brightness = -0.16, Contrast = 0.1, Saturation = -0.1 }, 0.25)
		end
	end)
end

-- The scale shot. One row of windows after another, and with each of them the light on the ground. Then it only hangs there.
local function theShip(stage: Stage)
	stage:Pose(1, "Admires", { From = 0.3 })
	Props.victims(stage, "LookUp", { From = 0.2 })
	Fx.tint("Scene", nil, 0.1)
	local rows = stage.Seconds * ROWS_DONE
	stage:Shake(rows, Vector3.new(0, 0.5, 0), 0.4, 3)
	stage:Blow("ScenePressure", rows)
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
local function burns(stage: Stage, from: number, seconds: number)
	stage:Sound("SceneBurns", from)
	stage.Memory.Burnt = true
	local place = Mothership.at(stage.Origin.Position)
	if stage.Close and place then
		stage:Each(function(t)
			place.Field.Burn(math.clamp((t - from) / seconds, 0, 1) ^ 0.8)
		end)
	end
end

local function handBack(stage: Stage)
	-- In the short version nobody has been lifted: the board burns in ahead of him while the camera comes down.
	if not stage.Memory.Burnt then
		burns(stage, 0, stage.Seconds)
	end
end

-- They stand in the dark and look up. It snaps on round everybody but him, and where it hits the ground a board burns outwards.
local function lifted(stage: Stage)
	Props.victims(stage, "LookUp", { From = 0.08, Speed = 0.5, Fade = 0 })
	Props.victims(stage, "Held", { At = SNAPS_ON + 0.05, Fade = 0.15 })
	stage:Pose(1, "OpensArms", { From = 0.5 })
	burns(stage, SNAPS_ON, 0.7)
	stage:Slow(SNAPS_ON - 0.06, 0.2, 0.12)
	stage:Impact(SNAPS_ON, Impacts.taken(2))
	stage:Shake(SNAPS_ON, Vector3.new(0, 0.5, 0), 0.35, 4)
	stage:Face(2, "Shock")
	stage:Rim(2, Paint.Window, { Side = -1, Width = 0.09, At = SNAPS_ON })
	stage:Swell(0, SNAPS_ON - 0.06)
	stage:Blow("SceneBeam", SNAPS_ON)
	Air.shock(stage, SNAPS_ON, Vector3.new(0, 0.2, -16), 13, Paint.Window, 0.45)
	Air.dust(stage, SNAPS_ON, Vector3.new(0, 0, -16), 7, { Color = Paint.Leaf, Count = 20 })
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
	local clear = math.min(0.92, 0.82 + 0.04 * #list)
	-- Fins in the grass round the first of them.
	local fins = {}
	for i = 1, 3 do
		local fin = Steed.new(4.6, stage.Folder, true)
		stage.Maid:Add(fin.Model)
		fins[i] = fin
	end
	Props.floats(stage, Vector3.new(0, 0, -16), 4, 26, 12, SNAPS_ON)
	stage:Each(function(t)
		local since = t - SNAPS_ON
		local open = if since < 0 then 0.01 else Paint.over(since / 0.12)
		for _, one in list do
			local up = LIFT * Paint.over(since / 0.5) * math.sign(math.max(0, since)) + 0.2 * math.sin(since * 5)
			stage:Place(
				one.Index,
				one.Feet
					* CFrame.new(0, math.max(0, up), 0)
					* CFrame.Angles(0, math.max(0, since) * 0.9, 0.16 * math.sin(math.max(0, since) * 4))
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

return {
	["Hand back"] = handBack,
	["A gift"] = aGift,
	["It falls up"] = itFallsUp,
	["The shadow"] = theShadow,
	["Mothership"] = theShip,
	["Lifted"] = lifted,
}
