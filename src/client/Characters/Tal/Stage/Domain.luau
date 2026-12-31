--!strict
-- The Deep Dark Forest, shot by shot: something looks out of his cape, he pinches out the sun, and the trees can't count.

local ClientTypes = require("../../../ClientTypes")
local Digits = require("../../../Model/Digits")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Props = require("./Props")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

------------------------------------------------------------------------------------------------
-- What's in the cape. Frames of the pose OpensCape: it stands open on 32
------------------------------------------------------------------------------------------------

local OPEN = 32 / 60
local INSIDE = { -- eyes, in the dark of the lining
	{ At = Vector3.new(-1.75, 4.15, 0.1), Size = 0.15, From = OPEN + 0.1 },
	{ At = Vector3.new(-1.45, 2.5, 0.2), Size = 0.2, From = OPEN + 0.22 },
	{ At = Vector3.new(-2.05, 3.2, 0.1), Size = 0.11, From = OPEN + 0.4 },
	{ At = Vector3.new(1.6, 3.55, 0.1), Size = 0.18, From = OPEN + 0.3 },
	{ At = Vector3.new(1.35, 1.7, 0.2), Size = 0.12, From = OPEN + 0.45 },
}

local function whatsInTheCape(stage: Stage)
	stage:Pose(1, "OpensCape", { Fade = 0.06 })
	stage:Sound("SceneCloth", OPEN - 0.18)
	stage:Sound("Owl", OPEN + 0.1)
	Props.cape(stage, function(t)
		return Props.out((t - OPEN + 0.14) / 0.2)
	end)
	stage:Rim(1, Look.Ember, { Side = -1 })
	stage:Grade(Props.Evening)
	stage:Shake(OPEN, Vector3.new(0.15, 0, 0), 0.2, 1)
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "LookAround", { At = 0.3 })
	end)
	if stage.Close then
		Props.eyes(stage, INSIDE)
	end
end

------------------------------------------------------------------------------------------------
-- Lights out. He has the sun between two fingers
------------------------------------------------------------------------------------------------

local PINCH = 42 / 60
local FAR, SUN = 70, 9 -- studs behind his hand, and how wide it is there
local DARK = 0.16 -- seconds; the forest is there before they are over

local function lightsOut(stage: Stage)
	local at = math.min(PINCH, stage.Seconds - 0.12)
	stage:Strike(1, "PutsOutTheSun", at, { Fade = 0 })
	stage:Sound("SceneSnap", at)
	Props.cape(stage)
	stage:Grade(Props.Evening)
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "LookUp", { At = 0.1 })
	end)
	stage:Draw(at, DARK, Impacts.dark(0.055), { Of = 1, Part = "Head" })
	Props.forest(stage, function(t)
		return Props.out((t - at - DARK) / 0.5)
	end, function()
		return 0
	end)
	stage:Sound("Trunk", at + DARK + 0.04)
	stage:Sound("Trunk", at + DARK + 0.2)
	stage:Shake(at + DARK + 0.1, Vector3.new(0, 0.3, 0), 0.4, 1)
	if not stage.Close then
		return
	end
	local sun, halo = Props.glow(stage, "Cylinder", Look.Paper), Props.glow(stage, "Cylinder", Look.Ember)
	stage:After(function(t, lens)
		local hand = Props.hand(stage.Cast[1], "Right")
		local size = SUN * (1 - 0.75 * Props.smooth((t - at + 0.22) / 0.2))
		if not hand or t >= at then
			sun.CFrame, halo.CFrame = stage.Origin * Props.AWAY, stage.Origin * Props.AWAY
			return
		end
		local spot = hand + Vector3.new(0, 0.35, 0)
		local way = (spot - lens.Position).Unit
		local face = CFrame.lookAlong(spot + way * FAR, way) * CFrame.Angles(0, math.pi / 2, 0)
		sun.Size, sun.CFrame = Vector3.new(0.2, size, size), face
		halo.Size = Vector3.new(0.2, size * 1.3, size * 1.3)
		halo.CFrame = face + way * 1.5
	end)
end

------------------------------------------------------------------------------------------------
-- Two and two. In these shots the room is the one they are in from now on
------------------------------------------------------------------------------------------------

local function twoAndTwo(stage: Stage)
	stage:Pose(1, "CountsToFive", { Fade = 0, Speed = math.min(2, 2.7 / stage.Seconds) })
	Props.cape(stage, function(t)
		return 0.35 * Props.out((t - 1.55) / 0.2) -- so what?
	end)
	stage:Sound("SceneTheme", 0.1)
	stage:Sound("WrongSum", stage.Seconds * 0.55)
	stage:Rim(1, Look.Moon, { Side = 1, Width = 0.1 })
	Props.embers(stage, Vector3.new(0, 5, -4), Vector3.new(0.4, 0.5, 0), nil, 30)
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "LookAround")
	end)
	Props.forest(stage, function(t)
		return 0.75 + 0.25 * Props.out(t / 0.4)
	end, function(t)
		return Props.smooth((t - 0.5) / (stage.Seconds - 0.9))
	end)
end

-- Whoever is watching stands alone, and what hangs over their head can't be true.
local ALONE = CFrame.new(0, 0, -16) * Props.FACING
local SAYS: { { At: number, Text: string } } = {
	{ At = 0, Text = "100" },
	{ At = 0.42, Text = "2 2" },
	{ At = 0.72, Text = " 5 " },
	{ At = 1.0, Text = "999" },
	{ At = 1.22, Text = " 12" },
	{ At = 1.42, Text = " 0 " },
}
local LOOKS, SEES = 0.35, 1.42
local function countAgain(stage: Stage)
	local shown = 2
	for index, body in stage.Cast :: { [number]: Body } do
		if index > 2 and body.IsLocal then
			shown = index
		end
	end
	stage:Pose(shown, "LookAround", { Fade = 0 })
	stage:Pose(shown, "LookUp", { At = LOOKS, Fade = 0.16 })
	stage:Face(shown, "Shock", SEES)
	stage:Rim(shown, Look.Moon, { Side = 1 })
	stage:Each(function()
		Props.eachVictim(stage, function(index)
			stage:Place(index, if index == shown then ALONE else Props.AWAY)
		end)
	end)
	Props.embers(stage, Vector3.new(0, 5, -18), Vector3.new(0.4, 0.4, 0))
	Props.forest(stage, function()
		return 1
	end, function(t)
		return if t < SEES + 0.1 then 0.3 else 1
	end)
	local digits = Digits.new(3, 1.25, Look.Ember, stage.Folder)
	stage.Maid:Add(digits.Model)
	for i, says in SAYS do
		if i > 1 then
			stage:Sound("ScenePiece", says.At)
		end
	end
	stage:Sound("WrongSum", SEES)
	stage:Each(function(t)
		local text, since = SAYS[1].Text, t
		for _, says in SAYS do
			if t >= says.At then
				text, since = says.Text, t - says.At
			end
		end
		local jumps = 0.35 * math.exp(-since * 14)
		digits:Show(text, stage.Origin * ALONE * CFrame.new(0, 6.35 + jumps, 0) * CFrame.Angles(math.rad(8), 0, 0))
	end)
end

local function handBack(stage: Stage)
	stage:Once(0.05, function()
		Look.puff(stage.Origin.Position + Vector3.new(0, 2.5, 0), 5)
		Fx.dust(stage.Origin.Position, 4)
	end)
end

return {
	["What's in the cape"] = whatsInTheCape,
	["Lights out"] = lightsOut,
	["Two and two"] = twoAndTwo,
	["Count again"] = countAgain,
	["Hand back"] = handBack,
}
