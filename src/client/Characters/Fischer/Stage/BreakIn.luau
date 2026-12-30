--!strict
--[[
	Not My Board, shot by shot. docs/v3/scenes/fischer.md. It plays in the domain of the first of the cast; Fischer is the
	second. Whoever stands outside sees only the door in the wall (Effects/Rooms).
]]

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Door = require("../Door")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Pool = require("../../../Fx/Pool")
local Props = require("./Props")
local Spot = require("./Spot")

type Stage = ClientTypes.Stage

local DOOR = CFrame.new(0, 0, -33.4) * CFrame.Angles(0, math.pi, 0) -- he comes towards the owner
local QUIET = "BreakIn"
local CIRCLE = 4 -- studs of plain floor
local SKY = 30 -- studs up: where the line begins

-- From the click of the latch on the domain has no colour and no sound of its own.
local function hush(stage: Stage, seconds: number)
	if stage.Close and not stage.Memory.Hush then
		stage.Memory.Hush = true
		Fx.tint(QUIET, { Saturation = -0.55, Brightness = -0.04 }, seconds)
		stage.SceneMaid:Add(function()
			Fx.tint(QUIET, nil, 0.15)
		end)
	end
end

local LINE, SHRINKS, LATCH, OPEN = 0.05, 0.5, 0.84, 1.5 -- seconds; later ones say what happens until then
local SEEN = 0.55 -- how far the door must be open for him to stand behind it

-- A line is drawn down from the sky to the floor, then it is only as tall as a door, then it is one, and it opens.
local function theDoor(stage: Stage)
	local early = if stage.Short then LATCH - 0.1 else 0 -- the short version begins with the latch
	local latch, open = LATCH - early, (if stage.Short then 1.3 else OPEN) - early
	Props.dress(stage, 2, true)
	stage:Pose(1, "M1_3", { From = 0.12, Speed = 0.05, Fade = 0 })
	stage:Pose(3, "Shield", { From = 0.3, Speed = 0.1, Fade = 0 })
	stage:Pose(2, "Doorway", { Speed = 1, At = latch })
	stage:Rim(2, Look.White, { Side = 1, Width = 0.1 })
	Air.motes(
		stage,
		Vector3.new(0, 4, -28),
		Vector3.new(6, 7, 14),
		{ Color = Look.White, Size = 0.1, Wind = Vector3.new(0, 0.1, 3), At = latch }
	)
	if not stage.Short then
		stage:Sound("SceneHum", 0.25)
	end
	stage:Sound("SceneLatch", latch)
	stage:Sound("SceneHum", latch + 0.05)
	if not stage.Close then
		return
	end
	local line = Build.part("Block", Vector3.one, CFrame.identity, Look.White, {
		Material = Enum.Material.Neon,
		Anchored = true,
		Shadow = false,
	})
	line.Parent = stage.Folder
	stage.Maid:Add(line)
	local door = Door.new(stage.Folder, stage.Maid, 17)
	stage:Each(function(t)
		local own = t + early
		local foot = SKY * (1 - Look.smooth(Look.share(own, LINE, LINE + 0.4)))
		local head = SKY + (Door.Tall - SKY) * Look.smooth(Look.share(own, SHRINKS, SHRINKS + 0.24))
		line.Size = Vector3.new(0.18 + 0.1 * Look.share(own, SHRINKS, LATCH), math.max(0.05, head - foot), 0.1)
		line.CFrame = if t < latch then stage.Origin * DOOR * CFrame.new(1.9, (head + foot) / 2, 0) else Pool.Away
		local share = Look.smooth(Look.share(t, latch, open))
		door.Place(if t < latch then Pool.Away else stage.Origin * DOOR, share)
		if t >= latch then
			hush(stage, 0.3)
		end
		if share < SEEN then
			stage:Place(2, CFrame.new(0, -60, 0))
		end
	end)
end

local STEPS = { { At = 0.24, Z = -18.6, X = 0.2 }, { At = 0.72, Z = -15.4, X = -0.2 } }

local function shoes(stage: Stage)
	hush(stage, 0)
	Props.dress(stage, 2, true)
	stage:Pose(2, "Walk")
	for _, step in STEPS do
		stage:Sound("SceneStep", step.At)
		stage:Shake(step.At, Vector3.new(0, 0.05, 0), 0.15, 0.3)
		Air.dust(stage, step.At, Vector3.new(step.X, 0, step.Z), 1.3, { Count = 10, Color = Look.Lamp, Seconds = 0.6 })
	end
	stage:Focus(6.5, 2, 0.8)
	if not stage.Close then
		return
	end
	local laid = {}
	for i, step in STEPS do
		laid[i] = Props.boards(stage.Folder, stage.Maid, CIRCLE)
	end
	stage:Each(function(t)
		for i, step in STEPS do
			laid[i](stage.Origin * CFrame.new(step.X, 0.02 * i, step.Z), Look.share(t, step.At, step.At + 0.14))
		end
	end)
end

-- The name of the domain once more, over the head of the one whom it belongs to. It goes out letter by letter.
local SIGN_WIDTH = 640 -- pixels: more than that is out of the picture
local function sign(stage: Stage, words: string): (left: number) -> ()
	local board = Build.part("Block", Vector3.new(11, 1.5, 0.05), stage.Origin * CFrame.new(-4.1, 6.4, -5), Look.Ink, {
		Transparency = 0.25,
		Anchored = true,
		Shadow = false,
	})
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.LightInfluence = 0
	gui.Parent = board
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.HorizontalAlignment = Enum.HorizontalAlignment.Center
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	row.Parent = gui
	local size = math.min(58, SIGN_WIDTH / #words)
	local letters: { TextLabel } = {}
	for _, code in utf8.codes(words) do
		local letter = Instance.new("TextLabel")
		letter.BackgroundTransparency = 1
		letter.Text = utf8.char(code)
		letter.LayoutOrder = #letters
		letter.Size = UDim2.fromOffset(if letter.Text == " " then size * 0.4 else size * 0.74, 90)
		letter.TextSize = size
		letter.FontFace = Font.new(Config.Art.Fonts.Display.Family)
		letter.TextStrokeTransparency = 0.2
		letter.Parent = gui
		table.insert(letters, letter)
	end
	board.Parent = stage.Folder
	stage.Maid:Add(board)
	return function(left)
		for i, letter in letters do
			local on = i <= left * #letters
			letter.TextColor3 = if on then Look.White else Look.Ink:Lerp(Look.Grey, 0.3)
			letter.TextStrokeColor3 = Look.Ink
		end
	end
end

local GOES_OUT = 0.3 -- seconds

local function theOwner(stage: Stage)
	hush(stage, 0)
	stage:Pose(1, "ThrowsArms", { Speed = 1.4 })
	stage:Pose(1, "Stare", { At = 0.5 })
	stage:Sound("SceneMuffled", 0.1)
	local owner = stage.Cast[1]
	local domain = owner and owner.Character.Domain
	if not stage.Close or not domain then
		return
	end
	Spot.fill(stage, Vector3.new(-1, 7, -13), 0.7)
	stage:Rim(1, Look.Lamp, { Side = -1 })
	stage:Focus(8, 4, 0.4)
	local show = sign(stage, string.upper(Names.text(domain.Name)))
	for i = 0, 4 do
		stage:Sound("ScenePop", GOES_OUT + i * 0.12)
	end
	stage:Each(function(t)
		show(1 - Look.share(t, GOES_OUT, stage.Seconds * 0.86))
	end)
end

local function notMyBoard(stage: Stage)
	Props.dress(stage, 2, true)
	stage:World("Black")
	stage:Pose(2, "Buttons", { Speed = 0.9 })
	stage:Rim(2, Look.White, { Side = 1 })
	Air.motes(
		stage,
		Vector3.new(0, 5, -16),
		Vector3.new(7, 9, 7),
		{ Color = Look.White, Size = 0.06, Wind = Vector3.new(0.1, -0.2, 0) }
	)
	stage:Sound("SceneRoom")
	if not stage.Close then
		return
	end
	Spot.fill(stage, Vector3.new(3, 7, -10), 1)
	local floor = stage.Origin * CFrame.new(0, 0, -16)
	Props.boards(stage.Folder, stage.Maid, CIRCLE)(floor, 1)
	Spot.new(stage.Folder, stage.Maid, { Height = 13, Radius = 3.4 })(floor * CFrame.Angles(0, math.pi, 0), 1)
end

local function handBack(stage: Stage)
	stage:Sound("SceneShut")
end

return {
	["The door"] = theDoor,
	Shoes = shoes,
	["The owner"] = theOwner,
	["Not my board"] = notMyBoard,
	["Hand back"] = handBack,
}
