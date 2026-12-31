--!strict
-- Everybody Eats: it points, and the whole flock comes from behind it and is all over that place for seven courses.

local ClientTypes = require("../../../ClientTypes")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Flock = require("../Flock")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")

type Cue = ClientTypes.Cue

local MOVE: any = Characters.get("Pigeon").Moves.EverybodyEats
local BIRDS, SIZE = 30, 1.05
local COMES, GOES = 16, 24 -- frames
local BOX: { number } = MOVE.Hit.Shape.Size
local AHEAD: number = -MOVE.Hit.Shape.Offset[3]

local function eats(cue: Cue)
	local body = cue.Body
	local startup: number, active: number = MOVE.Startup, MOVE.Active
	cue:Wait(4)
	Look.sound("FlockCalled", body.Root)
	Fx.star(Hands.at(body, "Right") + Vector3.new(0, 1.4, 0), 2.4, Look.Orange)
	cue:Wait(startup - 4 - COMES * 0.5)
	local at = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector))
	local middle = at * CFrame.new(0, 0, -AHEAD)
	local floor = Paper.floor(middle.Position + Vector3.new(0, 3, 0), 8) or at.Y
	-- The place that is about to be eaten empty.
	cue.Maid:Add(Fx.square(CFrame.lookAlong(middle.Position, at.LookVector), BOX[1], COMES * 0.5 / 60, Look.Orange, {
		Depth = BOX[3],
		Hold = 0.15, -- after that the birds show where it is
		Danger = not cue.Mine,
	}))
	local count = math.ceil(BIRDS * math.max(0.5, cue.Detail))
	local flock = Flock.new(count, SIZE, if cue.Detail < 0.7 then "Plain" else "Fine")
	local lasts = COMES + active
	cue.Maid:Add(Hands.draw(body, lasts + GOES, function(frame)
		for i = 1, count do
			local lane, deep = ((i * 0.618) % 1 - 0.5) * BOX[1], ((i * 0.382) % 1 - 0.5) * BOX[3]
			local spot = middle * CFrame.new(lane, 0, deep)
			local place = Vector3.new(spot.X, floor, spot.Z)
			local begins = (i % 7) * 0.8
			local u = math.clamp((frame - begins) / COMES, 0, 1)
			local away = math.clamp((frame - lasts - (i % 5)) / GOES, 0, 1)
			if u <= 0 or away >= 1 then
				flock.Hide(i)
				continue
			end
			-- Every bird hops from crumb to crumb, a new way every few frames.
			local hop = frame / 9 + i * 0.7
			local side = CFrame.Angles(0, math.floor(hop) * 2.3 + i, 0)
			local jump = math.abs(math.sin(hop * math.pi))
			local start = (at * CFrame.new(((i * 0.77) % 1 - 0.5) * 22, 9 + i % 6, 16)).Position
			local here = start:Lerp(place + side.LookVector * 1.3, 1 - (1 - u) ^ 2)
			local high = Flock.Stands * SIZE + jump * (1.4 + i % 3) + math.sin(u * math.pi) * 2 + away * away * 20
			local out = (place - middle.Position) * away * 1.4 + at.LookVector * away * 9
			local facing = if u < 1 or away > 0 then at.Rotation else side
			local flies = u < 1 or away > 0 or jump > 0.35
			flock.Put(
				i,
				CFrame.new(here + out + Vector3.new(0, high, 0))
					* facing
					* CFrame.Angles(if flies then 0.1 else -0.3, 0, 0),
				if flies then Flock.flap(frame / 60, i, 36) else nil,
				if flies then 0 else 1.1
			)
		end
		flock.Show()
	end, flock.Give))
	cue:Wait(COMES * 0.5)
	for i = 1, MOVE.Params.Hits do
		Look.sound("Course", middle.Position, { Pitch = 0.9 + i * 0.05 })
		local spot = middle * CFrame.new(((i * 0.618) % 1 - 0.5) * 7, 1.2, ((i * 0.4) % 1 - 0.5) * 14)
		Look.feathers(CFrame.lookAlong(spot.Position, Vector3.yAxis), 3, 13)
		Look.crumbs(spot.Position, 3, 11)
		cue:Wait(MOVE.Every)
	end
end

local function lastCourse(cue: Cue)
	local at: Vector3 = if cue.Data and cue.Data.At then (cue.Data.At :: CFrame).Position else cue.At.Position
	Look.sound("FlockLands", at)
	Fx.ring(Fx.down(at - Vector3.new(0, 2, 0)), 18, 0.3, Look.Pale)
	Look.feathers(CFrame.lookAlong(at, Vector3.yAxis), 18, 22)
	Fx.dust(at - Vector3.new(0, 2.5, 0), 8)
end

return { EverybodyEats = eats, EverybodyEatsLast = lastCourse }
