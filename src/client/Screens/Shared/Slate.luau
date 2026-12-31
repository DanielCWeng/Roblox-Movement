--!strict
--[[
	Slate: a small school slate with a tally in chalk: four strokes, and the fifth across them. It is only there while there is
	something on it. Wiped, the strokes smear and are gone.
]]

local Box = require("../Kit/Box")
local Make = require("../Kit/Make")
local Motion = require("../Kit/Motion")
local Timeline = require("../../Fx/Timeline")

export type Slate = { Whole: Frame, show: (Slate, strokes: number) -> () }

local GATE, GATES = 5, 4 -- strokes in one, and how many fit
local STROKE = { Wide = 3, High = 17, Gap = 6 }
local ACROSS = { Long = 29, Turn = -62 }
local CELL = Vector2.new(33, 25)
local PAD = 7
local WIPE_SECONDS = 0.35

local Slate = {}
Slate.__index = Slate

Slate.Size = Vector2.new(2 * CELL.X + PAD + 4, 2 * CELL.Y + PAD)

-- Chalk in a hand: no two strokes stand quite the same.
local function lean(i: number): number
	return ((i * 37) % 11) - 5
end

local function stroke(parent: Frame, i: number): Frame
	local gate, own = (i - 1) // GATE, (i - 1) % GATE + 1
	local corner = Vector2.new(PAD + gate % 2 * CELL.X, PAD + gate // 2 * CELL.Y)
	local isAcross = own == GATE
	local middle = if isAcross
		then corner + Vector2.new(1.5 * STROKE.Gap + STROKE.Wide / 2, STROKE.High / 2)
		else corner + Vector2.new((own - 1) * STROKE.Gap + STROKE.Wide / 2, STROKE.High / 2 + lean(i) * 0.2)
	return Make("Frame", {
		Name = `Stroke{i}`,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(middle.X, middle.Y),
		Size = UDim2.fromOffset(STROKE.Wide, if isAcross then ACROSS.Long else STROKE.High),
		Rotation = if isAcross then ACROSS.Turn else lean(i),
		BackgroundColor3 = "Ivory",
		BackgroundTransparency = 0.08,
		Visible = false,
		Parent = parent,
	})
end

-- props: where it stands.
function Slate.new(props: { [string]: any }): Slate
	props.Name = "Slate"
	props.Size = UDim2.fromOffset(Slate.Size.X, Slate.Size.Y)
	props.Visible = false
	local face, whole = Box(props, { Face = "Ink", Line = 3, LineColor = "Walnut", Shadow = 3 })
	local strokes: { Frame } = {}
	for i = 1, GATE * GATES do
		strokes[i] = stroke(face, i)
	end
	return setmetatable({ Whole = whole, Strokes = strokes, Shown = 0 }, Slate) :: any
end

local function wipe(self: any)
	local whole: Frame, strokes: { Frame } = self.Whole, self.Strokes
	self.Wiping = Timeline.add(if Motion.isReduced() then 0 else WIPE_SECONDS, function(t)
		for _, one in strokes do
			one.BackgroundTransparency = 0.08 + 0.92 * t
			one.Size = UDim2.fromOffset(STROKE.Wide + 14 * t, one.Size.Y.Offset)
		end
	end, function()
		self.Wiping = nil
		whole.Visible = self.Shown > 0
		for i, one in strokes do
			one.Visible = i <= self.Shown
			one.BackgroundTransparency = 0.08
			one.Size = UDim2.fromOffset(STROKE.Wide, one.Size.Y.Offset)
		end
	end)
end

-- The newest stroke is drawn from the top down.
local function draw(one: Frame)
	one.Visible = true
	if Motion.isReduced() then
		return
	end
	local long = one.Size.Y.Offset
	Timeline.add(0.12, function(t)
		one.Size = UDim2.fromOffset(STROKE.Wide, long * t)
	end, function()
		one.Size = UDim2.fromOffset(STROKE.Wide, long)
	end)
end

function Slate.show(self: any, strokes: number)
	if strokes == self.Shown then
		return
	end
	local before = self.Shown
	self.Shown = strokes
	if strokes < before then
		wipe(self)
		return
	elseif self.Wiping then
		self.Wiping()
	end
	self.Whole.Visible = true
	for i = before + 1, math.min(strokes, #self.Strokes) do
		draw(self.Strokes[i])
	end
end

return Slate
