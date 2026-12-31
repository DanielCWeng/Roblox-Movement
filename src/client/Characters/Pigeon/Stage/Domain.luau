--!strict
-- The Park, shot by shot: one crumb, a much bigger one, and somebody else who has it. docs/v3/scenes/pigeon.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Flock = require("../Flock")
local Fx = require("../../../Fx/Fx")
local Loaf = require("../Loaf")
local Look = require("../Look")
local Props = require("./Props")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

------------------------------------------------------------------------------------------------
-- One crumb. Frames of the pose Domain: pecks at 0.25 and 0.43, looks up at 0.7, wings out at 1.1
------------------------------------------------------------------------------------------------

local PECKS, EATEN, NOTICES, OPENS = 0.25, 0.43, 0.7, 1.05

local function oneCrumb(stage: Stage)
	stage:Pose(1, "Domain", { Fade = 0.06 })
	stage:Sound("PeckBoard", PECKS)
	stage:Sound("PeckBoard", EATEN)
	stage:Sound("HeadTurns", NOTICES - 0.05)
	stage:Sound("BigCrumb", 0.85)
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "LookUp", { At = 0.75 })
	end)
	stage:Rim(1, Look.Orange, { Side = 1 })
	stage:Grade(Props.Morning)
	stage:Shake(EATEN, Vector3.new(0, 0.05, 0), 0.1)
	Props.tail(stage, function(t)
		return if t > OPENS then 1 else 0.3,
			if t > OPENS then 24 else -26 + 40 * math.sin(math.clamp(t / 0.6, 0, 1) * math.pi)
	end)
	local crumb = Props.part(stage, "Block", Vector3.new(0.42, 0.3, 0.38), Look.Crumb)
	-- Something is over them, and it gets bigger.
	local shadow = Props.part(stage, "Cylinder", Vector3.new(0.05, 1, 1), Look.Ink)
	shadow.Transparency = 1
	stage:Each(function(t)
		local hop = if t > PECKS then math.min(1, (t - PECKS) / 0.14) else 0
		local at = Vector3.new(0.12 * hop, 0.16 + 1.1 * hop * (1 - hop), -2.3 - 0.35 * hop)
		crumb.CFrame = if t < EATEN
			then stage.Origin * CFrame.new(at) * CFrame.Angles(hop * 6, 0.4, 0)
			else CFrame.new(0, -400, 0)
		local grows = math.clamp((t - NOTICES) / 0.55, 0, 1)
		shadow.Transparency = 1 - 0.42 * grows
		shadow.Size = Vector3.new(0.05, 4 + 34 * grows, 4 + 34 * grows)
		shadow.CFrame = stage.Origin * CFrame.new(0, 0.05, -4) * Build.turn(0, 0, 90)
	end)
	stage:Once(OPENS, function()
		Look.feathers(CFrame.lookAlong(stage.Origin.Position + Vector3.new(0, 3, 0), Vector3.yAxis), 10, 14)
	end)
end

------------------------------------------------------------------------------------------------
-- It was a small one
------------------------------------------------------------------------------------------------

local LANDS = 0.5 -- share of the shot
local THERE = Vector3.new(0, 0, -13)

-- A piece of bread as big as a house: soft inside, crust on one side.
local function bigCrumb(stage: Stage): Model
	local parts = {}
	local random = Random.new(9)
	for i = 1, 15 do
		local size = random:NextNumber(4.4, 7.4)
		local at = random:NextUnitVector() * 3.6
		local turn = CFrame.Angles(random:NextNumber(0, 3), random:NextNumber(0, 3), 0)
		local color = if i % 3 == 0 then Color3.fromRGB(232, 188, 116) else Look.Crumb
		table.insert(
			parts,
			Build.part("Block", Vector3.new(size, size * 0.8, size * 0.9), CFrame.new(at) * turn, color)
		)
	end
	for i = -1, 1 do
		local at = CFrame.new(i * 3.6, 5.4 - math.abs(i) * 0.7, 0.6) * Build.turn(0, i * 14, i * -14)
		table.insert(parts, Build.part("Block", Vector3.new(4.6, 1.5, 9), at, Look.Crust))
	end
	return Props.put(stage, Build.model("BigCrumb", parts))
end

local function aSmallOne(stage: Stage)
	if not stage.Close then
		return
	end
	stage:World("Underfoot")
	local lands = stage.Seconds * LANDS
	stage:Sound("StoneFalls", lands)
	stage:Shake(lands, Vector3.new(0.2, 0.9, 0), 0.45, 6)
	stage:Grade(Props.Morning)
	for index in stage.Cast :: { [number]: Body } do
		stage:Place(index, Props.AWAY)
	end
	local crumb = bigCrumb(stage)
	Air.dust(stage, lands, THERE, 17, { Count = 30, Size = 2, Color = Look.Crumb })
	Air.shock(stage, lands, THERE + Vector3.new(0, 0.4, 0), 30, Look.Pale, 0.4)
	Air.shatter(stage, lands, THERE, 9, { Hang = 0.2, Color = Look.Crumb })
	stage:Each(function(t)
		local u = math.min(1, t / lands)
		local after = math.max(0, t - lands)
		local sinks = 0.8 * math.exp(-after * 9) * math.cos(after * 34)
		local at = THERE + Vector3.new(0, 6.6 + 62 * (1 - u) ^ 1.15 - sinks, 0)
		crumb:PivotTo(stage.Origin * CFrame.new(at) * CFrame.Angles((1 - u) * 0.9, 0.5, (1 - u) * -0.6))
	end)
end

------------------------------------------------------------------------------------------------
-- The park itself: they are in it from now on. Its middle is eight studs ahead of the scene's
------------------------------------------------------------------------------------------------

local function thePark(stage: Stage)
	stage:Sound("ParkOpens")
	stage:Pose(1, "Win", { Fade = 0 })
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "LookUp", { Fade = 0, Speed = 0.6 })
	end)
	Props.feathers(stage, Vector3.new(-8, 6, 18), Vector3.new(1, -1, -2))
	-- Over our heads and on, to where the bread is.
	Props.friends(stage, 26, 2, "Plain", function(i, t)
		local u = (t + 0.25 + (i % 9) * 0.05) / 2.6
		local lane, high = ((i * 0.618) % 1 - 0.5) * 46, 7 + (i % 6) * 4
		local at = Vector3.new(-6 + lane, high + 22 * u * u, 48 - 105 * u - (i % 4) * 6)
		return CFrame.new(at) * CFrame.Angles(0.24, 0, 0.1 * math.sin(i)), Flock.flap(t, i, 20), 0
	end)
end

local TURN_ROUND = 0.78
local ROWS = 8 -- birds in one of them

-- Behind it everybody looks at the bread. And then everybody looks at you.
local function eyes(stage: Stage)
	stage:Pose(1, "Stares", { Fade = 0 })
	stage:Pose(1, "Proud", { At = TURN_ROUND, Fade = 0.08 })
	stage:Face(1, "Smug", TURN_ROUND)
	stage:Sound("EyesOpen", 0.1)
	stage:Sound("HeadTurns", TURN_ROUND)
	stage:Sound("OneCoo", TURN_ROUND + 0.1)
	stage:Rim(1, Look.Orange, { Side = -1 })
	stage:Focus(8, 7, 0.4)
	Props.eachVictim(stage, function(index)
		stage:Place(index, Props.AWAY)
	end)
	Props.tail(stage, function(t)
		return if t > TURN_ROUND then 0.9 else 0.3, if t > TURN_ROUND then 14 else -26
	end)
	Props.friends(stage, ROWS * 4, 2.2, "Fine", function(i, t)
		local row, place = math.floor((i - 1) / ROWS), (i - 1) % ROWS
		local x = (place - (ROWS - 1) / 2) * 3.6 + (row % 2) * 1.8
		local at = Vector3.new(x, Flock.Stands * 2.2 + row * 0.5, 4.6 + row * 3.4)
		-- One after the other, but nearly at once
		local turned = t > TURN_ROUND + (i % 7) * 0.02
		local yaw = if turned then math.atan2(x - 1.8, at.Z + 6.6) else 1.9 + (i % 5) * 0.5
		return CFrame.new(at) * CFrame.Angles(0, yaw, 0), nil, if turned then -0.1 else Flock.nod(t * 2, i)
	end)
end

------------------------------------------------------------------------------------------------
-- You have the bread
------------------------------------------------------------------------------------------------

local FALLS, SEES = 0.42, 0.62
local ALONE = CFrame.new(0, 0, -16) * Props.FACING

local function youHaveIt(stage: Stage)
	local shown = 2
	for index, body in stage.Cast :: { [number]: Body } do
		if index > 2 and body.IsLocal then
			shown = index
		end
	end
	stage:Pose(shown, "LookAround", { Fade = 0 })
	stage:Pose(shown, "LookUp", { At = FALLS, Fade = 0.06 })
	stage:Face(shown, "Shock", SEES)
	stage:Rim(shown, Look.Orange, { Side = 1 })
	stage:Sound("PeckBoard", FALLS)
	stage:Sound("WireLeaves", SEES + 0.1)
	stage:Shake(FALLS, Vector3.new(0, 0.14, 0), 0.16, 2)
	stage:Each(function()
		Props.eachVictim(stage, function(index)
			stage:Place(index, if index == shown then ALONE else Props.AWAY)
		end)
	end)
	local loaf = Props.put(stage, Loaf.build(3))
	stage:After(function(t)
		local body = stage.Cast[shown]
		local head = body and body.Model:FindFirstChild("Head", true) :: BasePart?
		if not head then
			return
		end
		local on = head.Position + Vector3.new(0, 1.5, 0)
		local up = 26 * (1 - math.min(1, t / FALLS))
		local bounce = if t > FALLS then math.abs(math.sin((t - FALLS) * 13)) * 0.9 * math.exp(-(t - FALLS) * 6) else 0
		loaf:PivotTo(CFrame.new(on + Vector3.new(0, up + bounce, 0)) * CFrame.Angles(up * 0.3, 0.5, 0.1))
	end)
	-- They stand behind them in a half circle. They have seen it, too.
	Props.friends(stage, 22, 2, "Fine", function(i, t)
		local turn = math.rad(-84 + (i - 1) * 8)
		local runs = math.max(0, t - SEES - (i % 5) * 0.03)
		local far = 21 + (i % 3) * 3.4 - math.min(12, runs * runs * 22)
		local hop = if runs > 0 then math.abs(math.sin(t * 13 + i)) else 0
		local at = Vector3.new(math.sin(turn) * far, Flock.Stands * 2 + hop * 1.3, -16 - math.cos(turn) * far)
		local yaw = math.atan2(at.X, at.Z + 16)
		if t < SEES then
			yaw += 1.4 + (i % 4) * 0.6
		end
		return CFrame.new(at) * CFrame.Angles(0, yaw, 0), if runs > 0 then Flock.flap(t, i) else nil, -0.1
	end)
end

local function handBack(stage: Stage)
	stage:Once(0.05, function()
		Fx.dust(stage.Origin.Position, 6)
	end)
end

return {
	["One crumb"] = oneCrumb,
	["It was a small one"] = aSmallOne,
	["The park"] = thePark,
	["Two hundred eyes"] = eyes,
	["You have the bread"] = youHaveIt,
	["Hand back"] = handBack,
}
