--!strict
-- Gukesh's emotes: props and sound by the emote's id. The poses are in Poses/Emotes; frames here follow their keys.

local ClientTypes = require("../../ClientTypes")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Seat = require("./Seat")

type Cue = ClientTypes.Cue

local ENDLESS = 60 * 60 * 10 -- frames of an emote that goes on until somebody ends it

local function floorOf(cue: Cue): CFrame
	return CFrame.lookAlong(Hands.feet(cue.Body), Look.flat(cue.Body.Root.CFrame.LookVector))
end

local function furniture(cue: Cue, floor: CFrame): Seat.Row
	Look.put(Seat.chair(false), cue.Maid):PivotTo(floor)
	Look.put(Seat.table(false), cue.Maid):PivotTo(floor)
	local row = Seat.row(cue.Maid)
	row.Place(floor)
	return row
end

-- Chair, table, a clock nobody looks at.
local function sitsAndThinks(cue: Cue)
	furniture(cue, floorOf(cue))
	Look.sound("SitsDown", cue.Body.Root)
	cue:Wait(ENDLESS)
end

-- Out of the box, one after the other. index: in the row of Seat; Lands: frame at which it stands.
local SETS =
	{ { Index = 1, Lands = 68 }, { Index = 5, Lands = 86 }, { Index = 6, Lands = 104 }, { Index = 3, Lands = 128 } }
local TAKEN = 12 -- frames it is in his hand before that
local TURNS, STRAIGHT = 136, 146 -- the knight looks the wrong way, and then it doesn't
local WRONG = 0.9

local function setsUp(cue: Cue)
	local floor = floorOf(cue)
	Look.put(Seat.table(false), cue.Maid):PivotTo(floor)
	local row, places = Seat.row(cue.Maid)
	cue.Maid:Add(Hands.draw(cue.Body, ENDLESS, function(frame)
		for _, one in SETS do
			local home = floor * CFrame.new(places[one.Index][2], Seat.Top, Seat.Deep)
			if frame < one.Lands - TAKEN then
				row.Lift(one.Index, CFrame.new(0, -900, 0))
			elseif frame < one.Lands then
				local hand = Hands.at(cue.Body, "Right") - Vector3.new(0, 0.62, 0)
				row.Lift(one.Index, floor.Rotation + hand:Lerp(home.Position, math.max(0, 1 - (one.Lands - frame) / 4)))
			elseif one.Index == 3 then
				local turn = WRONG * (1 - math.clamp((frame - TURNS) / (STRAIGHT - TURNS), 0, 1))
				row.Lift(3, home * CFrame.Angles(0, turn, 0))
			else
				row.Lift(one.Index, nil)
			end
		end
		row.Place(floor)
	end))
	local before = 0
	for _, one in SETS do
		cue:Wait(one.Lands - before)
		before = one.Lands
		Look.sound("Counts", cue.Body.Root, { Pitch = 1.2, Volume = 0.6 })
	end
	cue:Wait(STRAIGHT - before)
	Look.sound("SeenIt", cue.Body.Root, { Volume = 0.4 })
	cue:Wait(210 - STRAIGHT)
end

-- The chair he has jumped up from falls over behind him.
local UP, FALLEN = 36, 62
local function cantBelieveIt(cue: Cue)
	local floor = floorOf(cue)
	local chair = Look.put(Seat.chair(false), cue.Maid)
	Look.put(Seat.table(false), cue.Maid):PivotTo(floor)
	local row = Seat.row(cue.Maid)
	row.Place(floor)
	cue.Maid:Add(Hands.draw(cue.Body, 230, function(frame)
		local u = math.clamp((frame - UP) / (FALLEN - UP), 0, 1)
		local slides = floor * CFrame.new(0, 0, 1.3 * math.min(1, u * 2) + 1.06)
		chair:PivotTo(slides * CFrame.Angles(math.pi / 2 * u * u, 0, 0) * CFrame.new(0, 0, -1.06))
	end))
	cue:Wait(12)
	Look.sound("SeenIt", cue.Body.Root)
	cue:Wait(FALLEN - 12)
	Look.sound("SitsDown", cue.Body.Root)
	Fx.dust((floor * CFrame.new(0, 0, 3.4)).Position, 2)
	cue:Wait(230 - FALLEN)
end

-- The dust round his feet goes out when he breathes in, and lies down when he breathes out.
local function oneBreath(cue: Cue)
	Look.sound("Breath", cue.Body.Root)
	cue:Wait(60)
	Fx.ring(Fx.down(Hands.feet(cue.Body) + Vector3.new(0, 0.3, 0)), 7, 1, Look.Paper)
	cue:Wait(14)
	Look.sound("Quiet", cue.Body.Root, { Volume = 0.6 })
	Fx.dust(Hands.feet(cue.Body), 3)
	cue:Wait(76)
end

-- He sees it now: the square it would have been.
local FINDS = 134
local function missedOne(cue: Cue)
	cue:Wait(FINDS)
	Look.sound("SeenIt", cue.Body.Root, { Volume = 0.5 })
	Look.box(Hands.feet(cue.Body) + Look.flat(cue.Body.Root.CFrame.LookVector) * 4.5, 3, 1.2, 0.8, Look.Ghost)
	cue:Wait(190 - FINDS)
end

return {
	SitsAndThinks = { Pose = "SitsAndThinks", Loop = true, Effect = sitsAndThinks },
	SetsItUp = { Pose = "SetsItUp", Effect = setsUp },
	CantBelieveIt = { Pose = "CantBelieveIt", Effect = cantBelieveIt },
	OneBreath = { Pose = "OneBreath", Effect = oneBreath },
	Win = { Pose = "Win", Effect = setsUp },
	Lose = { Pose = "Defeat", Effect = missedOne },
}
