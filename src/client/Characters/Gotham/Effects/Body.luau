--!strict
-- What belongs to his body: the rolled lesson in his fist, the sheet he blocks with, the chat that lengthens his punches, and
-- the card that says he has seen this before.

local Build = require("../../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Chat = require("../Chat")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Shared = require("../../../Moves/SharedEffects")
local Swings = require("../../../Moves/Swings")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local COLORS = Config.Art.Colors
local IVORY, EBONY, MINT = Build.rgb(COLORS.Ivory), Build.rgb(COLORS.Ebony), Build.rgb(COLORS.Mint)
local MAIN = Build.rgb(Characters.get("Gotham").Colors.Main)
local INK = Color3.fromRGB(43, 30, 74)

-- Awakened: three messages run ahead of the fist, as far as the punch reaches.
local function chatPunch(cue: Cue, limb: string)
	if not cue.Body.Model:GetAttribute("Awake") or cue.Detail < 0.3 then
		return
	end
	cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 11) - 1))
	local look = cue.Body.Root.CFrame.LookVector
	local from = Hands.at(cue.Body, limb)
	for i = 1, 3 do
		local bubble = Chat.take()
		Timeline.add(0.16 + 0.03 * i, function(t)
			local at = from + look * (1 + (3 + 1.6 * i) * (1 - (1 - t) ^ 2)) + Vector3.new(0, (i - 2) * 0.6 * t, 0)
			bubble.Place(at, 0.75 + 0.25 * t, math.clamp((t - 0.6) / 0.4, 0, 1))
		end, function()
			Chat.give(bubble)
		end)
	end
	Fx.streaks(CFrame.lookAlong(from, look), 2, 7, Chat.Lilac)
end

local function punch(name: string, limb: string): ClientTypes.Effect
	local plain = (Shared :: any)[name] :: ClientTypes.Effect
	return function(cue)
		task.spawn(plain, cue)
		chatPunch(cue, limb)
	end
end

-- The rolled sheet out of the back pocket, into the right hand, and back.
local function borrow(cue: Cue, hand: CFrame): ()
	for _, name in { "Sheet", "SheetBand" } do
		local part = cue.Body.Costume[name] :: any
		local weld = part and part:FindFirstChildOfClass("Weld")
		if part and weld then
			local limb, pocket = weld.Part0, weld.C0
			weld.Part0 = Hands.limb(cue.Body, "RightHand")
			weld.C0 = hand
			cue.Maid:Add(function()
				weld.Part0, weld.C0 = limb, pocket
			end)
		end
	end
end

-- From high on his right down across them: one swats a fly like that.
local swat = Swings.strike(
	{ Color = MAIN, Core = IVORY, Awake = Chat.Lilac, Radius = 5.2, Width = 1.4, Seconds = 0.2 },
	{ Up = 0.8, Roll = 24, From = -120, To = 80 }
)
local function hookWithSheet(cue: Cue)
	borrow(cue, CFrame.new(0, 0, -0.9) * CFrame.Angles(0, math.pi / 2, 0))
	task.spawn(swat, cue)
	chatPunch(cue, "Right")
end

-- Held up with both hands while he blocks: a lesson, with squares on it.
local function block(cue: Cue)
	local body = cue.Body
	local parts = { Build.part("Block", Vector3.new(2.3, 1.7, 0.08), CFrame.identity, IVORY) }
	for x = 0, 3 do
		for y = 0, 3 do
			if (x + y) % 2 == 0 then
				table.insert(
					parts,
					Build.part(
						"Block",
						Vector3.new(0.3, 0.3, 0.1),
						CFrame.new(-0.25 + x * 0.3, -0.45 + y * 0.3, 0),
						INK
					)
				)
			end
		end
	end
	for i = 0, 2 do
		table.insert(
			parts,
			Build.part("Block", Vector3.new(0.5, 0.08, 0.1), CFrame.new(-0.78, 0.4 - i * 0.3, 0), EBONY)
		)
	end
	local sheet = Build.model("Lesson", parts)
	for _, name in { "Sheet", "SheetBand" } do
		local rolled = body.Costume[name] :: any
		if rolled then
			rolled.Transparency = 1
			cue.Maid:Add(function()
				rolled.Transparency = 0
			end)
		end
	end
	Build.attach(sheet, Hands.limb(body, "UpperTorso"), CFrame.new(0, 0.72, -1.72) * CFrame.Angles(math.rad(10), 0, 0))
	cue.Maid:Add(sheet)
end

-- A small card beside him: the name of the move, and a tick.
local function seenItBefore(cue: Cue)
	local ok, move = pcall(Characters.move, cue.Data.By, cue.Data.Move)
	if not ok then
		return
	end
	local board = Instance.new("BillboardGui")
	board.Name = "Lesson"
	board.LightInfluence = 0
	board.AlwaysOnTop = true
	board.MaxDistance = 90
	board.StudsOffset = Vector3.new(3.4, 1.4, 0)
	board.Size = UDim2.fromScale(4, 2.2)
	local function frame(size: UDim2, at: UDim2, color: Color3, parent: Instance): Frame
		local made = Instance.new("Frame")
		made.AnchorPoint = Vector2.new(0.5, 0.5)
		made.Size, made.Position, made.BackgroundColor3, made.BorderSizePixel = size, at, color, 0
		made.Parent = parent
		return made
	end
	local shade = frame(UDim2.fromScale(0.98, 0.98), UDim2.fromScale(0.5, 0.5), EBONY, board)
	local card = frame(UDim2.fromScale(0.94, 0.89), UDim2.fromScale(0.5, 0.5), IVORY, shade)
	frame(UDim2.fromScale(1, 0.24), UDim2.fromScale(0.5, 0.12), INK, card)
	local function text(words: string, size: UDim2, at: UDim2, color: Color3)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Size, label.Position = size, at
		label.Text, label.TextScaled, label.TextColor3 = words, true, color
		label.FontFace = Font.new(Config.Art.Fonts.Display.Family)
		label.Parent = card
	end
	text("SEEN IT", UDim2.fromScale(0.8, 0.18), UDim2.fromScale(0.5, 0.12), IVORY)
	text(Names.text(move.Name), UDim2.fromScale(0.66, 0.42), UDim2.fromScale(0.38, 0.6), EBONY)
	for _, stroke in { { 0.8, 0.68, 0.14, 45 }, { 0.88, 0.58, 0.3, -52 } } do
		local bar = frame(UDim2.fromScale(stroke[3], 0.1), UDim2.fromScale(stroke[1], stroke[2]), MINT, card)
		bar.Rotation = stroke[4]
	end
	board.Adornee = Hands.limb(cue.Body, "Head")
	board.Parent = Hands.limb(cue.Body, "Head")
	Timeline.add(1.6, function(t)
		local now = t * 1.6
		-- Flips up, stays, flips away.
		local open = math.min(math.clamp(now / 0.12, 0, 1), math.clamp((1.6 - now) / 0.12, 0, 1))
		shade.Size = UDim2.fromScale(0.98, math.max(0.02, 0.98 * open))
	end, function()
		board:Destroy()
	end)
end

return {
	M1_1 = punch("M1_1", "Left"),
	M1_2 = punch("M1_2", "Right"),
	M1_3 = hookWithSheet,
	M1_4 = punch("M1_4", "Right"),
	Block = block,
	SeenItBefore = seenItBefore,
}
