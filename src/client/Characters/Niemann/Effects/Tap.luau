--!strict
-- Speaks for Itself and, awakened, Louder: a finger, a tap, nothing, and then all of it at once.

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glitter = require("../Glitter")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Paper = require("../../../Fx/Paper")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local GOLD, RASPBERRY, IVORY, VIOLET, NIGHT =
	Glitter.Gold, Glitter.Raspberry, Glitter.Ivory, Glitter.Violet, Glitter.Night
local NEON = Enum.Material.Neon

local function play(name: string, at: BasePart | Vector3, volume: number?, pitch: number?)
	Sounds.play(name, at, { Character = "Niemann", Volume = volume, Pitch = pitch })
end

local function ribbon(cue: Cue, limb: string, wide: number, color: Color3)
	local part = Hands.limb(cue.Body, limb)
	Fx.trail(part, Vector3.new(0, -wide / 2, 0), Vector3.new(0, wide / 2, 0), color, 0.18, cue.Maid)
end

-- One finger. His hands have none of their own, so it is put on for the occasion.
local function finger(cue: Cue)
	local part = Build.part("Block", Vector3.new(0.3, 0.3, 0.95), CFrame.identity, Build.rgb({ 236, 196, 166 }))
	local model = Build.model("Finger", { part })
	Build.attach(model, Hands.limb(cue.Body, "RightHand"), CFrame.new(-0.2, -0.5, 0) * CFrame.Angles(math.pi / 2, 0, 0))
	cue.Maid:Add(model)
	return part
end

local function speaks(cue: Cue)
	local startup = if cue.Move then cue.Move.Startup else 22
	local tip = finger(cue)
	cue:Wait(7)
	Glitter.flashbulb(tip.Position + Vector3.new(0, 0.6, 0), 3.2)
	play("OneFinger", tip.Position, if cue.Mine then 1 else 0.6)
	cue:Wait(startup - 12)
	ribbon(cue, "RightHand", 0.35, IVORY)
end

--[[
	Data: Victim, Frames until it hurts. Nothing happens, and that is what it looks like: a dot where the finger was, no sound,
	and a thin square round them that gets smaller. Whoever knows him knows how long that takes.
]]
local function touched(size: number, color: Color3): ClientTypes.Effect
	return function(cue)
		local victim = Bodies.get(cue.Data.Victim or 0)
		if not victim then
			return
		end
		local frames = cue.Data.Frames or 44
		play("Boop", victim.Root.Position)
		Fx.star(victim.Root.Position + victim.Root.CFrame.LookVector * 0.8 + Vector3.new(0, 0.8, 0), 1.2, IVORY)
		if victim.IsLocal or cue.Mine then
			Sounds.hush("Niemann", true)
		end
		local frame = Ink.frame({ Color = color, Material = NEON })
		Hands.draw(cue.Body, frames, function(_, t)
			local eye = workspace.CurrentCamera.CFrame.Position
			local at = victim.Root.Position
			local side = size * (1 - t) + 1.2
			frame.Place(
				CFrame.lookAt(at, eye) * CFrame.Angles(0, 0, math.pi / 4 * (1 - t)),
				side,
				if t > 0.85 then 0.22 else 0.07
			)
		end, function()
			Ink.release(frame)
			Sounds.hush("Niemann", false)
		end)
	end
end

local function speaksHit(cue: Cue)
	local victim = cue.Victim
	if not victim or (cue.Data.Damage or 0) <= 0 then
		return -- the tap itself: that was nothing
	end
	local at = victim.Root.CFrame
	Fx.ring(CFrame.lookAlong(at.Position, cue.At.LookVector), 13, 0.28, GOLD)
	Fx.star(at.Position, 8, GOLD)
	Fx.streaks(CFrame.lookAlong(at.Position, cue.At.LookVector), 10, 14, IVORY)
	Glitter.confetti(
		CFrame.lookAlong(at.Position, cue.At.LookVector + Vector3.yAxis * 0.6),
		math.ceil(18 * cue.Detail),
		26
	)
	Fx.square(CFrame.new(Hands.feet(victim)), 8, 0.05, GOLD, { Hold = 0.3 })
	play("Speaks", at.Position)
	if cue.Mine then
		Fx.speedLines(0.6, 0.25)
	end
end

------------------------------------------------------------------------------------------------
-- Louder
------------------------------------------------------------------------------------------------

type Speaker = { Model: Model, Cones: { BasePart } }

local LOUD = Characters.move("Niemann", "Louder") :: any
local TALL = 4.2
local STAY = 116 -- frames from the first moment of the move until they have sunk again

local speakers: { [Body]: { Pump: (number) -> () } } = {}

-- A stage speaker: two square cones and a row of lights. Its root is the middle of its foot; it plays towards -z.
local function speaker(): Speaker
	local parts = {
		Build.part("Block", Vector3.new(2.4, TALL, 1.8), CFrame.new(0, TALL / 2, 0), NIGHT),
		Build.part("Block", Vector3.new(2.6, 0.2, 2), CFrame.new(0, TALL, 0), GOLD, { Material = Enum.Material.Metal }),
		Build.part("Block", Vector3.new(2.6, 0.2, 2), CFrame.new(0, 0.1, 0), GOLD, { Material = Enum.Material.Metal }),
	}
	local cones: { BasePart } = {}
	for i, size in { 1.9, 1.3 } do
		local y = if i == 1 then 1.3 else 3.1
		table.insert(parts, Build.part("Block", Vector3.new(size, size, 0.1), CFrame.new(0, y, -0.92), VIOLET))
		local cone = Build.part("Block", Vector3.new(size * 0.7, size * 0.7, 0.2), CFrame.new(0, y, -0.95), RASPBERRY)
		table.insert(parts, cone)
		table.insert(cones, cone)
		table.insert(parts, Build.part("Block", Vector3.one * size * 0.25, CFrame.new(0, y, -1.02), GOLD))
	end
	local model = Build.model("Speaker", parts)
	model.Parent = workspace:FindFirstChild("Effects")
	return { Model = model, Cones = cones }
end

-- They rise left and right of him, and stay until everybody has heard it.
local function louder(cue: Cue)
	local body = cue.Body
	task.spawn(speaks, cue)
	local look = Glitter.flat(body.Root.CFrame.LookVector)
	local feet = Hands.feet(body)
	local pair: { Speaker } = { speaker(), speaker() }
	local pump = 0
	speakers[body] = {
		Pump = function(strength)
			pump = strength
		end,
	}
	local own = speakers[body]
	play("SpeakersRise", feet)
	Hands.draw(body, STAY, function(frame)
		local up = 1 - (1 - math.clamp(frame / 16, 0, 1)) ^ 3
		local down = math.clamp((frame - (STAY - 18)) / 18, 0, 1) ^ 2
		pump = math.max(0, pump - 0.06)
		for i, one in pair do
			local side = if i == 1 then -1 else 1
			local at = CFrame.lookAlong(feet, look) * CFrame.new(side * 3.6, 0, 1.2) * CFrame.Angles(0, side * 0.24, 0)
			local floor = Paper.floor(at.Position + Vector3.new(0, 2, 0), 8) or feet.Y
			at = CFrame.new(at.X, floor, at.Z) * at.Rotation
			local beat = 1 + 0.12 * math.sin(frame * 1.7) * pump
			one.Model:PivotTo(
				at
					* CFrame.new(0, (TALL + 0.2) * (up - 1 - down), 0)
					* CFrame.Angles(0, 0, 0.04 * pump * math.sin(frame))
			)
			for c, cone in one.Cones do
				local size = if c == 1 then 1.33 else 0.91
				cone.Size = Vector3.new(size * beat, size * beat, 0.2 + 0.5 * pump)
			end
		end
	end, function()
		if speakers[body] == own then
			speakers[body] = nil
		end
		for _, one in pair do
			one.Model:Destroy()
		end
	end)
	for _, side in { -3.6, 3.6 } do
		Fx.dust((CFrame.lookAlong(feet, look) * CFrame.new(side, 0, 1.2)).Position, 3)
	end
end

-- Everybody round them gets it too: one low note, in squares.
local function louderHit(cue: Cue)
	if (cue.Data.Damage or 0) <= 0 or cue.Data.Damage < LOUD.Hit.Damage then
		return -- the tap, or somebody who only stood near
	end
	speaksHit(cue)
	local own = speakers[cue.Body]
	if own then
		own.Pump(1)
	end
	local victim = cue.Victim
	if not victim then
		return
	end
	local reach = LOUD.Params.SplashRadius
	local feet = Hands.feet(victim)
	local floor = Paper.floor(feet + Vector3.new(0, 2, 0), 12) or feet.Y
	feet = Vector3.new(feet.X, floor, feet.Z)
	Fx.crack(feet, 11)
	play("Bass", feet)
	for i = 1, 3 do
		local bars = Ink.frame({ Color = if i == 2 then RASPBERRY else GOLD, Material = NEON })
		Timeline.add(0.34 + i * 0.1, function(t)
			local grown = 1 - (1 - t) ^ 2
			bars.Place(
				CFrame.new(feet + Vector3.new(0, 0.3 + i * 0.5 * (1 - t), 0)) * CFrame.Angles(math.pi / 2, 0, 0),
				2 + reach * 2 * grown * (1.1 - i * 0.12),
				(1.3 - i * 0.3) * (1 - t) + 0.05
			)
		end, function()
			Ink.release(bars)
		end)
	end
	if cue.Mine then
		Fx.flash(GOLD, 0.25, 0.14)
	end
end

return {
	SpeaksForItself = speaks,
	SpeaksForItselfTouch = touched(9, VIOLET),
	SpeaksForItselfHit = speaksHit,
	Louder = louder,
	LouderTouch = touched(14, RASPBERRY),
	LouderHit = louderHit,
}
