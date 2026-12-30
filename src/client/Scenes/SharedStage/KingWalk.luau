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
	for i = 0, 2 do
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
	stage:Sound("Bell", 0.05)
	stage:Sound("Rumble", 0.34)
	if stage.Close then
		lightning(stage)
	end
end

-- Both at the same moment, at you.
local function really(stage: Stage)
	stage:World("Storm")
	stage:Pose(1, "Glance", { Fade = 0 })
	stage:Pose(2, "Glance", { Mirror = true, Fade = 0 })
end

local STEPS =
	{ { At = 0, X = 5.4, Name = "e1" }, { At = 0.37, X = 1.8, Name = "e2" }, { At = 0.74, X = 5.4, Name = "e1" } }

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

-- Whoever walked in second laughs first.
local function heBreaks(stage: Stage)
	stage:World("Board")
	stage:Pose(1, "ThrowsArms", { At = 0.12 })
	stage:Pose(2, "Laugh")
	stage:Sound("Laughter", 0.05)
end

local function draw(stage: Stage)
	stage:Impact(0, Blows.collide(stage.Cast[1], stage.Cast[2], Vector3.new(0, 4, 0)))
	stage:Shake(0, Vector3.new(0, 0.6, 0), 0.35, 3)
	Air.dust(stage, 0, Vector3.zero, 9, { Color = IVORY, Up = 0.4, Count = 16 })
	stage:Pose(1, "SlidesBack")
	stage:Pose(2, "SlidesBack", { Mirror = true })
	stage:Sound("SoftThump")
	stage:Sound("TaDa", 0.14)
	local middle = stage.Origin
	Fx.ring(Fx.down((middle * CFrame.new(0, 0.5, 0)).Position), 40, 0.5, IVORY)
	Fx.squares(CFrame.lookAlong((middle * CFrame.new(0, 2, 0)).Position, Vector3.yAxis), 18, 20, IVORY)
	Fx.dust(middle.Position, 9)
	if not stage.Close then
		return
	end
	local anchor = Build.part("Block", Vector3.one * 0.1, middle * CFrame.new(0, 7.4, 0), IVORY, {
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
		local pop = math.clamp(t / 0.12, 0, 1)
		local size = 1.25 * pop - 0.25 * math.clamp((t - 0.12) / 0.1, 0, 1)
		board.Size = UDim2.fromScale(11 * size, 4.4 * size)
	end)
end

return {
	["The walk"] = theWalk,
	["King to king"] = kingToKing,
	["Really?"] = really,
	["The shuffle"] = theShuffle,
	["He breaks"] = heBreaks,
	Draw = draw,
}
