--!strict
--[[
	Look: the strokes Polgar's effects are made of. Three things and nothing else: red thread pulled tight, the thin crescent
	of a blade, and pieces of paper crowns. Lines are there at once and leave by getting thin. docs/v3/ART.md
]]

local ClientTypes = require("../../ClientTypes")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Own = require("../../Control/Own")
local Pool = require("../../Fx/Pool")
local Sounds = require("../../Sound/Sounds")
local Timeline = require("../../Fx/Timeline")

type Maid = ClientTypes.Maid

local NEON = Enum.Material.Neon

local Look = {}

Look.Red = Color3.fromRGB(200, 48, 66)
Look.Thread = Color3.fromRGB(255, 196, 186) -- the light edge of a red line
Look.Brass = Color3.fromRGB(226, 168, 104)
Look.Paper = Color3.fromRGB(246, 238, 224)
Look.Night = Color3.fromRGB(44, 24, 30)

-- Her cuts are thin, and they are the whole of what she does: View/ClearView dims them by a quarter at most.
Look.Kept = 0.75

function Look.flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 0.01 then f.Unit else -Vector3.zAxis
end

-- A thread pulled tight from one place to another, gone again soon.
function Look.thread(
	from: Vector3,
	to: Vector3,
	width: number,
	seconds: number,
	color: Color3?,
	delay: number?
): () -> ()
	local way = to - from
	if way.Magnitude < 0.1 then
		return function() end
	end
	local main: BasePart, edge: BasePart
	Pool.keeping(Look.Kept, function()
		main = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = color or Look.Red, Material = NEON })
		edge = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Paper, Material = NEON })
	end)
	local at = CFrame.lookAlong((from + to) / 2, way.Unit)
	return Timeline.add(seconds, function(t)
		local wide = math.max(0.02, width * math.clamp((1 - t) * 2, 0, 1))
		main.Size, main.CFrame = Vector3.new(wide, wide, way.Magnitude), at
		edge.Size = Vector3.new(wide * 0.35, wide * 0.35, way.Magnitude)
		edge.CFrame = at * CFrame.new(0, wide * 0.6, 0)
	end, function()
		Pool.give(main)
		Pool.give(edge)
	end, delay)
end

-- The crescent a blade leaves (Fx.crescent), in her colours.
function Look.crescent(
	at: CFrame,
	radius: number,
	from: number,
	to: number,
	width: number,
	seconds: number,
	color: Color3?,
	delay: number?
): () -> ()
	local stop
	Pool.keeping(Look.Kept, function()
		stop = Fx.crescent(at, radius, from, to, width, seconds, color or Look.Red, Look.Paper, delay)
	end)
	return stop
end

-- A ribbon on her blades until the cast is over.
function Look.edges(cue: ClientTypes.Cue, seconds: number, color: Color3?)
	for _, side in { "Left", "Right" } do
		local blade = cue.Body.Costume["Blade" .. side]
		local part = if blade and blade:IsA("BasePart") then blade else Hands.limb(cue.Body, side .. "Hand")
		local half = Vector3.new(0, 0, part.Size.Z / 2)
		Fx.trail(part, -half, half * 0.4, color or Look.Red, seconds, cue.Maid)
	end
end

-- Whom a move is aimed at. The own one begins before the server has said so, with the target of the press.
function Look.target(cue: ClientTypes.Cue): ClientTypes.Body?
	return cue.Victim or (if cue.Mine and Own.Cast then Own.Cast.Target else nil)
end

-- One of her own sounds.
function Look.sound(name: string, at: BasePart | Vector3, options: { Pitch: number?, Volume: number? }?)
	Sounds.play(name, at, {
		Character = "Polgar",
		Pitch = if options then options.Pitch else nil,
		Volume = if options then options.Volume else nil,
	})
end

-- Something as big as a house comes down here.
function Look.lands(at: Vector3)
	Fx.ring(Fx.down(at + Vector3.new(0, 0.4, 0)), 24, 0.35, Look.Paper)
	Fx.dust(at, 10)
	Fx.debris(at, 14, 40)
	Look.sound("KingFalls", at, { Volume = 0.9 })
end

-- A model that belongs to an effect.
function Look.put(model: Model, maid: Maid): Model
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	maid:Add(model)
	return model
end

return Look
