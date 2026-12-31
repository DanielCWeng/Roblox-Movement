--!strict
--[[
	OwnCast: the own move as it runs here, before and after the server has named it. It carries out the motions,
	looks for the expected hit on the first active frame, and gives a cast up that nobody confirms. Which moves may start is
	asked in Tries; Predict starts them.
]]

local Clocks = require("./Clocks")
local ComboChain = require("@game/ReplicatedStorage/Shared/Core/ComboChain")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local ExpectedHit = require("./ExpectedHit")
local Facing = require("./Facing")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Motion = require("./Motion")
local Overlay = require("./Overlay")
local Own = require("./Own")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")
local Players = game:GetService("Players")
local Tries = require("./Tries")

local Feel = Config.Feel
local FPS = Feel.FPS
local ANSWER_SECONDS = 0.5 -- on top of the ping: a cast nobody has confirmed by then is given up

local OwnCast = {}

-- Predict listens here and passes it on to whoever draws.
OwnCast.Undone = function(_castId: number) end
OwnCast.Turned = function(_castId: number, _moveId: string, _target: any) end
OwnCast.Left = function(_castId: number) end
OwnCast.Touched = function(_castId: number, _moveId: string, _victim: any, _at: Vector3) end

-- Ends it here and now: refused, interrupted, replaced.
function OwnCast.drop()
	local cast = Own.Cast
	if cast then
		Own.Cast = nil
		Motion.stop(cast.Id)
		if cast.Id < 0 then
			if cast.CooldownKey then
				Cooldowns.clear(Own.Cooldowns, cast.CooldownKey)
			end
			OwnCast.Undone(cast.Id)
		end
	end
end

-- It has run its course: the body keeps its direction for a moment.
function OwnCast.finish()
	Own.Cast = nil
	Facing.hold()
end

-- Let go of by its owner before its time: a cord. What it had going stays with the body.
function OwnCast.leave(jumps: boolean)
	local cast = Own.Cast
	if cast then
		OwnCast.finish()
		Motion.stop(cast.Id, jumps)
		OwnCast.Left(cast.Id)
	end
end

-- The same cast goes on as another move.
function OwnCast.turn(plan: Tries.Plan)
	local cast = Own.Cast
	if cast then
		cast.MoveId, cast.Move, cast.Target = plan.MoveId, plan.Move, plan.Target or cast.Target
		cast.StartedAt, cast.NextMotion, cast.Struck, cast.Extra, cast.Longer = Own.time(), 1, false, 0, 0
	end
end

-- castId: the server's number, or minus the number of the press until it is known.
function OwnCast.begin(plan: Tries.Plan, seq: number, castId: number, point: Vector3?)
	OwnCast.drop()
	Own.Blocking = false
	local now, move = Own.time(), plan.Move
	Own.Cast = {
		Id = castId,
		Seq = seq,
		MoveId = plan.MoveId,
		Move = move,
		StartedAt = now,
		Extra = 0,
		Longer = 0,
		NextMotion = 1,
		Struck = false,
		HasHit = false,
		Target = plan.Target,
		Point = point,
		Began = plan.MoveId,
		CooldownKey = nil,
	}
	if move.Kind == "M1" then
		local seconds = MovePhase.length(move) / FPS
		ComboChain.onSwingStart(Own.Chain, (move.Params :: any).Index, now, seconds, Feel.M1 :: any, FPS)
	elseif MoveClass.startsAfresh(plan.MoveId, move) then
		ComboChain.startOver(Own.Chain)
	end
end

local function motions(cast: Own.Cast, frame: number)
	local list = cast.Move.Motion
	while list and list[cast.NextMotion] and frame >= list[cast.NextMotion].At do
		local motion = list[cast.NextMotion]
		cast.NextMotion += 1
		local look = Tries.lookOf(cast)
		if motion.Kind == "Zip" then
			local to = if cast.Target then Overlay.position(cast.Target) elseif motion.Level then nil else cast.Point
			Motion.zip(motion, to or (Own.Body :: any).Root.Position + look * motion.Distance, look, cast.Id)
			continue
		elseif motion.Kind == "Swing" then
			if cast.Point then
				Motion.swing(cast.Point, (cast.Move.Params :: any).Rope, look, cast.Id)
			end
			continue
		elseif motion.Kind == "Leap" and motion.Side then
			motion = Paths.leap(motion, Tries.sideOf(cast), Tries.aheadOf(cast))
		end
		Motion.play(motion, look, cast.Id)
	end
end

-- The first active frame: does it touch somebody on this screen? Then stop for a moment and show a small flash.
local function strike(cast: Own.Cast)
	cast.Struck = true
	local own, victim = Own.Body, ExpectedHit.touched(cast)
	if own and victim then
		local stop = ExpectedHit.stopFrames(cast, victim.Body)
		Clocks.expectStop(own.Id, stop / FPS)
		OwnCast.Touched(cast.Id, cast.MoveId, victim.Body, victim.At)
	elseif cast.Move.Kind == "FrontDash" then
		cast.Extra = Feel.Dash.Front.Strike.WhiffRecovery - cast.Move.Recovery
	else
		cast.Extra = MoveClass.missed(cast.MoveId, cast.Move)
	end
end

-- Every frame.
function OwnCast.step()
	local cast = Own.Cast
	if not cast then
		return
	end
	local move, frame = cast.Move, Own.castFrame()
	motions(cast, frame)
	if frame > move.Startup and not cast.Struck then
		strike(cast)
	end
	if frame > Own.lastFrame() then
		OwnCast.finish()
	elseif move.Kind == "M1" and Own.Chain.chainDeadline == math.huge and frame > move.Startup + move.Active then
		ComboChain.onActiveEnd(Own.Chain, Own.time(), Feel.M1 :: any, FPS)
	elseif cast.Id < 0 and Own.time() - cast.StartedAt > ANSWER_SECONDS + Players.LocalPlayer:GetNetworkPing() then
		OwnCast.drop()
	end
end

return OwnCast
