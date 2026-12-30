--!strict
-- Back Rank and Crush the Mind: floorboards, a square dent, and splinters.

local Body = require("./Body")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local BOARD_EVERY = 2.2 -- studs of his way
local BOARD_JUMP = 0.34 -- seconds

local random = Random.new()

local Rook = {}

-- A board under his feet jumps and falls back: laid across the way he runs.
function Rook.rattle(at: Vector3, look: Vector3)
	local height = Paper.floor(at, 8)
	if not height then
		return
	end
	local boards = {}
	for side = -1, 1, 2 do
		table.insert(boards, {
			Part = Pool.take("Block", Vector3.new(3, 0.22, BOARD_EVERY * 0.82), Pool.Away, {
				Color = Look.Wood:Lerp(Look.Ink, random:NextNumber(0, 0.3)),
				Material = Enum.Material.WoodPlanks,
			}),
			At = CFrame.lookAlong(Vector3.new(at.X, height + 0.06, at.Z), look) * CFrame.new(1.6 * side, 0, 0),
			High = random:NextNumber(0.7, 1.3),
			Tip = -side * random:NextNumber(0.25, 0.5),
		})
	end
	Timeline.add(BOARD_JUMP * 1.7, function(t)
		local now = t * 1.7
		local up = if now < 1 then 4 * now * (1 - now) else 0
		for _, board in boards do
			board.Part.CFrame = board.At * CFrame.new(0, board.High * up, 0) * CFrame.Angles(0, 0, board.Tip * up)
			board.Part.Transparency = math.clamp((now - 1.2) / 0.5, 0, 1)
		end
	end, function()
		for _, board in boards do
			Pool.give(board.Part)
		end
	end)
end

local function backRank(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 16
	cue:Wait(5)
	Fx.dust(Hands.feet(body), 2.5)
	cue:Wait(startup - 6)
	Body.ribbon(cue, "Right", 8)
	local last = body.Root.Position
	local active = if move then move.Active else 26
	cue.Maid:Add(Hands.draw(body, active, function()
		local now = body.Root.Position
		local way = now - last
		if way.Magnitude >= BOARD_EVERY then
			last = now
			local look = Look.flat(body.Root.CFrame.LookVector)
			Rook.rattle(Hands.feet(body) - look, look)
			Fx.streaks(CFrame.lookAlong(now - look * 1.5, -look), 1, 5, Look.Ivory)
			Sounds.play("Boards", now, { Character = "Fischer" })
		end
	end))
end

local DENT = 5.4 -- studs
local DENT_STAYS = 3.5

-- At: on the wall, looking away from it. A square, and a square in it, as deep as he is stubborn.
local function backRankWall(cue: Cue)
	local at = cue.Data.At or cue.At
	local shapes = {}
	for i = 1, 3 do
		shapes[i] = Ink.frame({ Color = Look.Ink:Lerp(Look.Grey, (i - 1) * 0.22) })
	end
	local slabs = {}
	for i = 1, 8 do
		local side = CFrame.Angles(0, 0, math.pi / 2 * (i % 4))
		slabs[i] = {
			Part = Pool.take("Block", Vector3.new(random:NextNumber(1.2, 2), 0.9, 0.3), Pool.Away, {
				Color = Look.Grey:Lerp(Look.Ink, random:NextNumber(0.1, 0.5)),
			}),
			At = side
				* CFrame.new((i % 2 - 0.5) * DENT * 0.5, DENT / 2, -0.12)
				* CFrame.Angles(math.rad(random:NextNumber(24, 44)), 0, random:NextNumber(-0.2, 0.2)),
		}
	end
	Timeline.add(DENT_STAYS, function(t)
		local now = t * DENT_STAYS
		local grown = math.min(1, now / 0.06)
		local gone = math.clamp((now - DENT_STAYS + 0.5) / 0.5, 0, 1)
		for i, shape in shapes do
			shape.Place(at * CFrame.new(0, 0, -0.03 * i), DENT * grown * (1 - 0.3 * (i - 1)), 0.46 - 0.1 * i)
			shape.Fade(gone)
		end
		for _, slab in slabs do
			slab.Part.CFrame = at * CFrame.new(0, 0, gone * 0.6) * slab.At
		end
	end, function()
		for _, shape in shapes do
			Ink.release(shape)
		end
		for _, slab in slabs do
			Pool.give(slab.Part)
		end
	end)
	Fx.debris(at.Position, 16, 22)
	Fx.squares(at, 8, 14, Look.Ivory)
	Fx.ring(at, 13, 0.2, Look.White)
	Fx.badge(cue.Body, "Brilliant")
	Sounds.play("WallKnock", at.Position, { Character = "Fischer" })
end

------------------------------------------------------------------------------------------------
-- Crush the Mind
------------------------------------------------------------------------------------------------

local function headOfTheHammer(cue: Cue): Vector3
	return (Hands.limb(cue.Body, "RightHand").CFrame * CFrame.new(0, -0.6, -1.4)).Position
end

local function crushTheMind(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 24
	-- All the way up, and there it waits: a square on the floor says where it comes down.
	cue:Wait(8)
	local ahead = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector)) * CFrame.new(0, 0, -4)
	cue.Maid:Add(Fx.square(ahead, 6, (startup - 8) / 60, Look.White, { Hold = 0.05 }))
	cue:Wait(4)
	Fx.star(headOfTheHammer(cue), 2.6, Look.White)
	cue:Wait(startup - 12 - 5)
	Body.ribbon(cue, "Right", 10)
	cue:Wait(5)
	local feet = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector)) * CFrame.new(0, 0, -4)
	Fx.crack(feet.Position, 6)
	Fx.dust(feet.Position, 6)
	Fx.ring(Fx.down(feet.Position + Vector3.new(0, 0.3, 0)), 13, 0.24, Look.Ivory)
	Fx.debris(feet.Position, 10, 18, Look.Wood)
	cue:Wait(14)
	Fx.dust(body.Root.Position + body.Root.CFrame.LookVector, 1.6) -- and out with the breath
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
	BackRank = backRank,
	BackRankWall = backRankWall,
	CrushTheMind = crushTheMind,
	CrushTheMindHit = crushTheMindHit,
}

return Rook
