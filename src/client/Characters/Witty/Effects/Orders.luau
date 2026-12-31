--!strict
-- What the giant's orders do to the floor: a shadow that grows, plates that break, a man who flies, two squares that swap.

local Build = require("../../../Model/Build")
local Camera = require("../../../View/Camera")
local Carried = require("../Carried")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local Hands = require("../../../Moves/Hands")
local Marker = require("../Marker")
local Paint = require("../Paint")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")

type Cue = ClientTypes.Cue

local FLAG = Build.rgb(Config.Art.Colors.Flag)
local STOMP = 13 -- studs, as in the data
local TILES = 9

local function sound(name: string, at: Vector3)
	Sounds.play(name, at, { Character = "Witty" })
end

local function bigStomp(cue: Cue)
	Marker.follow(cue, STOMP, ((cue.Move and cue.Move.Params) :: any or { OrderAt = 8 }).OrderAt)
	cue:Wait(if cue.Move then cue.Move.Startup else 26)
	-- He stamps too. It counts for nothing, but he is proud of it.
	local feet = Hands.feet(cue.Body)
	Fx.dust(feet, 2.5)
	Fx.square(CFrame.new(feet), 2.6, 0.05, Paint.Green, { Hold = 0.15 })
end

-- Round, dark, and there is only one thing it can be.
local function shadow(cue: Cue)
	local at = Glow.floor(cue.Data.At.Position)
	local frames = cue.Data.Frames
	local disc = Pool.take("Cylinder", Vector3.new(0.05, 1, 1), Pool.Away, { Color = Paint.Night, Transparency = 0.5 })
	local edge = Glow.circle(28, if cue.Mine then Paint.Green else FLAG, true, cue.Detail)
	Hands.draw(cue.Body, frames, function(frame, t)
		local wide = STOMP * 2 * (0.25 + 0.75 * t)
		disc.Size = Vector3.new(0.05, wide, wide)
		disc.CFrame = CFrame.new(at + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		disc.Transparency = 0.72 - 0.42 * t
		edge.Place(CFrame.new(at) * CFrame.Angles(0, frame * 0.02, 0), STOMP, 0.3 + 0.35 * t, 0.05)
	end, function()
		Pool.give(disc)
		edge.Release()
	end)
end

local function kingLands(cue: Cue)
	local at = Glow.floor(cue.Data.At.Position)
	Fx.crack(at, STOMP * 0.72, 3)
	Fx.debris(at, 16, 26)
	Fx.dust(at, 13)
	Fx.star(at + Vector3.new(0, 2, 0), 9)
	for i = 0, 2 do
		Fx.ring(Fx.down(at + Vector3.new(0, 0.4 + 0.5 * i, 0)), STOMP * (2.6 - 0.5 * i), 0.3 + 0.08 * i, Paint.Green)
	end
	-- Every other square around him lights up for a moment.
	for i = 1, TILES do
		local turn = CFrame.Angles(0, i / TILES * math.pi * 2, 0)
		Fx.square(CFrame.new(at) * turn * CFrame.new(0, 0, -STOMP * 0.86), 2.1, 0.04, Paint.Leaf, { Hold = 0.4 })
	end
	Camera.shake("Heavy", at)
	sound("KingThud", at)
	sound("PlatesJump", at)
end

------------------------------------------------------------------------------------------------
-- Throw Me!
------------------------------------------------------------------------------------------------

local function throwMe(cue: Cue)
	Marker.follow(cue, 7, if cue.Move then cue.Move.Startup - 1 else 23)
	Glow.cropCircle(Hands.feet(cue.Body), 2, 0.5)
end

local function goes(cue: Cue)
	local body = cue.Body
	local at = Glow.floor(cue.Data.At.Position)
	local bring = Carried.hide(body)
	local edge = Glow.circle(20, if cue.Mine then Paint.Green else FLAG, true, cue.Detail)
	local near = (workspace.CurrentCamera.CFrame.Position - body.Root.Position).Magnitude < 60
	if near then
		Sounds.hush("ThrowMe", true) -- the scream has no sound, and neither has anything else
	end
	local last = body.Root.Position
	cue.Maid:Add(Hands.draw(body, cue.Data.Frames, function(frame)
		edge.Place(CFrame.new(at) * CFrame.Angles(0, frame * 0.1, 0), 7, 0.35, 0.05)
		local now = body.Root.Position
		if (now - last).Magnitude > 3.5 then
			Fx.ring(CFrame.lookAt(now, now + (now - last)), 5, 0.18, Paint.Window)
			Fx.streaks(CFrame.lookAt(now, last), 2, 6, Paint.Green)
			Fx.afterimage(body, Paint.Green, 0.22)
			last = now
		end
	end, function()
		edge.Release()
		bring()
		if near then
			Sounds.hush("ThrowMe", false)
		end
	end))
	if cue.Mine then
		Fx.speedLines(0.8, cue.Data.Frames / 60)
	end
end

local function lands(cue: Cue)
	Sounds.hush("ThrowMe", false)
	local at = Glow.floor(cue.Data.At.Position)
	Fx.impact(CFrame.lookAlong(at + Vector3.new(0, 1.5, 0), Vector3.yAxis), "Heavy", Paint.Green)
	Glow.whump(at, 7)
	sound("ThrowMeLands", at)
	Camera.shake("Medium", at)
end

------------------------------------------------------------------------------------------------
-- Castling
------------------------------------------------------------------------------------------------

local function castled(cue: Cue)
	local from, to = Glow.floor(cue.Data.From.Position), Glow.floor(cue.Data.To.Position)
	local look = Paint.flat(to - from)
	for i, at in { from, to } do
		local size = if i == 1 then 7 else 4.4 -- the giant's square, and his own
		Fx.square(CFrame.lookAlong(at, look), size, 0.05, Paint.Green, { Hold = 0.9 })
		Fx.squares(CFrame.lookAlong(at, Vector3.yAxis), 9, 16, Paint.Green)
		Fx.streaks(CFrame.lookAlong(at + Vector3.new(0, 1, 0), Vector3.yAxis), 5, 13, Paint.Window)
	end
	Fx.arrow(from + look * 3, to - look * 3, 1, 0.45, Paint.Green)
	sound("CastlingTock", from)
	sound("CastlingTack", to)
end

return {
	BigStomp = bigStomp,
	KingShadow = shadow,
	KingLands = kingLands,
	Catch = throwMe,
	ThrowMeGo = goes,
	ThrowMeLands = lands,
	CastlingDone = castled,
}
