--!strict
-- Twelve and a Half, shot by shot: thirteen kings in a row, one breath, and the last one only half.

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")
local Props = require("./Props")
local Shelf = require("../../../Scenes/Shelf")

type Stage = ClientTypes.Stage
type Row = { Folder: Folder, Kings: { Paper } }
type Paper = { Low: { Bit }, High: { Bit }, At: CFrame }
type Bit = { Part: BasePart, From: CFrame }

local RED, BRASS, PAPER = Look.Red, Look.Brass, Look.Paper
local KINGS, TALL = 13, 5.8
local FIRST, APART = -9, 2.1 -- studs: where the row begins, and from one to the next
local ROW, LANE = -1.7, 0.9 -- x of the kings, x of her
local CUT = 0.53 -- of their height
local WALL = -14 -- where they stand before she starts

local function kingAt(i: number): number
	return FIRST - (i - 1) * APART
end

-- Each king in two halves, that can go their own ways.
local function makeRow(maid: ClientTypes.Maid, rest: (number) -> ()): Row
	local folder = Instance.new("Folder")
	maid:Add(folder)
	local list: { Paper } = {}
	for i = 1, KINGS do
		local model =
			Pieces.piece("King", TALL, { Color = PAPER, Trim = if i == KINGS then RED else BRASS, Detail = 0.4 })
		local king: Paper = { Low = {}, High = {}, At = CFrame.new(ROW, 0, kingAt(i)) }
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				part.Anchored = true
				local half = if part.Position.Y > CUT * TALL then king.High else king.Low
				table.insert(half, { Part = part, From = part.CFrame })
			end
		end
		model.Parent = folder
		list[i] = king
		rest(#king.Low + #king.High)
	end
	return { Folder = folder, Kings = list }
end

-- Kept for the whole scene.
local function row(stage: Stage): { Paper }
	if not stage.Memory.Row then
		local made: Row = Shelf.thing("Row", makeRow, stage.SceneMaid)
		made.Folder.Parent = stage.Folder.Parent
		stage.Memory.Row = made.Kings
	end
	return stage.Memory.Row
end

local function put(stage: Stage, bits: { Bit }, at: CFrame)
	for _, bit in bits do
		bit.Part.CFrame = stage.Origin * at * bit.From
	end
end

local function hide(stage: Stage, kings: { Paper })
	for _, king in kings do
		put(stage, king.Low, Props.AWAY)
		put(stage, king.High, Props.AWAY)
	end
end

local function thirteen(stage: Stage)
	stage:Pose(1, "FacesThem", { Speed = 84 / 60 / stage.Seconds })
	stage:Sound("Gather", 0.2)
	if not stage.Close then
		return
	end
	stage:World("Olympiad")
	stage:Rim(1, BRASS, { Side = -1 })
	stage:Focus(5, 4, 0.45)
	Props.wind(stage, 1, Vector3.new(2, 0, 5))
	Air.motes(
		stage,
		Vector3.new(-3, 6, -8),
		Vector3.new(18, 11, 30),
		{ Count = 56, Size = 0.07, Color = PAPER, Glow = true, Wind = Vector3.new(0.5, 0.2, 0) }
	)
	local own = stage.Cast[1]
	if own then
		Costume.Calm(own)
	end
	local kings = row(stage)
	stage.Maid:Add(function()
		hide(stage, kings)
	end)
	stage:Each(function()
		for i, king in kings do
			-- Side by side in her way, like a wall. When she runs she takes them from its end.
			local aside = i - (KINGS + 1) / 2
			local at = CFrame.new(aside * 2.35, 0, WALL + math.abs(aside) * 0.35)
			put(stage, king.Low, at)
			put(stage, king.High, at)
		end
	end)
end

local STARTS, STOPS = 0.06, 0.95
local BEGIN = -3

local function reaches(z: number): number
	return STARTS + (STOPS - STARTS) * (BEGIN - z) / (BEGIN - kingAt(KINGS))
end

-- Twelve of them come apart behind her. In the thirteenth the blade stays.
local function andAHalf(stage: Stage)
	stage:Sound("TwelveCuts", STARTS + 0.12)
	stage:Sound("HalfCut", STOPS)
	if not stage.Close then
		stage:Pose(1, "HalfPoint")
		return
	end
	stage:World("Olympiad")
	stage:Impact(STOPS + 0.02, Impacts.half({ Of = 1, Part = "RightHand" }, 4))
	stage:Pose(1, "DownTheRow", { Speed = 1.25, Fade = 0 })
	stage:Pose(1, "HalfPoint", { At = STOPS - 0.16, Fade = 0.04 })
	stage:Smear(1, "RightHand", STARTS + 0.06, STOPS - 0.1, RED)
	stage:Smear(1, "LeftHand", STARTS + 0.06, STOPS - 0.1, PAPER)
	stage:Whip(STARTS, STOPS - STARTS - 0.1, 0)
	stage:Rim(1, RED, { Side = 1 })
	stage:Shake(STOPS, Vector3.new(0.25, 0.1, 0), 0.25, 3)
	local own = stage.Cast[1]
	if own then
		Costume.Calm(own)
	end
	local function zAt(t: number): number
		local u = math.clamp((t - STARTS) / (STOPS - STARTS), 0, 1)
		return BEGIN + (kingAt(KINGS) - BEGIN) * u
	end
	Props.wind(stage, 1, function(t)
		return Vector3.new(1, 0, if t < STOPS then 64 else 5 + 50 * math.exp(-(t - STOPS) * 7))
	end)
	local kings = row(stage)
	stage.Maid:Add(function()
		hide(stage, kings)
	end)
	stage:Each(function(t)
		stage:Place(1, CFrame.new(LANE, 0, zAt(t)))
		for i, king in kings do
			put(stage, king.Low, king.At)
			local since = t - reaches(kingAt(i))
			if since < 0 or i == KINGS then
				put(stage, king.High, king.At)
				continue
			end
			-- Off along the cut, over, and down on the far side.
			local side = -1 - (i % 3) * 0.4
			local lift = 5 * since - 22 * since * since
			local flies = CFrame.new(side * 7 * since, math.max(lift, -CUT * TALL + 0.6), -3 * since)
			local pivot = CFrame.new(0, CUT * TALL, 0)
			put(
				stage,
				king.High,
				king.At * flies * pivot * CFrame.Angles(-since * 1.5, 0, math.min(since * 4.4, 2)) * pivot:Inverse()
			)
		end
	end)
	-- Every cut leaves its line.
	for i = 1, KINGS do
		local line = Props.cord(stage, if i == KINGS then 0.16 else 0.09, if i == KINGS then BRASS else RED)
		local at = Vector3.new(ROW, CUT * TALL, kingAt(i))
		stage:Each(function(t)
			local since = t - reaches(kingAt(i))
			if since < 0 or (i < KINGS and since > 0.3) then
				line.Hide()
				return
			end
			local half = Vector3.new(3.4 * Props.out(since / 0.07), 0.15 * (i % 2), 0)
			line.Place(stage.Origin * (at - half), stage.Origin * (at + half), 0)
		end)
	end
end

local SHINES = 0.3

-- Back in the street: the scarf is longer, and there is thread all round her.
local function gold(stage: Stage)
	stage:Pose(1, "Awaken", { Fade = 0, Speed = 1.05 })
	stage:Sound("ScarfFlies", 0.12)
	stage:Sound("Gold", SHINES)
	Air.shock(stage, SHINES, Vector3.new(0, 0.3, 0), 22, BRASS, 0.45)
	Air.dust(stage, SHINES, Vector3.zero, 7, { Count = 18 })
	stage:Shake(SHINES, Vector3.new(0, 0.2, 0), 0.3, 3)
	stage:Once(SHINES, function()
		Fx.squares(CFrame.lookAlong(stage.Origin.Position + Vector3.new(0, 2, 0), Vector3.yAxis), 16, 18, BRASS)
	end)
	for i = 1, 7 do
		local line = Props.cord(stage, 0.12, if i % 3 == 0 then BRASS else RED)
		stage:Each(function(t)
			local since = t - SHINES + i * 0.02
			if since < 0 then
				line.Hide()
				return
			end
			-- Out of the ground round her feet, up past her, and tight.
			local turn = i / 8 * math.pi -- behind her: nothing in front of her face
			local way = Vector3.new(math.cos(turn), 0, math.sin(turn))
			local foot = way * 3.2
			local out = Props.out(since / 0.2)
			line.Place(stage.Origin * foot, stage.Origin * foot:Lerp(-way * 1.2 + Vector3.new(0, 26, 1), out), 0)
		end)
	end
	local own = stage.Cast[1]
	if not (stage.Close and own) then
		return
	end
	Costume.Calm(own)
	stage:Rim(1, BRASS, { Side = 1, Width = 0.1 })
	stage:Grade(Props.Dusk)
	Props.wind(stage, 1, function(t)
		return if t < SHINES
			then Vector3.new(0, 0, 4)
			else Vector3.new(16 * math.exp(-(t - SHINES) * 2) + 7, 12 * math.exp(-(t - SHINES) * 3), 8)
	end)
	Props.sparks(stage, Vector3.new(0, 4, 0), Vector3.new(0, 7, 0), BRASS, SHINES)
	local awake = false
	stage:Each(function(t)
		if t >= SHINES and not awake then
			awake = true
			Costume.Awaken(own)
		end
	end)
end

return {
	Shots = { Thirteen = thirteen, ["And a half"] = andAHalf, Gold = gold },
	Ahead = { Things = { Row = makeRow }, Sets = { "Olympiad" } },
}
