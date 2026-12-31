--!strict
-- He is somewhere else: Premove and its ghost, the kick from above, King Walk, Mouse Slip.

local ClientTypes = require("../../../ClientTypes")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Look = require("../Look")
local Movement = require("../../../Control/Movement")
local Overlay = require("../../../Control/Overlay")
local Paper = require("../../../Fx/Paper")
local Pieces = require("../../../Model/Pieces")
local PremoveSide = require("@game/ReplicatedStorage/Shared/Core/PremoveSide")
local Shades = require("../Shades")
local Shout = require("../../../Fx/Shout")
local Timeline = require("../../../Fx/Timeline")
local Words = require("../../../Screens/Words")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local MINT, AMBER, PAPER = Look.Mint, Look.Amber, Look.Paper
local PARAMS = (Characters.move("Hikaru", "Premove") :: any).Params
local LATEST, ARRIVED = 0.45, 2 -- seconds the ghost waits for him at most; studs that mean he has moved
local AIRBORNE = 5 -- studs between the root and the floor from which somebody counts as flying

------------------------------------------------------------------------------------------------
-- Premove
------------------------------------------------------------------------------------------------

type Ghost = { Shade: Shades.Shade, Side: PremoveSide.Side, Ahead: Vector3 }
local ghosts: { [Body]: Ghost } = {}

local function drop(body: Body)
	local ghost = ghosts[body]
	if ghost then
		ghosts[body] = nil
		ghost.Shade.Give()
	end
end

local function isFlying(victim: Body): boolean
	local at = Overlay.position(victim)
	local floor = Paper.floor(at, 40)
	return floor == nil or at.Y - floor > AIRBORNE
end

-- Beside them, or above them with the heel up if they fly.
local function place(ghost: Ghost, body: Body, victim: Body)
	local at = Overlay.position(victim) -- where they are on this screen: somebody who flies is drawn ahead of the server's word
	if isFlying(victim) then
		local over = at + Vector3.new(0, PARAMS.KickHeight, 0)
		ghost.Shade.Show(CFrame.lookAlong(over, ghost.Ahead), "PremoveKick", 0.05)
		return
	end
	local x, z = PremoveSide.offset(ghost.Side, PARAMS.Side)
	local spot = at + ghost.Ahead:Cross(Vector3.yAxis) * x + ghost.Ahead * z
	ghost.Shade.Show(CFrame.lookAlong(spot, Look.flat(at - spot)), "Idle", 0)
end

local function ghostOf(body: Body, victim: Body): Ghost
	local ghost = ghosts[body]
	if not ghost then
		local ahead = Look.flat(victim.Root.Position - body.Root.Position)
		ghost = { Shade = Shades.take(body, MINT, 0.15), Side = "Right", Ahead = ahead }
		ghosts[body] = ghost
	end
	return ghost
end

-- On his own screen the ghost follows the camera at once; the server's word would come when it is all over.
local function ownInput(before: Vector3): PremoveSide.Input
	local now = Look.flat(workspace.CurrentCamera.CFrame.LookVector)
	local wish = Movement.wish()
	return {
		Turned = math.deg(math.atan2(before:Cross(now):Dot(-Vector3.yAxis), before:Dot(now))),
		Right = wish:Dot(now:Cross(Vector3.yAxis)),
		Back = -wish:Dot(now),
	}
end

local function arrive(body: Body, left: CFrame)
	local from, to = left.Position, body.Root.Position
	Shades.leave(body, left, MINT, 0.6, "Premove", 0)
	for i = -1, 1, 2 do
		local up = Vector3.new(0, i * 0.8, 0)
		Look.line(from + up, to + up, 0.12, 0.12, MINT)
	end
	Fx.square(CFrame.lookAlong(Hands.feet(body), Look.flat(to - from)), 4, 0.03, MINT, { Hold = 0.16 })
end

local function premove(cue: Cue)
	local body, victim = cue.Body, Look.target(cue)
	local startup = if cue.Move then cue.Move.Startup else 8
	local left = body.Root.CFrame
	if not victim then
		return -- a King Walk begins instead
	end
	cue.Maid:Add(function()
		drop(body)
	end)
	local before, side = Look.flat(workspace.CurrentCamera.CFrame.LookVector), nil :: PremoveSide.Side?
	cue.Maid:Add(Hands.draw(body, startup, function(frame)
		local ghost = ghostOf(body, victim)
		if cue.Mine then
			side = PremoveSide.choose(ownInput(before), side)
			ghost.Side = side :: PremoveSide.Side
		end
		-- Blinks once, so that nobody takes it for him.
		ghost.Shade.Fade(if frame < 2 then 0.6 else 0.15)
		place(ghost, body, victim)
	end))
	cue:Wait(startup + 1)
	-- The server puts him there, so with a slow connection he comes later: until then the ghost keeps his place.
	local ghost = ghosts[body]
	ghosts[body] = nil
	local came = false
	Timeline.add(LATEST, function()
		if not came and (body.Root.Position - left.Position).Magnitude > ARRIVED then
			came = true
			if ghost then
				ghost.Shade.Give()
			end
			arrive(body, left)
		end
	end, function()
		if ghost then
			ghost.Shade.Give()
		end
	end)
end

local function premoveGhost(cue: Cue)
	if not cue.Mine and cue.Victim then
		local ghost = ghostOf(cue.Body, cue.Victim)
		ghost.Side, ghost.Ahead = cue.Data.Side, cue.Data.Ahead
	end
end

-- An axe that comes down on them.
local function premoveKick(cue: Cue)
	local body = cue.Body
	Look.ribbon(cue, { "RightFoot" }, 1.7, MINT)
	cue:Wait((if cue.Move then cue.Move.Startup else 6) + 1)
	local at = body.Root.Position + Look.flat(body.Root.CFrame.LookVector) * 2
	Look.line(at + Vector3.new(0, 4, 0), at - Vector3.new(0, 6, 0), 0.45, 0.16, MINT)
end

local function premoveKickHit(cue: Cue)
	if cue.Victim then
		cue:Wait(3)
		local floor = Hands.feet(cue.Victim)
		Fx.crack(floor, 6)
		Fx.dust(floor, 5)
		Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), 13, 0.24, MINT)
		Shout.word(floor + Vector3.new(0, 6.5, 0), Words.Shouts.Premoved, { Color = MINT, Height = 1.9 })
	end
end

------------------------------------------------------------------------------------------------
-- King Walk
------------------------------------------------------------------------------------------------

local CROWN = 0.62 -- of his head's width

local function crown(cue: Cue)
	local head = Hands.limb(cue.Body, "Head")
	local king = Look.put(Pieces.piece("King", 1.3, { Color = AMBER, Trim = PAPER }), cue.Maid)
	cue.Maid:Add(Hands.draw(cue.Body, 60, function(frame)
		-- Drops onto his head and rocks a little with every step.
		local drop = math.clamp(frame / 6, 0, 1)
		local up = CROWN + 2 * (1 - drop) ^ 2
		king:PivotTo(head.CFrame * CFrame.new(0, up, 0) * CFrame.Angles(0, frame * 0.05, math.sin(frame * 0.5) * 0.09))
	end))
end

local function kingWalkStep(cue: Cue)
	local from: CFrame, body = cue.Data.At, cue.Body
	Shades.leave(body, from, if cue.Data.Step % 2 == 0 then PAPER else MINT, 0.34, "KingWalk", 0.1)
	Look.sound("KingWalkStep", from.Position, { Volume = if cue.Mine then 1 else 0.6 })
	cue:Wait(1)
	local feet = Hands.feet(body)
	Fx.square(
		CFrame.lookAlong(feet, Look.flat(from.LookVector)),
		4.4,
		0.02,
		if cue.Data.Step % 2 == 0 then PAPER else AMBER,
		{
			Hold = 0.26,
		}
	)
	Look.line(from.Position, body.Root.Position, 0.12, 0.1, MINT)
end

------------------------------------------------------------------------------------------------
-- Mouse Slip
------------------------------------------------------------------------------------------------

-- The pointer of a mouse, as big as he is, that slides off.
local function mouseSlip(cue: Cue)
	local body = cue.Body
	local shade = Ink.spike({ Color = Look.Night })
	local tip = Ink.spike({ Color = PAPER, Material = Enum.Material.Neon })
	local move = cue.Move
	local frames = (if move then move.Startup else 6) + 10
	local at = body.Root.Position + Vector3.new(0, 4.4, 0)
	cue.Maid:Add(Hands.draw(body, frames, function(frame, t)
		local camera = workspace.CurrentCamera.CFrame
		local slid = math.clamp((frame - 3) / 5, 0, 1) ^ 2
		local size = if t > 0.8 then (1 - t) * 5 else math.min(1, 0.4 + frame / 4)
		local place = at + camera.RightVector * (4.5 * slid) - Vector3.new(0, 1.2 * slid, 0)
		local way = (camera.UpVector * 1 - camera.RightVector * 0.55).Unit
		local facing = Ink.facing(place - way * 1.4, way, camera.Position)
		tip.Place(facing, 2.6 * size, 1.7 * size)
		shade.Place(facing * CFrame.new(-0.1, 0, 0.18), 3.2 * size, 2.35 * size)
	end, function()
		Ink.release(shade)
		Ink.release(tip)
	end))
end

-- What stands where he was: it flickers, a square closes round it, and pop.
local function mouseSlipGhost(cue: Cue)
	local at: CFrame, frames: number = cue.Data.At, cue.Data.Frames
	local seconds = frames / 60
	local body = cue.Body
	local shade = Shades.take(body, AMBER, 0.2)
	shade.Show(at, "MouseSlip", 0.1)
	local feet = at.Position - Vector3.new(0, body.Root.Position.Y - Hands.feet(body).Y, 0)
	local ring = Ink.frame({ Color = AMBER, Material = Enum.Material.Neon })
	Look.line(at.Position, body.Root.Position, 0.2, 0.14, PAPER)
	Timeline.add(seconds, function(t)
		shade.Fade(if math.floor(t * frames / 3) % 2 == 0 then 0.2 else 0.55)
		ring.Place(Fx.down(feet + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, t), 16 - 11 * t * t, 0.3)
	end, function()
		shade.Give()
		Ink.release(ring)
		local middle = CFrame.lookAlong(at.Position, Vector3.yAxis)
		Fx.star(at.Position, 8, PAPER)
		Fx.ring(Fx.down(feet + Vector3.new(0, 0.5, 0)), 20, 0.26, AMBER)
		Fx.squares(middle, 14, 20, AMBER)
		Fx.streaks(middle, 7, 8, PAPER)
		Fx.dust(feet, 7)
		Look.sound("SlipPop", at.Position)
	end)
end

return {
	Premove = premove,
	PremoveGhost = premoveGhost,
	PremoveKick = premoveKick,
	PremoveKickHit = premoveKickHit,
	KingWalk = crown,
	KingWalkStep = kingWalkStep,
	MouseSlip = mouseSlip,
	MouseSlipGhost = mouseSlipGhost,
}
