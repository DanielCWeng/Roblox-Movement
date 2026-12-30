--!strict
-- His signature cuts, a second or two each. When they play: server/Fight/Cuts. docs/v3/scenes/niemann.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Glitter = require("../Glitter")
local Impacts = require("./Impacts")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local FACING = CFrame.Angles(0, math.pi, 0)
local GOLD, ROSE, IVORY = Glitter.Gold, Glitter.Raspberry, Glitter.Ivory

local function block(stage: Stage, shape: Build.Shape, size: Vector3, color: Color3, neon: boolean?): BasePart
	local part = Build.part(shape, size, CFrame.identity, color, {
		Anchored = true,
		Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
	})
	part.Parent = stage.Folder
	stage.Maid:Add(part)
	return part
end

-- Dust in the light of a show.
local function haze(stage: Stage, middle: Vector3, wind: Vector3?)
	Air.motes(stage, middle, Vector3.new(12, 8, 12), {
		Color = Color3.fromRGB(255, 232, 170),
		Glow = true,
		Count = 30,
		Size = 0.07,
		Wind = wind or Vector3.new(0.5, 0.4, 0),
	})
end

-- Flashbulbs go off at these places, one after the other.
local function press(stage: Stage, from: number, every: number, places: { Vector3 })
	for i, place in places do
		stage:Once(from + every * (i - 1), function()
			Glitter.flashbulb((stage.Origin * CFrame.new(place)).Position, 2.4)
		end)
	end
end

------------------------------------------------------------------------------------------------
-- Strike: Louder
------------------------------------------------------------------------------------------------

local function testing(stage: Stage)
	stage:World("Spot")
	stage:Pose(1, "Pokes", { Fade = 0, From = 0.11, Speed = 0.3 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.1 })
	stage:Face(1, "Smug")
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Rim(2, ROSE, { Side = -1 })
	stage:Focus(5, 2, 0.6)
	stage:Sound("SceneBreath", 0.05)
	haze(stage, Vector3.new(0, 4, -2))
end

local TURNED_UP_AT = 0.4
local STACK = 11 -- studs of loudspeaker

-- Two towers of loudspeakers have always been standing there.
local function turnItUp(stage: Stage)
	stage:World("Spot")
	stage:Hold(TURNED_UP_AT - 0.03, 0.09)
	stage:Impact(TURNED_UP_AT, Impacts.loud(2, 90))
	stage:Pose(1, "PointsUp", { Fade = 0, From = 0.05 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.2 })
	stage:Pose(2, "Struck", { At = TURNED_UP_AT, Fade = 0 })
	stage:Face(2, "Shock")
	stage:Face(1, "Smug")
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Rim(2, IVORY, { Side = -1 })
	stage:Shake(TURNED_UP_AT, Vector3.new(0.3, 0.8, 0), 0.6, 6)
	stage:Sound("SceneThud", TURNED_UP_AT)
	Air.dust(stage, TURNED_UP_AT, Vector3.new(0, 0, -8), 11, { Count = 22, Size = 1.1 })
	Air.shock(stage, TURNED_UP_AT, Vector3.new(0, 0.2, -8), 16, GOLD, 0.35)
	haze(stage, Vector3.new(0, 4, -4))
	stage:Each(function(t)
		local u = 1 - math.exp(-6 * math.max(0, t - TURNED_UP_AT))
		stage:Place(
			2,
			CFrame.new(0.4, 4.4 * u * (1.75 - u), -8 - 2.4 * u) * FACING * CFrame.Angles(math.rad(28 * u), 0, 0.3 * u)
		)
	end)
	if not stage.Close then
		return
	end
	for side = -1, 1, 2 do
		local at = CFrame.new(side * 7.4, 0, -12) * CFrame.Angles(0, side * -0.5, 0)
		local cones = {}
		for i = 0, 1 do
			local box = block(stage, "Block", Vector3.new(5.4, STACK / 2 - 0.12, 4), Color3.fromRGB(34, 24, 52))
			box.CFrame = stage.Origin * at * CFrame.new(0, STACK / 4 + i * STACK / 2, 0)
			for k, wide in { 4.2, 3.4, 1.3 } do
				local color = if k == 1 then GOLD elseif k == 2 then Color3.fromRGB(18, 12, 30) else ROSE
				local cone = block(stage, "Cylinder", Vector3.new(0.3, wide, wide), color)
				table.insert(
					cones,
					{ Part = cone, High = STACK / 4 + i * STACK / 2, Out = 1.9 + k * 0.12, Moves = k > 1 }
				)
			end
		end
		stage:Each(function(t)
			-- They draw breath, and then they don't stop.
			local since = t - TURNED_UP_AT
			local beat = if since < 0
				then -0.1 * Props.smooth(t / TURNED_UP_AT)
				else 0.9 * math.exp(-4 * since) * math.abs(math.cos(since * 30))
			for _, cone in cones do
				local out = cone.Out + (if cone.Moves then beat else 0)
				-- The victim's side of a box is its +z.
				cone.Part.CFrame = stage.Origin * at * CFrame.new(0, cone.High, out) * CFrame.Angles(0, math.pi / 2, 0)
			end
		end)
	end
end

------------------------------------------------------------------------------------------------
-- Answer: next question
------------------------------------------------------------------------------------------------

local NEXT_AT, SHRUGS_AT = 0.3, 0.62

local function nextQuestion(stage: Stage)
	stage:Impact(NEXT_AT, Impacts.photographs(2, "RightHand"))
	-- He is busy with his collar. The flick at the end of it happens to meet the fist.
	stage:Strike(1, "Collar", NEXT_AT, { Fade = 0 })
	stage:Pose(1, "Shrugs", { At = SHRUGS_AT, Fade = 0.08, From = 0.05 })
	stage:Strike(2, "M1_2", NEXT_AT, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "GuardBreak", { At = NEXT_AT + 0.02, Speed = 0.5, Fade = 0.05 })
	stage:Face(1, "Smug")
	stage:Face(2, "Shock", NEXT_AT)
	stage:Twos(0, NEXT_AT - 0.06)
	stage:Smear(2, "RightHand", NEXT_AT - 0.08, 0.1, IVORY)
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Rim(2, ROSE, { Side = -1 })
	stage:Shake(NEXT_AT, Vector3.new(0.35, 0.1, 0), 0.25, 5)
	stage:Grade(Props.Dusk)
	stage:Sound("SceneSnap", NEXT_AT)
	haze(stage, Vector3.new(0, 4, -2))
	Air.dust(stage, NEXT_AT, Vector3.new(0, 0.1, -3), 4, { Way = Vector3.new(0, 0.05, -1), Count = 14, Size = 0.8 })
	press(stage, NEXT_AT + 0.05, 0.12, {
		Vector3.new(7, 5, -5),
		Vector3.new(6, 3.4, 2),
		Vector3.new(8, 6.4, -1),
		Vector3.new(7, 2.6, -7),
	})
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -4.7 - 1.6 * Props.smooth((t - NEXT_AT) / 0.5)) * FACING)
	end)
end

------------------------------------------------------------------------------------------------
-- LastHit: the curtain
------------------------------------------------------------------------------------------------

local LAST_AT = 0.36

local function lastAct(stage: Stage)
	stage:World("Spot")
	stage:Hold(LAST_AT - 0.03, 0.1)
	stage:Impact(LAST_AT, Impacts.loud(2, 80))
	stage:Strike(1, "M1_Uppercut", LAST_AT, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.25 })
	stage:Pose(2, "Struck", { At = LAST_AT, Fade = 0 })
	stage:Twos(0, LAST_AT - 0.06)
	stage:Smear(1, "RightHand", LAST_AT - 0.07, 0.14, GOLD)
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Rim(2, ROSE, { Side = -1 })
	stage:Shake(LAST_AT, Vector3.new(0.1, 0.7, 0), 0.35, -6)
	stage:Sound("SceneThud", LAST_AT)
	stage:Sound("SceneRoll")
	Air.dust(stage, LAST_AT, Vector3.new(0, 0, -5), 5, { Count = 18, Size = 0.9, Up = 0.6 })
	haze(stage, Vector3.new(0, 4, -3))
	stage:Each(function(t)
		-- Up, and out of the show.
		local since = math.max(0, t - LAST_AT)
		stage:Place(2, CFrame.new(0, 15 * since, -4.2 - 3 * since) * FACING * CFrame.Angles(since * 3.2, 0, 0))
	end)
end

local FOLDS, SHUTS_AT = 9, 0.3 -- of velvet on each side; seconds

-- He is out in front of it already when it shuts.
local function curtain(stage: Stage)
	stage:World("Spot")
	stage:Pose(1, "Bow", { From = 0.25, Fade = 0 })
	stage:Pose(2, "Struck", { From = 0.3, Speed = 0.2, Fade = 0 })
	stage:Rim(1, GOLD, { Side = 1, Width = 0.09 })
	stage:Shake(SHUTS_AT, Vector3.new(0, 0.25, 0), 0.25, 2)
	stage:Sound("SceneTent")
	stage:Sound("SceneApplause", SHUTS_AT)
	haze(stage, Vector3.new(0, 4, -2))
	Air.dust(stage, SHUTS_AT, Vector3.new(0, 0, 3), 5, { Count = 14, Size = 0.8 })
	stage:Once(SHUTS_AT, function()
		for side = -1, 1, 2 do
			local at = stage.Origin * CFrame.new(6 * side, 0, -1) * CFrame.Angles(math.pi / 2, 0, -0.25 * side)
			Glitter.confetti(at, 22, 36, 0.4)
		end
	end)
	press(stage, SHUTS_AT + 0.1, 0.13, { Vector3.new(-5, 3, 1), Vector3.new(5, 5, 1), Vector3.new(-6, 6, 0) })
	if not stage.Close then
		return
	end
	local place, off = Glitter.spotlight(stage.Origin, 7, 0)
	stage.Maid:Add(off)
	place(stage.Origin, 1)
	local folds = {}
	for side = -1, 1, 2 do
		for i = 1, FOLDS do
			local deep = i % 2 == 0
			local fold = block(
				stage,
				"Block",
				Vector3.new(2, 24, if deep then 1 else 1.7),
				if deep then Color3.fromRGB(132, 34, 78) else ROSE
			)
			local hem = block(stage, "Block", Vector3.new(2.02, 0.7, if deep then 1.1 else 1.8), GOLD)
			table.insert(folds, { Part = fold, Hem = hem, Side = side, Place = i })
		end
	end
	stage:Each(function(t)
		local shut = Props.part(t, 0, SHUTS_AT) ^ 2
		local sway = 0.3 * math.exp(-5 * math.max(0, t - SHUTS_AT)) * math.sin(math.max(0, t - SHUTS_AT) * 20)
		for _, fold in folds do
			-- Gathered at the sides, then drawn out over the stage.
			local x = fold.Side * ((fold.Place - 0.5) * (0.8 + 1.1 * shut) + 9 * (1 - shut) + sway)
			local at = stage.Origin * CFrame.new(x, 0, 3.4)
			fold.Part.CFrame = at * CFrame.new(0, 12.1, 0)
			fold.Hem.CFrame = at * CFrame.new(0, 0.5, 0)
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Entrance and Victory: before and after a duel
------------------------------------------------------------------------------------------------

local LIGHTS_AT = 0.42

-- One light, on nobody. Another one. And then he has been there all the time.
local function inPerson(stage: Stage)
	stage:World("Spot")
	stage:Impact(LIGHTS_AT, Impacts.show())
	stage:Pose(1, "Welcomes", { From = 0.1 })
	stage:Face(1, "Smug")
	stage:Rim(1, GOLD, { Side = 1, Width = 0.09, At = LIGHTS_AT })
	stage:Shake(LIGHTS_AT, Vector3.new(0, 0.3, 0), 0.3, -4)
	stage:Grade({ Brightness = -0.04, Contrast = 0.12 })
	stage:Sound("SceneLight", 0.04)
	stage:Sound("SceneLight", 0.2)
	stage:Sound("SceneBand", LIGHTS_AT)
	haze(stage, Vector3.new(0, 4, 0))
	press(stage, LIGHTS_AT + 0.1, 0.1, {
		Vector3.new(-6, 3, 4),
		Vector3.new(6, 5, 5),
		Vector3.new(-4, 7, 6),
		Vector3.new(7, 2.5, 3),
	})
	local places, offs = {}, {}
	for i = 1, 3 do
		places[i], offs[i] = Glitter.spotlight(stage.Origin, 6, if stage.Close then 0 else 14)
		stage.Maid:Add(offs[i])
	end
	stage:Once(LIGHTS_AT, function()
		for side = -1, 1, 2 do
			local at = stage.Origin * CFrame.new(5 * side, 0, 2) * CFrame.Angles(math.pi / 2, 0, -0.2 * side)
			Glitter.confetti(at, 20, 40, 0.4)
		end
	end)
	stage:Each(function(t)
		places[1](stage.Origin * CFrame.new(-7, 0, 2), if t > 0.04 and t < LIGHTS_AT then 1 else 0)
		places[2](stage.Origin * CFrame.new(6.5, 0, -2), if t > 0.2 and t < LIGHTS_AT then 1 else 0)
		places[3](stage.Origin, if t >= LIGHTS_AT then 1 else 0)
		-- Out of the light he can't be seen: he stands behind the velvet until he is wanted.
		stage:Place(1, CFrame.new(0, if t < LIGHTS_AT then -30 else 0, 0))
	end)
end

local function theOtherOne(stage: Stage)
	stage:Pose(1, "HearsIt", { From = 0.1 })
	stage:Pose(2, "Stand")
	stage:Rim(1, GOLD, { Side = -1 })
	stage:Rim(2, ROSE, { Side = 1 })
	stage:Whip(0, 0.18, 0)
	stage:Grade(Props.Dusk)
	stage:Sound("SceneDing", 0.2)
	haze(stage, Vector3.new(0, 4, -8))
end

local FALLS_AT = 0.72

local function anyComment(stage: Stage)
	stage:World("Spot")
	stage:Pose(1, "LeansToMic", { Fade = 0 })
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Focus(6, 3, 0.5)
	stage:Sound("SceneBreath", 0.18)
	stage:Sound("SceneMicFalls", FALLS_AT)
	haze(stage, Vector3.new(0, 4, 0))
	press(
		stage,
		0.1,
		0.17,
		{ Vector3.new(-6, 4, 5), Vector3.new(6, 5, 6), Vector3.new(-7, 6, 4), Vector3.new(5, 3, 4) }
	)
	if stage.Close then
		Props.micStand(stage, CFrame.new(0.12, 0, -2.35), 0.66)
	end
end

local OPENS_AT = 0.16

-- That was the comment.
local function thatsAll(stage: Stage)
	stage:World("Spot")
	stage:Impact(OPENS_AT, Impacts.crowned())
	stage:Pose(1, "Runway")
	stage:Face(1, "Smug")
	stage:Rim(1, GOLD, { Side = 1, Width = 0.09 })
	stage:Shake(OPENS_AT, Vector3.new(0, 0.3, 0), 0.3, 4)
	stage:Sound("SceneApplause")
	stage:Sound("SceneBand", OPENS_AT)
	haze(stage, Vector3.new(0, 4, 0))
	stage:Once(OPENS_AT, function()
		for side = -1, 1, 2 do
			local at = stage.Origin * CFrame.new(6 * side, 0, 1) * CFrame.Angles(math.pi / 2, 0, -0.2 * side)
			Glitter.confetti(at, 26, 44, 0.4)
		end
	end)
	press(stage, OPENS_AT + 0.05, 0.13, {
		Vector3.new(-7, 4, 4),
		Vector3.new(6, 6, 5),
		Vector3.new(-5, 7, 6),
		Vector3.new(7, 3, 2),
		Vector3.new(-8, 3, 0),
	})
	local place, off = Glitter.spotlight(stage.Origin, 7, if stage.Close then 0 else 14)
	stage.Maid:Add(off)
	stage:Each(function(t)
		local feet = CFrame.new(0, 0, 2 - 3.2 * t)
		stage:Place(1, feet)
		place(stage.Origin * Props.feet(stage, 1, feet), 1)
	end)
end

return {
	Strike = { Testing = testing, ["Turn it up"] = turnItUp },
	Answer = { ["Next question"] = nextQuestion },
	LastHit = { ["Last act"] = lastAct, Curtain = curtain },
	Entrance = { ["In person"] = inPerson, ["The other one"] = theOtherOne },
	Victory = { ["Any comment"] = anyComment, ["That is all"] = thatsAll },
}
