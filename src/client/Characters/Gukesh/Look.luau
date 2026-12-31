--!strict
--[[
	Look: the strokes Gukesh's effects are made of. One thing, really: the woven border of his jacket, laid out as light. Along the floor it
	is a line he has calculated, round a square it is a place he has seen, and when that comes true the square stands up as a box.
	Nothing sprays, nothing wobbles. docs/v3/ART.md
]]

local ClientTypes = require("../../ClientTypes")
local Fx = require("../../Fx/Fx")
local Ink = require("../../Fx/Ink")
local Own = require("../../Control/Own")
local Paper = require("../../Fx/Paper")
local Pool = require("../../Fx/Pool")
local Quality = require("../../Fx/Quality")
local Sounds = require("../../Sound/Sounds")
local Timeline = require("../../Fx/Timeline")

type Maid = ClientTypes.Maid
type Body = ClientTypes.Body

local NEON = Enum.Material.Neon
local FLOOR = 0.09 -- studs over the floor, so that it doesn't flicker
local STITCH, MOST_STITCHES = 2.1, 14 -- studs from one diamond of the border to the next
local DIAMOND = CFrame.Angles(0, math.pi / 4, 0)
local SIMPLE_UNDER = 0.5 -- detail: from here on only what one has to read
local LIGHT_CLEAR = 0.5 -- how much one sees through a square that has just stood up
local SMALL_LIMB = 0.9 -- studs: a ghost without the limbs whose longest side is shorter

local Look = {}

Look.Gold = Color3.fromRGB(246, 168, 48)
Look.Blue = Color3.fromRGB(58, 92, 196)
Look.Ghost = Color3.fromRGB(126, 158, 246) -- what he sees and the others don't yet
Look.Ink = Color3.fromRGB(20, 25, 54)
Look.Stone = Color3.fromRGB(206, 112, 78)
Look.Paper = Color3.fromRGB(252, 244, 226)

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

type Ribbon = { Place: (from: Vector3, to: Vector3, wide: number) -> (), Give: () -> () }

-- The border as a strip from one place to another: marigold with an ink edge and diamonds. Place it as often as you like.
-- isPlain: without the diamonds.
function Look.ribbon(color: Color3?, isPlain: boolean?): Ribbon
	local gold = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = color or Look.Gold, Material = NEON })
	local edge = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Ink })
	local stitches: { BasePart } = {}
	return {
		Place = function(from, to, wide)
			local way = to - from
			local long = way.Magnitude
			local count = if isPlain
					or long < 0.3
					or wide < 0.12
				then 0
				else math.min(MOST_STITCHES, math.floor(long / STITCH))
			for i = #stitches, count + 1, -1 do
				Pool.give(table.remove(stitches, i) :: BasePart)
			end
			if long < 0.05 or wide < 0.02 then
				gold.CFrame, edge.CFrame = Pool.Away, Pool.Away
				return
			end
			local at = CFrame.lookAlong((from + to) / 2, way.Unit)
			gold.Size, gold.CFrame = Vector3.new(wide, 0.07, long), at
			edge.Size, edge.CFrame = Vector3.new(wide + 0.26, 0.05, long + 0.26), at * CFrame.new(0, -0.03, 0)
			for i = 1, count do
				local stitch = stitches[i]
				if not stitch then
					stitch = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Ink })
					stitches[i] = stitch
				end
				stitch.Size = Vector3.new(wide * 0.5, 0.1, wide * 0.5)
				stitch.CFrame = at * CFrame.new(0, 0.01, long / 2 - (i - 0.5) / count * long) * DIAMOND
			end
		end,
		Give = function()
			Pool.give(gold)
			Pool.give(edge)
			for _, stitch in stitches do
				Pool.give(stitch)
			end
			table.clear(stitches)
		end,
	}
end

-- A line on the floor. It is drawn from him outward, waits, and is rolled up from his end.
function Look.line(from: Vector3, to: Vector3, wide: number, seconds: number, color: Color3?, delay: number?): () -> ()
	local ribbon = Look.ribbon(color, Look.isSimple(from))
	return Timeline.add(seconds, function(t)
		local now = t * seconds
		local head = 1 - (1 - math.clamp(now / math.min(0.12, seconds * 0.4), 0, 1)) ^ 3
		local tail = math.clamp((now - seconds + 0.16) / 0.16, 0, 1) ^ 2
		ribbon.Place(from:Lerp(to, tail), from:Lerp(to, head), wide)
	end, ribbon.Give, delay)
end

-- The square he has seen comes true: four posts and a lid out of the floor, light between them, with whoever is in it, and gone.
function Look.box(at: Vector3, side: number, high: number, seconds: number, color: Color3?)
	local floor = CFrame.new(Look.onFloor(at))
	local look = { Color = color or Look.Gold, Material = NEON }
	local posts = {}
	for i = 1, 4 do
		posts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, look)
	end
	local light = Pool.take("Block", Vector3.one * 0.05, Pool.Away, look)
	local lid = Ink.frame(look)
	local foot = if Look.isSimple(at) then nil else Ink.frame({ Color = Look.Paper, Material = NEON })
	Timeline.add(seconds, function(t)
		local up = high * (1 - (1 - math.min(1, t * 3.6)) ^ 3)
		local thin = 1 - math.clamp((t - 0.35) / 0.65, 0, 1) ^ 1.5
		local wide = 0.06 + 0.6 * thin * math.min(1, side / 8)
		for i, post in posts do
			local corner = floor * CFrame.Angles(0, math.rad(90 * i), 0) * CFrame.new(side / 2, up / 2, side / 2)
			post.Size, post.CFrame = Vector3.new(wide, math.max(0.05, up), wide), corner
			post.Transparency = 1 - thin
		end
		light.Size, light.CFrame = Vector3.new(side, math.max(0.05, up), side), floor * CFrame.new(0, up / 2, 0)
		light.Transparency = LIGHT_CLEAR + (1 - LIGHT_CLEAR) * math.min(1, t * 1.7)
		local flat = CFrame.Angles(math.pi / 2, 0, 0)
		lid.Place(floor * CFrame.new(0, up, 0) * flat, side, wide)
		lid.Fade(1 - thin)
		if foot then
			foot.Place(floor * CFrame.new(0, 0.05, 0) * flat, side * (1 + 0.35 * t), wide * 0.8)
			foot.Fade(1 - thin)
		end
	end, function()
		for _, post in posts do
			Pool.give(post)
		end
		Pool.give(light)
		Ink.release(lid)
		if foot then
			Ink.release(foot)
		end
	end)
end

-- A square frame with a diamond in it, upright: where his palm is. at looks along the blow. A second one, thinner, runs ahead.
function Look.stamp(at: CFrame, side: number, seconds: number, color: Color3?)
	local frame = Ink.frame({ Color = color or Look.Gold, Material = NEON })
	local ahead = if Look.isSimple(at.Position) then nil else Ink.frame({ Color = Look.Paper, Material = NEON })
	local core = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Paper, Material = NEON })
	Timeline.add(seconds, function(t)
		local out = 1 - (1 - t) ^ 3
		local thin = 1 - t ^ 2
		frame.Place(at * CFrame.new(0, 0, -1.2 * out), side * (0.45 + 0.75 * out), math.max(0.02, side * 0.085 * thin))
		if ahead then
			ahead.Place(
				at * CFrame.new(0, 0, -side * 0.9 * out),
				side * (0.3 + 0.55 * out),
				math.max(0.02, side * 0.05 * thin)
			)
		end
		local diamond = side * 0.36 * (1 - t) ^ 1.4
		core.Size = Vector3.new(diamond, diamond, 0.08)
		core.CFrame = at * CFrame.new(0, 0, -0.6 * out) * CFrame.Angles(0, 0, math.pi / 4)
	end, function()
		Ink.release(frame)
		if ahead then
			Ink.release(ahead)
		end
		Pool.give(core)
	end)
end

type Limb = { Size: Vector3, From: CFrame }

--[[
	Somebody's shape in light, somewhere else than they are: how they stand now, put at `at` (the middle of their body). clear: how much one
	sees through it. The function draws it at another place; the second gives it back.
]]
function Look.ghost(body: Body, color: Color3): ((at: CFrame, clear: number) -> (), () -> ())
	local limbs: { Limb } = {}
	local parts: { BasePart } = {}
	local root = body.Root.CFrame
	local least = if Look.isSimple(root.Position) then SMALL_LIMB else 0
	for _, limb in body.Model:GetChildren() do
		if
			limb:IsA("BasePart")
			and limb ~= body.Root
			and limb.Transparency < 1
			and math.max(limb.Size.X, limb.Size.Y, limb.Size.Z) >= least
		then
			table.insert(limbs, { Size = limb.Size * 0.94, From = root:ToObjectSpace(limb.CFrame) })
			table.insert(parts, Pool.take("Block", limb.Size * 0.94, Pool.Away, { Color = color, Material = NEON }))
		end
	end
	return function(at, clear)
		for i, part in parts do
			part.CFrame, part.Transparency = at * limbs[i].From, clear
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end
end

-- Whom a move is aimed at. The own one begins before the server has said so, with the target of the press.
function Look.target(cue: ClientTypes.Cue): Body?
	return cue.Victim or (if cue.Mine and Own.Cast then Own.Cast.Target else nil)
end

-- One of his own sounds.
function Look.sound(name: string, at: BasePart | Vector3, options: { Pitch: number?, Volume: number? }?)
	Sounds.play(name, at, {
		Character = "Gukesh",
		Pitch = if options then options.Pitch else nil,
		Volume = if options then options.Volume else nil,
	})
end

-- A model that belongs to an effect.
function Look.put(model: Model, maid: Maid): Model
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	maid:Add(model)
	return model
end

-- A square lights up on the floor until it is time. Red edge for whoever it is meant for.
function Look.warns(at: Vector3, radius: number, seconds: number, danger: boolean): () -> ()
	return Fx.square(Fx.down(at + Vector3.new(0, 0.3, 0)), radius * 1.8, seconds, Look.Gold, { Danger = danger })
end

return Look
