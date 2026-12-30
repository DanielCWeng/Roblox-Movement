--!strict
-- Sits Up Straight, shot by shot. docs/v3/scenes/magnus.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Crown = require("../Crown")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Marble = require("../Marble")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local GREY = "Awakening"
local SEAT = CFrame.new(0, 0, 0.4) -- where he stands in front of his chair, as in Scenes

local function drain(stage: Stage)
	if stage.Close and not stage.Memory.Grey then
		stage.Memory.Grey = true
		Fx.tint(GREY, { Saturation = -0.55, Contrast = 0.1 }, 0.2)
		stage.SceneMaid:Add(function()
			Fx.tint(GREY, nil, 0.1)
		end)
	end
end

-- Before he sits up he looks as he always does, also when the server has already said otherwise.
local function asAlways(stage: Stage)
	local own = stage.Cast[1]
	if own and stage.Close and not stage.Memory.Changed then
		Costume.Calm(own)
	end
end

-- Dust that hardly moves: nothing has happened here for a long time.
local function still(stage: Stage, middle: Vector3)
	Air.motes(
		stage,
		middle,
		Vector3.new(9, 7, 9),
		{ Wind = Vector3.new(0.1, 0.12, 0), Color = Marble.Ivory, Size = 0.07, Count = 32 }
	)
end

local function slumped(stage: Stage)
	stage:World("Dark")
	stage:Rim(1, Marble.Ivory, { Side = 1 })
	stage:Focus(7.4, 3, 0.4)
	still(stage, Vector3.new(0, 3.5, 0))
	drain(stage)
	asAlways(stage)
	stage:Pose(1, "Hangs")
	stage:Sound("SceneFingers", 0.42)
	Props.chair(stage, Props.feet(stage, SEAT))
end

------------------------------------------------------------------------------------------------
-- Fingers
------------------------------------------------------------------------------------------------

local HAND = 1.7
local ORDER = { "Little", "Ring", "Middle", "Index" }
local KNUCKLES = { Little = 0.35, Ring = 0.12, Middle = -0.12, Index = -0.36 }
local FIRST, BETWEEN, AGAIN = 0.03, 0.055, 0.27 -- seconds; the second round stops after two
local STOPS = 0.4

-- How far a finger is lifted: up, and down on its beat.
local function lifted(t: number, beat: number): number
	local since = t - beat
	if since < -0.09 or since > 0 then
		return 0
	end
	return math.sin((since + 0.09) / 0.09 * math.pi * 0.72)
end

local function fingers(stage: Stage)
	stage:World("Dark")
	drain(stage)
	asAlways(stage)
	stage:Pose(1, "Hangs", { From = 0.8 })
	stage:Focus(4.4, 1.4, 0.8)
	still(stage, Vector3.new(0, 2.6, -1))
	stage:Sound("SceneFingers", FIRST)
	if not stage.Close then
		return
	end
	local arm = Props.put(
		stage,
		Build.model("Armrest", {
			Build.part("Block", Vector3.new(2.6, 0.5, 9), CFrame.new(0, -0.25, 3.4), Marble.Lacquer),
			Build.part("Block", Vector3.new(2.62, 0.14, 0.12), CFrame.new(0, -0.25, -1.12), Marble.Gold),
			Build.part("Block", Vector3.new(1.7, 9, 1.7), CFrame.new(0, -5, 0), Marble.Lacquer),
		})
	)
	local top = stage.Origin * CFrame.new(0, 1.4, 0)
	arm:PivotTo(top)
	local hand = Props.hand(stage, HAND)
	local wrist = top * CFrame.new(0.1, 0.36 * HAND, 1.5) * CFrame.Angles(math.rad(-9), math.rad(6), 0)
	hand.Model:PivotTo(wrist)
	stage:Each(function(t)
		hand:Pose("Open", 1)
		for i, name in ORDER do
			local first, again = FIRST + (i - 1) * BETWEEN, AGAIN + FIRST + (i - 1) * BETWEEN
			local up = lifted(t, first)
			if i <= 2 then
				up = math.max(up, lifted(t, again))
			elseif t > AGAIN and t < STOPS then
				up = math.max(up, 0.8 * Props.smooth((t - AGAIN) / 0.08)) -- lifted, and it doesn't come down
			elseif t >= STOPS then
				up = math.max(up, 0.8 * (1 - Props.smooth((t - STOPS) / 0.05)))
			end
			if up > 0 then
				local knuckle = wrist * CFrame.new(KNUCKLES[name] * HAND, 0.02 * HAND, -0.92 * HAND)
				local turn = knuckle * CFrame.Angles(math.rad(34 * up), 0, 0) * knuckle:Inverse()
				for _, part in hand.Model:GetChildren() do
					if part:IsA("BasePart") and string.sub(part.Name, 1, #name) == name then
						part.CFrame = turn * part.CFrame
					end
				end
			end
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Up
------------------------------------------------------------------------------------------------

-- The crown over his double's head, as much of it as has been drawn.
local function wears(stage: Stage, own: ClientTypes.Body, lit: boolean): (share: number) -> ()
	local crown = Crown.new(lit)
	stage.Maid:Add(crown.Free)
	local head = own.Model:FindFirstChild("Head") :: BasePart
	return function(share)
		local at = CFrame.new(head.Position + Vector3.new(0, 1.35, 0)) * CFrame.Angles(0, 0.3, 0)
		crown.Draw(if share > 0 then at else nil, share)
	end
end

local EYES = 0.5 -- seconds into the shot: straight, and awake

local function up(stage: Stage)
	stage:World("Dark")
	drain(stage)
	asAlways(stage)
	stage:Pose(1, "SitsUp", { Speed = if stage.Short then 1.25 else 1 })
	stage:Impact(EYES, { Impacts.eyes(1) })
	stage:Rim(1, Marble.Ivory, { Side = -1 })
	stage:Rim(1, Marble.Gold, { Side = 1, At = EYES })
	still(stage, Vector3.new(0, 3.5, 0))
	stage:Sound("SceneString", 0.1)
	Props.chair(stage, Props.feet(stage, SEAT))
	local own = stage.Cast[1]
	if not (own and stage.Close) then
		return
	end
	local crown = wears(stage, own, true)
	stage:Each(function(t)
		if t >= EYES and not stage.Memory.Changed then
			stage.Memory.Changed = true
			Costume.Awaken(own)
		end
		crown(Props.smooth((t - 0.36) / 0.42))
	end)
end

------------------------------------------------------------------------------------------------
-- Fine
------------------------------------------------------------------------------------------------

-- { kind, height, degrees round him, studs away }
local COURT: { { any } } = {
	{ "Pawn", 2.2, 0, 6.4 },
	{ "Knight", 3.1, 38, 7.6 },
	{ "Pawn", 2.2, 74, 6 },
	{ "Rook", 3, 112, 8 },
	{ "Bishop", 3.5, 152, 7 },
	{ "Queen", 4.2, 196, 8.4 },
	{ "Bishop", 3.5, 238, 7 },
	{ "Rook", 3, 278, 7.8 },
	{ "Knight", 3.1, 322, 7.2 },
}
local BOWS, FALL = 0.22, 0.36 -- seconds into the shot
local BOW = 16 -- degrees

local function fine(stage: Stage)
	Props.noChair(stage)
	stage:Pose(1, "Fine")
	stage:Hold(FALL - 0.02, 0.1) -- they have bowed; and now
	stage:Impact(FALL, Impacts.court(Vector3.zero))
	stage:Shake(FALL, Vector3.new(0, 0.5, 0), 0.35, 1.5)
	stage:Rim(1, Marble.Ivory, { Side = 1 })
	Air.dust(stage, FALL + 0.2, Vector3.zero, 11, { Color = Marble.Ivory, Count = 26 })
	stage:Sound("SceneThump", FALL + 0.24)
	local own = stage.Cast[1]
	if stage.Close then
		if stage.Memory.Grey then
			Fx.tint(GREY, nil, 0.12)
		end
		if own and not stage.Memory.Changed then
			stage.Memory.Changed = true
			Costume.Awaken(own)
		end
		if own then
			local crown = wears(stage, own, false)
			stage:Each(function()
				crown(1)
			end)
		end
	end
	local feet = Props.feet(stage)
	local court: { { Piece: Model, Foot: CFrame, Tall: number } } = {}
	for i, one in COURT do
		-- Nobody stands in front of him: the first of them would be in the picture's way.
		local turn = math.rad(one[3] + 20)
		local out = Vector3.new(math.sin(turn), 0, -math.cos(turn))
		local foot = CFrame.lookAlong(feet * (out * one[4]), feet:VectorToWorldSpace(out))
		local piece = Marble.piece(one[1], one[2], if i % 2 == 0 then Marble.Lacquer else Marble.Ivory)
		court[i] = { Piece = piece, Foot = foot, Tall = one[2] }
	end
	local fallen = false
	stage.Maid:Add(function()
		if not fallen then
			for _, one in court do
				one.Piece:Destroy()
			end
		end
	end)
	stage:Each(function(t)
		if fallen then
			return
		end
		local bow = Props.smooth((t - 0.06) / (BOWS - 0.06))
		for _, one in court do
			local edge = one.Tall * 0.22
			one.Piece:PivotTo(
				one.Foot * CFrame.new(0, 0, -edge) * CFrame.Angles(-math.rad(BOW * bow), 0, 0) * CFrame.new(0, 0, edge)
			)
		end
		if t >= FALL then
			fallen = true
			for _, one in court do
				Marble.topple(one.Piece, one.Foot, one.Tall, 0, 1.1)
			end
			for i = 0, 8 do
				local way = (feet.Rotation * CFrame.Angles(0, math.rad(40 * i), 0)).LookVector
				Marble.line(feet.Position + way * 3, feet.Position + way * 16, 0.18, 0.8, Marble.Ivory, 0.24)
			end
		end
	end)
end

local function handBack(stage: Stage)
	Props.noChair(stage)
end

return {
	Slumped = slumped,
	Fingers = fingers,
	Up = up,
	Fine = fine,
	["Hand back"] = handBack,
}
