--!strict
-- Knight Visitor's emotes: pose, props and sound by the emote's id. The poses are in Poses/Acting.

local Bodies = require("../../Bodies")
local Build = require("../../Model/Build")
local Carried = require("./Carried")
local ClientTypes = require("../../ClientTypes")
local Fx = require("../../Fx/Fx")
local Glow = require("./Glow")
local Hands = require("../../Moves/Hands")
local Paint = require("./Paint")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")
local Sounds = require("../../Sound/Sounds")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local function sound(name: string, at: Vector3)
	Sounds.play(name, at, { Character = "Witty" })
end

local function put(model: Model, cue: Cue)
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(model)
end

-- For ten studs around him and two seconds the world has no sound either.
local SCREAM = { From = 21, To = 96, Hush = 120, Studs = 10 }
local function silentScream(cue: Cue)
	local body = cue.Body
	local rings = {}
	for i = 1, 3 do
		rings[i] = Glow.circle(18, Paint.Bone)
		cue.Maid:Add(rings[i].Release)
	end
	cue:Wait(SCREAM.From)
	local reason = `Scream{body.Id}`
	local mine = Bodies.mine()
	if mine and (mine.Root.Position - body.Root.Position).Magnitude <= SCREAM.Studs then
		Sounds.hush(reason, true)
		local thread = task.delay(SCREAM.Hush / 60, Sounds.hush, reason, false)
		cue.Maid:Add(function()
			pcall(task.cancel, thread)
			Sounds.hush(reason, false)
		end)
	end
	local frames = SCREAM.To - SCREAM.From
	cue.Maid:Add(Hands.draw(body, frames, function(frame, t)
		local head = body.Model:FindFirstChild("Head") :: BasePart?
		if not head then
			return
		end
		for i, ring in rings do
			local u = (frame / 34 + i / #rings) % 1
			local at = head.CFrame * CFrame.new(0, -0.3, -0.7 - 4 * u) * CFrame.Angles(math.pi / 2, 0, 0)
			ring.Place(at, 0.3 + 2.4 * u, 0.07, math.max(0.3 + 0.7 * u, t ^ 6))
		end
	end))
	cue:Wait(frames)
end

-- It takes three bites. The rest of the carrot is for next time.
local BITES = { 32, 52, 72 }
local function feedTheKnight(cue: Cue)
	local body = cue.Body
	local orange, leaf = Color3.fromRGB(238, 140, 58), Color3.fromRGB(86, 170, 84)
	local slices = {}
	for i = 1, 4 do
		local wide = 0.2 + 0.09 * i
		slices[i] = Build.part("Block", Vector3.new(wide, wide, 0.3), CFrame.new(0, 0, -0.75 + 0.3 * i), orange)
	end
	local parts = table.clone(slices)
	for i = -1, 1 do
		table.insert(
			parts,
			Build.part(
				"Wedge",
				Vector3.new(0.12, 0.2, 0.6),
				CFrame.new(i * 0.12, 0.04, 0.9) * Build.turn(12 * i, 14 * i, 0),
				leaf
			)
		)
	end
	local carrot = Build.model("Carrot", parts)
	put(carrot, cue)
	local bitten = 0
	cue.Maid:Add(Hands.draw(body, 92, function(frame)
		local out = Paint.over((frame - 8) / 8) * math.clamp((92 - frame) / 6, 0, 1)
		local at = Hands.at(body, "Right")
		local knight = Hands.at(body, "Left") + Vector3.new(0, 1.7, 0)
		carrot:PivotTo(
			if out > 0.05
				then CFrame.lookAt(at + Vector3.new(0, 0.2, 0), knight) * CFrame.new(0, 0, -0.5)
				else Pool.Away
		)
		for i, when in BITES do
			if frame >= when and bitten < i then
				bitten = i
				slices[i].Transparency = 1
				sound("Munch", at)
				Fx.squares(CFrame.lookAt(knight, at), 4, 5, orange)
			end
		end
	end))
	cue:Wait(92)
end

-- The ship has him for as long as he likes.
local function hover(cue: Cue)
	local body = cue.Body
	local beam, circle = Glow.beam(cue.Detail), Glow.circle(18, Paint.Window)
	cue.Maid:Add(beam.Release)
	cue.Maid:Add(circle.Release)
	local floor = Glow.floor(body.Root.Position)
	sound("BeamOn", floor)
	cue.Maid:Add(Hands.draw(body, 100000, function(frame)
		local open = Paint.over(frame / 9)
		local at = Glow.floor(body.Root.Position)
		beam.Place(at, 2.9 * open, 0.82)
		circle.Place(CFrame.new(at) * CFrame.Angles(0, frame * 0.02, 0), 3.1 * open, 0.25, 0.1)
	end))
	cue:Wait(100000)
end

local GIFT = { Out = 14, Opens = 64, Hops = 88, HopFrames = 26, Sits = 170, Reach = 11, Box = 1.25 }

-- Whoever stands in front of him and looks interested enough.
local function taker(body: Body): Body?
	local best: Body?, least = nil, GIFT.Reach
	local look = body.Root.CFrame.LookVector
	for _, other in Bodies.all() do
		local way = other.Root.Position - body.Root.Position
		if other ~= body and way.Magnitude < least and way.Unit:Dot(look) > 0.5 then
			best, least = other, way.Magnitude
		end
	end
	return best
end

-- A box with a bow. Out comes a small knight, which moves in with the nearest person, on top of their head.
local function giftBox(cue: Cue)
	local body = cue.Body
	cue.Maid:Add(Carried.hide(body))
	local w = GIFT.Box
	local box = Build.model("GiftBox", {
		Build.part("Block", Vector3.new(w, w * 0.8, w), CFrame.new(0, w * 0.4, 0), Paint.Indigo),
		Build.part("Block", Vector3.new(w * 1.02, w * 0.8, w * 0.2), CFrame.new(0, w * 0.4, 0), Paint.Green),
		Build.part("Block", Vector3.new(w * 0.2, w * 0.8, w * 1.02), CFrame.new(0, w * 0.4, 0), Paint.Green),
	})
	local lid = Build.model("Lid", {
		Build.part("Block", Vector3.new(w * 1.14, w * 0.22, w * 1.14), CFrame.identity, Color3.fromRGB(78, 82, 184)),
		Build.part("Block", Vector3.new(w * 1.16, w * 0.23, w * 0.2), CFrame.identity, Paint.Green),
		Build.part("Block", Vector3.new(w * 0.2, w * 0.23, w * 1.16), CFrame.identity, Paint.Green),
		Build.part(
			"Ball",
			Vector3.new(0.5, 0.3, 0.28) * w,
			CFrame.new(-0.22 * w, 0.24 * w, 0) * Build.turn(0, 0, -24),
			Paint.Green
		),
		Build.part(
			"Ball",
			Vector3.new(0.5, 0.3, 0.28) * w,
			CFrame.new(0.22 * w, 0.24 * w, 0) * Build.turn(0, 0, 24),
			Paint.Green
		),
	})
	local knight = Pieces.piece("Knight", w * 1.05, { Color = Paint.Bone, Trim = Paint.Leaf })
	put(box, cue)
	put(lid, cue)
	put(knight, cue)
	local popped, friend = false, nil :: Body?
	cue.Maid:Add(Hands.draw(body, GIFT.Sits, function(frame)
		local middle = (Hands.at(body, "Left") + Hands.at(body, "Right")) / 2 - Vector3.new(0, 0.15, 0)
		local turn = CFrame.lookAlong(middle, Paint.flat(body.Root.CFrame.LookVector))
		local out = Paint.over((frame - GIFT.Out) / 9)
		local isOut = frame > GIFT.Out and frame < GIFT.Sits - 22
		box:PivotTo(if isOut then turn * CFrame.new(0, -1.2 * (1 - out), 0) else Pool.Away)
		local opens = (frame - GIFT.Opens) / 60
		if opens < 0 then
			local rattle = if frame > GIFT.Opens - 22 then 0.05 * math.sin(frame * 1.5) else 0
			lid:PivotTo(if isOut then turn * CFrame.new(rattle, w * 0.86 - 1.2 * (1 - out), 0) else Pool.Away)
			return
		end
		if not popped then
			popped, friend = true, taker(body)
			sound("Present", middle)
			Fx.squares(CFrame.lookAlong(middle + Vector3.new(0, 1.4, 0), Vector3.yAxis), 14, 13, Paint.Green)
		end
		local thrown = turn * CFrame.new(1.4 * opens, w * 0.86 + 8 * opens - 16 * opens * opens, 2.2 * opens)
		lid:PivotTo(if opens < 0.9 then thrown * CFrame.Angles(opens * 7, 0, opens * 5) else Pool.Away)
		local rises = turn * CFrame.new(0, w * (0.1 + 0.75 * Paint.over(opens / 0.2)), 0)
		local head = friend and friend.Model:FindFirstChild("Head") :: BasePart?
		if not head or not head.Parent then
			knight:PivotTo(if isOut then rises * CFrame.Angles(0, math.sin(opens * 5) * 0.5, 0) else Pool.Away)
			return
		end
		local u = Paint.smooth((frame - GIFT.Hops) / GIFT.HopFrames)
		local seat = CFrame.new(0, head.Size.Y / 2 + 0.15, 0)
		local at = rises:Lerp(head.CFrame * seat, u)
		knight:PivotTo(at + Vector3.new(0, 3 * math.sin(u * math.pi), 0))
	end))
	cue:Wait(GIFT.Sits)
end

return {
	SilentScream = { Pose = "SilentScream", Effect = silentScream },
	Lose = { Pose = "SilentScream", Effect = silentScream }, -- after a duel he has lost
	FeedTheKnight = { Pose = "FeedTheKnight", Effect = feedTheKnight },
	Hover = { Pose = "Hover", Loop = true, Effect = hover },
	GiftBox = { Pose = "GiftBox", Effect = giftBox },
}
