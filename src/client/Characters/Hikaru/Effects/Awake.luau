--!strict
-- What he has when he is half an hour late: Fifteen Arrows and King, Launched.

local ArrowFan = require("@game/ReplicatedStorage/Shared/Core/ArrowFan")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local MINT, AMBER, PAPER = Look.Mint, Look.Amber, Look.Paper

local random = Random.new()

------------------------------------------------------------------------------------------------
-- Fifteen Arrows
------------------------------------------------------------------------------------------------

-- He scribbles in the air with both hands, faster and faster.
local function arrowStorm(cue: Cue)
	local body = cue.Body
	local startup = if cue.Move then cue.Move.Startup else 18
	Look.ribbon(cue, { "LeftHand", "RightHand" }, 0.5, MINT)
	local waited, step = 0, 4
	while waited < startup do
		local root = body.Root.CFrame
		local from = root * Vector3.new(random:NextNumber(-2, 2), random:NextNumber(0, 2.6), -2.6)
		local to = from
			+ root:VectorToWorldSpace(Vector3.new(random:NextNumber(-2.4, 2.4), random:NextNumber(-1.6, 1.6), -0.4))
		local arrow = Look.arrow(if waited % 8 < 4 then MINT else AMBER)
		Timeline.add(0.22, function(t)
			local drawn = math.min(1, t * 3)
			arrow.Place(from, from:Lerp(to, drawn), 0.13 * math.clamp((1 - t) * 3, 0, 1))
		end, arrow.Give)
		Look.sound("Scribble", from, { Pitch = 1 + waited / startup * 0.7, Volume = if cue.Mine then 0.7 else 0.35 })
		cue:Wait(step)
		waited += step
		step = math.max(2, step - 0.5)
	end
end

-- All of them together: one arrow as thick as a door, with a white middle. It is there at once, stays, and closes to a line.
local THICK, CORE, HEAD, BEAM_UP = 6, 2, 2.4, 2.6 -- studs
local SHELL_FROM = 5 -- studs in front of him: nearer it would stand between him and what he looks at
local POINT = 9 -- studs that its point is ahead of the beam
local FLIES, STAYS = 0.12, 0.62 -- shares of its time, until it has arrived and until it closes
local SECONDS = 0.55
local AHEAD = 4 -- frames before the hit: the hit stops him, and the arrow has to be there for it

local function hugeArrow(at: CFrame, length: number)
	local function tube(color: Color3, transparency: number): BasePart
		local look = { Color = color, Material = Enum.Material.Neon, Transparency = transparency }
		return Pool.take("Cylinder", Vector3.one * 0.1, Pool.Away, look)
	end
	local shell, core = tube(MINT, 0.62), tube(PAPER, 0)
	local front = Look.arrow(AMBER)
	Timeline.add(SECONDS, function(t)
		local long = length * math.min(1, t / FLIES)
		local open = 1 - math.clamp((t - STAYS) / (1 - STAYS), 0, 1) ^ 2
		local pulse = 1 + 0.08 * math.sin(t * 60)
		for part, thick in { [shell] = THICK * open * pulse, [core] = CORE * open } :: { [BasePart]: number } do
			local from = if part == shell then math.min(SHELL_FROM, long - 0.1) else 0
			part.Size = Vector3.new(long - from, math.max(0.05, thick), math.max(0.05, thick))
			part.CFrame = at * CFrame.new(0, 0, -(long + from) / 2) * CFrame.Angles(0, math.pi / 2, 0)
		end
		front.Place(
			(at * CFrame.new(0, 0, POINT - long)).Position,
			(at * CFrame.new(0, 0, -long - POINT)).Position,
			HEAD * open
		)
	end, function()
		Pool.give(shell)
		Pool.give(core)
		front.Give()
	end)
	for share = 0.1, 1, 0.15 do
		local on = at * CFrame.new(0, 0, -length * share)
		Fx.ring(
			CFrame.lookAlong(on.Position, at.LookVector),
			12,
			0.3 + 0.2 * share,
			if share < 0.5 then MINT else AMBER
		)
		Fx.dust(on.Position - Vector3.new(0, BEAM_UP, 0), 7)
	end
end

-- Chalk on the floor first, one after the other; then each of them goes off in the same order.
local function arrowFan(cue: Cue)
	local params: any = cue.Move and cue.Move.Params
	if not params then
		return
	end
	local count, length, warn = params.Arrows, params.Length, params.WarnFrames
	local at = cue.At
	local feet = Hands.feet(cue.Body)
	local floor = CFrame.lookAlong(Vector3.new(at.X, feet.Y + 0.14, at.Z), Look.flat(at.LookVector))
	local drawEvery = warn * 0.6 / count
	for index = 1, count do
		local way = (floor * CFrame.Angles(0, ArrowFan.turn(index, count, params.Degrees), 0)).LookVector
		local from, to = floor.Position + way * 2.4, floor.Position + way * length
		local color = if index % 5 == 0 then AMBER elseif index % 2 == 0 then PAPER else MINT
		local born, fires = index * drawEvery / 60, (warn + (index - 1) * params.EveryFrames) / 60
		task.delay(born, function()
			Fx.arrow(from, to, 0.55, fires - born + 0.1, color)
		end)
	end
	cue:Wait(warn - AHEAD)
	hugeArrow(floor * CFrame.new(0, BEAM_UP, -2), length - 2)
	if cue.Mine then
		Fx.speedLines(0.5, 0.35)
	end
	for index = 1, count do
		local way = (floor * CFrame.Angles(0, ArrowFan.turn(index, count, params.Degrees), 0)).LookVector
		local from = floor.Position + way * 2 + Vector3.new(0, 1.7, 0)
		local color = if index % 5 == 0 then AMBER else MINT
		local bolt = Look.arrow(color)
		Timeline.add(0.2, function(t)
			local head = math.min(1, t * 2.2)
			local tail = math.clamp((t - 0.3) / 0.7, 0, 1)
			bolt.Place(from + way * length * tail * 0.96, from + way * length * head, 0.9 * (1 - 0.6 * t))
		end, bolt.Give)
		if index % 2 == 1 then
			Fx.streaks(CFrame.lookAlong(from + way * 4, way), 2, 9, PAPER)
			Fx.dust(floor.Position + way * (length * 0.4 + index), 2.4)
		end
		Look.sound("ArrowZip", from, { Pitch = 0.9 + index * 0.045, Volume = if cue.Mine then 0.8 else 0.5 })
		cue:Wait(params.EveryFrames)
	end
end

------------------------------------------------------------------------------------------------
-- King, Launched
------------------------------------------------------------------------------------------------

local KING = 3.6 -- studs

-- Only its trim glows: all of it in neon would be a yellow blot without a shape.
local function glowingKing(height: number): Model
	local king = Pieces.piece("King", height, { Color = AMBER, Trim = PAPER })
	for _, part in king:GetDescendants() do
		if part:IsA("BasePart") and part.Color == PAPER then
			part.Material = Enum.Material.Neon
		end
	end
	return king
end

-- It grows out of a point over his hand while he winds up.
local function kingLaunch(cue: Cue)
	local body = cue.Body
	local startup = if cue.Move then cue.Move.Startup else 22
	local king = Look.put(glowingKing(KING), cue.Maid)
	local full = king:GetScale()
	local gathered = 0
	cue.Maid:Add(Hands.draw(body, startup, function(frame, t)
		local hand = Hands.at(body, "Right")
		local grown = math.clamp(t * 1.3, 0.05, 1)
		king:ScaleTo(full * grown)
		local look = Look.flat(body.Root.CFrame.LookVector)
		king:PivotTo(CFrame.lookAlong(hand + Vector3.new(0, 0.3, 0), look) * CFrame.Angles(0, frame * 0.3, 0))
		if frame - gathered > 4 then
			gathered = frame
			local out = CFrame.new(hand) * CFrame.Angles(random:NextNumber(-1, 1), random:NextNumber(0, 6.2), 0)
			Look.line((out * CFrame.new(0, 0, -5)).Position, (out * CFrame.new(0, 0, -1.2)).Position, 0.14, 0.1, AMBER)
		end
	end, function()
		king:PivotTo(CFrame.new(0, 9999, 0))
	end))
	cue:Wait(startup)
	local root = body.Root.CFrame
	Fx.streaks(root * CFrame.new(1, 1.6, -2.4), 10, 13, AMBER)
	Fx.ring(root * CFrame.new(1, 1.6, -3), 11, 0.2, PAPER)
	Fx.dust(Hands.feet(body), 5)
end

local function kingLaunchShot(cue: Cue)
	local king = Look.put(glowingKing(KING), cue.Maid)
	local spin, last = 0, cue.At.Position
	local whistled = 0
	cue.Data.Each(function(at: CFrame, dt: number)
		spin += dt * 15
		king:PivotTo(at * CFrame.Angles(-spin, 0, 0) * CFrame.new(0, -KING / 2, 0))
		if (at.Position - last).Magnitude > 3 then
			-- Two lines beside each other, so that its way can be seen from afar.
			for side = -1, 1, 2 do
				local beside = at.RightVector * side * 0.9
				Look.line(last + beside, at.Position + beside, 0.26, 0.3, if side < 0 then AMBER else PAPER)
			end
			last = at.Position
		end
		whistled += dt
		if whistled > 0.16 then
			whistled = 0
			Look.sound("KingWhistle", at.Position, { Pitch = 1 + at.LookVector.Y * 0.4 })
		end
	end)
end

-- Its cross stays in the ground, a little crooked, and blinks out.
local function kingsCross(floor: Vector3)
	local maid: { BasePart } = {}

	local lean = CFrame.new(floor) * CFrame.Angles(math.rad(-9), random:NextNumber(0, 6), math.rad(14))
	for i, size in { Vector3.new(0.7, 4.4, 0.7), Vector3.new(2.7, 0.7, 0.7) } do
		local part = Build.part("Block", size, lean * CFrame.new(0, if i == 1 then 1.5 else 2.5, 0), AMBER, {
			Material = Enum.Material.Neon,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = workspace:FindFirstChild("Effects")
		maid[i] = part
	end
	Timeline.add(1.9, function(t)
		local shown = t < 0.8 or math.floor(t * 40) % 2 == 0
		for _, part in maid do
			part.Transparency = if shown then 0 else 1
		end
	end, function()
		for _, part in maid do
			part:Destroy()
		end
	end)
end

local function kingLaunchBurst(cue: Cue)
	local at = cue.At.Position
	local floor = Paper.floor(at, 16)
	local up = CFrame.lookAlong(at, Vector3.yAxis)
	Fx.impact(up, "Heavy", AMBER)
	Fx.squares(up, 26, 30, AMBER)
	Fx.streaks(up, 12, 18, PAPER)
	Look.sound("KingBursts", at)
	if floor then
		local ground = Vector3.new(at.X, floor, at.Z)
		Fx.crack(ground, 13)
		Fx.debris(ground, 16, 26)
		Fx.dust(ground, 12)
		Fx.ring(Fx.down(ground + Vector3.new(0, 0.4, 0)), 30, 0.32, AMBER)
		Fx.ring(Fx.down(ground + Vector3.new(0, 1.6, 0)), 20, 0.24, PAPER)
		kingsCross(ground)
	end
end

return {
	ArrowStorm = arrowStorm,
	ArrowStormFan = arrowFan,
	KingLaunch = kingLaunch,
	KingLaunchShot = kingLaunchShot,
	KingLaunchShotEnd = function() end, -- the burst is a cue of its own
	KingLaunchBurst = kingLaunchBurst,
}
