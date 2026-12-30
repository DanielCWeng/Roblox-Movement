--!strict
--[[
	Look: the strokes Hikaru's effects are made of: hard thin lines with a second edge, move arrows that hang in the air,
	numbers in clock type. They are there at once and leave by getting thin, never by fading. docs/v3/ART.md
]]

local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Ink = require("../../Fx/Ink")
local Own = require("../../Control/Own")
local Pool = require("../../Fx/Pool")
local Sounds = require("../../Sound/Sounds")
local Timeline = require("../../Fx/Timeline")

type Maid = ClientTypes.Maid

local NEON = Enum.Material.Neon
local EDGE_BESIDE, EDGE_SHARE = 0.34, 0.35 -- the second edge: how far from the line, how thick against it

local Look = {}

Look.Mint = Color3.fromRGB(110, 230, 215)
Look.Amber = Color3.fromRGB(255, 190, 70)
Look.Paper = Color3.fromRGB(240, 240, 245)
Look.Night = Color3.fromRGB(10, 14, 22)

function Look.flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 0.01 then f.Unit else -Vector3.zAxis
end

-- 1 for the first half of the time, then down to 0.
local function thinning(t: number): number
	return math.clamp((1 - t) * 2, 0, 1)
end

function Look.line(from: Vector3, to: Vector3, width: number, seconds: number, color: Color3, delay: number?): () -> ()
	local way = to - from
	if way.Magnitude < 0.1 then
		return function() end
	end
	local main = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = color, Material = NEON })
	local edge = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Paper, Material = NEON })
	local at = CFrame.lookAlong((from + to) / 2, way.Unit)
	return Timeline.add(seconds, function(t)
		local wide = math.max(0.02, width * thinning(t))
		main.Size = Vector3.new(wide, wide, way.Magnitude)
		main.CFrame = at
		-- The second edge runs ahead of the line and is gone first.
		local thin = math.max(0.02, width * EDGE_SHARE * thinning(math.min(1, t * 1.4)))
		edge.Size = Vector3.new(thin, thin, way.Magnitude * 0.82)
		edge.CFrame = at * CFrame.new(0, width * 0.5 + EDGE_BESIDE, -way.Magnitude * 0.12 * t)
	end, function()
		Pool.give(main)
		Pool.give(edge)
	end, delay)
end

export type Arrow = { Place: (from: Vector3, to: Vector3, width: number) -> (), Hide: () -> (), Give: () -> () }

-- An arrow anywhere in space, its head turned to whoever looks.
function Look.arrow(color: Color3): Arrow
	local shaft = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = color, Material = NEON })
	local head = Ink.spike({ Color = color, Material = NEON })
	local function hide()
		shaft.CFrame = Pool.Away
		head.Place(Pool.Away, 0.05, 0.05)
	end
	hide()
	return {
		Place = function(from, to, width)
			local way = to - from
			if way.Magnitude < 0.2 or width <= 0 then
				hide()
				return
			end
			local point = math.min(width * 3.4, way.Magnitude * 0.6)
			local long = way.Magnitude - point
			shaft.Size = Vector3.new(width, width, math.max(0.05, long))
			shaft.CFrame = CFrame.lookAlong(from + way.Unit * long / 2, way.Unit)
			local eye = workspace.CurrentCamera.CFrame.Position
			head.Place(Ink.facing(from + way.Unit * long, way.Unit, eye), point, width * 3.6)
		end,
		Hide = hide,
		Give = function()
			Pool.give(shaft)
			Ink.release(head)
		end,
	}
end

export type Number = { Board: BillboardGui, Text: TextLabel }

-- Text in clock type over a part, for as long as the maid lives. height: of the line, in studs.
function Look.number(over: BasePart, up: number, height: number, color: Color3, maid: Maid): Number
	local board = Instance.new("BillboardGui")
	board.Name = "Number"
	board.LightInfluence = 0
	board.AlwaysOnTop = true
	board.MaxDistance = 160
	board.Size = UDim2.fromScale(height * 4, height)
	board.StudsOffsetWorldSpace = Vector3.new(0, up, 0)
	board.Adornee = over
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.TextScaled = true
	text.TextColor3 = color
	text.TextStrokeColor3, text.TextStrokeTransparency = Look.Night, 0
	text.FontFace = Font.new(Config.Art.Fonts.Clock.Family, Enum.FontWeight.Bold)
	text.Text = ""
	text.Parent = board
	board.Parent = over
	maid:Add(board)
	return { Board = board, Text = text }
end

-- Whom a move is aimed at. The own one begins before the server has said so, with the target of the press.
function Look.target(cue: ClientTypes.Cue): ClientTypes.Body?
	return cue.Victim or (if cue.Mine and Own.Cast then Own.Cast.Target else nil)
end

-- One of his own sounds.
function Look.sound(name: string, at: BasePart | Vector3, options: { Pitch: number?, Volume: number? }?)
	Sounds.play(name, at, {
		Character = "Hikaru",
		Pitch = if options then options.Pitch else nil,
		Volume = if options then options.Volume else nil,
	})
end

-- A ribbon on some limbs until the cast is over.
function Look.ribbon(cue: ClientTypes.Cue, limbs: { string }, wide: number, color: Color3)
	for _, name in limbs do
		local up = Vector3.new(0, wide / 2, 0)
		Fx.trail(Hands.limb(cue.Body, name), -up, up, color, 0.13, cue.Maid)
	end
end

-- A model that belongs to an effect.
function Look.put(model: Model, maid: Maid): Model
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	maid:Add(model)
	return model
end

-- The dial of a chess clock, flat on the floor or anywhere: twelve marks and one hand. turn: of the hand, in radians.
function Look.dial(
	color: Color3,
	maid: Maid,
	marks: number?
): (at: CFrame, radius: number, turn: number, power: number) -> ()
	local count = marks or 12
	local ticks: { BasePart } = {}
	for i = 1, count do
		ticks[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = color, Material = NEON })
	end
	local hand = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Amber, Material = NEON })
	maid:Add(function()
		for _, tick in ticks do
			Pool.give(tick)
		end
		Pool.give(hand)
	end)
	return function(at, radius, turn, power)
		for i, tick in ticks do
			local isQuarter = (i * 4) % count == 0
			local long = radius * (if isQuarter then 0.2 else 0.12) * power
			tick.Size = Vector3.new(radius * 0.035 * power, 0.05, math.max(0.02, long))
			tick.CFrame = if power <= 0
				then Pool.Away
				else at * CFrame.Angles(0, -i / count * math.pi * 2, 0) * CFrame.new(0, 0, -radius + long / 2)
		end
		hand.Size = Vector3.new(radius * 0.05 * power, 0.06, math.max(0.02, radius * 0.86))
		hand.CFrame = if power <= 0
			then Pool.Away
			else at * CFrame.Angles(0, -turn, 0) * CFrame.new(0, 0.02, -radius * 0.36)
	end
end

return Look
