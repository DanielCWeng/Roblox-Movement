--!strict
--[[
	Vanishing Trick: the cape closes round him, there is a puff of squares, and he is where his piece lay. In his bright year the cape stays
	standing where he was, and looks at people.
]]

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Props = require("../Props")

type Cue = ClientTypes.Cue

local WIDE = 4 -- frame at which he holds the cape widest

local function closes(cue: Cue)
	local startup = if cue.Move then cue.Move.Startup else 13
	local radius = if cue.Move and cue.Move.Hit then (cue.Move.Hit.Shape :: any).Radius else 6.5
	cue.Maid:Add(function()
		Look.opens(cue.Body, 0)
	end)
	cue.Maid:Add(Hands.draw(cue.Body, startup + 16, function(frame)
		local open = if frame < WIDE
			then frame / WIDE
			elseif frame < startup then math.max(0, 1 - (frame - WIDE) / (startup - WIDE - 2))
			else 1.2 * math.max(0, 1 - (frame - startup) / 16)
		Look.opens(cue.Body, open)
	end))
	Look.sound("Swirl", cue.Body.Root)
	cue:Wait(startup - 3)
	Look.hem(cue.Body.Root.CFrame * CFrame.new(0, 0.4, 0), 2.6, 220, -140, 3, 0.2, Look.isAwake(cue.Body))
	cue:Wait(3)
	-- Here he is again, with all of the cape.
	local root = cue.Body.Root.CFrame
	Look.hem(root * CFrame.new(0, 0.3, 0), radius * 0.86, 190, -170, 2, 0.3, Look.isAwake(cue.Body))
	Fx.ring(Fx.down(Hands.feet(cue.Body) + Vector3.new(0, 0.5, 0)), radius * 2.2, 0.26, Look.Paper)
	Fx.dust(Hands.feet(cue.Body), 3)
	Look.sound("Voila", cue.Body.Root)
	if cue.Mine then
		Fx.speedLines(0.3, 0.2)
	end
end

-- Only a hint, and only just in time: his piece trembles.
local function trembles(cue: Cue)
	local at = cue.At.Position
	Look.glint(at + Vector3.new(0, 1.8, 0), 2.4, 0.3)
	Fx.square(CFrame.new(at + Vector3.new(0, 0.12, 0)), 3.4, 0.2, Look.Ember, { Hold = 0.1 })
end

local CARDS = 5
local function gone(cue: Cue)
	local from, to = cue.At.Position + Vector3.new(0, 2.8, 0), (cue.Data.To :: CFrame).Position + Vector3.new(0, 2.8, 0)
	Look.puff(from, 5, 0.5)
	Look.puff(to, 5, 0.4)
	Fx.squares(CFrame.lookAlong(from, Vector3.yAxis), CARDS * 2, 11, Look.Paper)
	Look.sound("Gone", from)
	-- Where he went: a few squares that light up one after the other. Fair is fair.
	local way = to - from
	local count = math.clamp(math.floor(way.Magnitude / 5), 1, 9)
	for i = 1, count do
		local at = Look.onFloor(from + way * (i / (count + 1)))
		Fx.square(CFrame.lookAlong(at, Look.flat(way)), 2.2, 0.03 + i * 0.02, Look.Ember, { Hold = 0.18 })
	end
end

local FALLS = 9 -- frames
local function capeStays(cue: Cue)
	local frames = cue.Data.Frames :: number
	local cape = Props.emptyCape(true)
	Look.put(cape.Model, cue.Maid)
	local eyes = {}
	for side = -1, 1, 2 do
		local eye = Pool.take("Block", Vector3.new(0.34, 0.2, 0.1), Pool.Away, {
			Color = Look.Ember,
			Material = Enum.Material.Neon,
		})
		eyes[side] = eye
		cue.Maid:Add(function()
			Pool.give(eye)
		end)
	end
	local radius = 7.5
	cue.Maid:Add(
		Fx.square(
			CFrame.new(cue.At.Position + Vector3.new(0, 0.1, 0)),
			radius * 1.6,
			frames / 60,
			Look.Ember,
			{ Danger = true }
		)
	)
	cue.Maid:Add(Hands.draw(cue.Body, frames + FALLS, function(frame)
		local t = frame / frames
		local swells = if frame < frames then 0.25 * t + 0.5 * math.max(0, t - 0.75) * 4 else 1
		cape.Place(cue.At, math.clamp((frame - frames) / FALLS, 0, 1), swells, frame / 60)
		local blink = math.floor(frame) % 17 < 2
		for side, eye in eyes do
			eye.CFrame = if blink or frame > frames
				then Pool.Away
				else cue.At * CFrame.new(0.24 * side, 4.85, -0.2) * CFrame.Angles(0, 0, 0.35 * side)
		end
	end, function()
		cape.Model:PivotTo(Pool.Away)
	end))
	cue:Wait(frames)
	Look.puff(cue.At.Position + Vector3.new(0, 2.4, 0), 7.5, 0.5, Look.Coal)
	Look.lands(cue.At.Position, radius)
	Look.sound("CapeBites", cue.At.Position)
end

return {
	Vanish = closes,
	NobodyThere = closes,
	VanishTo = trembles,
	Vanished = gone,
	CapeStays = capeStays,
}
