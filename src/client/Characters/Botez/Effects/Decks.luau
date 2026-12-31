--!strict
--[[
	Little Sis at the decks: they stand in front of her for as long as she plays. Sound Check sends upright rows of bars across
	the floor, one a beat; Remix sends rings of them, which one jumps like a rope. And Round One, which needs no decks.
]]

local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Animator = require("../../../Anim/Animator")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Props = require("../Props")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local OPENS, CLOSES = 7, 8 -- frames
local FRONT = 2.3 -- studs before her

--[[
	Puts the decks up in front of her. frames: until they go. hits: the frames at which she plays, and their lights jump.
	They belong to the cast: whoever is hit has no decks any more.
]]
local function decks(cue: Cue, frames: number, hits: { number }, scale: number?)
	local body = cue.Body
	local model = Look.put(Props.decks(scale), cue.Maid)
	local levels: { BasePart } = {}
	for i = 1, 8 do
		levels[i] = model:FindFirstChild(`Level{i}`) :: BasePart
	end
	local size = levels[1].Size
	local places: { [BasePart]: CFrame } = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			places[part] = model:GetPivot():ToObjectSpace(part.CFrame)
		end
	end
	local pivot = body.Root.CFrame
	cue.Maid:Add(Hands.draw(body, frames, function(frame)
		local open = Look.out(frame / OPENS) * (1 - Look.smooth((frame - frames + CLOSES) / CLOSES))
		pivot = CFrame.new(Hands.feet(body)) * body.Root.CFrame.Rotation * CFrame.new(0, 0, -FRONT)
		local last = -math.huge
		for _, at in hits do
			if frame >= at then
				last = at
			end
		end
		local jump = math.clamp(1 - (frame - last) / 14, 0, 1)
		for part, at in places do
			local spin = string.sub(part.Name, 1, 4) == "Mark"
			local own = if spin
				then CFrame.new(at.X, 0, 0) * CFrame.Angles(0, -frame * 0.09 * (1 + jump * 2), 0) * CFrame.new(
					-at.X,
					0,
					0
				) * at
				else at
			-- It comes up out of the floor, and goes back into it.
			part.CFrame = pivot * CFrame.new(0, (open - 1) * 3.6, 0) * own
		end
		for i, level in levels do
			level.Size = Vector3.new(size.X, size.Y * (0.5 + 1.9 * jump * Look.level(i, frame / 60)), size.Z)
		end
	end, function()
		model:Destroy()
	end))
	Look.sound("DecksUp", body.Root)
end

local function soundCheck(cue: Cue)
	local move: any = cue.Move
	if not move then
		return
	end
	local hits: { number } = {}
	for i, hit in move.Hits do
		hits[i] = move.Startup + (hit.At or 0)
	end
	decks(cue, move.Startup + move.Active + 6, hits)
	local waited = 0
	for i, at in hits do
		cue:Wait(at - waited)
		waited = at
		local front = cue.Body.Root.CFrame * CFrame.new(0, 0.4, -FRONT - 0.8)
		Fx.ring(front, 5 + i, 0.18, Look.Pink)
		Look.sound(if i == #hits then "WaveLast" else "Wave", cue.Body.Root)
	end
end

-- One wave: a bent row of bars, highest in the middle, on its way.
local BARS, BAR_GAP = 9, 0.62

local function wave(cue: Cue)
	local bars: { BasePart } = {}
	for i = 1, BARS do
		bars[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 2 == 0 then Look.Paper else Look.Pink,
			Material = Enum.Material.Neon,
		})
	end
	cue.Maid:Add(function()
		for _, bar in bars do
			Pool.give(bar)
		end
	end)
	local age = 0
	cue.Data.Each(function(at: CFrame, dt: number)
		age += dt
		local open = Look.out(age / 0.12)
		for i, bar in bars do
			local x = i - (BARS + 1) / 2
			local tall = open * (4.6 - math.abs(x) * 0.62) * Look.level(i, age)
			bar.Size = Vector3.new(0.3, math.max(0.1, tall), 0.3)
			bar.CFrame = at * CFrame.new(x * BAR_GAP * open, 0, x * x * 0.09)
		end
	end)
end

local function waveEnds(cue: Cue)
	Fx.squares(cue.At, 6, 12, Look.Pink)
	Fx.star(cue.At.Position, 2.2, Look.Paper)
end

------------------------------------------------------------------------------------------------
-- Remix
------------------------------------------------------------------------------------------------

local CARDS_RIDE = 6 -- on every ring

local function remix(cue: Cue)
	local move = cue.Move
	if move then
		decks(cue, move.Startup + move.Active + 6, { move.Startup, move.Startup + 30 }, 1.12)
		-- The other one is on her side of it, and claps the time.
		local sister = Company.of(cue.Body)
		if sister then
			Animator.play(sister, "SisterClimbs", "Action", { Seconds = move.Startup / 60 })
		end
	end
end

local function remixRings(cue: Cue)
	local params: any = if cue.Move then cue.Move.Params else nil
	if not params then
		return
	end
	local floor = cue.Data.At
	floor = (if typeof(floor) == "CFrame" then floor.Position else floor) + Vector3.new(0, 0.05, 0)
	for ring = 1, params.Rings do
		local seconds = params.Frames / 60
		-- The height is what one has to jump, so it doesn't sink on the way.
		Look.ring(floor, params.From, params.To, seconds, { High = 2, Count = 42, Fades = false }, function(t)
			return t
		end)
		for i = 1, CARDS_RIDE do
			local slip = Look.put(Props.slip(1.3, if i % 2 == 0 then Look.Pink else Look.Teal))
			local angle = (i + ring * 0.5) / CARDS_RIDE * math.pi * 2
			Timeline.add(seconds, function(t)
				local radius = params.From + (params.To - params.From) * t
				slip:PivotTo(
					CFrame.new(floor)
						* CFrame.Angles(0, angle, 0)
						* CFrame.new(0, 2.2 + math.sin(t * 9 + i) * 0.3, -radius)
						* CFrame.Angles(0, t * 12, 0.3)
				)
			end, function()
				slip:Destroy()
			end)
		end
		Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), 9, 0.2, if ring % 2 == 0 then Look.Teal else Look.Pink)
		Look.sound("RemixBeat", floor)
		if cue.Mine then
			Fx.speedLines(0.25, 0.12)
		end
		cue:Wait(cue.Data.Every or 30)
	end
end

-- Whoever got over it in time hears that they did.
local function jumped(cue: Cue)
	if cue.Victim then
		local feet = Hands.feet(cue.Victim)
		Fx.ring(CFrame.lookAlong(feet, Vector3.yAxis), 4, 0.2, Look.Paper)
		Look.sound("Jumped", cue.Victim.Root)
	end
end

------------------------------------------------------------------------------------------------
-- Round One
------------------------------------------------------------------------------------------------

local function roundOne(cue: Cue)
	local body, move = cue.Body, cue.Move :: any
	if not move then
		return
	end
	-- Under a punch: where her head was, there is still a pink one.
	cue:Wait(move.IFrames.From)
	Fx.afterimage(body, Look.Pink, 0.22)
	Look.sound("Slip", body.Root)
	cue:Wait(move.Startup - move.IFrames.From)
	local waited = 0
	for i, hit in move.Hits do
		cue:Wait((hit.At or 0) - waited)
		waited = hit.At or 0
		local side = if i == 1 then "Left" else "Right"
		local at = Hands.at(body, side)
		Fx.star(at, if i == 3 then 4.6 else 2.4, if i == 3 then Look.Pink else Look.Paper)
		if i == 3 then
			Look.ring(at - Vector3.new(0, 1, 0), 0.8, 3.6, 0.22, { High = 2, Count = 12, Color = Look.Pink })
			Look.sound("Hook", body.Root)
		end
	end
end

return {
	SoundCheck = soundCheck,
	SoundWave = wave,
	SoundWaveEnd = waveEnds,
	Remix = remix,
	RemixRings = remixRings,
	Jumped = jumped,
	RoundOne = roundOne,
}
