--!strict
--[[
	The Gambit: their queen comes down into their hands, bigger than both of them, and goes. She turns end over end, slowly
	enough to be recognised, because everybody has to know what just missed them.
]]

local Animator = require("../../../Anim/Animator")
local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Props = require("../Props")
local Sister = require("../Sister")

type Body = ClientTypes.Body
type Cue = ClientTypes.Cue

local COMES, THERE = 8, 18 -- frames: she appears over them, and lies in their hands
local TUMBLE = 7.5 -- radians a second
local HALF = Props.QueenHeight / 2
local BESIDE, LETS_GO = 2.6, 14 -- studs to the other one who helps to lift, and frames she stays after the throw
local SEEN_THROUGH = 0.75 -- on the own screen: whoever throws has to see whom at

-- From high up into the hands, and there until the throw. The hands know where the throw is. aside: studs to the right of them,
-- when four hands hold her.
local function lift(cue: Cue, body: Body, startup: number, aside: number)
	local queen = Look.put(Props.queen(), cue.Maid)
	if body.IsLocal then
		for _, item in queen:GetDescendants() do
			if item:IsA("BasePart") then
				item.LocalTransparencyModifier = SEEN_THROUGH
			end
		end
	end
	cue.Maid:Add(Hands.draw(body, startup, function(frame)
		if frame < COMES then
			return
		end
		local u = Look.smooth((frame - COMES) / (THERE - COMES))
		local throw = Look.smooth((frame - startup + 5) / 5)
		local hands = CFrame.new(Hands.between(body)) * body.Root.CFrame.Rotation
		-- Lying across their hands, the crown to the front, then tipping over it.
		queen:PivotTo(
			hands
				* CFrame.new(aside, 1.6 + (1 - u) * 16, 0.4)
				* CFrame.Angles(math.rad(-90) * u - throw * 0.7, 0, (1 - u) * 1.2)
				* CFrame.new(0, -HALF, 0)
		)
	end, function()
		queen:Destroy()
	end))
	cue:Wait(THERE)
	Look.sound("QueenLands", body.Root)
	Fx.dust(Hands.feet(body), 4)
	Fx.ring(Fx.down(Hands.feet(body) + Vector3.new(0, 0.3, 0)), 7, 0.22, Look.Pink)
end

local function goes(body: Body)
	local at = body.Root.CFrame * CFrame.new(0, 3.2, -2)
	Look.sound("QueenGoes", body.Root)
	Fx.ring(at, 9, 0.24, Look.Paper)
	Fx.streaks(at, 10, 6, Look.Pink)
end

local function gambit(cue: Cue)
	local startup = if cue.Move then cue.Move.Startup else 34
	-- She is as heavy as she looks: the one who rests comes for as long as it takes. Awakened each has one of her own.
	local helps = Company.of(cue.Body) ~= nil and cue.Body.Model:GetAttribute("Awake") ~= true
	if helps then
		cue.Maid:Add(Company.lend(cue.Body, "Gambit", (startup + LETS_GO) / 60, function()
			return Sister.beside(cue.Body, CFrame.new(BESIDE, 0, 0))
		end))
	end
	lift(cue, cue.Body, startup, if helps then BESIDE / 2 else 0)
	cue:Wait(startup - THERE)
	goes(cue.Body)
end

-- A queen each: the other one has hers over her head as the first one flies.
local function double(cue: Cue)
	local move = cue.Move :: any
	if not move then
		return
	end
	local sister = Company.of(cue.Body)
	if sister then
		local later: Cue = table.clone(cue)
		task.spawn(function()
			later:Wait(move.Params.SecondAfter)
			Animator.play(sister, "Gambit", "Action", {})
			lift(later, sister, move.Startup, 0)
			later:Wait(move.Startup - THERE)
			goes(sister)
		end)
	end
	gambit(cue)
end

local function flies(cue: Cue)
	local queen = Look.put(Props.queen(), cue.Maid)
	local age, last = 0, 0
	cue.Data.Each(function(at: CFrame, dt: number)
		age += dt
		queen:PivotTo(at * CFrame.Angles(math.rad(-90) - age * TUMBLE, 0, 0) * CFrame.new(0, -HALF, 0))
		-- What she leaves in the air: a row of bars, now and then.
		if age - last > 0.07 then
			last = age
			Fx.ring(at, 5.5, 0.2, if math.floor(age / 0.07) % 2 == 0 then Look.Pink else Look.Teal)
		end
	end)
	Look.sound("QueenFlies", cue.Body.Root)
end

local function lands(cue: Cue)
	local at = cue.At.Position
	Fx.star(at, 9, Look.Paper)
	Fx.squares(cue.At, 14, 24, Look.Pink)
	if cue.Victim then
		Look.sound("QueenHits", at)
		Look.ring(Hands.feet(cue.Victim), 2, 11, 0.4, { High = 3.6, Count = 36 })
		Fx.crack(Hands.feet(cue.Victim), 9)
		Fx.speedLines(0.6, 0.25)
	else
		Look.sound("QueenMisses", at)
	end
end

return { Gambit = gambit, DoubleGambit = double, GambitShot = flies, GambitShotEnd = lands }
