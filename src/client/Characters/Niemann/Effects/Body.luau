--!strict
-- What belongs to his body: the ribbons of his string, the board he reads while he blocks, the card he draws, and the ring of
-- bulbs while he leads.

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Card = require("../Card")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glitter = require("../Glitter")
local Hands = require("../../../Moves/Hands")
local Marquee = require("../Marquee")
local RunService = game:GetService("RunService")
local Shared = require("../../../Moves/SharedEffects")
local Sign = require("../Sign")
local Sounds = require("../../../Sound/Sounds")
local Swings = require("../../../Moves/Swings")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local GOLD, RASPBERRY, IVORY, VIOLET = Glitter.Gold, Glitter.Raspberry, Glitter.Ivory, Glitter.Violet
local LEAD = 5 -- frames before the contact at which a ribbon begins

------------------------------------------------------------------------------------------------
-- The string
------------------------------------------------------------------------------------------------

local ARC: Swings.Style = { Color = GOLD, Core = IVORY, Awake = RASPBERRY, Radius = 5, Width = 1.25, Seconds = 0.19 }

local function swing(limb: string, wide: number, papers: number, ...: Swings.Cut): ClientTypes.Effect
	local arc = Swings.strike(ARC, ...)
	return function(cue)
		local move = cue.Move
		if not move then
			return
		end
		task.spawn(arc, cue)
		cue:Wait(math.max(0, move.Startup - LEAD))
		local part = Hands.limb(cue.Body, limb)
		Fx.trail(part, Vector3.new(0, -wide / 2, 0), Vector3.new(0, wide / 2, 0), GOLD, 0.15, cue.Maid)
		if cue.Body.Model:GetAttribute("Awake") then
			Fx.trail(part, Vector3.new(0, -wide, 0), Vector3.new(0, -wide / 2, 0), RASPBERRY, 0.22, cue.Maid)
		end
		cue:Wait(LEAD)
		if cue.Detail > 0.4 then
			Glitter.confetti(CFrame.lookAlong(part.Position, cue.Body.Root.CFrame.LookVector), papers, 14)
		end
	end
end

-- The hat that isn't there: something glitters where it would be, all the way up.
local throwsUp = swing("RightHand", 1.3, 4, { Up = 0.6, Roll = 112, From = 80, To = -120, Radius = 5.4, Width = 1.5 })
local function uppercut(cue: Cue)
	task.spawn(throwsUp, cue)
	cue:Wait((if cue.Move then cue.Move.Startup else 13) + 1)
	local from = Hands.at(cue.Body, "Right")
	for i = 1, 4 do
		Glitter.flashbulb(from + Vector3.new(0, i * 1.8, 0), 1.2 + i * 0.3)
		cue:Wait(3)
	end
end

local divesDown = swing("UpperTorso", 1.8, 6, { Up = 0.2, Roll = 80, From = -150, To = 70, Radius = 5.4, Width = 1.7 })
local lands = (Shared :: any).M1_DownslamHit :: ClientTypes.Effect
local function downslamHit(cue: Cue)
	task.spawn(lands, cue)
	local victim = cue.Victim
	if victim then
		Glitter.confetti(CFrame.lookAlong(Hands.feet(victim), Vector3.yAxis), math.ceil(12 * cue.Detail), 22)
	end
end

------------------------------------------------------------------------------------------------
-- Block
------------------------------------------------------------------------------------------------

-- A small folding board, open towards him, squares towards everybody else.
local function block(cue: Cue)
	local parts: { BasePart } = {}
	for side = -1, 1, 2 do
		local half = CFrame.Angles(0, math.rad(-14 * side), 0) * CFrame.new(0.72 * side, 0, 0)
		table.insert(parts, Build.part("Block", Vector3.new(1.44, 2.3, 0.1), half, GOLD))
		table.insert(parts, Build.part("Block", Vector3.new(1.3, 2.16, 0.14), half, IVORY))
		for x = 0, 1 do
			for y = 0, 3 do
				if (x + y + (side + 1) / 2) % 2 == 0 then
					local where = half * CFrame.new(-0.325 + x * 0.65, -0.81 + y * 0.54, 0)
					table.insert(parts, Build.part("Block", Vector3.new(0.65, 0.54, 0.18), where, VIOLET))
				end
			end
		end
	end
	local menu = Build.model("Menu", parts)
	local chest = Hands.limb(cue.Body, "UpperTorso")
	Build.attach(menu, chest, CFrame.new(0, 0.35, -1.85) * CFrame.Angles(math.rad(8), 0, 0))
	cue.Maid:Add(menu)
end

------------------------------------------------------------------------------------------------
-- The card he draws
------------------------------------------------------------------------------------------------

local CARD_SECONDS = 1.5

-- It spins over his head, stops, can be read, and drops into the lanyard.
local function card(cue: Cue)
	local print = Card.print(cue.Data.Card)
	if not print then
		return
	end
	local body = cue.Body
	local parts = Sign.board(Vector3.new(2.1, 2.9, 0.12), CFrame.identity, "", print.Color, print.Ink, GOLD)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Sign.write(parts[2], print.Word, print.Ink, {
			Face = face,
			Fill = UDim2.fromScale(0.86, 0.4),
			At = UDim2.fromScale(0.5, 0.42),
		})
		Sign.write(parts[2], print.Name, print.Ink, {
			Face = face,
			Fill = UDim2.fromScale(0.86, 0.16),
			At = UDim2.fromScale(0.5, 0.8),
		})
	end
	local model = Build.model("Card", parts)
	model.Parent = workspace:FindFirstChild("Effects")
	local shown = false
	Timeline.add(CARD_SECONDS, function(t)
		local eye = workspace.CurrentCamera.CFrame.Position
		local over = body.Root.Position + Vector3.new(0, 5.4, 0)
		local into = body.Root.Position + body.Root.CFrame.LookVector * 0.7
		local rise = math.clamp(t / 0.2, 0, 1)
		local fall = math.clamp((t - 0.86) / 0.14, 0, 1)
		local at = into:Lerp(over, (1 - (1 - rise) ^ 3) * (1 - fall * fall))
		local toEye = Vector3.new(eye.X - at.X, (eye.Y - at.Y) * 0.4, eye.Z - at.Z)
		local turn = (1 - math.clamp(t / 0.32, 0, 1)) ^ 2 * math.pi * 5
		if toEye.Magnitude > 0.1 then
			model:PivotTo(CFrame.lookAlong(at, toEye.Unit) * CFrame.Angles(0, turn, 0))
		end
		model:ScaleTo(math.max(0.12, math.min(rise, 1 - fall * 0.9)))
		if t > 0.32 and not shown then
			shown = true
			Glitter.flashbulb(at, 2.6)
		end
	end, function()
		model:Destroy()
	end)
	Sounds.play("CardFlips", body.Root, { Character = "Niemann", Volume = if cue.Mine then 1 else 0.4 })
end

------------------------------------------------------------------------------------------------
-- As long as it lasts
------------------------------------------------------------------------------------------------

local RUN_EVERY = 0.12 -- seconds: the light that runs round the ring
local PAPER_EVERY = 0.22

local function aura(cue: Cue)
	local body = cue.Body
	local model = body.Model
	local lit = model:GetAttribute("Bulbs") :: number? or 12
	local step, sinceStep, sincePaper = 0, 0, 0
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness = GOLD, 12, 0.9
	lamp.Parent = Hands.limb(body, "UpperTorso")
	cue.Maid:Add(lamp)
	cue.Maid:Connect(RunService.RenderStepped, function(dt: number)
		local ring = body.Costume.Marquee
		if not ring then
			return
		end
		sinceStep += dt
		sincePaper += dt
		if sincePaper > PAPER_EVERY and cue.Detail > 0.4 then
			sincePaper = 0
			Glitter.confetti(CFrame.lookAlong(body.Root.Position + Vector3.new(0, 2.6, 0), Vector3.yAxis), 1, 5)
		end
		if sinceStep < RUN_EVERY then
			return
		end
		sinceStep, step = 0, step + 1
		local now = model:GetAttribute("Bulbs") :: number? or 0
		for gone = now + 1, lit do -- this one has just burst
			local bulb = ring:FindFirstChild("Bulb" .. gone) :: BasePart?
			if bulb then
				Fx.star(bulb.Position, 1.8, IVORY)
				Sounds.play("BulbBreaks", bulb.Position, { Character = "Niemann" })
			end
		end
		lit = now
		Marquee.show(ring, now, step)
	end)
end

-- Everybody goes home; what is left of his evening is on the floor.
local function awakens(body: ClientTypes.Body)
	Glitter.confetti(CFrame.lookAlong(body.Root.Position + Vector3.new(0, 2, 0), Vector3.yAxis), 30, 30)
end

local function leading(cue: Cue)
	awakens(cue.Body)
	aura(cue)
	-- For a moment they are all as bright as they get.
	local began = Bodies.time(cue.Body)
	Hands.draw(cue.Body, 30, function()
		local ring = cue.Body.Costume.Marquee
		if ring and Bodies.time(cue.Body) - began < 0.5 then
			Marquee.show(ring, 12, nil)
		end
	end)
end

return {
	M1_1 = swing("RightHand", 0.8, 3, { Up = 1.1, Roll = 20, From = -100, To = 20 }),
	M1_2 = swing("LeftHand", 1, 3, { Up = 1, Roll = 8, From = -45, To = 115 }),
	M1_3 = swing(
		"RightLowerArm",
		1.3,
		5,
		{ Up = 1, Roll = 6, From = -190, To = 80, Radius = 4.8, Width = 1.4, Seconds = 0.22 }
	),
	M1_4 = swing(
		"Head",
		1.6,
		7,
		{ Up = 0.4, Roll = 84, From = -115, To = 50, Radius = 5.4, Width = 1.6, Seconds = 0.22 }
	),
	M1_Uppercut = uppercut,
	M1_Downslam = divesDown,
	M1_DownslamHit = downslamHit,
	DashStrike = swing("RightHand", 1.4, 6, { Up = 0.6, Roll = 30, From = 70, To = -90, Radius = 5.2, Width = 1.4 }),
	Block = block,
	Card = card,
	Aura = leading,
}
