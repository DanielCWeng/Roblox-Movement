--!strict
-- The Queen: out of his hand like a spear, upright in the floor for as long as he may follow her, and once round with her.

local Case = require("../Case")
local ClientTypes = require("../../../ClientTypes")
local Cut = require("../Cut")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local HEIGHT = 4 -- studs: a queen one can throw
local LEAVES = 18 -- frame of TheQueen in which she is gone
local BACK, AHEAD = 7, 13 -- frames in which she is held upright, and in which she points at them
local TILT = math.rad(13)
local TICKS = 7
local SWEEP = 7.4 -- studs

local standing: { [Body]: () -> () } = {}

local function queen(maid: ClientTypes.Maid): Model
	local model = Pieces.piece("Queen", HEIGHT, { Color = Look.Ivory, Trim = Look.Leather })
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	maid:Add(model)
	return model
end

-- Her crown first, lying along `look`.
local function lying(at: Vector3, look: Vector3, roll: number): CFrame
	return CFrame.lookAlong(at, look) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(0, roll, 0)
end

local function theQueen(cue: Cue)
	local body = cue.Body
	Case.empty(body, cue.Maid, true)
	local model = queen(cue.Maid)
	local startup = if cue.Move then cue.Move.Startup else LEAVES
	cue.Maid:Add(Hands.draw(body, startup, function(frame, t)
		local share = t * LEAVES
		local hand = Hands.at(body, "Right")
		local look = body.Root.CFrame.LookVector
		local up = CFrame.lookAlong(hand, look) * CFrame.new(0, -HEIGHT * 0.3, 0)
		local spear = lying(hand, look, 0) * CFrame.new(0, -HEIGHT * 0.45, 0)
		model:PivotTo(if share < 2 then Pool.Away else up:Lerp(spear, Look.smooth(Look.share(share, BACK, AHEAD))))
	end, function()
		model:Destroy()
	end))
	cue:Wait(AHEAD)
	Fx.star(Hands.at(body, "Right") + body.Root.CFrame.LookVector * 2, 2.4, Look.White)
	cue:Wait(startup - AHEAD)
	Fx.streaks(body.Root.CFrame * CFrame.new(0.6, 1.2, -2), 5, 8, Look.White)
end

local function flying(cue: Cue)
	local model = queen(cue.Maid)
	local roll = 0
	local from = cue.At.Position
	local line = Cut.line()
	cue.Maid:Add(line.Release)
	cue.Data.Each(function(at: CFrame, dt: number)
		roll += dt * 16
		model:PivotTo(lying(at.Position, at.LookVector, roll) * CFrame.new(0, -HEIGHT * 0.6, 0))
		local back = at.Position - at.LookVector * math.min(13, (at.Position - from).Magnitude)
		line.Draw(back, at.Position - at.LookVector * 1.5, 0.26)
	end)
end

local function landed(cue: Cue)
	Fx.star(cue.At.Position, 4, Look.White)
	Sounds.play("QueenBell", cue.At.Position, { Character = "Fischer" })
end

-- The square round her closes for as long as he may still come.
local function stands(cue: Cue)
	local body = cue.Body
	local old = standing[body]
	if old then
		old()
	end
	local at: CFrame = cue.Data.At
	local seconds: number = cue.Data.Seconds
	local model = Pieces.piece("Queen", HEIGHT, { Color = Look.Ivory, Trim = Look.Leather })
	model.Parent = workspace:FindFirstChild("Effects")
	local home = at * CFrame.new(if cue.Data.Victim then 2.2 else 0, -0.35, 0)
	local square = if cue.Mine
		then Fx.square(CFrame.new(home.Position), 3.6, seconds, Look.White, { Hold = 0.02 })
		else nil
	Fx.crack(home.Position, 3, seconds)
	Fx.dust(home.Position, 3)
	local over = false
	local stop: () -> ()
	local function finish()
		if over then
			return
		end
		over = true
		standing[body] = nil
		stop()
		if square then
			square()
		end
		model:Destroy()
		Fx.squares(CFrame.new(home.Position + Vector3.new(0, 2, 0)), 9, 11, Look.Ivory)
	end
	stop = Timeline.add(seconds, function(t)
		local now = t * seconds
		local swing = math.sin(now * 34) * 0.16 * math.exp(-now * 7)
		model:PivotTo(home * CFrame.Angles(-TILT + swing, 0, swing * 0.4))
	end, function()
		task.defer(finish)
	end)
	standing[body] = finish
end

local function followed(cue: Cue)
	local body = cue.Body
	local finish = standing[body]
	if finish then
		finish()
	end
	local up = Vector3.new(0, 3, 0)
	local from: Vector3, to: Vector3 = cue.Data.From.Position + up, cue.Data.To.Position + up
	Cut.open(from, to, 0.7, 0.24)
	Fx.star(from, 3, Look.White)
	Fx.dust(cue.Data.To.Position, 4)
end

-- Once round with her in his hand; what she passes over ticks, seven times.
local function again(cue: Cue)
	local body, move = cue.Body, cue.Move
	Case.empty(body, cue.Maid, true)
	local model = queen(cue.Maid)
	local startup = if move then move.Startup else 8
	local frames = if move then move.Active + 12 else 17
	cue:Wait(startup - 2)
	local crown = Hands.limb(body, "RightHand")
	local ribbon: ClientTypes.Maid = Trove.new() :: any
	Fx.trail(crown, Vector3.new(0, 0, -1), Vector3.new(0, 0, -3.4), Look.White, 0.13, ribbon)
	cue.Maid:Add(Hands.draw(body, 9, function() end, function()
		ribbon:Clean()
	end))
	local middle = Hands.feet(body)
	local start = body.Root.CFrame.Rotation
	Fx.ring(Fx.down(middle + Vector3.new(0, 2.6, 0)), SWEEP * 2, 0.26, Look.White)
	cue.Maid:Add(Hands.draw(body, frames, function()
		local hand = Hands.at(body, "Right")
		local out = Look.flat(hand - body.Root.Position)
		model:PivotTo(lying(hand, out, 0) * CFrame.new(0, -HEIGHT * 0.3, 0))
	end))
	for i = 1, TICKS do
		local point = CFrame.new(middle)
			* start
			* CFrame.Angles(0, i / TICKS * math.pi * 2, 0)
			* CFrame.new(0, 0, -SWEEP)
		local height = Paper.floor(point.Position, 6)
		if height then
			local to = Vector3.new(point.X, height, point.Z)
			Cut.floor(to, to + point.LookVector * 1.6, 0.03, 0.7, 0.4)
		end
		Sounds.play("Tick", point.Position, { Character = "Fischer", Pitch = 1 + 0.05 * i })
		if i % 2 == 0 then
			cue:Wait(1)
		end
	end
end

return {
	TheQueen = theQueen,
	TheQueenShot = flying,
	TheQueenShotEnd = landed,
	TheQueenStands = stands,
	QueenFollowed = followed,
	AfterTheQueen = again,
}
