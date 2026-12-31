--!strict
-- Gotham's emotes: pose, props and sound by the emote's id. The poses are in Poses/Acting and Poses/Stance.

local Build = require("../../Model/Build")
local Chat = require("./Chat")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Hands = require("../../Moves/Hands")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")
local Rook = require("./Rook")
local Sounds = require("../../Sound/Sounds")
local Timeline = require("../../Fx/Timeline")
local Words = require("../../Screens/Words")

type Cue = ClientTypes.Cue

local COLORS = Config.Art.Colors
local IVORY, EBONY = Build.rgb(COLORS.Ivory), Build.rgb(COLORS.Ebony)
local FELT, WALNUT = Color3.fromRGB(47, 93, 80), Color3.fromRGB(107, 68, 48)

local function put(model: Model, cue: Cue)
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(model)
end

local function stroke(parent: Model, color: Color3): (from: Vector3, to: Vector3, share: number, on: CFrame) -> ()
	local part = Build.part("Block", Vector3.one * 0.1, Pool.Away, color, { Anchored = true, Shadow = false })
	part.Parent = parent
	return function(from, to, share, on)
		if share <= 0 then
			part.CFrame = Pool.Away
			return
		end
		local tip = from:Lerp(to, math.min(1, share))
		local way = tip - from
		part.Size = Vector3.new(0.14, 0.06, math.max(0.05, way.Magnitude))
		part.CFrame = on * CFrame.lookAt((from + tip) / 2, tip, Vector3.zAxis)
	end
end

-- A board folds open beside him; one arrow, underlined twice, always.
local BOARD = { Wide = 3.6, Tall = 2.7 }
local function whiteboard(cue: Cue)
	local body = cue.Body
	local parts = {
		Build.part("Block", Vector3.new(BOARD.Wide + 0.3, BOARD.Tall + 0.3, 0.16), CFrame.new(0, 0, 0.1), WALNUT),
		Build.part("Block", Vector3.new(BOARD.Wide, BOARD.Tall, 0.16), CFrame.identity, IVORY),
	}
	for side = -1, 1, 2 do
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.new(0.16, 4.6, 0.16),
				CFrame.new(side * 1.5, -2, 0.35) * Build.turn(8, 0, 0),
				WALNUT
			)
		)
	end
	local board = Build.model("Whiteboard", parts)
	put(board, cue)
	local ink = Color3.fromRGB(96, 68, 160)
	local draws = {
		{
			Draw = stroke(board, ink),
			From = Vector3.new(1.1, -0.1, -0.1),
			To = Vector3.new(-1, 0.8, -0.1),
			At = 26,
			Ends = 44,
		},
		{
			Draw = stroke(board, ink),
			From = Vector3.new(-1, 0.8, -0.1),
			To = Vector3.new(-0.45, 0.85, -0.1),
			At = 44,
			Ends = 47,
		},
		{
			Draw = stroke(board, ink),
			From = Vector3.new(-1, 0.8, -0.1),
			To = Vector3.new(-0.75, 0.35, -0.1),
			At = 47,
			Ends = 50,
		},
		{
			Draw = stroke(board, EBONY),
			From = Vector3.new(1.1, -0.6, -0.1),
			To = Vector3.new(-1.1, -0.6, -0.1),
			At = 60,
			Ends = 70,
		},
		{
			Draw = stroke(board, EBONY),
			From = Vector3.new(1.1, -0.85, -0.1),
			To = Vector3.new(-1.1, -0.85, -0.1),
			At = 80,
			Ends = 90,
		},
	}
	-- To his right and a little ahead, turned so that both he and whoever watches can read it.
	local at = CFrame.lookAlong(Hands.feet(body), cue.At.LookVector) * CFrame.new(2.7, 3.9, -2.2) * Build.turn(0, 24, 0)
	local squeaks = 0
	cue.Maid:Add(Hands.draw(body, 150, function(frame)
		local open = math.clamp((frame - 6) / 10, 0, 1) * math.clamp((146 - frame) / 8, 0, 1)
		local here = at * CFrame.new(0, -3.4 * (1 - open), 0) * CFrame.Angles(math.rad(-84) * (1 - open), 0, 0)
		board:PivotTo(if open > 0 then here else Pool.Away)
		for i, one in draws do
			one.Draw(one.From, one.To, if open < 1 then 0 else (frame - one.At) / (one.Ends - one.At), here)
			if frame > one.At and squeaks < i then
				squeaks = i
				Sounds.play("Squeak", at.Position, { Character = "Gotham" })
			end
		end
	end))
	cue:Wait(150)
end

-- Off with it, and the cord brings it back.
local THROWN, BACK = 34, 68
local function headsetThrow(cue: Cue)
	local body = cue.Body
	local worn = body.Costume.HeadsetNeck :: any
	local flies = Build.model("Headset", {
		Build.part("Block", Vector3.new(1.5, 0.2, 0.24), CFrame.new(0, 0.6, 0), EBONY),
		Build.part("Block", Vector3.new(0.2, 0.7, 0.24), CFrame.new(-0.7, 0.3, 0), EBONY),
		Build.part("Block", Vector3.new(0.2, 0.7, 0.24), CFrame.new(0.7, 0.3, 0), EBONY),
		Build.part("Block", Vector3.new(0.3, 0.66, 0.6), CFrame.new(-0.62, -0.1, 0), Rook.Brass),
		Build.part("Block", Vector3.new(0.3, 0.66, 0.6), CFrame.new(0.62, -0.1, 0), Rook.Brass),
	})
	put(flies, cue)
	local cord: { BasePart } = {}
	for i = 1, 7 do
		cord[i] = Pool.take("Block", Vector3.one * 0.1, Pool.Away, { Color = EBONY })
	end
	local function show(on: boolean)
		for _, part in if worn then worn:GetDescendants() else {} do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = if on then 0 else 1
			end
		end
	end
	cue.Maid:Add(function()
		show(true)
		for _, part in cord do
			Pool.give(part)
		end
	end)
	local hidden = false
	cue.Maid:Add(Hands.draw(body, 110, function(frame)
		local neck = body.Root.CFrame * CFrame.new(0, 1.6, 0)
		if frame < 12 or frame > BACK + 2 then
			if hidden then
				hidden = false
				show(true)
				Sounds.play("Snap", neck.Position, { Character = "Gotham" })
			end
			flies:PivotTo(Pool.Away)
			for _, part in cord do
				part.CFrame = Pool.Away
			end
			return
		elseif not hidden then
			hidden = true
			show(false)
		end
		local at: CFrame
		if frame < THROWN then
			at = body.Root.CFrame.Rotation + Hands.at(body, "Right") + Vector3.new(0, 0.3, 0)
		else
			local u = (frame - THROWN) / (BACK - THROWN)
			local out = math.sin(math.min(1, u * 1.15) * math.pi) ^ 0.8 * 9
			at = neck * CFrame.new(0, 1.4 * math.sin(u * math.pi), -out) * CFrame.Angles(u * 12, u * 5, 0)
		end
		flies:PivotTo(at)
		-- The cord sags as long as it isn't taut.
		local from, to = neck.Position, at.Position
		local slack = math.max(0, 9 - (to - from).Magnitude) * 0.16
		local function point(i: number): Vector3
			local s = i / #cord
			return from:Lerp(to, s) - Vector3.new(0, slack * 4 * s * (1 - s), 0)
		end
		for i, part in cord do
			local a, b = point(i - 1), point(i)
			part.Size = Vector3.new(0.1, 0.1, math.max(0.05, (b - a).Magnitude))
			part.CFrame = CFrame.lookAt((a + b) / 2, b + Vector3.new(0, 0.001, 0))
		end
	end))
	cue:Wait(110)
end

-- The sign that says it, and he taps it until everybody has read it.
local function readTheBoard(cue: Cue)
	local body = cue.Body
	local sign = Build.model("Sign", {
		Build.part("Block", Vector3.new(2.5, 1.4, 0.14), CFrame.new(0, 0, 0.06), Rook.Brass),
		Build.part("Block", Vector3.new(2.3, 1.2, 0.16), CFrame.identity, FELT, { Name = "Face" }),
	})
	local face = sign:FindFirstChild("Face") :: BasePart
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(230, 120)
	gui.Parent = face
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size, text.Position = UDim2.fromScale(0.6, 0.8), UDim2.fromScale(0.36, 0.1)
	text.Text, text.TextScaled, text.TextColor3 = "ROOK", true, IVORY
	text.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	text.Parent = gui
	put(sign, cue)
	local rook = Pieces.piece("Rook", 0.8, { Color = IVORY, Trim = EBONY })
	put(rook, cue)
	local taps = { 24, 38, 52 }
	local next = 1
	cue.Maid:Add(Hands.draw(body, 100, function(frame)
		local up = math.clamp((frame - 6) / 8, 0, 1) * math.clamp((96 - frame) / 8, 0, 1)
		if up <= 0 then
			sign:PivotTo(Pool.Away)
			rook:PivotTo(Pool.Away)
			return
		end
		if taps[next] and frame >= taps[next] then
			next += 1
			Sounds.play("SignTap", sign:GetPivot().Position, { Character = "Gotham" })
		end
		local last = taps[next - 1]
		local jolt = if last then math.exp(-(frame - last) / 3) * 0.1 else 0
		-- Held up in the left hand, its face to whoever stands in front.
		local at = CFrame.lookAlong(Hands.at(body, "Left"), body.Root.CFrame.LookVector)
			* CFrame.new(-0.75, 0.6 * up, -0.35 + jolt)
			* Build.turn(8, 0, 4)
		sign:PivotTo(at)
		rook:PivotTo(at * CFrame.new(0.72, -0.4, -0.22))
	end))
	cue:Wait(100)
end

-- He doesn't look, and his chat tries to help. It isn't good at that.
local COMFORT = { First = 0.7, Every = 1.25, Seconds = 2.4 }
local function comfort(cue: Cue)
	cue:Wait(COMFORT.First * 60)
	local said = 0
	while cue.Body.Model.Parent do
		local text = Words.Comfort[said % #Words.Comfort + 1]
		said += 1
		local bubble = Chat.take(text)
		local side = if said % 2 == 0 then 1 else -1
		local from = Hands.limb(cue.Body, "Head").Position + cue.Body.Root.CFrame.RightVector * 2.1 * side
		Timeline.add(COMFORT.Seconds, function(t)
			local pop = math.clamp(t * COMFORT.Seconds / 0.12, 0, 1)
			bubble.Place(from + Vector3.new(0, 0.4 + 2.6 * t, 0), 0.8 * pop, math.clamp((t - 0.8) / 0.2, 0, 1))
		end, function()
			Chat.give(bubble)
		end)
		cue:Wait(COMFORT.Every * 60)
	end
end

return {
	FaceInHands = { Pose = "FaceInHands", Loop = true, Effect = comfort, Sound = "Sigh" },
	Whiteboard = { Pose = "Whiteboard", Effect = whiteboard },
	Lose = { Pose = "FaceInHands", Loop = true, Effect = comfort, Sound = "Sigh" }, -- after a duel he has lost
	HeadsetThrow = { Pose = "HeadsetThrow", Effect = headsetThrow, Sound = "RookThrow" },
	Pointer = { Pose = "Pointer", Effect = readTheBoard },
}
