--!strict
-- What stays on people: the pawns of Ten Threats around somebody's feet, the squares of Matter of Principle around him, the
-- crown and the pale world while he is awakened; and the one hand of his string.

local Animator = require("../../../Anim/Animator")
local Bodies = require("../../../Bodies")
local Crown = require("../Crown")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Marble = require("../Marble")
local Pool = require("../../../Fx/Pool")
local RunService = game:GetService("RunService")
local Sounds = require("../../../Sound/Sounds")
local Swings = require("../../../Moves/Swings")
local Threats = require("@game/ReplicatedStorage/Shared/Core/Threats")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local IVORY, GOLD, LACQUER = Marble.Ivory, Marble.Gold, Marble.Lacquer
local OWN = { Character = "Magnus" }
local RULE: any = Characters.get("Magnus").Passive.Params

local function gone(body: Body): boolean
	return body.Model.Parent == nil
end

------------------------------------------------------------------------------------------------
-- Ten Threats
------------------------------------------------------------------------------------------------

local RING, PAWN = 2.3, 0.75 -- studs

type Ring = { By: Body, On: Body, Count: Threats.Count, Pawns: { Model } }
local rings: { Ring } = {}
local link: RBXScriptConnection?

local function placeOf(ring: Ring, i: number): CFrame
	-- Two of him on the same person: the second circle is wider.
	local others = 0
	for _, other in rings do
		if other == ring then
			break
		elseif other.On == ring.On then
			others += 1
		end
	end
	local feet = Hands.feet(ring.On)
	local turn = CFrame.Angles(0, (i - 1) / RULE.HitsToFill * math.pi * 2, 0)
	return CFrame.new(feet) * turn * CFrame.new(0, 0.05, -RING - others * 0.8) * CFrame.Angles(0, math.pi, 0)
end

local function drop(ring: Ring)
	for _, pawn in ring.Pawns do
		pawn:Destroy()
	end
	table.clear(ring.Pawns)
	local index = table.find(rings, ring)
	if index then
		table.remove(rings, index)
	end
	if #rings == 0 and link then
		link:Disconnect()
		link = nil
	end
end

local function drawRings()
	for _, ring in table.clone(rings) do
		local value = Threats.now(ring.Count, Bodies.time(ring.On), RULE)
		if value <= 0 or gone(ring.On) or gone(ring.By) then
			drop(ring)
			continue
		end
		while #ring.Pawns > value do
			(table.remove(ring.Pawns) :: Model):Destroy()
		end
		local hidden = Doubles.isCovered(ring.On)
		for i, pawn in ring.Pawns do
			pawn:PivotTo(if hidden then Pool.Away else placeOf(ring, i))
		end
	end
end

-- All ten at once: they step in and fall.
local function close(ring: Ring)
	local feet = Marble.stand(ring.On)
	for i = 1, RULE.HitsToFill do
		local foot = placeOf(ring, i)
		local pawn = Marble.piece("Pawn", PAWN * 1.5, LACQUER, 0.4)
		Marble.topple(
			pawn,
			CFrame.new(foot.Position) * CFrame.lookAt(foot.Position, feet.Position).Rotation,
			PAWN * 1.5,
			0.03 * i,
			0.4
		)
	end
	Marble.square(feet, RING * 2, 0.8, GOLD, 0.24)
	Fx.badge(ring.On, "Blunder")
	Sounds.play("Blunder", ring.On.Root, OWN)
end

local function threats(cue: Cue)
	local victim, by = cue.Victim, cue.Body
	if not victim then
		return
	end
	local value = cue.Data.Count or 0
	local ring: Ring?
	for _, one in rings do
		if one.By == by and one.On == victim then
			ring = one
		end
	end
	if value <= 0 then
		if ring then
			drop(ring)
		end
		return
	end
	local mine: Ring = ring or { By = by, On = victim, Count = { Value = 0, At = 0 }, Pawns = {} }
	if not ring then
		table.insert(rings, mine)
	end
	if value >= RULE.HitsToFill then
		close(mine)
		drop(mine)
		return
	end
	mine.Count = { Value = value, At = Bodies.time(victim) }
	while #mine.Pawns < value do
		table.insert(mine.Pawns, Marble.piece("Pawn", PAWN, if #mine.Pawns % 2 == 0 then IVORY else GOLD, 0.4))
		Sounds.play("Threat", victim.Root, { Character = "Magnus", Pitch = 0.9 + 0.05 * #mine.Pawns })
	end
	link = link or RunService.RenderStepped:Connect(drawRings)
end

------------------------------------------------------------------------------------------------
-- Matter of Principle, kept
------------------------------------------------------------------------------------------------

local kept: { [Body]: boolean } = {}

-- One thin square around him for every beat in hand, until the skill comes that uses them.
local function keep(body: Body)
	if kept[body] then
		return
	end
	kept[body] = true
	local frames = {}
	for i = 1, 3 do
		frames[i] = Ink.frame({ Color = GOLD, Material = Enum.Material.Metal })
	end
	local seen = { 0, 0, 0 }
	local loop: RBXScriptConnection
	loop = RunService.RenderStepped:Connect(function()
		local beats = body.Model:GetAttribute("Principle")
		local count = if type(beats) == "number" then beats else 0
		local hidden = Doubles.isCovered(body)
		local feet = Hands.feet(body)
		local still = false
		for i, frame in frames do
			local wanted = if i <= count then 1 else 0
			seen[i] += (wanted - seen[i]) * 0.3
			still = still or seen[i] > 0.02
			local side = 3.5 + 2 * (1 - seen[i])
			frame.Place(
				if hidden or seen[i] < 0.02
					then Pool.Away
					else CFrame.new(feet + Vector3.new(0, 0.6 + 1.15 * i, 0))
						* body.Root.CFrame.Rotation
						* CFrame.Angles(math.pi / 2, 0, 0),
				side,
				0.1 * seen[i]
			)
		end
		if gone(body) or (count == 0 and not still) then
			loop:Disconnect()
			kept[body] = nil
			for _, frame in frames do
				Ink.release(frame)
			end
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Awakened
------------------------------------------------------------------------------------------------

local PALE_WITHIN = 14
local DUST_EVERY = 0.35
local STRAIGHTENS = 0.35 -- seconds

-- He stands straight, under a thin crown drawn with a ruler, and there is no colour left near him.
local function aura(cue: Cue)
	local body = cue.Body
	local crown = Crown.new()
	local reason = `Pale{body.Id}`
	local pale = false
	local began, dusted = os.clock(), 0
	local loop = RunService.RenderStepped:Connect(function()
		-- Blocking takes the same layer; afterwards he straightens up again.
		if not Animator.isPlaying(body, "Stance") then
			Animator.play(body, "Upright", "Stance", { Upper = true, FadeSeconds = STRAIGHTENS })
		end
		local camera = workspace.CurrentCamera
		local own = Bodies.mine()
		local near = own ~= nil and own ~= body and (own.Root.Position - body.Root.Position).Magnitude < PALE_WITHIN
		if near ~= pale then
			pale = near
			Fx.tint(reason, if near then { Saturation = -0.25 } else nil, 0.35)
		end
		local hidden = Doubles.isCovered(body)
			or body.IsLocal and (camera.Focus.Position - camera.CFrame.Position).Magnitude < 1
		if hidden then
			crown.Draw(nil, 0)
			return
		end
		local head = Hands.limb(body, "Head")
		local at = CFrame.new(head.Position + Vector3.new(0, 1.35 + 0.04 * math.sin((os.clock() - began) * 1.4), 0))
			* CFrame.lookAlong(Vector3.zero, Marble.flat(body.Root.CFrame.LookVector))
		crown.Draw(at, 1)
		if os.clock() - dusted > DUST_EVERY and cue.Detail > 0.5 then
			dusted = os.clock()
			Marble.dust(body.Root.Position + Vector3.new(0, 4, 0), 1, 3)
		end
	end)
	cue.Maid:Add(function()
		loop:Disconnect()
		Animator.stop(body, "Stance", STRAIGHTENS)
		crown.Free()
		if pale then
			Fx.tint(reason, nil, 0.35)
		end
	end)
end

------------------------------------------------------------------------------------------------
-- One hand
------------------------------------------------------------------------------------------------

-- Gold with marble inside, slow to go: nothing he does is in a hurry.
local ARC: Swings.Style = { Color = GOLD, Core = IVORY, Awake = IVORY, Radius = 5, Width = 1.6, Seconds = 0.26 }

local function hand(wide: number, ...: Swings.Cut): ClientTypes.Effect
	local arc = Swings.strike(ARC, ...)
	return function(cue)
		task.spawn(arc, cue)
		cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 14) - 4))
		Fx.trail(
			Hands.limb(cue.Body, "RightHand"),
			Vector3.new(0, -wide / 2, 0),
			Vector3.new(0, wide / 2, 0),
			IVORY,
			0.13,
			cue.Maid
		)
	end
end

-- A finger, a pause, and somebody is far away.
local function fingerHit(cue: Cue)
	local victim = cue.Victim
	if not victim then
		return
	end
	local from = victim.Root.Position + Vector3.new(0, 0.4, 0)
	local look = Marble.flat(cue.At.LookVector)
	Fx.streaks(CFrame.lookAlong(from, look), math.ceil(5 * cue.Detail), 10, IVORY)
	Marble.line(Hands.feet(cue.Body) + look * 2, Hands.feet(cue.Body) + look * 15, 0.2, 0.9, LACQUER, 0.04)
	Fx.dust(Hands.feet(victim), 3)
end

local function lidHit(cue: Cue)
	local victim = cue.Victim
	if victim then
		Marble.thud(Marble.stand(victim), 5)
	end
end

return {
	Threats = threats,
	Aura = aura,
	keep = keep,
	M1_1 = hand(0.8, { Up = 1, Roll = -8, From = 80, To = -100 }),
	M1_2 = hand(1, { Up = 0.9, Roll = 10, From = -120, To = 15 }),
	M1_3 = hand(1, { Up = 0.7, Roll = -14, From = -120, To = 25, Radius = 5.3 }),
	M1_4 = hand(0.5, { Up = 1.2, Roll = 0, From = -35, To = 35, Radius = 4.4, Width = 0.5 }),
	M1_4Hit = fingerHit,
	M1_Uppercut = hand(1, { Up = 0.6, Roll = 108, From = 70, To = -115, Width = 1.8 }),
	M1_Downslam = hand(1.4, { Up = 0.2, Roll = 78, From = -140, To = 75, Radius = 5.4, Width = 1.7 }),
	M1_DownslamHit = lidHit,
}
