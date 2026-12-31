--!strict
-- Thirteen Rounds, The Whole Street and Everything Is a Threat. No Wall Holds is in Skills, All the Crowns in Crowns.

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cord = require("../Cord")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Overlay = require("../../../Control/Overlay")
local Pool = require("../../../Fx/Pool")
local Punches = require("./Punches")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local FLAG = Build.rgb(Config.Art.Colors.Flag)
local MOVES: any = Characters.get("Polgar").Moves
local CORD = 0.17

------------------------------------------------------------------------------------------------
-- Thirteen Rounds: she stands where she is and is seen on six sides
------------------------------------------------------------------------------------------------

local FAR = 9 -- studs on each side of them
local ROUND = 6 -- studs from the middle to the edge of a cut

local function goes(cue: Cue)
	local victim = Look.target(cue)
	local startup = if cue.Move then cue.Move.Startup else 15
	cue:Wait(4)
	Look.sound("CordOut", cue.Body.Root)
	if victim then
		local cord = Cord.new(CORD)
		cue.Maid:Add(Hands.draw(cue.Body, startup - 4, function(frame, t)
			local hand = Hands.at(cue.Body, "Left")
			cord.Place(hand, hand:Lerp(victim.Root.Position, math.min(1, frame / 3)), 0.8 * (1 - t), frame)
		end, cord.Give))
	end
	Look.edges(cue, 0.2)
end

local function storm(cue: Cue)
	local at: Vector3 = cue.Data.At.Position
	local params = MOVES.ThirteenRounds.Params
	local each = MOVES.ThirteenRounds.Every
	local first = Look.flat(cue.Body.Root.CFrame.LookVector)
	local start = math.atan2(-first.X, -first.Z)
	for i = 1, params.Hits do
		-- Each one five twelfths further round, so that no two come from sides next to each other.
		local turn = start + (i - 1) * math.pi * 2 * 5 / 12
		local tilt = math.rad(if i % 2 == 0 then 18 else -14)
		local way = CFrame.Angles(0, turn, 0) * CFrame.Angles(tilt, 0, 0)
		local middle = CFrame.new(at) * way
		local last = i == params.Hits
		Look.thread(
			(middle * CFrame.new(0, 0, FAR)).Position,
			(middle * CFrame.new(0, 0, -FAR)).Position,
			if last then 0.45 else 0.28,
			0.24,
			Look.Red
		)
		-- Wide and thin: they cut round her opponent, not over them.
		Look.crescent(middle * CFrame.new(0, 0, 2), ROUND, 100, -100, if last then 1.3 else 0.7, 0.2, Look.Paper)
		Look.sound("RoundCut", at, { Pitch = 0.9 + i * 0.07 })
		Fx.squares(CFrame.lookAlong(at, way.LookVector), 4, 12, if i % 2 == 0 then Look.Brass else Look.Red)
		cue:Wait(each)
	end
end

local function lastRound(cue: Cue)
	local at: Vector3 = cue.Data.At.Position
	Look.sound("EveryWallBurst", at)
	Fx.ring(Fx.down(at - Vector3.new(0, 2, 0)), 16, 0.26, Look.Paper)
	for i = 0, 5 do
		local turn = CFrame.new(at) * CFrame.Angles(0, i * math.pi / 3, 0.35)
		Look.thread(at, (turn * CFrame.new(0, 0, -FAR)).Position, 0.4, 0.3, if i % 2 == 0 then Look.Red else Look.Brass)
	end
end

------------------------------------------------------------------------------------------------
-- The Whole Street
------------------------------------------------------------------------------------------------

local FAN = 4
local FAN_FROM = 9

-- Four cords at once, over the whole street, whoever may stand there.
local function street(cue: Cue)
	local body = cue.Body
	cue:Wait(FAN_FROM)
	Look.sound("CordOut", body.Root)
	local params = MOVES.WholeStreet.Params
	local cords, goals = {}, {}
	for i = 1, FAN do
		cords[i] = Cord.new(CORD)
		local turn = math.rad((i - (FAN + 1) / 2) / FAN * 2 * params.AimDegrees)
		goals[i] = CFrame.Angles(0, -turn, 0) * CFrame.new(0, 0.5, -params.Range * 0.8)
	end
	cue.Maid:Add(Hands.draw(body, 22, function(frame, t)
		local root = body.Root.CFrame
		local out = math.min(1, frame / 6) * math.clamp((1 - t) * 3, 0, 1)
		for i, cord in cords do
			local hand = Hands.at(body, if i <= FAN / 2 then "Left" else "Right")
			cord.Place(hand, hand:Lerp((root * goals[i]).Position, out), 1.4 * (1 - out), frame + i)
		end
	end, function()
		for _, cord in cords do
			cord.Give()
		end
	end))
end

local function streetPulls(cue: Cue)
	local body = cue.Body
	Look.sound("StreetPull", body.Root)
	local params, hits = MOVES.WholeStreet.Params, MOVES.WholeStreet.Hits
	for i, id in cue.Data.Victims do
		local victim = Bodies.get(id)
		if not victim then
			continue
		end
		local cord = Cord.new(CORD * 1.2)
		local side = if i % 2 == 0 then "Left" else "Right"
		Fx.star(victim.Root.Position, 2.4, Look.Paper)
		cue.Maid:Add(Hands.draw(body, hits[2].At + 2, function()
			cord.Place(Hands.at(body, side), Overlay.position(victim), 0)
		end, cord.Give))
	end
	cue:Wait(params.PullFrames)
	Look.edges(cue, 0.3)
	cue:Wait(hits[2].At - params.PullFrames - 2)
	-- Thin: they go round herself, so one half of each lies between her and her own camera.
	Punches.cut(cue, {
		{ Up = 0.6, Roll = 8, From = 170, To = -170, Radius = 8, Width = 1.1, Seconds = 0.3 },
		{ Up = -0.4, Roll = -8, From = -10, To = -340, Radius = 6.6, Width = 0.7, Seconds = 0.28 },
	})
	local floor = Hands.feet(body)
	Fx.crack(floor, 6)
	Fx.dust(floor, 6)
end

------------------------------------------------------------------------------------------------
-- Everything Is a Threat: threads over the floor, knee high at the end
------------------------------------------------------------------------------------------------

local LINES = 11
local LOW, HIGH = 0.16, 2.2 -- studs over the floor: while they lie, and when they snap
local SNAP = 0.3

local function chords(middle: Vector3, radius: number): { { Vector3 } }
	local random = Random.new(1213)
	local list = {}
	for i = 1, LINES do
		local a = i / LINES * math.pi * 2 + random:NextNumber(-0.2, 0.2)
		local b = a + math.pi * random:NextNumber(0.62, 1.3)
		list[i] = {
			middle + Vector3.new(math.cos(a), 0, math.sin(a)) * radius,
			middle + Vector3.new(math.cos(b), 0, math.sin(b)) * radius,
		}
	end
	return list
end

local function webStarts(cue: Cue)
	local startup = if cue.Move then cue.Move.Startup else 20
	cue:Wait(startup - 3)
	Fx.dust(Hands.feet(cue.Body), 5)
	Look.edges(cue, 0.2)
end

local function web(cue: Cue)
	local middle: Vector3, radius: number = cue.Data.At.Position, cue.Data.Radius
	local params = MOVES.WebOfThreats.Params
	Look.sound("Web", middle)
	local mine = Bodies.mine()
	local isTheirs = mine ~= nil and not cue.Mine
	local parts, ends = {}, chords(middle, radius)
	for i in ends do
		parts[i] =
			Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Red, Material = Enum.Material.Neon })
	end
	local rim = Fx.square(Fx.down(middle + Vector3.new(0, 0.1, 0)), radius * 1.42, 0.1, Look.Red, {
		Hold = params.WarnFrames / 60,
		Danger = isTheirs,
	})
	cue.Maid:Add(rim)
	cue.Maid:Add(Hands.draw(cue.Body, params.WarnFrames, function(frame)
		-- For the last frames, the ones that count, they are taut and light up: whoever moves now is caught.
		local counts = frame >= params.WarnFrames - params.WatchFrames
		for i, chord in ends do
			local out = math.clamp((frame - i * 0.6) / 7, 0.01, 1)
			local a, b = chord[1], chord[1]:Lerp(chord[2], out)
			local shake = if counts then 0 else 0.12 * math.sin(frame * 1.7 + i * 2)
			local up = Vector3.new(0, if counts then 0.7 else LOW + math.abs(shake), 0)
			local way = b - a
			local wide = if counts then 0.24 else 0.13
			parts[i].Size = Vector3.new(wide, wide, way.Magnitude)
			parts[i].CFrame = CFrame.lookAlong(a + way / 2 + up, way.Unit)
			parts[i].Color = if counts then (if isTheirs then FLAG else Look.Paper) else Look.Red
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end))
end

local function webSnaps(cue: Cue)
	local middle: Vector3, radius: number = cue.Data.At.Position, cue.Data.Radius
	Look.sound("WebSnap", middle)
	for i, chord in chords(middle, radius) do
		local up = Vector3.new(0, HIGH * (0.5 + (i % 3) * 0.4), 0)
		Look.thread(
			chord[1] + Vector3.new(0, LOW, 0),
			chord[2] + up,
			0.3,
			SNAP,
			if i % 3 == 0 then Look.Brass else Look.Red
		)
	end
	for _, id in cue.Data.Victims do
		local victim = Bodies.get(id)
		if not victim then
			continue
		end
		local at = Overlay.position(victim)
		-- Every thread that crosses them: from four sides at once.
		for i = 0, 3 do
			local way = CFrame.Angles(0, i * math.pi / 4 + 0.3, 0).LookVector * 7
			local lift = Vector3.new(0, 1.5 - i, 0)
			Look.thread(at + way - lift, at - way + lift, 0.45, 0.34, if i % 2 == 0 then Look.Paper else Look.Red)
		end
		Fx.squares(CFrame.new(at), 10, 14, Look.Red)
		local cord = Cord.new(CORD)
		Timeline.add(0.4, function(t)
			cord.Place(Hands.at(cue.Body, "Right"), Overlay.position(victim), t * 0.6, t * 10)
		end, cord.Give)
	end
end

return {
	ThirteenRounds = goes,
	ThirteenRoundsStorm = storm,
	ThirteenRoundsLast = lastRound,
	WholeStreet = street,
	StreetPull = streetPulls,
	WebOfThreats = webStarts,
	Web = web,
	WebSnap = webSnaps,
}
