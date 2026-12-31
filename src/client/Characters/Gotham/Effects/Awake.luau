--!strict
-- Versus the World: what the chat adds: Chat Storm, THE ROOOOKS!, Discovered Attack, The Pin, and the bubbles around him.

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Chat = require("../Chat")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Doubles = require("../../../Scenes/Doubles")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Paper = require("../../../Fx/Paper")
local Pieces = require("../../../Model/Pieces")
local Pointer = require("../Pointer")
local Pool = require("../../../Fx/Pool")
local Rook = require("../Rook")
local RunService = game:GetService("RunService")
local Skills = require("./Skills")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local COLORS = Config.Art.Colors
local BRASS, IVORY, EBONY = Build.rgb(COLORS.Brass), Build.rgb(COLORS.Ivory), Build.rgb(COLORS.Ebony)
local VIOLET, LILAC = Chat.Violet, Chat.Lilac
local ROOK = 4.6
local HIDDEN = Pool.Away

local random = Random.new()

local function flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 0.01 then f.Unit else -Vector3.zAxis
end

------------------------------------------------------------------------------------------------
-- Chat Storm
------------------------------------------------------------------------------------------------

local LENGTH, WIDTH, FLIGHT = 34, 9, 26 -- studs, studs, frames from his hand to the end

type Message = {
	Born: number,
	From: CFrame?,
	Side: number,
	Up: number,
	Size: number,
	Bubble: Chat.Bubble?,
	Dot: BasePart?,
	Popped: boolean,
}

local function chatStorm(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 16
	local active = if move then move.Active else 48
	local look = flat(cue.At.LookVector)
	local warning = Fx.square(
		CFrame.lookAlong(Hands.feet(body) + look * (LENGTH / 2 + 1), look),
		WIDTH,
		startup / 60,
		VIOLET,
		{ Depth = LENGTH, Danger = not cue.Mine }
	)
	cue.Maid:Add(warning)
	cue:Wait(startup - 1)

	local messages: { Message } = {}
	local readable, crowd = math.ceil(26 * cue.Detail), math.ceil(70 * cue.Detail)
	for i = 1, readable + crowd do
		local isBubble = i <= readable
		table.insert(messages, {
			Born = random:NextNumber(0, active - 4),
			From = nil,
			Side = random:NextNumber(-1, 1),
			Up = random:NextNumber(-0.8, 1),
			Size = if isBubble then random:NextNumber(1, 1.7) else random:NextNumber(0.25, 0.6),
			Bubble = if isBubble then Chat.take() else nil,
			Dot = if isBubble then nil else Chat.dot(1),
			Popped = false,
		})
	end
	local function drop(message: Message)
		if message.Bubble then
			Chat.give(message.Bubble)
		elseif message.Dot then
			Pool.give(message.Dot)
		end
	end
	local ended = math.huge
	local pops = 0
	Hands.draw(body, active + FLIGHT + 6, function(frame)
		for _, m in messages do
			local age = frame - m.Born
			if m.Popped or age < 0 or m.Born > ended then
				continue
			end
			local from: CFrame
			if m.From then
				from = m.From
			else
				local now = flat(body.Root.CFrame.LookVector)
				from = CFrame.lookAlong(Hands.at(body, "Right") + now, now)
				m.From = from
				pops += 1
				if pops % 4 == 0 then
					Sounds.play("ChatPop", from.Position, { Character = "Gotham" })
				end
			end
			local t = age / FLIGHT
			if t >= 1 then
				m.Popped = true
				drop(m)
				continue
			end
			local spread = math.min(1, t * 2.6)
			local at = from
				* CFrame.new(
					m.Side * WIDTH / 2 * spread,
					m.Up * 3 * spread + math.sin(age * 0.5 + m.Side * 9) * 0.25,
					-LENGTH * t
				)
			local grow = m.Size * math.min(1, 0.35 + t * 4) * (if t > 0.85 then 1 + (t - 0.85) * 3 else 1)
			local fade = math.clamp((t - 0.85) / 0.15, 0, 1)
			if m.Bubble then
				m.Bubble.Place(at.Position, grow, fade)
			elseif m.Dot then
				m.Dot.Size = Vector3.new(grow * 1.5, grow, 0.08)
				m.Dot.CFrame = at * CFrame.Angles(0, 0, m.Side)
				m.Dot.Transparency = fade
			end
		end
	end, function()
		for _, m in messages do
			if not m.Popped then
				drop(m)
			end
		end
	end)
	-- Interrupted: what is in the air flies on, nothing new comes.
	cue.Maid:Add(function()
		ended = 0
		for _, m in messages do
			if not m.From then
				m.Born = math.huge
			else
				ended = math.max(ended, m.Born)
			end
		end
	end)
	for _ = 1, math.floor(active / 8) do
		local now = body.Root.CFrame
		Fx.streaks(now * CFrame.new(0, 0.8, -3), 3, 12, if random:NextNumber() < 0.5 then LILAC else IVORY)
		cue:Wait(8)
	end
end

local function chatStormLast(cue: Cue)
	local at = cue.Body.Root.CFrame * CFrame.new(0, 0.6, -4)
	Fx.ring(at, 14, 0.25, LILAC)
	Fx.squares(at, 18, 26, LILAC)
	Fx.streaks(at, 10, 16, IVORY)
end

------------------------------------------------------------------------------------------------
-- THE ROOOOKS!
------------------------------------------------------------------------------------------------

local function doubleRook(cue: Cue)
	local body = cue.Body
	local throwAt = if cue.Move then cue.Move.Startup else 22
	local left, right = Rook.make(ROOK * 0.8, cue.Maid), Rook.make(ROOK * 0.8, cue.Maid)
	local gather, release = Rook.squares(math.ceil(20 * cue.Detail), 6)
	local tossed = 41
	local stop = Hands.draw(body, tossed + 14, function(frame)
		local grown = math.clamp((frame - 2) / 9, 0, 1)
		local look = flat(body.Root.CFrame.LookVector)
		for side, rook in { [-1] = left, [1] = right } :: { [number]: Model } do
			local hand = Hands.at(body, if side < 0 then "Left" else "Right")
			local at = CFrame.lookAlong(hand, look) * CFrame.Angles(math.rad(-12), 0, math.rad(-14 * side))
			if side > 0 and frame >= throwAt then
				at = HIDDEN -- it flies now, drawn by its shot
			elseif side < 0 and frame > tossed then
				local up = (frame - tossed) / 14
				at = CFrame.new(hand + Vector3.new(0, 60 * up, 0) + look * 6 * up) * CFrame.Angles(up * 6, 0, 0)
			elseif grown < 1 then
				at = if grown > 0.5 then at else HIDDEN
			end
			rook:PivotTo(at)
		end
		gather(grown, CFrame.lookAlong(Hands.between(body), look), ROOK * 0.8)
	end)
	cue.Maid:Add(function()
		stop()
		release()
	end)
	cue:Wait(throwAt - 4)
	Fx.trail(Hands.limb(body, "RightHand"), Vector3.new(0, -0.8, 0), Vector3.new(0, 0.8, 0), BRASS, 0.18, cue.Maid)
end

-- Data: At, the foot of where it lands; Frames until then.
local function doubleRookFall(cue: Cue)
	local at = cue.Data.At.Position :: Vector3
	local frames = cue.Data.Frames or 24
	local floor = Paper.floor(at + Vector3.new(0, 2, 0), 40) or at.Y
	local foot = CFrame.new(at.X, floor, at.Z)
	Fx.square(foot, 17, frames / 60, EBONY, { Danger = not cue.Mine, Hold = 0.05 })
	local tall = ROOK * 1.7
	local rook = Rook.make(tall)
	Hands.draw(cue.Body, frames, function(frame)
		local u = math.clamp((frame - (frames - 11)) / 11, 0, 1)
		rook:PivotTo(if u > 0 then foot * CFrame.new(0, 90 * (1 - u) ^ 1.4, 0) * CFrame.Angles(0, u * 2, 0) else HIDDEN)
	end, function()
		Fx.impact(CFrame.lookAlong(foot.Position + Vector3.new(0, 1.5, 0), Vector3.yAxis), "Heavy", BRASS)
		Fx.crack(foot.Position, 12)
		Fx.ring(Fx.down(foot.Position + Vector3.new(0, 0.4, 0)), 26, 0.3, BRASS)
		Rook.squareDust(foot.Position, 10)
		Fx.debris(foot.Position, 14, 30)
		Sounds.play("RookFalls", foot.Position, { Character = "Gotham" })
		Rook.topple(rook, foot * CFrame.Angles(0, random:NextNumber(0, 6), 0), tall, 0.25, 0.9)
	end)
	Sounds.play("RookWhistle", foot.Position, { Character = "Gotham" })
end

local function doubleRookEnd(cue: Cue)
	Rook.shatter(cue.At * CFrame.new(0, -ROOK / 2, 0), ROOK, 16)
end

------------------------------------------------------------------------------------------------
-- Discovered Attack
------------------------------------------------------------------------------------------------

local LINE, LINE_WIDE, BISHOP = 60, 6, 13

local waiting: { [ClientTypes.Body]: Model } = {}

-- Data.At: where he stood, looking along the line. The bishop rises behind him while he steps out of the way.
local function line(cue: Cue)
	local at = cue.Data.At :: CFrame
	local look = flat(at.LookVector)
	local foot = CFrame.lookAlong(at.Position - Vector3.new(0, 2.9, 0), look)
	local floor = Paper.floor(foot.Position + Vector3.new(0, 2, 0), 12) or foot.Y
	foot += Vector3.new(0, floor - foot.Y, 0)
	cue.Maid:Add(Fx.square(foot * CFrame.new(0, 0, -LINE / 2), LINE_WIDE, 18 / 60, IVORY, {
		Depth = LINE,
		Danger = not cue.Mine,
		Hold = 0.05,
	}))
	local bishop = Pieces.piece("Bishop", BISHOP, { Color = IVORY, Trim = VIOLET })
	bishop:PivotTo(HIDDEN)
	bishop.Parent = workspace:FindFirstChild("Effects")
	waiting[cue.Body] = bishop
	cue.Maid:Add(function()
		if waiting[cue.Body] == bishop then
			waiting[cue.Body] = nil
			bishop:Destroy()
		end
	end)
	-- Up through the floor behind him, turning.
	Hands.draw(cue.Body, 18, function(_, t)
		if waiting[cue.Body] == bishop then
			local up = 1 - (1 - math.clamp(t * 1.25, 0, 1)) ^ 3
			bishop:PivotTo(foot * CFrame.new(0, -BISHOP * (1 - up), 4) * CFrame.Angles(0, 4 * (1 - up), 0))
		end
	end)
end

local function bishopGoes(cue: Cue)
	local at = cue.Data.At :: CFrame
	local look = flat(at.LookVector)
	local foot = CFrame.lookAlong(at.Position - Vector3.new(0, 2.9, 0), look)
	local bishop = waiting[cue.Body] or Pieces.piece("Bishop", BISHOP, { Color = IVORY, Trim = VIOLET })
	waiting[cue.Body] = nil
	bishop.Parent = workspace:FindFirstChild("Effects")
	local light = Pool.take("Block", Vector3.one, HIDDEN, { Color = IVORY, Material = Enum.Material.Neon })
	local rim = Pool.take("Block", Vector3.one, HIDDEN, { Color = VIOLET, Material = Enum.Material.Neon })
	local squares = 0
	Timeline.add(0.42, function(t)
		local gone = math.clamp(t * 2.8, 0, 1)
		local way = LINE * gone
		bishop:PivotTo(foot * CFrame.new(0, 0.6, 4 - way) * CFrame.Angles(math.rad(-38 * math.min(1, gone * 4)), 0, 0))
		local thin = 1 - math.clamp((t - 0.35) / 0.65, 0, 1)
		local long = math.max(way, 1)
		light.Size = Vector3.new(1.7 * thin + 0.02, 1.7 * thin + 0.02, long)
		light.CFrame = foot * CFrame.new(0, 3, -long / 2) * CFrame.Angles(0, 0, math.pi / 4)
		rim.Size = Vector3.new(3.2 * thin + 0.02, 0.12, long)
		rim.CFrame = foot * CFrame.new(0, 0.15, -long / 2)
		light.Transparency, rim.Transparency = 0.1 + 0.9 * (1 - thin), 0.15 + 0.85 * (1 - thin)
		while squares < way / 7 do
			squares += 1
			local side = if squares % 2 == 0 then 1 else -1
			Fx.squares(foot * CFrame.new(side * 1.5, 2, -squares * 7) * CFrame.Angles(0, -side * 1.2, 0), 4, 14, IVORY)
		end
		if gone >= 1 then
			bishop:PivotTo(HIDDEN)
		end
	end, function()
		Pool.give(light)
		Pool.give(rim)
		bishop:Destroy()
	end)
	Fx.dust(foot.Position, 6)
	for i = 0, 3 do
		Fx.ring(foot * CFrame.new(0, 3, -8 - i * 13), 9 - i, 0.2 + i * 0.05, if i % 2 == 0 then VIOLET else IVORY)
	end
	Fx.streaks(foot * CFrame.new(0, 3, -4), 10, 20, IVORY)
	local far = foot * CFrame.new(0, 3, -LINE)
	task.delay(0.15, function()
		Fx.squares(CFrame.lookAlong(far.Position, -look), 16, 18, IVORY)
		Fx.ring(far, 9, 0.25, VIOLET)
	end)
end

------------------------------------------------------------------------------------------------
-- The Pin
------------------------------------------------------------------------------------------------

local RUN_SQUARE = 4 -- studs

local function thePin(cue: Cue)
	local body = cue.Body
	local pin = Pointer()
	pin.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(pin)
	local last = Hands.feet(body)
	local dark = false
	local stop = Hands.draw(body, 49, function(frame)
		local look = flat(body.Root.CFrame.LookVector)
		local hand = Hands.at(body, "Right")
		local down = math.clamp((frame - 35) / 4, 0, 1)
		local grown = math.clamp(frame / 7, 0, 1)
		local aim = (look + Vector3.new(0, -0.05 - 1.5 * down, 0)).Unit
		pin:PivotTo(if grown > 0.2 then CFrame.lookAlong(hand, aim) * CFrame.new(0, 0, -1.2 * down) else HIDDEN)
		-- The line he runs down is drawn behind him, dark and light like the board's.
		local feet = Hands.feet(body)
		if frame >= 19 and frame <= 36 and (feet - last).Magnitude >= RUN_SQUARE then
			last = feet
			dark = not dark
			local at = CFrame.lookAlong(feet, look) * CFrame.new(0, 0.05, RUN_SQUARE / 2)
			Fx.square(at, RUN_SQUARE - 0.4, 0.1, if dark then BRASS else IVORY, { Hold = 0.5 })
			Fx.dust(feet, 2)
		elseif frame < 19 then
			last = feet
		end
	end)
	cue.Maid:Add(stop)
	cue:Wait(17)
	Fx.trail(Hands.limb(body, "RightHand"), Vector3.new(0, -0.6, 0), Vector3.new(0, 0.6, 0), BRASS, 0.18, cue.Maid)
	Fx.streaks(body.Root.CFrame * CFrame.new(0, 0, -2), 8, 12, BRASS)
	if cue.Mine then
		Fx.speedLines(0.6, 0.25)
	end
end

local function thePinHit(cue: Cue)
	local victim = cue.Victim
	if not victim then
		return
	end
	local look = flat(cue.At.LookVector)
	local foot = CFrame.lookAlong(Hands.feet(victim), look)
	Fx.square(foot * CFrame.new(0, 0, -7), 1.6, 0.12, BRASS, { Depth = 16, Hold = 1.2 })
	Fx.crack(foot.Position, 4)
	Fx.ring(Fx.down(foot.Position + Vector3.new(0, 0.3, 0)), 9, 0.22, BRASS)
	Sounds.play("PinRings", foot.Position, { Character = "Gotham" })
	local pin = Pointer()
	pin.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(pin)
	Hands.draw(victim, 96, function(frame)
		local quiver = math.sin(frame * 1.9) * 0.16 * math.exp(-frame / 16)
		local at = CFrame.new(Hands.feet(victim)) * foot.Rotation
		pin:PivotTo(at * CFrame.new(0.5, 2.6, 0.8) * CFrame.Angles(math.rad(-72) + quiver, 0, quiver))
	end, function()
		Fx.squares(CFrame.lookAlong(pin:GetPivot().Position, Vector3.yAxis), 6, 8, BRASS)
		pin:Destroy()
	end)
	cue:Wait(100)
end

------------------------------------------------------------------------------------------------
-- As long as it lasts
------------------------------------------------------------------------------------------------

local function aura(cue: Cue)
	local body = cue.Body
	local count = math.max(3, math.ceil(6 * cue.Detail))
	local bubbles: { { Bubble: Chat.Bubble, Turn: number, Up: number, Next: number } } = {}
	for i = 1, count do
		table.insert(bubbles, {
			Bubble = Chat.take(),
			Turn = i / count * math.pi * 2,
			Up = 2.9 + (i % 3) * 0.75,
			Next = random:NextNumber(1, 3),
		})
	end
	local began = Bodies.time(body)
	local link = RunService.RenderStepped:Connect(function()
		local age = Bodies.time(body) - began
		local hidden = Doubles.isCovered(body)
			or body.IsLocal
				and (workspace.CurrentCamera.Focus.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < 1
		for _, one in bubbles do
			if age > one.Next then -- another message
				one.Next = age + random:NextNumber(2, 4)
				Chat.give(one.Bubble)
				one.Bubble = Chat.take()
			end
			local left = one.Next - age
			local size = math.clamp(left * 5, 0, 1) * math.clamp(age * 2, 0, 1)
			local angle = one.Turn + age * 0.9
			local out = 2.5 + 0.3 * math.sin(age * 2 + one.Turn * 3)
			local at = body.Root.Position
				+ Vector3.new(
					math.cos(angle) * out,
					one.Up + math.sin(age * 1.6 + one.Turn) * 0.35,
					math.sin(angle) * out
				)
			one.Bubble.Place(at, if hidden then 0 else size * 0.6, 0.06)
		end
	end)
	cue.Maid:Add(function()
		link:Disconnect()
		for _, one in bubbles do
			Chat.give(one.Bubble)
		end
	end)
end

return {
	ChatStorm = chatStorm,
	ChatStormLast = chatStormLast,
	DoubleRook = doubleRook,
	DoubleRookShot = Skills.Flying(ROOK * 0.8, 16),
	DoubleRookShotEnd = doubleRookEnd,
	DoubleRookFall = doubleRookFall,
	DiscoveredAttackLine = line,
	DiscoveredAttackShot = bishopGoes,
	ThePin = thePin,
	ThePinHit = thePinHit,
	Aura = aura,
}
