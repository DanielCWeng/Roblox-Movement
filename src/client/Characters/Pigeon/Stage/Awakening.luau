--!strict
-- The Flock, shot by shot: one coo, the wire over the roofs, and everybody.

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Flock = require("../Flock")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local COO = 32 / 60 -- in the pose: the loudest moment

local function oneCoo(stage: Stage)
	local speed = 1.05 / stage.Seconds
	local coos = COO / speed
	stage:Pose(1, "Coo", { Speed = speed })
	stage:Sound("OneCoo", coos - 0.12)
	stage:Rim(1, Look.Orange, { Side = 1 })
	stage:Grade(Props.Morning)
	stage:Focus(6, 4, 0.5)
	stage:Shake(coos, Vector3.new(0, 0.06, 0), 0.3, 1)
	Props.tail(stage, function(t)
		return 0.3 + 0.4 * math.exp(-math.abs(t - coos) * 6), -26 + 18 * math.exp(-math.abs(t - coos) * 6)
	end)
	Props.feathers(stage, Vector3.new(0, 4, -1), Vector3.new(0.6, -0.6, 0))
	Air.shock(stage, coos, Vector3.new(0, 4.2, -2), 9, Look.Green, 0.4, CFrame.Angles(math.pi / 2, 0, 0))
	Air.shock(stage, coos + 0.1, Vector3.new(0, 4.2, -2), 14, Look.Purple, 0.5, CFrame.Angles(math.pi / 2, 0, 0))
	local own = stage.Cast[1]
	if stage.Close and own then
		Costume.Calm(own)
	end
end

------------------------------------------------------------------------------------------------
-- On the wire. It reaches the first of them, and the heads go round, one after the other
------------------------------------------------------------------------------------------------

local LOW, HIGH = 14.4, 18.8 -- the two wires
local FROM, TO, DEEP = -34, 30, -26
local ON_LOW, BIRDS = 13, 24
local SIZE = 2.3
local SITS = 0.4 * SIZE -- from the wire to the middle of a bird
local HEARS, LAST = 0.12, 0.62 -- shares of the shot: the first head, the last one
local LEAVES = 0.7
local HANGS = 1.1

local function wireAt(x: number, y: number, loose: number): number
	local u = (x - FROM) / (TO - FROM)
	return y - HANGS * 4 * u * (1 - u) * loose
end

local function onTheWire(stage: Stage)
	if not stage.Close then
		return
	end
	stage:World("Wires")
	local long = stage.Seconds
	stage:Place(1, Props.AWAY)
	stage:Sound("WireTurns", HEARS * long)
	stage:Sound("WireTurns", 0.36 * long)
	stage:Sound("WireLeaves", LEAVES * long)
	stage:Shake(LEAVES * long, Vector3.new(0.1, 0.3, 0), 0.4, 2)
	stage:Rim(1, Look.Orange, { Side = 1 })
	local pieces: { { Part: BasePart, From: number, Y: number } } = {}
	local step = (TO - FROM) / 12
	for _, y in { LOW, HIGH } do
		for i = 0, 11 do
			table.insert(
				pieces,
				{ Part = Props.part(stage, "Block", Vector3.one * 0.2, Look.Ink), From = FROM + i * step, Y = y }
			)
		end
	end
	stage:Each(function(t)
		local since = t - LEAVES * long
		-- Lighter by all of them, the wires jump.
		local loose = if since < 0 then 1 else 1 - 1.3 * math.exp(-since * 3) * math.cos(since * 24)
		for _, piece in pieces do
			local a = Vector3.new(piece.From, wireAt(piece.From, piece.Y, loose), DEEP)
			local b = Vector3.new(piece.From + step, wireAt(piece.From + step, piece.Y, loose), DEEP)
			piece.Part.Size = Vector3.new(0.16, 0.16, (b - a).Magnitude + 0.1)
			piece.Part.CFrame = stage.Origin * CFrame.lookAt((a + b) / 2, b)
		end
	end)
	Props.friends(stage, BIRDS, SIZE, "Fine", function(i, t)
		local low = i <= ON_LOW
		local n, count = if low then i else i - ON_LOW, if low then ON_LOW else BIRDS - ON_LOW
		local x = -24 + (n - 0.5) / count * 44 + math.sin(i * 5) * 0.7
		local share = (x + 24) / 44
		local hears = (HEARS + (LAST - HEARS) * share) * long
		local yaw = if t > hears
			then math.pi + (x - 2) * 0.03
			else 1.2 * (if i % 3 == 0 then -1 else 1) + math.sin(i) * 0.4
		local at = Vector3.new(x, wireAt(x, if low then LOW else HIGH, 1) + SITS, DEEP)
		local since = t - LEAVES * long - (i % 6) * 0.035
		if since <= 0 then
			return CFrame.new(at) * CFrame.Angles(0, yaw, 0), nil, 0
		end
		-- Off the wire and over the lens.
		local goes = at
			+ Vector3.new((x - 3) * since * 0.9, 9 * since * since - 1.2 * since + 4 * since, 34 * since ^ 1.5)
		return CFrame.new(goes) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(0.35, 0, 0), Flock.flap(t, i, 30), 0
	end)
end

------------------------------------------------------------------------------------------------
-- The flock
------------------------------------------------------------------------------------------------

local ARRIVES = 0.34
local COMES = 34

local function theFlock(stage: Stage)
	stage:Pose(1, "Summons", { Fade = 0 })
	stage:Sound("FlockLands", ARRIVES)
	stage:Shake(ARRIVES, Vector3.new(0, 0.3, 0), 0.4, 4)
	stage:Rim(1, Look.Orange, { Side = 1 })
	stage:Grade(Props.Morning)
	Air.shock(stage, ARRIVES, Vector3.new(0, 0.3, 0), 22, Look.Orange, 0.45)
	Air.dust(stage, ARRIVES, Vector3.zero, 8, { Count = 20 })
	Props.feathers(stage, Vector3.new(0, 5, 0), Vector3.new(0, 5, 2), ARRIVES)
	Props.tail(stage, function(t)
		return math.min(1, 0.3 + t * 3), -26 + 60 * Props.out(t / 0.4)
	end)
	stage:Once(ARRIVES, function()
		Fx.crack(stage.Origin.Position, 6)
	end)
	-- From behind the lens, round it, and up behind it like a pair of wings.
	Props.friends(stage, COMES, 1.8, "Plain", function(i, t)
		local side = if i % 2 == 0 then 1 else -1
		local row = math.floor((i - 1) / 2)
		local u = Props.out((t + 0.12 - row * 0.012) / 0.62)
		local start = Vector3.new(side * (7 + row % 5 * 2), 4 + row % 4 * 2.4, -20 - row)
		local a = 0.25 + row / (COMES / 2) * 1.35
		local far = 5.4 + (row % 3) * 1.7
		local goal = Vector3.new(side * math.sin(a) * far * 1.25, 3.2 + math.cos(a) * far, 2.4 + (row % 3) * 0.8)
		local bob = math.sin(t * 9 + i) * 0.3
		local at = start:Lerp(goal, u) + Vector3.new(side * 6 * u * (1 - u), bob, 0)
		local yaw = if u < 0.8 then math.pi else side * -0.5
		return CFrame.new(at) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0.2, 0, 0), Flock.flap(t, i, 24), 0
	end)
	local own = stage.Cast[1]
	if not (stage.Close and own) then
		return
	end
	Costume.Calm(own)
	local awake = false
	stage:Each(function(t)
		if t >= ARRIVES and not awake then
			awake = true
			Costume.Awaken(own)
		end
	end)
end

return { ["One coo"] = oneCoo, ["On the wire"] = onTheWire, ["The flock"] = theFlock }
