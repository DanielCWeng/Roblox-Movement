--!strict
--[[
	Party: it has won. The score that only it keeps, on a scrap of paper beside its head, and for as long as it celebrates the
	pose that goes with it. Both come from two attributes the server sets: "PigeonScore" and "Celebrates".
]]

local Animator = require("../../Anim/Animator")
local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Doubles = require("../../Scenes/Doubles")
local Fx = require("../../Fx/Fx")
local Look = require("./Look")
local RunService = game:GetService("RunService")

local LAYER, POSE = "Stance", "Celebrates"
local BESIDE = Vector3.new(2.5, 1.1, 0) -- studs from the head, as the camera sees it: the bar is over it
local WIDE, HIGH = 2.3, 1.15 -- studs
local SEEN_WITHIN = 70
local POP = 0.3 -- seconds a new point is too big

local Party = {}

type Sign = { Board: BillboardGui, Paper: Frame, Text: TextLabel, Edge: UIStroke }

local function make(head: BasePart): Sign
	local board = Instance.new("BillboardGui")
	board.Name = "Score"
	board.Adornee = head
	board.LightInfluence = 0
	board.MaxDistance = SEEN_WITHIN
	board.Size = UDim2.fromScale(WIDE * 1.5, HIGH * 1.5) -- room for the moment in which it is too big
	board.StudsOffset = BESIDE
	board.Enabled = false
	local paper = Instance.new("Frame")
	paper.AnchorPoint = Vector2.new(0.5, 0.5)
	paper.Position = UDim2.fromScale(0.5, 0.5)
	paper.Size = UDim2.fromScale(1 / 1.5, 1 / 1.5)
	paper.Rotation = 6
	paper.BackgroundColor3 = Look.Paper
	paper.BorderSizePixel = 0
	paper.Parent = board
	local edge = Instance.new("UIStroke")
	edge.Color = Look.Ink
	edge.Thickness = 2
	edge.Parent = paper
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(0.9, 0.86)
	text.Position = UDim2.fromScale(0.05, 0.07)
	text.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	text.TextScaled = true
	text.TextColor3 = Look.Ink
	text.Parent = paper
	board.Parent = head
	return { Board = board, Paper = paper, Text = text, Edge = edge }
end

local function pose(body: ClientTypes.Body, celebrates: boolean)
	local isOn = Animator.poseOf(body, LAYER) == POSE
	if celebrates and not Animator.isPlaying(body, LAYER) then
		Animator.play(body, POSE, LAYER, { Upper = true, FadeSeconds = 0.18 })
	elseif isOn and not celebrates then
		Animator.stop(body, LAYER, 0.2)
	end
end

function Party.wear(model: Model, maid: ClientTypes.Maid)
	local sign: Sign?
	local shown, since = 0, math.huge
	maid:Add(function()
		if sign then
			sign.Board:Destroy()
		end
	end)
	maid:Connect(RunService.Heartbeat, function(dt: number)
		local score = (model:GetAttribute("PigeonScore") :: number?) or 0
		local celebrates = model:GetAttribute("Celebrates") == true
		if score == 0 and shown == 0 and not celebrates then
			return
		end
		local body = Bodies.of(model)
		local head = model:FindFirstChild("Head") :: BasePart?
		if not body or not head then
			return
		end
		pose(body, celebrates)
		local s = sign or make(head)
		sign = s
		if score ~= shown then
			if score > shown then
				since = 0
				Look.sound("Point", body.Root)
				Fx.star(head.Position + Vector3.new(0, 1.6, 0), 1.8, Look.Orange)
			end
			shown = score
			s.Text.Text = `{score}–0`
		end
		since += dt
		local big = 1 + 0.5 * math.max(0, 1 - since / POP) ^ 2
		local wave = if celebrates then math.sin(since * 9) * 5 else 0
		s.Paper.Size = UDim2.fromScale(big / 1.5, big / 1.5)
		s.Paper.Rotation = 6 + wave
		s.Paper.BackgroundColor3 = if celebrates then Look.Orange else Look.Paper
		s.Board.Enabled = score > 0 and not Doubles.isCovered(body)
	end)
end

return Party
