--!strict
-- Double King Walk: the most serious stand-off in the game, until it can't be.

local Air = require("../Air")
local Blows = require("../Blows")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../../Fx/Fx")

type Stage = ClientTypes.Stage

local IVORY = Color3.fromRGB(246, 239, 222)
local EBONY = Color3.fromRGB(43, 35, 48)

local function both(stage: Stage, pose: string, options: ClientTypes.PoseOptions?)
	stage:Pose(1, pose, options)
	stage:Pose(2, pose, options)
end

local function theWalk(stage: Stage)
	both(stage, "Stroll")
	stage:Focus(13, 6, 0.4)
	Air.motes(stage, Vector3.new(4, 3, -7), Vector3.new(16, 6, 16), { Wind = Vector3.new(0, 0.2, 3), Count = 44 })
	for i = 0, 3 do
		stage:Sound("Footstep", 0.08 + i * 0.36)
	end
end

local function lightning(stage: Stage)
	local bolts = {}
	local random = Random.new(5)
	for bolt = 1, 2 do
		local from = Vector3.new(if bolt == 1 then -13 else 16, 40, 52)
		for _ = 1, 8 do
			local to = from + Vector3.new(random:NextNumber(-3.4, 3.4), -random:NextNumber(3.5, 6), 0)
			local part = Build.part(
				"Block",
				Vector3.new(0.45, 0.2, (to - from).Magnitude + 0.3),
				stage.Origin * CFrame.lookAt((from + to) / 2, to),
				Color3.fromRGB(236, 238, 255),
				{ Material = Enum.Material.Neon, Anchored = true, Shadow = false, Transparency = 1 }
			)
			part.Parent = stage.Folder
			stage.Maid:Add(part)
			table.insert(bolts, { Part = part, At = if bolt == 1 then 0.3 else 0.56 })
			from = to
		end
	end
	stage:Each(function(t)
		for _, bolt in bolts do
			local on = t >= bolt.At and t < bolt.At + 0.16 and not (t > bolt.At + 0.05 and t < bolt.At + 0.08)
			bolt.Part.Transparency = if on then 0 else 1
		end
	end)
end

local GLANCE_AT = 0.68 -- share of the shot

-- Nose to nose under a sky that takes it far too seriously. Then both look at you, at the same moment.
local function kingToKing(stage: Stage)
	stage:World("Storm")
	stage:Rim(1, IVORY, { Side = 1 })
	stage:Rim(2, IVORY, { Side = -1 })
	stage:Shake(0.3, Vector3.new(0, 0.08, 0), 0.25, 1)
	Air.motes(
		stage,
		Vector3.new(0, 4, 0),
		Vector3.new(9, 6, 8),
		{ Wind = Vector3.new(7, -2, 0), Color = IVORY, Size = 0.07 }
	)
	both(stage, "NoseToNose")
	stage:Pose(1, "Glance", { At = stage.Seconds * GLANCE_AT, Fade = 0 })
	stage:Pose(2, "Glance", { At = stage.Seconds * GLANCE_AT, Mirror = true, Fade = 0 })
	stage:Sound("Bell", 0.05)
	stage:Sound("Rumble", 0.34)
	if stage.Close then
		lightning(stage)
	end
end

local STEPS =
	{ { At = 0, X = 5.4, Name = "e1" }, { At = 0.44, X = 1.8, Name = "e2" }, { At = 0.88, X = 5.4, Name = "e1" } }

local function label(stage: Stage, side: number): (x: number, words: string, lit: number) -> ()
	local part = Build.part("Block", Vector3.new(3.5, 0.12, 3.5), CFrame.identity, IVORY, {
		Material = Enum.Material.Neon,
		Anchored = true,
		Shadow = false,
	})
	part.Parent = stage.Folder
	stage.Maid:Add(part)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(200, 200)
	gui.Parent = part
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size, text.Position = UDim2.fromScale(0.5, 0.42), UDim2.fromScale(0.03, 0.58)
	text.TextScaled, text.TextColor3 = true, EBONY
	text.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	text.Parent = gui
	return function(x, words, lit)
		text.Text = words
		part.CFrame = stage.Origin * CFrame.new(side * x, 0.05, 0) * CFrame.Angles(0, math.pi, 0)
		part.Color = IVORY:Lerp(Color3.fromRGB(255, 208, 110), lit)
	end
end

local function theShuffle(stage: Stage)
	stage:World("Board")
	both(stage, "Stare")
	for _, step in STEPS do
		stage:Sound("ClockSlap", step.At)
	end
	if not stage.Close then
		return
	end
	local squares = { label(stage, -1), label(stage, 1) }
	stage:Each(function(t)
		local now = STEPS[1]
		for _, step in STEPS do
			now = if t >= step.At then step else now
		end
		-- A small hop on every cut, and then they stand like furniture.
		local hop = math.max(0, 1 - (t - now.At) / 0.1) * 0.35
		for index = 1, 2 do
			local side = if index == 1 then -1 else 1
			stage:Place(index, CFrame.new(side * now.X, hop, 0) * CFrame.Angles(0, side * math.pi / 2, 0))
			squares[index](now.X, now.Name, math.exp(-(t - now.At) * 6))
		end
	end)
end

local BUMPS_AT, LAUGHS_AT = 0.3, 0.72 -- seconds
local OUT = 1.6 -- studs from the middle when they touch

local function burst(middle: CFrame)
	Fx.ring(Fx.down((middle * CFrame.new(0, 0.5, 0)).Position), 40, 0.5, IVORY)
	Fx.squares(CFrame.lookAlong((middle * CFrame.new(0, 2, 0)).Position, Vector3.yAxis), 18, 20, IVORY)
	Fx.dust(middle.Position, 9)
end

-- The score, over their heads.
local function result(stage: Stage)
	local anchor = Build.part("Block", Vector3.one * 0.1, stage.Origin * CFrame.new(0, 7.4, 0), IVORY, {
		Transparency = 1,
		Anchored = true,
	})
	anchor.Parent = stage.Folder
	stage.Maid:Add(anchor)
	local board = Instance.new("BillboardGui")
	board.LightInfluence = 0
	board.AlwaysOnTop = true
	board.Adornee = anchor
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.Text, text.TextScaled, text.TextColor3 = "½ - ½", true, IVORY
	text.TextStrokeTransparency, text.TextStrokeColor3 = 0, EBONY
	text.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	text.Parent = board
	board.Parent = anchor
	stage:Each(function(t)
		local pop = math.clamp((t - BUMPS_AT) / 0.12, 0, 1)
		local size = 1.25 * pop - 0.25 * math.clamp((t - BUMPS_AT - 0.12) / 0.1, 0, 1)
		board.Size = UDim2.fromScale(11 * size, 4.4 * size)
	end)
end

-- One step too many. Both slide away from it, and whoever walked in second laughs first.
local function draw(stage: Stage)
	stage:Impact(BUMPS_AT, Blows.collide(stage.Cast[1], stage.Cast[2], Vector3.new(0, 4, 0)))
	stage:Shake(BUMPS_AT, Vector3.new(0, 0.6, 0), 0.35, 3)
	Air.dust(stage, BUMPS_AT, Vector3.zero, 9, { Color = IVORY, Up = 0.4, Count = 16 })
	both(stage, "Stroll")
	stage:Pose(1, "SlidesBack", { At = BUMPS_AT, Fade = 0 })
	stage:Pose(2, "SlidesBack", { At = BUMPS_AT, Fade = 0, Mirror = true })
	stage:Pose(2, "Laugh", { At = LAUGHS_AT })
	stage:Pose(1, "ThrowsArms", { At = LAUGHS_AT + 0.12 })
	stage:Sound("SoftThump", BUMPS_AT)
	stage:Sound("TaDa", BUMPS_AT + 0.14)
	stage:Sound("Laughter", LAUGHS_AT)
	stage:Each(function(t)
		local x = if t < BUMPS_AT
			then OUT + 3.4 * (1 - t / BUMPS_AT)
			else OUT + 5.5 * (1 - math.exp(-6 * (t - BUMPS_AT)))
		for side = -1, 1, 2 do
			stage:Place(
				if side == -1 then 1 else 2,
				CFrame.new(side * x, 0, 0) * CFrame.Angles(0, side * math.pi / 2, 0)
			)
		end
	end)
	stage:Once(BUMPS_AT, function()
		burst(stage.Origin)
	end)
	if stage.Close then
		result(stage)
	end
end

return {
	["The walk"] = theWalk,
	["King to king"] = kingToKing,
	["The shuffle"] = theShuffle,
	Draw = draw,
}
