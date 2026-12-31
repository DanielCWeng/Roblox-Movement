--!strict
--[[
	He arrives late: the clock has been running for a while, his chair is empty, and he strolls in with a coffee. Sits down,
	drinks, one look, first move. docs/v3/scenes/magnus.md
]]

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Hands = require("../../../Moves/Hands")
local Marble = require("../Marble")
local Pieces = require("../../../Model/Pieces")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local GOLD = Color3.fromRGB(214, 178, 92)
local IVORY = Color3.fromRGB(238, 230, 212)
local FPS = 60

local TABLE = CFrame.new(0, 0, -3.6)
local TOP = 2.45 + 0.08
local CLOCK = TABLE * CFrame.new(-2.02, TOP, 0.4) * CFrame.Angles(0, math.rad(62), 0)
local CLOCK_LONG = 1.7
local LEFT = 34 -- seconds on his clock when the picture begins
local TICKS = 0.35 -- they go by faster than seconds: it is a picture
local SAT_AT, PUT_AT = 24 / FPS, 54 / FPS -- in the pose "Late"
local FIRST_MOVE = { From = 104, To = 114, Pressed = 130 } -- its frames
local SHOT_THREE = 90 -- where the third shot goes on in it

-- One rank of heavy pieces and one of pawns a side, on a board of six.
local BACK = { "Rook", "Knight", "Queen", "King", "Bishop", "Rook" }
local TALL: { [string]: number } = { King = 1.2, Queen = 1.1, Bishop = 1, Knight = 0.95, Rook = 0.85, Pawn = 0.7 }
local SQUARE = 0.7
local HIS_PAWN = 4 -- the one in front of the king

type Table_ = { Pawn: Model, Cup: Model, Clock: Model }

local function squareAt(file: number, rank: number): CFrame
	return TABLE * CFrame.new((file - 3.5) * SQUARE, TOP, (rank - 3.5) * SQUARE)
end

local function cup(): Model
	local paper, lid = Color3.fromRGB(236, 226, 206), Marble.Lacquer
	return Build.model("Cup", {
		Build.disc(0.4, 0.62, CFrame.new(0, 0.31, 0), paper),
		Build.disc(0.43, 0.24, CFrame.new(0, 0.3, 0), Marble.Gold),
		Build.disc(0.46, 0.09, CFrame.new(0, 0.66, 0), lid),
	})
end

-- The digits over the clock, for everybody who is waiting.
local function digits(clock: Model, stage: Stage): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(2.4, 0.9)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 1.35, 0)
	gui.LightInfluence = 0
	gui.Adornee = clock.PrimaryPart :: any
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.TextScaled = true
	text.TextColor3, text.TextStrokeColor3 = IVORY, Marble.Lacquer
	text.TextStrokeTransparency = 0
	text.FontFace = Font.new(Config.Art.Fonts.Clock.Family, Enum.FontWeight.Bold)
	text.Parent = gui
	gui.Parent = clock
	stage.SceneMaid:Add(gui)
	return text
end

-- Everything that has been waiting for him. It stays for the whole scene.
local function waiting(stage: Stage): Table_
	if stage.Memory.Table then
		return stage.Memory.Table
	end
	Marble.table(2.45, stage.SceneMaid).Place(stage.Origin * TABLE)
	local own: any = {}
	local function put(kind: string, file: number, rank: number, his: boolean): Model
		local color = if his then Marble.Ivory else Marble.Lacquer
		local piece = Props.put(stage, Marble.piece(kind, TALL[kind], color, 0.3), true)
		piece:PivotTo(stage.Origin * squareAt(file, rank))
		return piece
	end
	for file, kind in BACK do
		put(kind, file, 6, true)
		put(kind, file, 1, false)
		put("Pawn", file, 2, false)
		local pawn = put("Pawn", file, 5, true)
		if file == HIS_PAWN then
			own.Pawn = pawn
		end
	end
	local clock =
		Props.put(stage, Pieces.prop("Clock", CLOCK_LONG, { Color = Marble.Lacquer, Trim = Marble.Gold }), true)
	clock:PivotTo(stage.Origin * CLOCK)
	own.Clock = clock
	own.Cup = Props.put(stage, cup(), true)
	stage.Memory.Table = own
	return own
end

-- before: seconds of the scene that are over. unseen: the clock isn't in the picture, one only hears it.
local function runs(stage: Stage, table_: Table_, before: number, unseen: boolean?)
	if not unseen then
		local text = digits(table_.Clock, stage)
		stage.Maid:Add(text.Parent :: any)
		stage:Each(function(t)
			text.Text = string.format("0:%02d", math.max(0, LEFT - math.floor((before + t) / TICKS)))
		end)
	end
	local first = TICKS - before % TICKS
	for at = first, stage.Seconds, TICKS do
		stage:Sound("SceneClick", at)
	end
end

-- The cup is in his right hand, upright, whatever the wrist does.
local function holds(stage: Stage, table_: Table_, tips: (t: number) -> number)
	stage:After(function(t)
		local own = stage.Cast[1]
		if own then
			local hand = Hands.at(own, "Right")
			local ahead = own.Root.CFrame.Rotation
			table_.Cup:PivotTo(
				CFrame.new(hand) * ahead * CFrame.new(-0.12, -0.25, -0.24) * CFrame.Angles(math.rad(tips(t)), 0, 0)
			)
		end
	end)
end

local function look(stage: Stage)
	stage:Grade({ Saturation = -0.35, Contrast = 0.14, Brightness = -0.02 })
	Air.motes(stage, Vector3.new(0, 4, 0), Vector3.new(12, 8, 12), { Count = 24, Color = IVORY, Size = 0.08 })
end

local WALK_SPEED = 0.95

local function clockRuns(stage: Stage)
	look(stage)
	local table_ = waiting(stage)
	Props.chair(stage, stage.Origin * CFrame.new(0, 0, 0.05))
	runs(stage, table_, 0)
	stage:Pose(1, "Strolls", { Speed = WALK_SPEED, Fade = 0 })
	stage:Rim(1, GOLD, { Side = 1 })
	for at = 0.25, stage.Seconds, 0.5 / WALK_SPEED do
		stage:Sound("SceneStep", at)
	end
	holds(stage, table_, function()
		return 0
	end)
end

local function sitsDown(stage: Stage)
	look(stage)
	local table_ = waiting(stage)
	Props.chair(stage, stage.Origin * CFrame.new(0, 0, 0.05))
	runs(stage, table_, 1.4, true)
	stage:Pose(1, "Late", { Fade = 0 })
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Focus(6, 4, 0.35)
	stage:Sound("SceneThump", SAT_AT)
	stage:Sound("SceneTok", PUT_AT)
	local rests = stage.Origin * CFrame.new(1.95, TOP, -2.1)
	stage:After(function(t)
		local own = stage.Cast[1]
		if not own or t >= PUT_AT then
			table_.Cup:PivotTo(rests)
			return
		end
		local sip = Props.smooth((t * FPS - 31) / 6) * Props.smooth((51 - t * FPS) / 5)
		table_.Cup:PivotTo(
			CFrame.new(Hands.at(own, "Right"))
				* own.Root.CFrame.Rotation
				* CFrame.new(-0.12, -0.25, -0.24)
				* CFrame.Angles(math.rad(48 * sip), 0, 0)
		)
	end)
end

local function firstMove(stage: Stage)
	look(stage)
	local table_ = waiting(stage)
	Props.chair(stage, stage.Origin * CFrame.new(0, 0, 0.05))
	runs(stage, table_, 2.9)
	stage:Pose(1, "Late", { From = SHOT_THREE / FPS, Fade = 0 })
	stage:Rim(1, GOLD, { Side = 1 })
	local pressed = (FIRST_MOVE.Pressed - SHOT_THREE) / FPS
	stage:Sound("SceneTok", (FIRST_MOVE.To - SHOT_THREE) / FPS)
	stage:Sound("SceneSet", pressed)
	table_.Cup:PivotTo(stage.Origin * CFrame.new(1.95, TOP, -2.1))
	stage:Each(function(t)
		local u = Props.smooth((t * FPS + SHOT_THREE - FIRST_MOVE.From) / (FIRST_MOVE.To - FIRST_MOVE.From))
		local from, to = squareAt(HIS_PAWN, 5), squareAt(HIS_PAWN, 3)
		table_.Pawn:PivotTo(stage.Origin * from:Lerp(to, u) * CFrame.new(0, 0.25 * math.sin(u * math.pi), 0))
	end)
end

return { ["The clock is running"] = clockRuns, ["Sits down"] = sitsDown, ["First move"] = firstMove }
