--!strict
--[[
	They All Come Back: a snap of the fingers, and whatever he has given away rises, waits for its turn, and flies home. It goes through
	everybody: the way is drawn on the floor while it still hangs there.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")

type Cue = ClientTypes.Cue

local PASSIVE: any = Characters.get("Tal").Passive.Params
local CHEST = Vector3.new(0, 2.6, 0) -- as in server/Characters/Tal/Homing
local CAUGHT = 2
local TALL: { [string]: number } = { Pawn = 1.8, Knight = 2.1, Bishop = 2.3, Rook = 2, Queen = 4.4 }
local LONGEST = 3 * 60 -- frames; it is always home before that

local function snaps(cue: Cue)
	local startup = if cue.Move then cue.Move.Startup else 14
	cue:Wait(startup)
	local hand = Hands.at(cue.Body, "Right")
	Look.glint(hand + Vector3.new(0, 0.4, 0), 3.4, 0.3)
	Fx.ring(CFrame.lookAlong(hand, Vector3.yAxis), 6, 0.25, Look.Paper)
	Look.sound("Snap", cue.Body.Root)
end

local function homing(cue: Cue)
	local kind = cue.Data.Piece :: string
	local waits, speed = cue.Data.Waits :: number, (cue.Data.Speed or PASSIVE.ReturnSpeed) :: number
	local tall = TALL[kind] or 2
	local piece = Look.put(Look.piece(kind, tall, true), cue.Maid)
	local trail: any = nil
	local at = cue.At.Position + CHEST
	local isHome, lastFrame = false, 0
	local function clear()
		if trail then
			trail.Give()
			trail = nil
		end
		piece:PivotTo(Pool.Away)
	end
	cue.Maid:Add(clear)
	local stop: (() -> ())? = nil
	stop = cue.Maid:Add(Hands.draw(cue.Body, LONGEST, function(frame)
		if isHome then
			return
		end
		local dt = math.max(0, frame - lastFrame) / 60
		lastFrame = frame
		if frame < waits then
			local up = math.min(1, frame / math.max(1, math.min(waits, 8)))
			piece:PivotTo(
				CFrame.new(at - Vector3.new(0, (1 - up) * 2.4 + tall / 2, 0)) * CFrame.Angles(0, frame * 0.4, 0)
			)
			return
		end
		if not trail then
			trail = Look.checks(7, 0.9)
			Look.sound("FliesHome", at)
		end
		local home = Hands.feet(cue.Body) + CHEST
		local way = home - at
		local studs = speed * dt
		if way.Magnitude <= math.max(CAUGHT, studs) then
			isHome = true
			clear()
			Look.glint(home, 2, 0.2)
			Look.sound("BackOnTheChain", cue.Body.Root)
			if stop then
				task.defer(stop)
			end
			return
		end
		at += way.Unit * studs
		piece:PivotTo(
			CFrame.lookAlong(at, way.Unit) * CFrame.Angles(-math.pi / 2, frame * 0.7, 0) * CFrame.new(0, -tall / 2, 0)
		)
		trail.Step(at - way.Unit * 1.4)
	end))
	Fx.arrow(
		Look.onFloor(at),
		Look.onFloor(at:Lerp(cue.Body.Root.Position, 0.86)),
		0.5,
		math.max(0.25, waits / 60 + 0.1),
		Look.Ember
	)
	-- The maid of a cue without a cast is cleaned soon after it ends: it ends when the piece is home.
	while not isHome and lastFrame < LONGEST - 1 do
		cue:Wait(2)
	end
end

-- The Whole Board: eight pieces come up out of the floor in a wide ring, and look at the middle.
local HOVER = 0.5
local function ring(cue: Cue)
	local kinds, radius = cue.Data.Pieces :: { string }, cue.Data.Radius :: number
	local startup = if cue.Move then cue.Move.Startup else 24
	local pieces = {}
	for i, kind in kinds do
		local spot = cue.At * CFrame.Angles(0, 2 * math.pi * (i - 1) / #kinds, 0) * CFrame.new(0, 0, -radius)
		local tall = TALL[kind] or 2
		pieces[i] = { Model = Look.put(Look.piece(kind, tall, true), cue.Maid), At = spot, Tall = tall }
		Fx.square(CFrame.new(spot.Position + Vector3.new(0, 0.1, 0)), 3, startup / 60, Look.Ember, { Danger = true })
	end
	Look.sound("BoardRises", cue.Body.Root)
	cue.Maid:Add(Hands.draw(cue.Body, startup, function(frame)
		for i, piece in pieces do
			local up = 1 - (1 - math.clamp((frame - i) / (startup * 0.6), 0, 1)) ^ 3
			local high = -piece.Tall + (piece.Tall + HOVER) * up + 0.12 * math.sin(frame * 0.3 + i)
			piece.Model:PivotTo(piece.At * CFrame.new(0, high, 0) * CFrame.Angles(0, math.pi + frame * 0.06, 0))
		end
	end, function()
		for _, piece in pieces do
			piece.Model:PivotTo(Pool.Away)
		end
	end))
	cue:Wait(startup)
end

return {
	ComeBack = snaps,
	WholeBoard = snaps,
	Homing = homing,
	Ring = ring,
}
