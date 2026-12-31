--!strict
-- We Are Live, shot by shot: one clap for the two of them, a red lamp, and somebody who hadn't planned to be on. docs/v3/scenes/botez.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Props = require("./Props")
local Sets = require("../World/Sets")

type Stage = ClientTypes.Stage

local PINK, TEAL, PAPER = Look.Pink, Look.Teal, Look.Paper
local HERS = Props.HERS
local CASE = Color3.fromRGB(34, 24, 50)
local OFF = Color3.fromRGB(74, 22, 34)

------------------------------------------------------------------------------------------------
-- One clap. Frames of the pose Domain: a look at each other, both arms wide, together at 69
------------------------------------------------------------------------------------------------

local CLAP = 69 / 60

local function oneClap(stage: Stage)
	Props.join(stage)
	Props.sideBySide(stage)
	Props.bothPose(stage, "Domain", { Fade = 0.06 })
	stage:Sound("Rises", 0.25)
	stage:Sound("BigClap", CLAP - 0.02)
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "LookAround", { At = 0.5 })
	end)
	Props.rims(stage)
	Props.wind(stage, function(t)
		return Vector3.new(0, 0, if t < CLAP then 3 + t * 6 else 40)
	end)
	stage:Grade(Props.Evening)
	stage:Shake(CLAP, Vector3.new(0, 0.2, 0), 0.2, 3)
	Props.sparks(stage, Vector3.new(1.3, 4, 0), Vector3.new(0, 1.2, 0), PINK)
	-- The rings come in while the hands go apart, and go out from between them.
	Props.ring(stage, CLAP, Vector3.new(1.3, 0.1, 0), 1.6, 16, 2.4, 0.3)
	Air.shock(stage, CLAP, Vector3.new(1.3, 4.3, -2), 12, PAPER, 0.2, CFrame.Angles(math.pi / 2, 0, 0))
	stage:Draw(CLAP, 0.12, Marks.lines(PAPER, { Inner = 0.6, Wide = 0.06, Count = 40 }))
end

------------------------------------------------------------------------------------------------
-- On air: dark, a flicker, on
------------------------------------------------------------------------------------------------

local SIGN = CFrame.new(0, 13.4, -20) * Props.FACING
local LIT = { { 0.3, 0.36 }, { 0.44, 0.48 }, { 0.58, 99 } }

local function onAir(stage: Stage)
	if not stage.Close then
		return
	end
	stage:Sound("OnAirLamp", LIT[1][1])
	stage:Sound("LightsOn", LIT[3][1])
	local at = stage.Origin * SIGN
	local folder = Instance.new("Folder")
	folder.Name = "OnAir"
	folder.Parent = stage.Folder
	stage.Maid:Add(folder)
	local function beam(size: Vector3, offset: CFrame)
		Build.part("Block", size, at * offset, CASE, { Anchored = true, Shadow = false }).Parent = folder
	end
	-- What it hangs from, and a wall behind it, so that nothing else is in the picture.
	beam(Vector3.new(60, 40, 1), CFrame.new(0, 0, 6))
	beam(Vector3.new(60, 0.8, 0.8), CFrame.new(0, 5.4, 0.4))
	beam(Vector3.new(60, 0.8, 0.8), CFrame.new(0, 7.4, 0.4))
	for i = -7, 7 do
		beam(
			Vector3.new(0.4, 2.8, 0.4),
			CFrame.new(i * 4, 6.4, 0.4) * CFrame.Angles(0, 0, math.rad(if i % 2 == 0 then 42 else -42))
		)
	end
	for x = -1, 1, 2 do
		beam(Vector3.new(0.3, 3.4, 0.3), CFrame.new(x * 3.6, 3.6, 0.2))
	end
	local lamp = Sets.sign(folder, at, 1)
	local on = lamp.Color
	stage:Each(function(t)
		local lit = false
		for _, span in LIT do
			lit = lit or (t >= span[1] and t < span[2])
		end
		lamp.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
		lamp.Color = if lit then on else OFF
	end)
	stage:Shake(LIT[3][1], Vector3.new(0, 0.12, 0), 0.2, 2)
	Air.motes(stage, Vector3.new(0, 13, -16), Vector3.new(16, 9, 6), {
		Count = 30,
		Size = 0.07,
		Color = PAPER,
		Glow = true,
		Wind = Vector3.new(0.4, -0.3, 0),
	})
	Props.eachVictim(stage, function(index)
		stage:Place(index, Props.AWAY)
	end)
end

------------------------------------------------------------------------------------------------
-- The set. It is the one they are in from now on
------------------------------------------------------------------------------------------------

local WALKS, STOPS = 7, 1.35 -- studs, seconds

local function theSet(stage: Stage)
	Props.join(stage)
	stage:Sound("OnAir", 0.1)
	stage:Sound("Cheer", 0.7)
	for _, index in { 1, HERS } do
		stage:Pose(index, "Walk", { Fade = 0, From = if index == HERS then 0.3 else 0 })
		stage:Pose(index, "HiChat", { At = STOPS, Fade = 0.2, Mirror = index == HERS })
	end
	Props.rims(stage, 0.12)
	stage:Grade({ Contrast = 0.12, Saturation = 0.06 })
	Props.wind(stage, function(t)
		return Vector3.new(1, 0, if t < STOPS then 9 else 3)
	end)
	stage:Each(function(t)
		local z = 8 + WALKS * (1 - math.min(1, t / STOPS))
		if stage.Close then
			stage:Place(1, CFrame.new(-1.3, 0, z))
			stage:Place(HERS, CFrame.new(1.7, 0, z + 2)) -- one step behind: the camera sees them past each other
		end
	end)
	Air.motes(stage, Vector3.new(0, 12, -8), Vector3.new(70, 26, 60), {
		Count = 70,
		Size = 0.18,
		Color = PINK,
		Glow = true,
		Wind = Vector3.new(0.6, -1.2, 0),
	})
	Props.ring(stage, 0.5, Vector3.new(0, 0.1, -8), 4, 46, 4, 0.8)
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "LookAround")
	end)
end

local function hiChat(stage: Stage)
	Props.join(stage)
	stage:Sound("SmallClap", 0.02)
	stage:Pose(1, "HiChat", { Fade = 0 })
	stage:Pose(HERS, "HiChat", { Fade = 0, Mirror = true, From = 0.1 })
	stage:Face(HERS, "Smug", 0.9)
	Props.rims(stage, 0.09)
	stage:Focus(8, 5, 0.5)
	stage:Grade({ Contrast = 0.1, Saturation = 0.06 })
	Props.wind(stage, Vector3.new(2, 0, 4))
	stage:Each(function()
		if stage.Close then
			stage:Place(HERS, CFrame.new(1.3, 0, 8.3))
		end
	end)
	Props.sparks(stage, Vector3.new(0, 4, 8), Vector3.new(0.4, 1.4, 0), TEAL)
end

-- Whoever is watching stands with their back to us, in a light that wasn't there a moment ago.
local CAUGHT = 0.3
local LAMP = 16 -- studs over them

local function ourGuest(stage: Stage)
	local shown = 2
	for index, body in stage.Cast :: { [number]: any } do
		if index > 2 and index ~= HERS and body.IsLocal then
			shown = index
		end
	end
	stage:Pose(shown, "LookAround", { Fade = 0, From = 0.2 })
	stage:Pose(shown, "LookUp", { At = 0.75, Fade = 0.2 })
	stage:Sound("OnAirLamp", CAUGHT)
	stage:Sound("Cheer", CAUGHT + 0.15)
	stage:Rim(shown, PAPER, { Side = 1, Width = 0.12, At = CAUGHT })
	stage:Shake(CAUGHT, Vector3.new(0, 0.1, 0), 0.16)
	if stage.Close then
		-- Light has no edge: four thin beams, one in the other.
		local parts: { Instance } = {
			Build.disc(6.4, 0.06, CFrame.new(0, -LAMP / 2 + 0.05, 0), Look.Brass, {
				Material = Enum.Material.Neon,
				Transparency = 0.45,
				Shadow = false,
			}),
		}
		for wide = 3, 6, 1 do
			table.insert(
				parts,
				Build.part("Cylinder", Vector3.new(LAMP, wide, wide), Build.turn(0, 0, 90), PAPER, {
					Material = Enum.Material.Neon,
					Transparency = 0.988,
					Shadow = false,
				})
			)
		end
		local cone = Props.put(stage, Build.model("Beam", parts :: any))
		stage:Each(function(t)
			cone(if t < CAUGHT then Props.AWAY else CFrame.new(0, LAMP / 2, -10))
		end)
	end
	stage:Each(function()
		Props.eachVictim(stage, function(index)
			if index ~= shown then
				stage:Place(index, Props.AWAY)
			end
		end)
		stage:Place(shown, CFrame.new(0, 0, -10))
	end)
end

local function handBack(stage: Stage)
	stage:Once(0.05, function()
		Fx.dust(stage.Origin.Position, 5)
	end)
end

return {
	["One clap"] = oneClap,
	["On air"] = onAir,
	["The set"] = theSet,
	["Hi chat"] = hiChat,
	["Our guest"] = ourGuest,
	["Hand back"] = handBack,
}
