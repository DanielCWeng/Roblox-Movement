--!strict
-- Wild Card's emotes: pose, props and sound by the emote's id. The poses are in Poses/Acting and Poses/Stance.

local Bodies = require("../../Bodies")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Fx = require("../../Fx/Fx")
local Glitter = require("./Glitter")
local Hands = require("../../Moves/Hands")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")
local Sign = require("./Sign")
local Sounds = require("../../Sound/Sounds")
local Timeline = require("../../Fx/Timeline")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local GOLD, RASPBERRY, IVORY, NIGHT = Glitter.Gold, Glitter.Raspberry, Glitter.Ivory, Glitter.Night

local function play(name: string, at: BasePart | Vector3, volume: number?)
	Sounds.play(name, at, { Character = "Niemann", Volume = volume })
end

local function put(model: Model, maid: ClientTypes.Maid?)
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	if maid then
		maid:Add(model)
	end
end

-- Frames of the clip at which a finger is on the microphone.
local TAPS = { 28, 42 }
local MIC_OUT, MIC_AWAY = 10, 140

local function micTap(cue: Cue)
	local body = cue.Body
	local mic = Pieces.prop("Microphone", 1.5, { Color = NIGHT, Trim = GOLD })
	put(mic, cue.Maid)
	local heard = 0
	cue.Maid:Add(Hands.draw(body, 170, function(frame)
		if frame < MIC_OUT or frame > MIC_AWAY then
			mic:PivotTo(Pool.Away)
			return
		end
		local at = CFrame.lookAlong(Hands.at(body, "Left"), body.Root.CFrame.LookVector)
			* CFrame.new(0, 0.55, -0.1)
			* Build.turn(22, 0, 0)
		mic:PivotTo(at)
		if TAPS[heard + 1] and frame >= TAPS[heard + 1] then
			heard += 1
			local head = (at * CFrame.new(0, 0.7, 0)).Position
			Fx.ring(CFrame.lookAlong(head, body.Root.CFrame.LookVector), 1.6 + heard * 0.6, 0.3, GOLD)
			play("MicThump", head)
		end
	end))
	cue:Wait(170)
end

-- The light goes out before he is done.
local CLAPS_AT, LEAVES_AT = 34, 176
local function bow(cue: Cue)
	local body = cue.Body
	local place, off = Glitter.spotlight(CFrame.new(Hands.feet(body)), 7, 16)
	cue.Maid:Add(off)
	local clapped, photos = false, 0
	cue.Maid:Add(Hands.draw(body, 260, function(frame)
		local flickers = if frame > LEAVES_AT - 12 and frame % 6 < 3 then 0.35 else 1
		place(CFrame.new(Hands.feet(body)), math.min(1, frame / 8) * (if frame > LEAVES_AT then 0 else flickers))
		if frame >= CLAPS_AT and not clapped then
			clapped = true
			play("Applause", body.Root)
			local up = CFrame.lookAlong(Hands.feet(body) + Vector3.new(0, 8, 0), Vector3.yAxis)
			Glitter.confetti(up, math.ceil(16 * cue.Detail), 10, 1.4)
		end
		if photos < 3 and frame > CLAPS_AT + 16 + photos * 24 then
			photos += 1
			local side = body.Root.CFrame * CFrame.new(photos * 5 - 10, 1.5, -11)
			Glitter.flashbulb(side.Position, 2.4)
		end
	end))
	cue:Wait(260)
end

local REACH = 14 -- studs within which somebody gets it
local KEEPS = 5 -- seconds they hold it
local WRITES = { 18, 26, 34, 42, 50, 60 } -- frames at which the pen turns round

local function autographOf(words: string): Model
	local sheet = Build.model("Autograph", {
		Build.part("Block", Vector3.new(1.25, 1.55, 0.06), CFrame.identity, IVORY, { Name = "Face" }),
		Build.part("Block", Vector3.new(1.05, 0.08, 0.08), CFrame.new(0, -0.45, 0), RASPBERRY),
	})
	local face = sheet:FindFirstChild("Face") :: BasePart
	for _, side in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Sign.write(face, words, RASPBERRY, { Face = side, Fill = UDim2.fromScale(0.9, 0.42) })
	end
	return sheet
end

local function nearest(own: Body): Body?
	local best: Body?, near = nil, REACH
	for _, other in Bodies.all() do
		local far = (other.Root.Position - own.Root.Position).Magnitude
		if other ~= own and far < near then
			best, near = other, far
		end
	end
	return best
end

-- It goes to whoever stands closest, asked for or not, and they have it in their hand for a while.
local function handOver(from: CFrame, to: Body)
	local sheet = autographOf("W.C.")
	put(sheet, to.Maid)
	Timeline.add(KEEPS, function(t)
		local seconds = t * KEEPS
		local held = CFrame.lookAlong(Hands.at(to, "Right"), to.Root.CFrame.LookVector) * CFrame.new(0.1, 0.8, -0.2)
		local u = math.clamp(seconds / 0.6, 0, 1)
		local flies = CFrame.new(0, 2.4 * math.sin(u * math.pi), 0) * CFrame.Angles(0, u * math.pi * 2, 0)
		sheet:PivotTo(if u < 1 then flies * from:Lerp(held, u) else held)
	end, function()
		Glitter.confetti(CFrame.lookAlong(sheet:GetPivot().Position, Vector3.yAxis), 6, 8, 1)
		sheet:Destroy()
	end)
end

local function signAutograph(cue: Cue)
	local body = cue.Body
	local pen = Build.model("Pen", {
		Build.part("Cylinder", Vector3.new(1.5, 0.24, 0.24), CFrame.new(0, 0.5, 0) * Build.turn(0, 0, 90), NIGHT),
		Build.part("Cylinder", Vector3.new(0.36, 0.28, 0.28), CFrame.new(0, 0.1, 0) * Build.turn(0, 0, 90), GOLD),
	})
	local sheet = autographOf("W.C.")
	put(pen, cue.Maid)
	put(sheet, cue.Maid)
	local label = (sheet:FindFirstChild("Face") :: any).SignFront.TextLabel :: TextLabel
	local backLabel = (sheet:FindFirstChild("Face") :: any).SignBack.TextLabel :: TextLabel
	label.Text, backLabel.Text = "", ""
	local strokes = 0
	local signed, given = false, false
	cue.Maid:Add(Hands.draw(body, 200, function(frame)
		local ahead = body.Root.CFrame.LookVector
		local left = CFrame.lookAlong(Hands.at(body, "Left"), ahead)
		if frame < 8 or given then
			sheet:PivotTo(Pool.Away)
		elseif frame < 66 then
			sheet:PivotTo(left * CFrame.new(0.35, 0.5, -0.25) * Build.turn(-50, 0, 0))
		else
			sheet:PivotTo(left * CFrame.new(0, 0.6, -0.3) * Build.turn(8, 0, 0))
		end
		if frame >= 12 and frame < 70 then
			local tip = CFrame.lookAlong(Hands.at(body, "Right"), ahead) * CFrame.new(0, -0.45, -0.1)
			pen:PivotTo(tip * Build.turn(24, 0, -20))
		else
			pen:PivotTo(Pool.Away)
		end
		if WRITES[strokes + 1] and frame >= WRITES[strokes + 1] then
			strokes += 1
			if strokes == 1 then
				play("PenScribble", body.Root)
			end
		end
		if strokes == #WRITES and not signed then
			signed = true
			label.Text, backLabel.Text = "W.C.", "W.C."
			play("PaperTears", body.Root)
		end
		if frame > 104 and signed and not given then
			local other = nearest(body)
			if other then
				given = true
				handOver(sheet:GetPivot(), other)
			end
		end
	end))
	cue:Wait(200)
end

local FLICKS = 44
local function collarFlick(cue: Cue)
	local body = cue.Body
	cue:Wait(FLICKS)
	local shoulder = (body.Root.CFrame * CFrame.new(0.7, 1.7, -0.6)).Position
	Fx.squares(CFrame.lookAlong(shoulder, body.Root.CFrame.RightVector + Vector3.new(0, 0.4, 0)), 7, 6, IVORY)
	Fx.star(shoulder, 1, GOLD)
	play("DustOff", shoulder)
end

return {
	MicTap = { Pose = "MicTap", Effect = micTap },
	Bow = { Pose = "Bow", Effect = bow },
	SignAutograph = { Pose = "SignAutograph", Effect = signAutograph },
	CollarFlick = { Pose = "CollarFlick", Effect = collarFlick },
	Lose = { Pose = "CollarFlick", Effect = collarFlick }, -- a duel he has lost is dust, too
}
