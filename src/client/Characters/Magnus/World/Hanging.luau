--!strict
--[[
	Hanging: what the rules of The Endgame look like. The skill that goes next hangs over its owner's head on a thread, as the
	piece it is. When it is time the thread is pulled, and the piece goes to the hill. One that is won back comes down again.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Marble = require("../Marble")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")

type Body = ClientTypes.Body
type Hung = { Piece: Model, Thread: BasePart, Slot: number, Stop: () -> (), Free: () -> () }

local KINDS = { "Knight", "Bishop", "Rook", "Queen" } -- by button
local TALL, OVER, THREAD = 1.9, 4.4, 60 -- studs
local OWN = { Character = "Magnus" }

local Hanging = {}

local hung: { [Body]: Hung } = {}

local function colorOf(body: Body): Color3
	return Build.rgb(body.Character.Colors.Main)
end

local function over(body: Body): Vector3
	return Hands.limb(body, "Head").Position + Vector3.new(0, OVER - 1.5, 0)
end

local function drop(body: Body)
	local old = hung[body]
	if old then
		hung[body] = nil
		old.Stop()
		old.Free()
	end
end

-- The next to go: it comes down on its thread, turning, and the thread gets tighter until it is time.
function Hanging.warn(body: Body, slot: number, seconds: number, maid: ClientTypes.Maid)
	drop(body)
	local piece = Marble.piece(KINDS[slot] or "Pawn", TALL, colorOf(body))
	local thread = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Marble.Gold })
	local isFree = false
	local own: Hung
	own = {
		Piece = piece,
		Thread = thread,
		Slot = slot,
		Stop = function() end,
		Free = function()
			if not isFree then
				isFree = true
				piece:Destroy()
				Pool.give(thread)
			end
		end,
	}
	hung[body] = own
	local ticked = 0
	own.Stop = Timeline.add(seconds + 1, function(t)
		local now = t * (seconds + 1)
		if Doubles.isCovered(body) or not body.Model.Parent then
			piece:PivotTo(Pool.Away)
			thread.CFrame = Pool.Away
			return
		end
		local comes = 1 - (1 - math.clamp(now / 0.3, 0, 1)) ^ 3
		local tight = math.clamp(now / seconds, 0, 1)
		local tremble = math.sin(now * 55) * 0.05 * tight ^ 3
		local at = over(body) + Vector3.new(tremble, 14 * (1 - comes) + 0.5 * tight, 0)
		piece:PivotTo(CFrame.new(at) * CFrame.Angles(0, now * 1.6, 0))
		thread.Size = Vector3.new(0.09 - 0.05 * tight, THREAD, 0.09 - 0.05 * tight)
		thread.CFrame = CFrame.new(at + Vector3.new(0, TALL + THREAD / 2, 0))
		if now > ticked * 0.5 and now < seconds then
			ticked += 1
			Sounds.play("WorldTick", body.Root, { Character = "Magnus", Pitch = 1 + 0.12 * ticked })
		end
	end, own.Free)
	maid:Add(function()
		if hung[body] == own then
			drop(body)
		end
	end)
end

-- Gone. `to`: the hill.
function Hanging.taken(body: Body, slot: number, to: Vector3)
	local from = over(body)
	drop(body)
	if Doubles.isCovered(body) then
		return -- the scene is showing it, much closer
	end
	local piece = Marble.piece(KINDS[slot] or "Pawn", TALL, colorOf(body))
	Timeline.add(0.85, function(t)
		-- Up with a jerk, a moment of nothing, and away.
		local now = t * 0.85
		local lifted = from + Vector3.new(0, 5 * (1 - (1 - math.clamp(now / 0.08, 0, 1)) ^ 2), 0)
		local u = math.clamp((now - 0.3) / 0.55, 0, 1) ^ 2.2
		local at = lifted:Lerp(to, u) + Vector3.new(0, math.sin(u * math.pi) * 14, 0)
		piece:PivotTo(CFrame.new(at) * CFrame.Angles(u * 9, now * 2, 0))
		piece:ScaleTo(1 + 3.4 * u)
	end, function()
		piece:Destroy()
		Fx.dust(to, 6)
	end)
	Marble.square(Marble.stand(body), 5, 1.2, Marble.Gold, 0.2)
	Fx.badge(body, "Takes")
	Sounds.play("WorldTaken", body.Root, { Character = "Magnus", Volume = if body.IsLocal then 1 else 0.45 })
end

-- Won back: it falls out of the dark and stands before them for a moment.
function Hanging.back(body: Body, slot: number)
	drop(body)
	local piece = Marble.piece(KINDS[slot] or "Pawn", TALL * 1.3, colorOf(body))
	Timeline.add(0.9, function(t)
		local now = t * 0.9
		local falls = math.clamp(now / 0.16, 0, 1) ^ 2
		local gone = math.clamp((now - 0.7) / 0.2, 0, 1)
		piece:PivotTo(
			CFrame.new(over(body) + Vector3.new(0, 20 * (1 - falls) - 1.5 * gone, 0)) * CFrame.Angles(0, now * 3, 0)
		)
		piece:ScaleTo(math.max(0.05, 1 - gone))
	end, function()
		piece:Destroy()
	end)
	Fx.star(over(body), 4, Marble.Ivory)
	Sounds.play("WorldBack", body.Root, OWN)
end

return Hanging
