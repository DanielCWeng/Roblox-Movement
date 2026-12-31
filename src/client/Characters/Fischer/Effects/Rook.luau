--!strict
-- Everything with the Rook on its chain: the wide punches, Back Rank (out, and back with somebody) and Crush the Mind.

local Chain = require("../Chain")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Sounds = require("../../../Sound/Sounds")
local Swings = require("../../../Moves/Swings")

type Cue = ClientTypes.Cue

local random = Random.new()

local Rook = {}

------------------------------------------------------------------------------------------------
-- Punches
------------------------------------------------------------------------------------------------

-- A broad grey piece of air, as far out as the weight flies.
local ARC: Swings.Style = { Color = Look.Grey, Core = Look.White, Radius = 9, Width = 1.7, Seconds = 0.22 }
local OUT, SWEEPS, BACK = 4, 7, 5 -- frames: until the chain is long, for the way round, and home again

-- The weight at the end of the chain goes round on the arc that the air shows.
function Rook.swing(cut: Swings.Cut): ClientTypes.Effect
	local arc = Swings.strike(ARC, cut)
	return function(cue)
		task.spawn(arc, cue)
		local root = cue.Body.Root
		cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 14) - OUT))
		Chain.out(cue, OUT + SWEEPS + BACK, function(frame)
			local share = Look.share(frame, 0, OUT + SWEEPS)
			local long = Look.smooth(Look.share(frame, 0, OUT))
				- Look.smooth(Look.share(frame, OUT + SWEEPS, OUT + SWEEPS + BACK))
			local angle = math.rad(cut.From + (cut.To - cut.From) * share)
			local reach = 1.5 + ((cut.Radius or ARC.Radius) - 1.5) * long
			return (Swings.plane(root.CFrame, cut) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -reach)).Position
		end)
	end
end

------------------------------------------------------------------------------------------------
-- Back Rank
------------------------------------------------------------------------------------------------

local CIRCLES, HIGH, WIDE = 3, 3.4, 3.2 -- turns over his head; studs over the middle of his body, and to each side
local THROWN = 5 -- frames before the contact at which it leaves
local FAR = 30 -- studs: as far as the move reaches
local HOLDS = 9 -- frames it stays out before it goes back alone
local HOME = 14 -- frames back
local LETS_GO = 18 -- frames after the catch: they come of themselves by now

local caught: { [any]: { Root: BasePart, At: number } } = setmetatable({}, { __mode = "k" }) :: any

local function backRank(cue: Cue)
	local body = cue.Body
	local root = body.Root
	local startup = if cue.Move then cue.Move.Startup else 20
	caught[body] = nil
	local ends = Vector3.zero
	Chain.out(cue, startup + HOLDS + HOME, function(frame)
		local thrown = startup - THROWN
		if frame < thrown then
			local angle = -2 * math.pi * CIRCLES * (frame / thrown) ^ 1.3
			local wide = WIDE * Look.smooth(frame / 6)
			ends = root.Position
				+ Vector3.new(0, HIGH, 0)
				+ root.CFrame:VectorToWorldSpace(Vector3.new(math.sin(angle) * wide, 0, math.cos(angle) * wide))
			return ends
		end
		local far = (root.CFrame * CFrame.new(0, 0.4, -FAR)).Position
		if frame < startup then
			return ends:Lerp(far, Look.share(frame, thrown, startup) ^ 1.6)
		end
		local one = caught[body]
		local to = if one then one.Root.Position + Vector3.new(0, 0.6, 0) else far
		local goesHome = if one then LETS_GO else HOLDS
		local home = (root.CFrame * CFrame.new(1.3, 0, -0.5)).Position
		return to:Lerp(home, Look.smooth(Look.share(frame, startup + goesHome, startup + HOLDS + HOME)))
	end, 1.4)
	for turn = 1, CIRCLES do
		Sounds.play("ChainTurns", root, { Character = "Fischer", Pitch = 0.9 + 0.12 * turn })
		cue:Wait((startup - THROWN) / CIRCLES)
	end
	Fx.dust(Hands.feet(body), 3)
	cue:Wait(THROWN)
	-- The line it flew along: whoever was missed by it sees where it went.
	Fx.streaks(root.CFrame * CFrame.new(0, 0.4, -4), 5, 24, Look.White)
end

-- The first touch is the catch, the second the shoe.
local function backRankHit(cue: Cue)
	local body, victim = cue.Body, cue.Victim
	if not victim then
		return
	end
	if not caught[body] then
		caught[body] = { Root = victim.Root, At = 0 }
		Fx.star(victim.Root.Position + Vector3.new(0, 0.6, 0), 3.4, Look.White)
		Sounds.play("ChainCatches", victim.Root, { Character = "Fischer" })
		cue:Wait(6)
		-- What they leave on the floor while they come.
		for _ = 1, 4 do
			Fx.dust(Hands.feet(victim), 2.6)
			cue:Wait(3)
		end
	else
		caught[body] = nil
		local look = Look.flat(cue.At.LookVector)
		local at = victim.Root.Position
		Fx.ring(CFrame.lookAlong(at, look), 11, 0.22, Look.White)
		Fx.streaks(CFrame.lookAlong(at, look), 9, 16, Look.Ivory)
		Fx.dust(Hands.feet(body) + look * 2, 5)
		Sounds.play("Shoe", at, { Character = "Fischer" })
	end
end

------------------------------------------------------------------------------------------------
-- Crush the Mind
------------------------------------------------------------------------------------------------

local LONG, WIDTH = 22, 6 -- studs: the strip of floor that it comes down on
local UP = 11 -- studs over the middle of his body
local LIES = 10 -- frames
local DENTS = 4

local function strip(cue: Cue): CFrame
	return CFrame.lookAlong(Hands.feet(cue.Body), Look.flat(cue.Body.Root.CFrame.LookVector))
end

local function crushTheMind(cue: Cue)
	local body = cue.Body
	local root = body.Root
	local startup = if cue.Move then cue.Move.Startup else 26
	Chain.out(cue, startup + LIES + HOME, function(frame)
		-- Up behind his shoulder, over, and down: the angle from straight ahead.
		local up = Look.smooth(Look.share(frame, 2, 14))
		local down = Look.share(frame, startup - 5, startup) ^ 1.8
		local angle = math.rad(100 - 104 * down)
		local reach = 1.5 + (UP - 1.5) * up + (LONG - 2 - UP) * down
		local home = 1 - Look.smooth(Look.share(frame, startup + LIES, startup + LIES + HOME))
		return (root.CFrame * CFrame.Angles(angle, 0, 0) * CFrame.new(0, 0, -math.max(1.5, reach * home))).Position
	end, 0.5)
	cue:Wait(8)
	-- A strip on the floor says where it comes down.
	for i = 1, DENTS do
		local at = strip(cue) * CFrame.new(0, 0, -LONG * (i - 0.5) / DENTS)
		cue.Maid:Add(Fx.square(at, WIDTH - 0.6, (startup - 8) / 60, Look.White, { Hold = 0.05 }))
	end
	cue:Wait(startup - 13)
	Fx.star((root.CFrame * CFrame.new(0, UP, 1)).Position, 3.4, Look.White)
	cue:Wait(5)
	local floor = strip(cue)
	for i = 1, DENTS do
		local at = floor * Vector3.new(0, 0, -LONG * (i - 0.5) / DENTS)
		local isEnd = i == DENTS
		Fx.crack(at, if isEnd then 9 else 5)
		Fx.dust(at, if isEnd then 7 else 4)
		Fx.debris(at, if isEnd then 12 else 4, if isEnd then 22 else 13, Look.Wood)
	end
	local far = floor * Vector3.new(0, 0.3, 2 - LONG)
	Fx.ring(Fx.down(far), 15, 0.26, Look.Ivory)
	Sounds.play("ChainLands", far, { Character = "Fischer" })
end

-- The guard was made of wood.
local function crushTheMindHit(cue: Cue)
	local at = cue.At.Position + Vector3.new(0, 0.6, 0)
	for _ = 1, math.ceil(14 * cue.Detail) do
		local way = random:NextUnitVector()
		Paper.throw({
			At = at + way * 0.5,
			Velocity = Vector3.new(way.X * 20, math.abs(way.Y) * 24 + 4, way.Z * 20),
			Size = Vector3.new(0.16, random:NextNumber(0.7, 1.7), 0.22),
			Color = Look.Wood:Lerp(Look.Ivory, random:NextNumber(0, 0.45)),
			Material = Enum.Material.Wood,
			Flutter = 0.15,
			Rest = 0.9,
		})
	end
	Sounds.play("Splinters", at, { Character = "Fischer" })
end

Rook.Effects = {
	["M1_1:Rook"] = Rook.swing({ Up = 0.6, Roll = 5, From = -120, To = 80 }),
	["M1_2:Rook"] = Rook.swing({ Up = 0.8, Roll = -8, From = 110, To = -95 }),
	["M1_3:Rook"] = Rook.swing({ Up = 0.6, Roll = 82, From = 120, To = -30 }),
	["M1_4:Rook"] = Rook.swing({ Up = 0.5, Roll = 0, From = -170, To = 190 }),
	BackRank = backRank,
	BackRankHit = backRankHit,
	CrushTheMind = crushTheMind,
	CrushTheMindHit = crushTheMindHit,
}

return Rook
