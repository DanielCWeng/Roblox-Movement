--!strict
--[[
	Look: the shapes Tal's effects are made of. One cloth, really: the lining of his cape. Swung, it is a crescent of squares; dropped, it
	is a puff of them; and what lies on the floor afterwards is a chess piece with an ember ring. docs/v3/ART.md
]]

local ClientTypes = require("../../ClientTypes")
local Fx = require("../../Fx/Fx")
local Ink = require("../../Fx/Ink")
local Own = require("../../Control/Own")
local Paper = require("../../Fx/Paper")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")
local Quality = require("../../Fx/Quality")
local Sounds = require("../../Sound/Sounds")
local Timeline = require("../../Fx/Timeline")

local NEON = Enum.Material.Neon
local SIMPLE_UNDER = 0.5 -- detail: from here on only what one has to read
local SQUARE = 22 -- degrees of a crescent for each square of the cloth
local FLOOR = 0.09 -- studs over the floor, so that it doesn't flicker

local Look = {}

Look.Ember = Color3.fromRGB(246, 128, 52)
Look.Coal = Color3.fromRGB(198, 62, 24)
Look.Paper = Color3.fromRGB(250, 243, 222)
Look.Fir = Color3.fromRGB(18, 52, 46)
Look.Ink = Color3.fromRGB(14, 28, 28)
Look.Moon = Color3.fromRGB(196, 226, 214)
Look.Mud = Color3.fromRGB(78, 66, 44)
Look.Brass = Color3.fromRGB(217, 164, 65)

local random = Random.new()

function Look.flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 0.01 then f.Unit else -Vector3.zAxis
end

-- In a crowd, on a weak device or far away: the shapes stay, their trimmings go.
function Look.isSimple(at: Vector3): boolean
	return Quality.at(at) < SIMPLE_UNDER
end

function Look.onFloor(at: Vector3): Vector3
	local height = Paper.floor(at + Vector3.new(0, 1, 0), 14)
	return Vector3.new(at.X, (height or at.Y) + FLOOR, at.Z)
end

function Look.isAwake(body: ClientTypes.Body): boolean
	return body.Model:GetAttribute("Awake") == true
end

--[[
	The hem of the cape as it goes round. at: the middle of the turn, its y the axis; it opens towards -z. from, to: degrees round
	the axis, 0 = straight ahead, to the left of it positive. Light and dark squares, and the ember seam along the outer edge.
]]
function Look.hem(at: CFrame, radius: number, from: number, to: number, high: number, seconds: number, awake: boolean?)
	local isSimple = Look.isSimple(at.Position)
	local count = math.max(4, math.ceil(math.abs(to - from) / (if isSimple then SQUARE * 1.6 else SQUARE)))
	local squares, seam = {}, {}
	for i = 1, count do
		local isLight = i % 2 == 0
		squares[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if isLight then Look.Paper else (if awake then Look.Coal else Look.Fir),
			Material = if isLight or awake then NEON else nil,
		})
		seam[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Ember, Material = NEON })
	end
	local sweep = math.rad(to - from)
	local long = math.abs(sweep) * radius / count * 1.08
	Timeline.add(seconds, function(t)
		local head = math.min(1, t * 2.8)
		local tail = math.clamp((t - 0.35) / 0.65, 0, 1) ^ 1.5
		for i, square in squares do
			local share = (i - 0.5) / count
			local size = high * math.sin(share * math.pi) ^ 0.5 * (1 - tail) * math.clamp((head - share) * 6, 0, 1)
			if size < 0.05 or share < tail * 0.7 then
				square.CFrame, seam[i].CFrame = Pool.Away, Pool.Away
				continue
			end
			local wave = math.sin(share * 9 + t * 8) * 0.12 * high
			local place = at * CFrame.Angles(0, math.rad(from) + sweep * share, 0) * CFrame.new(0, wave, -radius)
			square.Size, square.CFrame = Vector3.new(long, size, 0.09), place * CFrame.Angles(-0.5, 0, 0)
			seam[i].Size = Vector3.new(long, 0.13, 0.13)
			seam[i].CFrame = place * CFrame.Angles(-0.5, 0, 0) * CFrame.new(0, -size / 2, 0)
		end
	end, function()
		for i, square in squares do
			Pool.give(square)
			Pool.give(seam[i])
		end
	end)
end

-- Somebody was here a moment ago: squares of the cloth that jump apart, turn over and are gone.
function Look.puff(at: Vector3, size: number, seconds: number?, color: Color3?)
	local count = if Look.isSimple(at) then 7 else 14
	local parts: { BasePart } = {}
	local ways: { { Out: Vector3, Far: number, Turns: number } } = {}
	for i = 1, count do
		local isLight = i % 2 == 0
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if isLight then Look.Paper elseif i % 3 == 0 then color or Look.Ember else Look.Fir,
			Material = if isLight or i % 3 == 0 then NEON else nil,
		})
		local turn = i / count * math.pi * 2 + random:NextNumber(-0.2, 0.2)
		local up = random:NextNumber(-0.5, 0.9)
		ways[i] = {
			Out = Vector3.new(math.cos(turn), up, math.sin(turn)),
			Far = random:NextNumber(0.6, 1.1),
			Turns = random:NextNumber(-5, 5),
		}
	end
	Timeline.add(seconds or 0.42, function(t)
		local out = 1 - (1 - t) ^ 3
		local big = math.min(1, t * 7) * (1 - t) ^ 0.8
		for i, part in parts do
			local way = ways[i]
			local side = size * 0.3 * way.Far * big -- many small ones: a big one is a curtain
			part.Size = Vector3.new(math.max(0.05, side), math.max(0.05, side), 0.08)
			part.CFrame = CFrame.new(at + way.Out * size * 0.75 * way.Far * out)
				* CFrame.Angles(way.Turns * t, way.Turns * t * 1.4 + i, 0)
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end)
end

-- A star of four points that stands still for a moment: a snap of the fingers, a glint in an eye.
function Look.glint(at: Vector3, size: number, seconds: number, color: Color3?)
	local star = Ink.star({ Color = color or Look.Ember, Material = NEON })
	Timeline.add(seconds, function(t)
		local eye = workspace.CurrentCamera.CFrame.Position
		local grown = math.sin(math.min(1, t * 1.6) * math.pi / 2) * (1 - math.clamp((t - 0.4) / 0.6, 0, 1))
		local place = CFrame.lookAt(at, eye) * CFrame.Angles(0, 0, t * 0.8)
		star.Place(place, math.max(0.05, size * grown), math.max(0.02, size * 0.14 * grown))
	end, function()
		Ink.release(star)
	end)
end

type Trail = { Step: (at: Vector3) -> (), Give: () -> () }

-- Squares of light and dark that stay behind a thing that flies, each a little smaller.
function Look.checks(count: number, side: number): Trail
	local parts: { BasePart } = {}
	local places: { Vector3 } = {}
	for i = 1, count do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 2 == 0 then Look.Paper else Look.Ember,
			Material = NEON,
		})
	end
	return {
		Step = function(at)
			local last = places[1]
			if not last or (last - at).Magnitude > side * 0.9 then
				table.insert(places, 1, at)
				places[count + 1] = nil
			end
			for i, part in parts do
				local place = places[i]
				if place then
					local size = side * (1 - i / (count + 1))
					part.Size = Vector3.new(size, size, 0.07)
					part.CFrame = CFrame.lookAt(place, workspace.CurrentCamera.CFrame.Position)
						* CFrame.Angles(0, 0, i * 0.4)
				end
			end
		end,
		Give = function()
			for _, part in parts do
				Pool.give(part)
			end
			table.clear(parts)
		end,
	}
end

-- One of his pieces: ivory, with an ember collar.
function Look.piece(kind: string, tall: number, isHot: boolean?): Model
	return Pieces.piece(kind, tall, {
		Color = if isHot then Look.Ember else Look.Paper,
		Trim = if isHot then Look.Paper else Look.Ember,
		Material = if isHot then NEON else nil,
		Detail = 0.35,
	})
end

-- Whom a move is aimed at. The own one begins before the server has said so, with the target of the press.
function Look.target(cue: ClientTypes.Cue): ClientTypes.Body?
	return cue.Victim or (if cue.Mine and Own.Cast then Own.Cast.Target else nil)
end

-- One of his own sounds.
function Look.sound(name: string, at: BasePart | Vector3, options: { Pitch: number?, Volume: number? }?)
	Sounds.play(name, at, {
		Character = "Tal",
		Pitch = if options then options.Pitch else nil,
		Volume = if options then options.Volume else nil,
	})
end

-- A model that belongs to an effect.
function Look.put(model: Model, maid: ClientTypes.Maid): Model
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	maid:Add(model)
	return model
end

-- How far he holds his cape open, over `frames` of his own time: 0 hangs, 1 stands out to both sides.
function Look.opens(body: ClientTypes.Body, open: number)
	body.Model:SetAttribute("Open", open)
end

-- He isn't in his cape, and the cape isn't there either. Keep is called in every picture, Give brings back what was to be seen before.
function Look.hide(body: ClientTypes.Body): { Keep: () -> (), Give: () -> () }
	local before: { [BasePart]: number } = {}
	for _, item in body.Model:GetDescendants() do
		if item:IsA("BasePart") then
			before[item] = item.LocalTransparencyModifier
		end
	end
	return {
		Keep = function()
			for part in before do
				part.LocalTransparencyModifier = 1
			end
		end,
		Give = function()
			for part, clear in before do
				part.LocalTransparencyModifier = clear
			end
			table.clear(before)
		end,
	}
end

-- A ring on the floor that opens with a blow.
function Look.lands(at: Vector3, radius: number)
	Fx.ring(Fx.down(at + Vector3.new(0, 0.4, 0)), radius * 2.2, 0.28, Look.Paper)
	Fx.dust(at, radius * 0.6)
end

return Look
