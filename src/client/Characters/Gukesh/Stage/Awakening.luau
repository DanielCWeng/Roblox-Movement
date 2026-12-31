--!strict
-- I'll Bring It Back, shot by shot: a boy in the last row, the shadow he grows into, and two eyes that open. No names, no year.

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local GOLD, PAPER = Look.Gold, Look.Paper
local WARM = Color3.fromRGB(255, 220, 160)
local SKIN, HAIR = Build.rgb(Costume.Skin), Color3.fromRGB(32, 27, 32)
local SHIRT, SHORTS = Color3.fromRGB(70, 104, 206), Color3.fromRGB(52, 44, 66)

-- Seven years old, from behind; his feet are the pivot, he looks along -z.
local function boy(stage: Stage): Model
	local parts: { BasePart } = {}
	local function add(size: Vector3, at: CFrame, color: Color3)
		table.insert(parts, Build.part("Block", size, at, color, {}))
	end
	for side = -1, 1, 2 do
		add(Vector3.new(0.42, 0.5, 0.42), CFrame.new(side * 0.26, 0.55, 0), SKIN)
		add(Vector3.new(0.46, 0.2, 0.66), CFrame.new(side * 0.26, 0.1, -0.08), Look.Paper)
		add(Vector3.new(0.5, 0.56, 0.52), CFrame.new(side * 0.26, 1.02, 0), SHORTS)
		add(Vector3.new(0.34, 0.5, 0.42), CFrame.new(side * 0.68, 1.95, 0), SHIRT)
		add(Vector3.new(0.28, 0.6, 0.3), CFrame.new(side * 0.66, 1.46, -0.06), SKIN)
		add(Vector3.new(0.1, 0.26, 0.2), CFrame.new(side * 0.5, 2.78, 0), SKIN)
	end
	add(Vector3.new(1.06, 1.06, 0.6), CFrame.new(0, 1.76, 0), SHIRT)
	add(Vector3.new(0.92, 0.9, 0.88), CFrame.new(0, 2.76, 0), SKIN)
	add(Vector3.new(1, 0.52, 0.98), CFrame.new(0, 3.06, 0.04), HAIR)
	add(Vector3.new(0.98, 0.5, 0.3), CFrame.new(0, 2.76, 0.36), HAIR)
	local model = Build.model("Boy", parts)
	model.WorldPivot = CFrame.identity
	model.Parent = stage.Folder
	stage.Maid:Add(model)
	return model
end

local function alone(stage: Stage)
	stage:Each(function()
		for index in stage.Cast :: { [number]: any } do
			stage:Place(index, Props.AWAY)
		end
	end)
end

local function theLastRow(stage: Stage)
	stage:Sound("HallMurmurs")
	if not stage.Close then
		return
	end
	stage:World("LastRow")
	alone(stage)
	stage:Focus(5, 5, 0.4)
	Air.motes(
		stage,
		Vector3.new(0, 5, -10),
		Vector3.new(20, 9, 26),
		{ Count = 40, Size = 0.07, Color = WARM, Glow = true }
	)
	local child = boy(stage)
	stage:Each(function(t)
		-- Up on his toes, to see it.
		local up = Props.smooth((t - 0.5) / 0.3)
		child:PivotTo(stage.Origin * CFrame.new(-1, 0.16 * up, 1.6) * CFrame.Angles(-0.05 * up, 0, 0))
	end)
end

-- What is on the wall, in shares of its height: x, y of the middle, width, height. The boy's shape turns into the man's.
local BOY = {
	{ -0.08, 0.17, 0.13, 0.34 },
	{ 0.08, 0.17, 0.13, 0.34 },
	{ 0, 0.52, 0.33, 0.36 },
	{ -0.21, 0.5, 0.1, 0.32 },
	{ 0.21, 0.5, 0.1, 0.32 },
	{ 0, 0.85, 0.29, 0.28 },
}
local MAN = {
	{ -0.075, 0.18, 0.13, 0.36 },
	{ 0.075, 0.18, 0.13, 0.36 },
	{ 0, 0.51, 0.37, 0.52 },
	{ -0.22, 0.62, 0.12, 0.34 },
	{ 0.22, 0.62, 0.12, 0.34 },
	{ 0, 0.895, 0.21, 0.21 },
}
local GROWS, GROWN = 0.25, 1.05
local WALL = -11.3
local SHADOW = Color3.fromRGB(70, 46, 54)

local function theSameShadow(stage: Stage)
	stage:Sound("Inhale", 0.1)
	if not stage.Close then
		return
	end
	stage:World("Shadow")
	alone(stage)
	stage:Sound("HandLaid", GROWN)
	Air.motes(
		stage,
		Vector3.new(0, 5, -6),
		Vector3.new(20, 11, 12),
		{ Count = 36, Size = 0.08, Color = PAPER, Glow = true }
	)
	boy(stage):PivotTo(stage.Origin * CFrame.new(-1.5, 0, -7.5))
	for i, small in BOY do
		local big = MAN[i]
		local part = Build.part(
			"Block",
			Vector3.one * 0.05,
			stage.Origin * Props.AWAY,
			SHADOW,
			{ Anchored = true, Shadow = false }
		)
		part.Parent = stage.Folder
		stage.Maid:Add(part)
		stage:Each(function(t)
			local u = Props.smooth((t - GROWS) / (GROWN - GROWS))
			local tall = 3.8 + 5.4 * u
			local function between(n: number): number
				return (small[n] + (big[n] - small[n]) * u) * tall
			end
			part.Size = Vector3.new(between(3), between(4), 0.06)
			part.CFrame = stage.Origin * CFrame.new(0.4 + 1.6 * u + between(1), between(2), WALL + i * 0.012)
		end)
	end
end

local OPENS, SHINES = 32 / 60, 50 / 60 -- in the pose Awaken
local WAYS, FAR = 8, 13

local function eyesOpen(stage: Stage)
	stage:Pose(1, "Awaken", { Fade = 0 })
	stage:Sound("EyesOpen", OPENS)
	stage:Sound("LinesAll", SHINES)
	Air.shock(stage, SHINES, Vector3.new(0, 0.3, 0), 20, GOLD, 0.45)
	Air.dust(stage, SHINES, Vector3.zero, 7, { Count = 18 })
	stage:Shake(SHINES, Vector3.new(0, 0.2, 0), 0.3, 3)
	-- One line for every way a king can go, and a square standing up at the end of it.
	for i = 1, WAYS do
		local turn = (i - 0.5) / WAYS * math.pi * 2
		local way = Vector3.new(math.sin(turn), 0, math.cos(turn))
		local begins = SHINES + i * 0.02
		Props.line(
			stage,
			way * 1.8 + Vector3.new(0, 0.1, 0),
			way * FAR + Vector3.new(0, 0.1, 0),
			0.6,
			begins,
			0.18,
			nil,
			if i % 2 == 0 then GOLD else Look.Ghost
		)
		if math.abs(way.Z) < 0.5 then -- nothing before this lens, nor before the player's own camera behind him
			stage:Once(begins + 0.16, function()
				Look.box((stage.Origin * CFrame.new(way * FAR)).Position, 4.4, 9, 0.7)
			end)
		end
	end
	stage:Once(SHINES, function()
		Fx.squares(CFrame.lookAlong(stage.Origin.Position + Vector3.new(0, 2, 0), Vector3.yAxis), 14, 16, GOLD)
	end)
	local own = stage.Cast[1]
	if not (stage.Close and own) then
		return
	end
	Costume.Calm(own)
	stage:Rim(1, GOLD, { Side = 1, Width = 0.1 })
	stage:Grade(Props.Dusk)
	Props.sparks(stage, Vector3.new(0, 4, 0), Vector3.new(0, 4, 0), GOLD, SHINES)
	local awake = false
	stage:Each(function(t)
		if t >= SHINES and not awake then
			awake = true
			Costume.Awaken(own)
		end
	end)
end

return { ["The last row"] = theLastRow, ["The same shadow"] = theSameShadow, ["Eyes open"] = eyesOpen }
