--!strict
--[[
	Twenty in a Row, for those who stand opposite him: with every fifth stroke the slate can be seen in the air beside his head for
	a moment, and whoever wipes it sees it go. His own slate, all the time: Screens/Shared/Slate.
]]

local ClientTypes = require("../../../ClientTypes")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")

type Cue = ClientTypes.Cue

local GATE = 5
local STROKE, WIDE, APART = Vector3.new(0.05, 0.85, 0.08), 0.26, 1.75 -- studs: one stroke, between two, between two gates
local BESIDE = Vector3.new(0, 3.9, 0) -- above the middle of his body
local LEANS = { 0.05, -0.04, 0.07, -0.06 } -- nobody draws them all alike
local COUNTS, WIPES = 54, 30 -- frames
local EACH = 3 -- frames between two strokes of the newest gate

local random = Random.new()

-- Seen from the front: the gates in one row, the middle over his head.
local function boardOf(cue: Cue): CFrame
	local at = cue.Body.Root.Position + BESIDE
	local eye = workspace.CurrentCamera.CFrame.Position
	return Ink.facing(at, Vector3.yAxis:Cross((eye - at) * Vector3.new(1, 0, 1)), eye)
end

type Stroke = { Part: BasePart, At: CFrame, Long: number, Born: number }

local function strokesFor(count: number, draws: boolean): { Stroke }
	local list: { Stroke } = {}
	local gates = math.max(1, count // GATE)
	for gate = 1, gates do
		local middle = (gate - (gates + 1) / 2) * APART
		for i = 1, GATE do
			local isAcross = i == GATE
			table.insert(list, {
				Part = Pool.take("Block", STROKE, Pool.Away, { Color = Look.White, Material = Enum.Material.Neon }),
				At = if isAcross
					then CFrame.new(0.03, 0, middle) * CFrame.Angles(math.rad(62), 0, 0)
					else CFrame.new(0, 0, middle + (i - 2.5) * WIDE) * CFrame.Angles(LEANS[i], 0, 0),
				Long = if isAcross then 1.3 else STROKE.Y,
				Born = if draws and gate == gates then i * EACH else 0,
			})
		end
	end
	return list
end

local function giveBack(list: { Stroke })
	for _, stroke in list do
		Pool.give(stroke.Part)
	end
end

local function runCounts(cue: Cue)
	local count: number = cue.Data.Strokes or GATE
	local list = strokesFor(count, true)
	Sounds.play("ChalkCounts", cue.Body.Root, { Character = "Fischer", Pitch = 0.9 + 0.02 * count })
	cue.Maid:Add(Hands.draw(cue.Body, COUNTS, function(frame)
		local board = boardOf(cue)
		local gone = Look.smooth(Look.share(frame, COUNTS - 12, COUNTS))
		for _, stroke in list do
			local own = Look.share(frame, stroke.Born, stroke.Born + 3)
			stroke.Part.Size = Vector3.new(STROKE.X, math.max(0.05, stroke.Long * own), STROKE.Z)
			stroke.Part.CFrame = if own <= 0 then Pool.Away else board * stroke.At
			stroke.Part.Transparency = gone
		end
	end, function()
		giveBack(list)
	end))
end

-- A sleeve across the slate: the strokes are drawn out sideways, and chalk comes down.
local function runWiped(cue: Cue)
	local count: number = cue.Data.Strokes or GATE
	local list = strokesFor(count, false)
	local board = boardOf(cue)
	Sounds.play("ChalkWiped", cue.Body.Root, { Character = "Fischer" })
	for _ = 1, math.ceil(math.min(count, 14) * cue.Detail) do
		Paper.throw({
			At = board * Vector3.new(0.1, random:NextNumber(-0.4, 0.4), random:NextNumber(-1.6, 1.6)),
			Velocity = board:VectorToWorldSpace(Vector3.new(random:NextNumber(-1, 3), 2, random:NextNumber(2, 8))),
			Size = Vector3.one * random:NextNumber(0.07, 0.16),
			Color = Look.White,
			Flutter = 1,
			Rest = 0.3,
		})
	end
	cue.Maid:Add(Hands.draw(cue.Body, WIPES, function(frame)
		local share = Look.smooth(frame / WIPES)
		for _, stroke in list do
			stroke.Part.Size = Vector3.new(STROKE.X, stroke.Long * (1 - 0.5 * share), STROKE.Z + 0.9 * share)
			stroke.Part.CFrame = board * CFrame.new(0, 0, 1.6 * share) * stroke.At
			stroke.Part.Transparency = 0.25 + 0.75 * share
		end
	end, function()
		giveBack(list)
	end))
end

return { RunCounts = runCounts, RunWiped = runWiped }
