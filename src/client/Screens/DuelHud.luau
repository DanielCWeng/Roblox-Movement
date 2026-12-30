--!strict
--[[
	DuelHud: what belongs to a duel, along the top: both healths, the score in squares, the big clock in the middle. Before
	each round it counts down, and says what it says before every game.
]]

local Bodies = require("../Bodies")
local Box = require("./Kit/Box")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Emblem = require("./Shared/Emblem")
local HealthBar = require("./Kit/HealthBar")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local Players = game:GetService("Players")
local Rival = require("./Shared/Rival")
local Shape = require("./Kit/Shape")
local Sounds = require("../Sound/Sounds")
local Theme = require("./Kit/Theme")
local TopPlace = require("./Shared/TopPlace")
local Words = require("./Words")
local Write = require("./Kit/Write")

local WIDTH = 760
local HIGH = 58
local WINS = math.ceil(Config.Game.Duel.BestOf / 2)
local START_SHOWN_SECONDS = 1.2 -- "Start the clocks." stays this long
local HURRY_SECONDS = 10

local BIG = 132 -- high enough for the countdown's numbers

local DuelHud = { Order = Look.Layers.Strips, Top = HIGH + 6 }

type Side = {
	Bar: HealthBar.HealthBar,
	Name: TextLabel,
	Points: { Frame },
	Plate: Frame,
	Emblem: Frame?,
	Character: string?,
	EmblemSize: number,
	Mirrored: boolean,
}

function DuelHud.Shows(now: Now.Now): boolean
	return now.InDuel and not now.InScene and now.PageKind ~= "Whole"
end

local function side(strip: Frame, width: number, mirrored: boolean, small: boolean): Side
	local x = if mirrored then 1 else 0
	local plate = Make("Frame", {
		Name = if mirrored then "Theirs" else "Mine",
		AnchorPoint = Vector2.new(x, 0),
		Position = UDim2.fromScale(x, 0),
		Size = UDim2.fromOffset(width, HIGH),
		Parent = strip,
	})
	local emblem = if small then 0 else HIGH - 4
	local from = if small then 0 else emblem + 8
	local bar = HealthBar.new({
		AnchorPoint = Vector2.new(x, 1),
		Position = UDim2.new(x, if mirrored then -from else from, 1, -4),
		Size = UDim2.new(1, -from, 0, if small then 20 else 26),
		Parent = plate,
	}, { Number = if small then Look.Small else Look.Body, Mirrored = mirrored })
	local points = {}
	for i = 1, WINS do
		local face = Box({
			Name = "Point",
			AnchorPoint = Vector2.new(1 - x, 0),
			Position = UDim2.new(1 - x, (if mirrored then 1 else -1) * (i - 1) * 21, 0, 4),
			Size = UDim2.fromOffset(17, 17),
			Parent = plate,
		}, { Face = "Shade", Line = 2, Shadow = 0 })
		points[i] = face
	end
	local name = Write.over(plate, "", {
		Name = "Who",
		TextSize = if small then Look.Small else Look.Body,
		TextScaled = true,
		TextXAlignment = if mirrored then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left,
		AnchorPoint = Vector2.new(x, 0),
		Position = UDim2.new(x, if mirrored then -from else from, 0, 0),
		Size = UDim2.new(1, -from - WINS * 21 - 6, 0, 24),
	})
	Make(
		"UITextSizeConstraint",
		{ MinTextSize = 11, MaxTextSize = if small then Look.Small else Look.Body, Parent = name }
	)
	return {
		Bar = bar,
		Name = name,
		Points = points,
		Plate = plate,
		Emblem = nil,
		Character = nil,
		EmblemSize = emblem,
		Mirrored = mirrored,
	}
end

local function show(one: Side, body: ClientTypes.Body?, character: string?, name: string, wins: number, dt: number)
	if one.Name.Text ~= name then
		one.Name.Text = name
	end
	for i, point in one.Points do
		point.BackgroundColor3 = Theme.color(if i <= wins then "Brass" else "Shade")
	end
	if character ~= one.Character and one.EmblemSize > 0 then
		one.Character = character
		if one.Emblem then
			one.Emblem:Destroy()
		end
		local x = if one.Mirrored then 1 else 0
		one.Emblem = Emblem(character, one.EmblemSize, {
			AnchorPoint = Vector2.new(x, 0),
			Position = UDim2.fromScale(x, 0),
			Parent = one.Plate,
		})
	end
	local model = if body then body.Model else nil
	local health = if model then (model:GetAttribute("Health") :: number?) or 0 else 0
	local max = if model then (model:GetAttribute("MaxHealth") :: number?) or 100 else 100
	one.Bar:show(health, max, dt)
end

function DuelHud.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local props, width = TopPlace.of(shape, WIDTH)
	props.Name = "Strip"
	props.Size = UDim2.fromOffset(width, HIGH)
	props.Parent = root
	local strip = Make("Frame", props)
	local small = shape.Compact
	local clockWidth = if small then 84 else 118
	local each = (width - clockWidth) / 2 - 10
	local mine, theirs = side(strip, each, false, small), side(strip, each, true, small)
	local case = Box({
		Name = "Clock",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(clockWidth, HIGH - 6),
		Parent = strip,
	}, { Face = "Walnut" })
	local glass = Make("Frame", {
		Name = "Glass",
		Position = 5,
		Size = UDim2.new(1, -10, 1, -10),
		BackgroundColor3 = "Display",
		Parent = case,
	})
	local time = Make("TextLabel", {
		Name = "Time",
		Font = "Clock",
		TextSize = if small then 24 else 32,
		Size = UDim2.fromScale(1, 1),
		Parent = glass,
	})

	local middle = Make("Frame", {
		Name = "Middle",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, if shape.Compact then 0.36 else 0.34),
		Size = UDim2.new(1, 0, 0, BIG + 40),
		Parent = root,
	})
	local scale = Make("UIScale", { Parent = middle })
	local big = Write.over(middle, "", { Name = "Big", Font = "Display", Size = UDim2.new(1, 0, 0, BIG) })
	local below = Write.over(middle, "", {
		Name = "Below",
		TextSize = Look.Big,
		Position = UDim2.fromOffset(0, BIG - 10),
		Size = UDim2.new(1, 0, 0, 30),
	})
	local huge = if shape.Compact then 72 else 104
	local wordy = if shape.Portrait then 34 elseif shape.Compact then 44 else 64
	local said = ""
	local function say(text: string, small_: string, size: number)
		if text .. small_ ~= said then
			said = text .. small_
			big.Text, below.Text = text, small_
			big.TextSize = size
			if text ~= "" then
				Motion.pop(scale, 1.3)
			end
		end
	end

	local lastCount = 0
	local fightingSince = 0
	local stage = ""
	local before = { 0, 0 }
	return function(dt)
		local duel: any = ClientState.State.Duel
		if not duel then
			return
		end
		if duel.Stage ~= stage then
			stage = duel.Stage
			fightingSince = os.clock()
			lastCount = 0
		end
		local own = Bodies.mine()
		show(mine, own, if own then own.Character.Id else nil, Players.LocalPlayer.DisplayName, duel.Score[1], dt)
		show(theirs, Rival.body(), Rival.character(), Rival.name(), duel.Score[2], dt)
		local left = math.max(0, duel.EndsAt - workspace:GetServerTimeNow())
		local sudden = stage == "Fighting" and (duel.SuddenDeath == true or left == 0)
		local seconds = if stage == "Fighting" then math.ceil(left) else Config.Game.Duel.RoundSeconds
		time.Text = string.format("%d:%02d", seconds // 60, seconds % 60)
		glass.BackgroundColor3 = Theme.color(
			if sudden then "Flag" elseif stage == "Fighting" and seconds <= HURRY_SECONDS then "Brass" else "Display"
		)
		if stage == "Countdown" then
			before = { duel.Score[1], duel.Score[2] }
			local count = math.ceil(left)
			local round = Words.round(duel.Round or duel.Score[1] + duel.Score[2] + 1)
			if count > Config.Game.Duel.CountdownSeconds then
				say(round, "", wordy)
			else
				say(tostring(count), round, huge)
				if count ~= lastCount then
					lastCount = count
					Sounds.play("Press")
				end
			end
		elseif stage == "BetweenRounds" then
			local won, lost = duel.Score[1] > before[1], duel.Score[2] > before[2]
			say(
				`{duel.Score[1]} : {duel.Score[2]}`,
				if won then Words.RoundWon elseif lost then Words.RoundLost else Words.RoundDrawn,
				huge
			)
		elseif sudden then
			say(Words.SuddenDeath, "", wordy)
		elseif os.clock() - fightingSince < START_SHOWN_SECONDS then
			say(Words.StartClocks, "", wordy)
		else
			say("", "", wordy)
		end
	end
end

return DuelHud
