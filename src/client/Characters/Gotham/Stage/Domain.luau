--!strict
-- Guess the Rating, shot by shot. docs/v3/scenes/gotham.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Chat = require("../Chat")
local ClientTypes = require("../../../ClientTypes")
local Digits = require("../../../Model/Digits")
local Dome = require("../../../Model/Dome")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Props = require("./Props")
local Shelf = require("../../../Scenes/Shelf")
local Studio = require("../World/Studio")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local PURPLE, INK = Color3.fromRGB(96, 68, 160), Color3.fromRGB(38, 26, 66)
local LID_ROWS = 6
local BRASS, LILAC = Color3.fromRGB(255, 205, 104), Color3.fromRGB(186, 150, 255)

local function victims(stage: Stage): { Body }
	local list = {}
	for index, body in stage.Cast :: { [number]: Body } do
		if index > 1 then
			table.insert(list, body)
		end
	end
	return list
end

local function everyVictim(stage: Stage, pose: string, options: ClientTypes.PoseOptions?)
	for index in stage.Cast :: { [number]: Body } do
		if index > 1 then
			stage:Pose(index, pose, options)
		end
	end
end

-- The gesture, and then nothing moves but the lens, until there is only the face in the frame.
local function theFrame(stage: Stage)
	stage:Pose(1, "Frame")
	stage:Rim(1, BRASS, { Side = -1 })
	stage:Focus(8, 4, 0.5)
	Air.motes(
		stage,
		Vector3.new(0, 4, 0),
		Vector3.new(12, 8, 12),
		{ Color = BRASS, Glow = true, Count = 26, Size = 0.07 }
	)
	stage:Sound("SceneCrowd")
	stage:Sound("Shutter", stage.Seconds - 0.05)
	if stage.Close then
		Fx.tint("Scene", { Brightness = -0.1, Saturation = -0.3, Contrast = 0.1 }, stage.Seconds)
		stage.SceneMaid:Add(function()
			Fx.tint("Scene", nil, 0.2)
		end)
	end
end

-- Seen from behind whoever is in it: row after row folds up round them, faster and faster, and shuts out the sky.
local LID_SECONDS, LID_EASE = 1.12, 1.5
local function lidShare(t: number): number
	return math.clamp(t / LID_SECONDS, 0, 1) ^ LID_EASE
end

local function makeDome(maid: ClientTypes.Maid): { Folder: Folder, Dome: Dome.Dome }
	local folder = Instance.new("Folder")
	maid:Add(folder)
	local dome = Dome.new({
		Radius = 31,
		Rows = LID_ROWS,
		Around = 26,
		Colors = { PURPLE, INK },
		Gap = 0.012,
		Thick = 1.4,
	}, folder)
	return { Folder = folder, Dome = dome }
end

local function theLid(stage: Stage)
	stage:World("Lid")
	stage:Pose(1, "Frame", { From = 1 })
	everyVictim(stage, "LookUp", { Speed = 0.8 })
	if not stage.Close then
		return
	end
	stage:Rim(2, LILAC, { Side = 1 })
	local made = Shelf.thing("Dome", makeDome, stage.Maid)
	made.Folder.Parent = stage.Folder
	local dome: Dome.Dome = made.Dome
	local middle = stage.Origin * CFrame.new(0, -0.2, -8)
	for row = 1, LID_ROWS + 1 do
		local at = LID_SECONDS * (row / (LID_ROWS + 1)) ^ (1 / LID_EASE)
		stage:Sound(if row > LID_ROWS then "SceneClackDeep" else "SceneClack", at)
		-- Every row comes down harder than the one before.
		stage:Shake(at, Vector3.new(0, 0.1 + 0.1 * row, 0), 0.14, if row % 2 == 0 then 0.7 else -0.7)
	end
	local dark = Instance.new("ColorCorrectionEffect")
	dark.Name = "FxTint"
	dark.Parent = game:GetService("Lighting")
	stage.Maid:Add(dark)
	stage:Each(function(t)
		dome.Draw(middle, lidShare(t))
		dark.Brightness = -0.5 * Props.smooth((t - LID_SECONDS) / 0.3) -- the last daylight is gone
	end)
end

local function makeHalo(maid: ClientTypes.Maid): { Folder: Folder, Draw: (CFrame, number, number) -> () }
	local folder = Instance.new("Folder")
	maid:Add(folder)
	return { Folder = folder, Draw = Props.halo(folder, maid) }
end

local LIGHTS_UP = 0.42 -- seconds of nothing at all, and then the tube catches
local function ringLight(stage: Stage)
	stage:World("Void")
	stage:Pose(1, "Host", { At = LIGHTS_UP - 0.1, Speed = 0.8 })
	stage:Rim(1, BRASS, { Side = 1, At = LIGHTS_UP })
	Air.motes(stage, Vector3.new(0, 5, 1), Vector3.new(12, 9, 8), { Color = Props.Cream, Count = 40, Size = 0.07 })
	stage:Sound("Relay", LIGHTS_UP - 0.08)
	stage:Sound("SceneHum", LIGHTS_UP)
	if not stage.Close then
		return
	end
	local made = Shelf.thing("Halo", makeHalo, stage.Maid)
	made.Folder.Parent = stage.Folder
	local halo = made.Draw
	local shadow = Build.part("Block", Vector3.new(14, 0.05, 9), stage.Origin * CFrame.new(0, 0.03, 0), Props.Cream, {
		Material = Enum.Material.Neon,
		Transparency = 1,
		Anchored = true,
		Shadow = false,
	})
	shadow.Parent = stage.Folder
	stage.Maid:Add(shadow)
	stage:Each(function(t)
		-- One blink before it stays.
		local since = t - LIGHTS_UP
		local power = if since < -0.08
			then 0
			elseif since < -0.04 then 0.6
			elseif since < 0 then 0.1
			else Props.over(since / 0.2)
		halo(stage.Origin * CFrame.new(0, 5.6, 1.6), 3.5 + 0.12 * t, math.clamp(power, 0, 1))
		shadow.Transparency = 1 - 0.07 * math.clamp(power, 0, 1)
	end)
end

-- The windows go on in rows while the camera flies back; it is still long before the last ones are.
local function theStudio(stage: Stage)
	stage:Pose(1, "HostRests", { Speed = 0.7 })
	everyVictim(stage, "LookAround", { Speed = 0.8 })
	stage:Sound("SceneStudio", 0.3)
	local studio = Studio.at(stage.Origin.Position)
	if not (stage.Close and studio) then
		return
	end
	stage.SceneMaid:Add(function()
		Studio.light(studio, 1)
	end)
	stage:Each(function(t)
		Studio.light(studio, Props.smooth((t - 0.2) / (stage.Seconds * 0.62)))
	end)
end

local function numbers(stage: Stage, maid: ClientTypes.Maid, count: number): { Digits.Digits }
	local list = {}
	for i = 1, count do
		local digits = Digits.new(4, 1.15, Props.Cream, stage.Folder, Color3.fromRGB(52, 38, 84), Props.Ink)
		maid:Add(digits.Model)
		list[i] = digits
	end
	return list
end

local DROPS, HUSH, SLAMS = 0.12, 0.6, 0.82 -- seconds: the window comes down, silence, the number is on it
local FIRST_KNOCK, KNOCK, KNOCKS = 1.18, 0.075, 5 -- then it falls, and nobody has touched them

local function window(stage: Stage): Model
	local parts = {}
	for _, bar in
		{
			{ 0, 0.15, 5.6, 0.3 },
			{ 0, 6.5, 5.6, 0.75 },
			{ -2.65, 3.4, 0.3, 6.4 },
			{ 2.65, 3.4, 0.3, 6.4 },
		}
	do
		table.insert(
			parts,
			Build.part("Block", Vector3.new(bar[3], bar[4], 0.45), CFrame.new(bar[1], bar[2], 0), Chat.Violet, {
				Material = Enum.Material.Neon,
			})
		)
	end
	table.insert(
		parts,
		Build.part(
			"Block",
			Vector3.new(0.4, 0.4, 0.55),
			CFrame.new(-2.3, 6.5, 0),
			Props.Red,
			{ Material = Enum.Material.Neon }
		)
	)
	local model = Build.model("Window", parts)
	model.Parent = stage.Folder
	stage.Maid:Add(model)
	return model
end

-- A window drops round everybody but him; their number slams down on it, and then it starts to fall: the rule of this place.
local function twoThousand(stage: Stage)
	stage:Impact(SLAMS, Impacts.number({ Of = 2, Part = "Head" }))
	stage:Pose(1, "PointsUp")
	everyVictim(stage, "Trapped", { Speed = 0.8 })
	everyVictim(stage, "Stare", { At = FIRST_KNOCK, Fade = 0.2 })
	stage:Rim(2, LILAC, { Side = -1 })
	stage:Shake(SLAMS, Vector3.new(0, 0.5, 0), 0.35, 3)
	stage:Swell(DROPS, HUSH)
	stage:Blow("SceneNumber", SLAMS)
	stage:Sound("SceneClack", DROPS + 0.2)
	stage:Sound("SceneTrombone", FIRST_KNOCK)
	for step = 0, KNOCKS - 1 do
		local way = if step % 2 == 0 then 0.12 else -0.12
		stage:Shake(FIRST_KNOCK + step * KNOCK, Vector3.new(way, 0, 0), 0.08, 0.6)
	end
	local studio = Studio.at(stage.Origin.Position)
	if studio then
		Studio.say(studio, "EVERY\nMISTAKE\nCOSTS YOU", 3)
	end
	if not stage.Close then
		return
	end
	local list = victims(stage)
	local windows: { Model } = {}
	for i in list do
		windows[i] = window(stage)
	end
	local digits = numbers(stage, stage.Maid, #list)
	local params = (Characters.get("Gotham") :: any).Domain.Params
	local start, first = params.Start, params.FirstDrop
	local landed = false
	stage:Each(function(t)
		local lens = stage:Lens(t)
		local down = Props.over((t - DROPS) / 0.26)
		local slam = math.clamp((t - SLAMS + 0.1) / 0.1, 0, 1) ^ 2
		local knocks = math.clamp(math.floor((t - FIRST_KNOCK) / KNOCK) + 1, 0, KNOCKS)
		local jolt = if knocks > 0 and knocks < KNOCKS then (if knocks % 2 == 0 then 0.12 else -0.12) else 0
		for i, body in list do
			local feet = body.Root.Position - Vector3.new(0, 3, 0)
			local at = CFrame.lookAt(feet, Vector3.new(lens.X, feet.Y, lens.Z))
			windows[i]:PivotTo(at * CFrame.new(0, 16 * (1 - down), -0.6 - 0.2 * math.max(0, down - 1)))
			digits[i]:Tint(if knocks > 0 then Color3.fromRGB(255, 176, 96) else Props.Cream)
			digits[i]:Show(
				start - first * knocks / KNOCKS,
				if slam <= 0 then nil else at * CFrame.new(jolt, 7.75 + 7 * (1 - slam), -0.7)
			)
			if slam >= 1 and not landed then
				Fx.squares(at * CFrame.new(0, 7.6, -0.8), 12, 12, Props.Cream)
				Fx.dust(feet, 4)
			end
		end
		landed = landed or slam >= 1
	end)
end

return {
	Shots = {
		["The frame"] = theFrame,
		["The lid"] = theLid,
		["Ring light"] = ringLight,
		["The studio"] = theStudio,
		["Two thousand"] = twoThousand,
	},
	Ahead = { Things = { Dome = makeDome, Halo = makeHalo }, Sets = { "Lid" } },
}
