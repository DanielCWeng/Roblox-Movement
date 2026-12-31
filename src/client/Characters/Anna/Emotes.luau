--!strict
--[[
	Her emotes. The cow is in all of them: she comes, she stands where the pose needs her, and she has an opinion. Frames here follow
	the keys of the poses of the same name (Poses/Emotes).
]]

local ClientTypes = require("../../ClientTypes")
local Company = require("./Company")
local Costume = require("./Costume")
local CowMoves = require("./Cow/Moves")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Props = require("./Props")
local Speech = require("../../Moves/Speech")

type Cue = ClientTypes.Cue

local ENDLESS = 60 * 60 * 10 -- frames of an emote that goes on until somebody ends it
local COMES = 16 -- frames the cow needs to be where the pose wants her
local P: any = CowMoves.Poses

-- Where she is to be, seen from the feet of the one who plays it, and what she does there at each frame.
local function withCow(cue: Cue, at: CFrame, act: (frame: number) -> any)
	local body = cue.Body
	local own, isMine, back = Company.lend(body)
	if not own then
		return
	end
	local from, last = own.At, 0
	cue.Maid:Add(back)
	cue.Maid:Add(Hands.draw(body, ENDLESS, function(frame)
		if not isMine() then
			return
		end
		local floor = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector)) * at
		local dt = math.max(0, frame - last) / 60
		last = frame
		Company.move(own, from:Lerp(floor, Look.smooth(frame / COMES)), dt, act(frame))
	end))
end

local function steps(cue: Cue): (frame: number) -> ()
	local waited = 0
	return function(frame)
		cue:Wait(math.max(0, frame - waited))
		waited = frame
	end
end

-- Up and down again within a stretch of frames, 0 to 1 to 0.
local function during(frame: number, from: number, to: number, soft: number): number
	return Look.smooth((frame - from) / soft) * (1 - Look.smooth((frame - to) / soft))
end

-- The cow looks where the hand points, and then away again, as one does when a friend overdoes it.
local function handshake(cue: Cue)
	withCow(cue, CFrame.new(-3.6, 0, 1.6) * CFrame.Angles(0, math.rad(-14), 0), function(frame)
		local round = frame % 210
		return CowMoves.blend(
			CowMoves.blend(P.Rest, P.Looks, during(round, 70, 120, 14)),
			P.Low,
			0.5 * during(round, 140, 160, 12)
		)
	end)
	while true do
		cue:Wait(145)
		Look.sound("SmallMoo", cue.Body.Root)
		cue:Wait(65)
	end
end

local DINGS = { 16, 32, 48, 64, 76, 88, 100 }
local TUNE = { 1, 1.26, 1.5, 1.26, 1.33, 1.5, 2 }
local LAST = 146
local function bellSolo(cue: Cue)
	withCow(cue, CFrame.new(-4.2, 0, 1.8) * CFrame.Angles(0, math.rad(-30), 0), function(frame)
		-- She nods along until the last one, which is too loud.
		local beat = if frame < 108 then 0.35 + 0.35 * math.sin(frame / 32 * math.pi * 2) else 0
		local nods = CowMoves.blend(P.Rest, P.Low, math.max(0, beat))
		return CowMoves.blend(nods, P.Rears, 0.55 * during(frame, 147, 166, 6))
	end)
	local to = steps(cue)
	local bell = Hands.at(cue.Body, "Right")
	for i, at in DINGS do
		to(at)
		bell = Hands.at(cue.Body, "Right")
		Look.sound("BellNote", cue.Body.Root, { Pitch = TUNE[i] })
		Fx.star(bell - Vector3.new(0, 1.2, 0), 2, Look.Brass)
	end
	to(LAST)
	bell = Hands.at(cue.Body, "Right")
	Look.sound("BellNote", cue.Body.Root, { Pitch = 0.5, Volume = 1.6 })
	Fx.ring(Fx.down(Hands.feet(cue.Body) + Vector3.new(0, 0.3, 0)), 14, 0.4, Look.Brass)
	Fx.star(bell, 5, Look.Brass)
	to(200)
	Look.sound("SmallMoo", cue.Body.Root, { Pitch = 0.9 })
	to(230)
end

local STROKES = { 6, 56 }
local function groomTheCow(cue: Cue)
	Costume.bell(cue.Body, false)
	cue.Maid:Add(function()
		Costume.bell(cue.Body, true)
	end)
	-- Across in front of her, head to the left, near enough to lean on.
	withCow(cue, CFrame.new(0.4, 0, -2.9) * CFrame.Angles(0, math.rad(90), 0), function(frame)
		local round = frame % 150
		local leans = 0.4 * math.sin(round / 150 * math.pi * 2)
		return CowMoves.blend(
			CowMoves.plus(P.Rest, { Body = { 0, 0, 3 * leans } }),
			CowMoves.plus(P.Moos, { Jaw = { 30, 0, 0 } }),
			0.7 * during(round, 98, 132, 8)
		)
	end)
	local brush = Look.put(Props.brush(), cue.Maid)
	local body = cue.Body
	cue.Maid:Add(Hands.draw(body, ENDLESS, function()
		local hand = Hands.at(body, "Right")
		local ahead = Look.flat(body.Root.CFrame.LookVector)
		brush:PivotTo(CFrame.lookAlong(hand + ahead * 0.35, Vector3.yAxis, -ahead) * CFrame.Angles(0, 0, math.pi / 2))
	end))
	while true do
		local to = steps(cue)
		for _, at in STROKES do
			to(at)
			Look.sound("Brush", body.Root)
		end
		to(108)
		local heart = Look.put(Props.heart(Look.Pink), cue.Maid)
		local from = Hands.feet(body)
			+ body.Root.CFrame:VectorToWorldSpace(Vector3.new(-2.6, 0, -2.4))
			+ Vector3.new(0, 6.4, 0)
		cue.Maid:Add(Hands.draw(body, 60, function(_, t)
			heart:PivotTo(CFrame.new(from + Vector3.new(0.3 * math.sin(t * 9), 1.8 * t, 0)) * body.Root.CFrame.Rotation)
			heart:ScaleTo(math.max(0.05, math.sin(math.min(1, t * 1.15) * math.pi)))
		end))
		Look.sound("SmallMoo", body.Root, { Pitch = 0.85, Volume = 0.6 })
		to(150)
		heart:Destroy()
	end
end

local BITE = 112 -- while she looks the other way
local function picnic(cue: Cue)
	Costume.bell(cue.Body, false)
	cue.Maid:Add(function()
		Costume.bell(cue.Body, true)
	end)
	local body = cue.Body
	-- Behind her on the right, where a neck reaches round a shoulder.
	withCow(cue, CFrame.new(3.3, 0, 3.0) * CFrame.Angles(0, math.rad(24), 0), function(frame)
		local round = frame % 300
		local steals = during(round, 86, 122, 14)
		local pose = CowMoves.blend(P.Rest, P.Grazes, 0.62 * steals)
		-- Innocence.
		return CowMoves.blend(pose, P.LooksRight, during(round, 146, 230, 10))
	end)
	local blanket = Look.put(Props.blanket(7), cue.Maid)
	local basket, bun, spare =
		Look.put(Props.bucket(), cue.Maid), Look.put(Props.bun(), cue.Maid), Look.put(Props.bun(), cue.Maid)
	basket:ScaleTo(0.62)
	bun:ScaleTo(0.8)
	cue.Maid:Add(Hands.draw(body, ENDLESS, function(frame)
		local floor = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector))
		local grows = Look.pop(frame / 14)
		blanket:PivotTo(floor * CFrame.new(0, 0.02, -0.4) * CFrame.Angles(0, math.rad(8), 0))
		blanket:ScaleTo(math.max(0.05, grows))
		basket:PivotTo(floor * CFrame.new(-2.2, 0.1, -1.6))
		spare:PivotTo(floor * CFrame.new(-1.2, 0.1, -2.6))
		local round = frame % 300
		local hand = Hands.at(body, "Right")
		if round < BITE or round > 262 then
			bun:PivotTo(CFrame.new(hand + Vector3.new(0, 0.2, 0)) * floor.Rotation * CFrame.Angles(math.rad(50), 0, 0))
		else
			bun:PivotTo(floor * CFrame.new(0, -30, 0))
		end
	end))
	while true do
		local to = steps(cue)
		to(BITE)
		local hand = Hands.at(body, "Right")
		Look.sound("Munch", body.Root)
		Fx.debris(hand, 5, 8, Color3.fromRGB(222, 164, 96))
		to(BITE + 14)
		Look.sound("Munch", body.Root)
		to(214)
		Look.sound("SmallMoo", body.Root)
		to(300)
	end
end

local JUMPS, LANDS = 24, 36
local function win(cue: Cue)
	withCow(cue, CFrame.new(-2.5, 0, 2.7) * CFrame.Angles(0, math.rad(-5), 0), function(frame)
		return CowMoves.blend(P.Rest, P.Moos, during(frame, 26, 58, 8))
	end)
	local to = steps(cue)
	to(JUMPS)
	Look.sound("Win", cue.Body.Root)
	Fx.squares(CFrame.lookAlong(cue.Body.Root.Position + Vector3.new(0, 3, 0), Vector3.yAxis), 16, 18, Look.Sky)
	to(LANDS)
	Fx.dust(Hands.feet(cue.Body), 4)
	Fx.squares(CFrame.lookAlong(cue.Body.Root.Position + Vector3.new(0, 3, 0), Vector3.yAxis), 12, 16, Look.Brass)
	to(ENDLESS)
end

local CLAPS = { 16, 30, 44, 58 }
local SITS_DOWN = 26
-- A duel lost. One of the two takes it well.
local function goodSport(cue: Cue)
	Costume.bell(cue.Body, false)
	cue.Maid:Add(function()
		Costume.bell(cue.Body, true)
	end)
	withCow(cue, CFrame.new(-2.7, 0, 0.6) * CFrame.Angles(0, math.rad(150), 0), function(frame)
		local pose = CowMoves.blend(P.Rest, P.Sits, Look.smooth((frame - SITS_DOWN) / 22))
		return CowMoves.plus(pose, { Neck = { 0, 0, 0 }, Head = { 0, 10 * during(frame, 140, 190, 14), 0 } })
	end)
	local to = steps(cue)
	for i, at in CLAPS do
		to(at)
		Look.sound("Claps", cue.Body.Root)
		if i == 2 then
			Speech.line(cue.Body, "Knockout")
		end
	end
	to(150)
	Look.sound("SmallMoo", cue.Body.Root, { Pitch = 0.8 })
	to(ENDLESS)
end

return {
	Handshake = { Pose = "Handshake", Loop = true, Effect = handshake },
	BellSolo = { Pose = "BellSolo", Effect = bellSolo },
	GroomTheCow = { Pose = "GroomTheCow", Loop = true, Effect = groomTheCow },
	Picnic = { Pose = "Picnic", Loop = true, Effect = picnic },
	Win = { Pose = "Win", Effect = win },
	Lose = { Pose = "GoodSport", Loop = true, Effect = goodSport }, -- after a duel she has lost
}
