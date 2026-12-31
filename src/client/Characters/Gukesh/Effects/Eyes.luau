--!strict
--[[
	Eyes Closed: a square is drawn round his feet, and as long as it is there he sees what comes. Whoever is closest comes at him as a
	ghost, again and again, before they have done it. When the square is gone he is only somebody with his eyes closed.
]]

local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Look = require("../Look")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local SEES = 34 -- studs
local EVERY = 21 -- frames from one ghost to the next
local BESIDE = 3.4 -- studs: where a ghost stops
local STEPS_OUT = 2.2 -- studs before whoever it is a ghost of: inside them it would only colour them
local SIDE = 5.4
local OVER = 6.2 -- studs over the floor

local function closest(body: Body): Body?
	local best, least = nil, SEES
	for _, other in Bodies.all() do
		if other ~= body and ((other.Model:GetAttribute("Health") :: number?) or 0) > 0 then
			local far = (other.Root.Position - body.Root.Position).Magnitude
			if far < least then
				best, least = other, far
			end
		end
	end
	return best
end

local function comes(cue: Cue, from: Body, frames: number)
	local draw, give = Look.ghost(from, Look.Ghost)
	local start = from.Root.CFrame
	cue.Maid:Add(Hands.draw(cue.Body, frames, function(_, t)
		local own = cue.Body.Root.Position
		local away = Look.flat(start.Position - own)
		local goal = own + away * BESIDE
		local at = (start.Position - away * STEPS_OUT):Lerp(goal, math.min(1, t * 1.6) ^ 2)
		draw(CFrame.lookAlong(at, -away), 0.5 + 0.5 * math.clamp((t - 0.6) / 0.4, 0, 1))
	end, give))
end

local function eyesClosed(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup, active = if move then move.Startup else 9, if move then move.Active else 42
	Look.sound("Breath", body.Root)
	cue:Wait(startup)
	Look.sound("Quiet", body.Root)
	local square = Ink.frame({ Color = Look.Gold, Material = Enum.Material.Neon })
	local inner = Ink.frame({ Color = Look.Ghost, Material = Enum.Material.Neon })
	local over = Ink.frame({ Color = Look.Gold, Material = Enum.Material.Neon })
	cue.Maid:Add(Hands.draw(body, active, function(_, t)
		-- The outer one stays, the inner one closes in; the one over his head, which can be seen from far away, closes as well. When
		-- they are shut it is over.
		local flat = CFrame.new(Look.onFloor(Hands.feet(body)))
			* body.Root.CFrame.Rotation
			* CFrame.Angles(math.pi / 2, 0, 0)
		square.Place(flat * CFrame.new(0, 0, -0.06), SIDE * (1 + 0.5 * math.max(0, 0.12 - t)), 0.34)
		inner.Place(flat * CFrame.new(0, 0, -0.12), SIDE * (1 - t), 0.16)
		over.Place(flat * CFrame.new(0, 0, -OVER), SIDE * (1 - t), 0.16)
	end, function()
		Ink.release(square)
		Ink.release(inner)
		Ink.release(over)
	end))
	if cue.Mine then
		Fx.tint("GukeshEyes", { Saturation = -0.55, Contrast = 0.12 }, 0.12)
		cue.Maid:Add(function()
			Fx.tint("GukeshEyes", nil, 0.12)
		end)
	end
	local passed = 0
	while passed + 6 < active do
		local other = if cue.Detail >= 0.5 then closest(body) else nil
		if other then
			comes(cue, other, math.min(EVERY - 2, active - passed))
		end
		cue:Wait(math.min(EVERY, active - passed))
		passed += EVERY
	end
end

-- Exactly that one. It freezes where it was going to be, and he isn't there any more.
local function caught(cue: Cue)
	local attacker = if cue.Data.Attacker then Bodies.get(cue.Data.Attacker) else cue.Victim
	local body = cue.Body
	Look.sound("SeenIt", body.Root)
	Fx.afterimage(body, Look.Gold, 0.4)
	Look.box(Hands.feet(body), SIDE, 6, 0.3)
	if attacker then
		Fx.afterimage(attacker, Look.Ghost, 0.4)
		Look.stamp(
			CFrame.lookAlong(
				(attacker.Root.Position + body.Root.Position) / 2,
				Look.flat(attacker.Root.Position - body.Root.Position)
			),
			2.6,
			0.3,
			Look.Paper
		)
	end
	if cue.Mine then
		Fx.speedLines(0.6, 0.25)
	end
end

local function answer(cue: Cue)
	local move = cue.Move
	local body = cue.Body
	cue:Wait(if move then move.Startup - 1 else 8)
	local root = body.Root.CFrame
	local reach = if move and move.Hit then (move.Hit.Shape :: any).Radius else 0
	local isForAll = reach > 10
	local wide = if isForAll then 1.7 else 1
	local hand = CFrame.lookAlong(Hands.at(body, "Right"), root.LookVector)
	Look.sound("Answer", body.Root)
	Look.stamp(hand, 3.4 * wide, 0.26)
	Look.stamp(hand * CFrame.new(0, 0, -1.6), 5 * wide, 0.3, Look.Ghost)
	Fx.streaks(root, 6, 9, Look.Paper)
	if isForAll then
		-- One for each of them: the four sides of the square all open at once.
		for i = 1, 3 do
			local turned = root * CFrame.Angles(0, math.rad(90 * i), 0) * CFrame.new(0, 0.6, -3)
			Look.stamp(turned, 5, 0.3)
		end
		Fx.ring(Fx.down(Hands.feet(body) + Vector3.new(0, 0.4, 0)), 26, 0.3, Look.Gold)
		Fx.crack(Hands.feet(body), 7)
	end
end

-- Something flew at him: he is beside whoever threw it.
local function dodge(cue: Cue)
	Look.sound("SeenIt", cue.Body.Root, { Pitch = 1.2 })
	Fx.afterimage(cue.Body, Look.Ghost, 0.35)
	Look.box(Hands.feet(cue.Body), 4, 5, 0.26, Look.Ghost)
end

return {
	EyesClosed = eyesClosed,
	AlreadySeen = eyesClosed,
	EyesClosedCaught = caught,
	AlreadySeenCaught = caught,
	EyesClosedDodge = dodge,
	AlreadySeenDodge = dodge,
	TheAnswer = answer,
	AllAnswers = answer,
}
