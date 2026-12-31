--!strict
-- You Took Everything, shot by shot: he kneels and gives away his queen, she isn't the only one who has come, and he shuts his hand.

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local THEM = Vector3.new(0, 0, -6)
local THEY = CFrame.new(THEM) * Props.FACING

-- She stands on somebody's open hand.
local function onHand(stage: Stage, model: Model, index: number, side: string, up: number)
	local hand = Props.hand(stage.Cast[index], side)
	if hand then
		model:PivotTo(stage.Origin.Rotation + hand + Vector3.new(0, up, 0))
	end
end

------------------------------------------------------------------------------------------------
-- Please, take it. Frames of the pose PleaseTakeIt: he is down on 34
------------------------------------------------------------------------------------------------

local TAKES = 0.72 -- share of the shot
local function pleaseTakeIt(stage: Stage)
	local takes = TAKES * stage.Seconds
	stage:Pose(1, "PleaseTakeIt", { Fade = 0, Speed = 1.6 / stage.Seconds })
	stage:Pose(2, "LookAround", { Fade = 0 })
	stage:Pose(2, "NoseToNose", { At = takes - 0.35, Fade = 0.2 })
	stage:Face(2, "Shock", 0.4 * stage.Seconds)
	stage:Face(2, "Grin", takes)
	Props.cape(stage)
	stage:Sound("Please", 0.3 * stage.Seconds)
	stage:Sound("ScenePiece", takes)
	stage:Rim(1, Look.Ember, { Side = -1 })
	stage:Grade(Props.Evening)
	local queen = Props.piece(stage, "Queen", 1.5)
	stage:After(function(t)
		local from, to = Props.hand(stage.Cast[1], "Right"), Props.hand(stage.Cast[2], "Right")
		if t < takes or not (from and to) then
			onHand(stage, queen, 1, "Right", 0.2)
		else
			local u = Props.smooth((t - takes) / 0.16)
			local arc = Vector3.new(0, math.sin(u * math.pi) * 0.5 + 0.2, 0)
			queen:PivotTo(stage.Origin.Rotation + from:Lerp(to, u) + arc)
		end
	end)
	stage:Once(0.45 * stage.Seconds, function()
		local hand = Props.hand(stage.Cast[1], "Right")
		if hand then
			Look.glint(hand + Vector3.new(0, 1.4, 0), 1.6, 0.35, Look.Paper)
		end
	end)
	Props.embers(stage, Vector3.new(0, 4, -3), Vector3.new(0, 0.5, 0))
end

------------------------------------------------------------------------------------------------
-- They came along. They were given away too
------------------------------------------------------------------------------------------------

local CAME: { { Kind: string, X: number, Z: number, Tall: number, Comes: number } } = { -- Comes: share of the shot
	{ Kind = "Bishop", X = -4.4, Z = -13, Tall = 11, Comes = 0.3 },
	{ Kind = "Knight", X = 4.6, Z = -12.5, Tall = 10.5, Comes = 0.42 },
	{ Kind = "Rook", X = 0.4, Z = -17, Tall = 13, Comes = 0.56 },
}
local function theyCameAlong(stage: Stage)
	local seconds = stage.Seconds
	stage:Pose(2, "LookAround", { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "LookUp", { At = 0.62 * seconds, Fade = 0.14 })
	stage:Face(2, "Grin")
	stage:Face(2, "Shock", 0.62 * seconds)
	stage:Rim(2, Look.Ember, { Side = 1, At = 0.3 * seconds })
	stage:Swell(0.2 * seconds, seconds - 0.08)
	if stage.Close then
		stage:World("Show")
	end
	local queen = Props.piece(stage, "Queen", 1.5)
	stage:After(function()
		onHand(stage, queen, 2, "Right", 0.2)
	end)
	local eyes: { Props.Pair } = {}
	for _, plan in CAME do
		local at, x, z, tall = plan.Comes * seconds, plan.X, plan.Z, plan.Tall
		local model = Props.piece(stage, plan.Kind, tall)
		stage:Sound("Trunk", at)
		stage:Shake(at, Vector3.new(0, 0.14, 0), 0.2, 1)
		stage:Each(function(t)
			local up = Props.out((t - at + 0.12) / 0.3)
			local place = CFrame.new(x, -tall * (1 - up) - 0.05, z) * CFrame.Angles(0, math.pi, 0)
			model:PivotTo(stage.Origin * (if up > 0 then place else Props.AWAY))
		end)
		table.insert(eyes, { At = Vector3.new(x, tall * 0.8, z + 1.9), Size = 0.34, From = at + 0.16 })
	end
	if stage.Close then
		Props.eyes(stage, eyes)
	end
end

------------------------------------------------------------------------------------------------
-- Taken. Frames of the pose TurnsAway: his hand shuts on 21, and that is the mark Hit
------------------------------------------------------------------------------------------------

local SHUTS = 21 / 60
local ONTO: { { Kind: string, X: number, Z: number, Tall: number } } = {
	{ Kind = "Bishop", X = -2.5, Z = -7.4, Tall = 5.4 },
	{ Kind = "Knight", X = 2.7, Z = -7, Tall = 5 },
	{ Kind = "Rook", X = 0.2, Z = -9.2, Tall = 6 },
	{ Kind = "Queen", X = 0.4, Z = -4.2, Tall = 6.4 },
}
local LAST = 0.2 -- seconds before it shuts: they are in the picture

local function taken(stage: Stage)
	stage:Impact(SHUTS, Impacts.taken({ Of = 2, Part = "UpperTorso" }))
	stage:Slow(SHUTS + 0.02, 0.2, 0.25)
	stage:Strike(1, "TurnsAway", SHUTS, { Fade = 0 })
	stage:Pose(2, "LookUp", { Fade = 0 })
	stage:Pose(2, "GuardBreak", { At = SHUTS, Fade = 0, Speed = 0.7 })
	stage:Face(2, "Shock")
	stage:Sound("Snap", SHUTS - 0.02)
	stage:Blow("SceneBlow", SHUTS)
	Props.cape(stage, nil, function(t)
		return Vector3.new(0, 4, 42) * math.exp(-math.max(0, t - SHUTS) * 3) * (if t > SHUTS then 1 else 0)
	end)
	stage:Shake(SHUTS, Vector3.new(0, 0.7, 0), 0.5, 4)
	stage:Rim(1, Look.Ember, { Side = -1, Width = 0.09 })
	stage:Grade(Props.Evening)
	Air.dust(stage, SHUTS, THEM, 10, { Count = 26 })
	Air.shock(stage, SHUTS, THEM + Vector3.new(0, 0.3, 0), 22, Look.Ember, 0.4)
	Air.shatter(stage, SHUTS, THEM, 4.6, { Hang = 0.35 })
	Props.embers(stage, Vector3.new(0, 5, -5), Vector3.new(0, 4, 0), SHUTS, 34)
	for i, plan in ONTO do
		local x, z, tall = plan.X, plan.Z, plan.Tall
		local model = Props.piece(stage, plan.Kind, tall)
		local lean = CFrame.Angles(0, i * 1.9, 0) * CFrame.Angles(0.14, 0, 0)
		stage:Each(function(t)
			local down = math.clamp((t - SHUTS + LAST) / LAST, 0, 1)
			local rises = 0.7 * math.exp(-math.max(0, t - SHUTS) * 8) * math.sin(math.max(0, t - SHUTS) * 24)
			local place = CFrame.new(x, 26 * (1 - down * down) + math.max(0, rises) - 0.3, z) * lean
			model:PivotTo(stage.Origin * (if down > 0 then place else Props.AWAY))
		end)
	end
	stage:Once(SHUTS, function()
		local spot = (stage.Origin * CFrame.new(THEM)).Position
		Look.puff(spot + Vector3.new(0, 3, 0), 8, 0.7)
		Fx.crack(spot, 9)
	end)
	stage:Each(function(t)
		local flat = Props.out((t - SHUTS) / 0.25)
		stage:Place(2, THEY * CFrame.new(0, -1.1 * flat, 0))
	end)
end

return { ["Please, take it"] = pleaseTakeIt, ["They came along"] = theyCameAlong, ["Taken"] = taken }
