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
local HeroHand = require("../../../Model/HeroHand")
local Impacts = require("./Impacts")
local Props = require("./Props")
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
	if stage.Close then
		Fx.tint("Scene", { Brightness = -0.05, Saturation = -0.15 }, 0.6)
		stage.SceneMaid:Add(function()
			Fx.tint("Scene", nil, 0.2)
		end)
	end
end

-- Through his own eyes. The right hand hangs from the upper corner, the left one stands in the lower.
local function throughTheFrame(stage: Stage)
	stage:Pose(1, "Frame", { From = 0.7 })
	everyVictim(stage, "LookAround", { From = 0.2 })
	stage:Sound("Shutter", stage.Seconds - 0.05)
	if not stage.Close then
		return
	end
	local skin = stage.Cast[1] and (stage.Cast[1] :: Body).Model:FindFirstChild("RightHand") :: BasePart?
	-- Lighter than he is: the light comes from the other side of them.
	local color = Build.lighter(if skin then skin.Color else Color3.fromRGB(226, 172, 128), 0.35)
	local hands = {}
	for i = 1, 2 do
		local hand = HeroHand.new(color, Color3.fromRGB(232, 226, 214), i == 1)
		hand.Model:ScaleTo(1.05)
		hand.Model.Parent = stage.Folder
		stage.Maid:Add(hand.Model)
		hand:Pose("Frame", 1)
		hands[i] = hand.Model
	end
	-- Columns: where the hand's own x, y and z point, seen from the lens.
	local left = CFrame.fromMatrix(Vector3.zero, Vector3.yAxis, -Vector3.zAxis, -Vector3.xAxis)
	local right = CFrame.fromMatrix(Vector3.zero, Vector3.yAxis, Vector3.zAxis, Vector3.xAxis)
	stage:Each(function(t)
		local lens = stage:Lens(t)
		local closer = Props.smooth(t / stage.Seconds)
		local x, y = 2.32 - 0.16 * closer, 1.12 - 0.12 * closer
		local shake = math.sin(t * 9) * 0.01
		hands[1]:PivotTo(lens * CFrame.new(-x, -y + shake, -2.6) * left)
		hands[2]:PivotTo(lens * CFrame.new(x, y - shake, -2.6) * right)
	end)
end

local function onAir(stage: Stage)
	stage:World("Void")
	if not stage.Close then
		return
	end
	local at = CFrame.lookAt(stage.Origin * Vector3.new(0, 8.4, -28), stage.Origin * Vector3.new(0, 5, 0))
	local lamps = Instance.new("Folder")
	lamps.Parent = stage.Folder
	stage.Maid:Add(lamps)
	local switch = Studio.lamp(lamps, at, 1)
	switch(false)
	local glow: { BasePart } = {}
	for i = 1, 3 do
		local part = Build.part(
			"Block",
			Vector3.new(9.6 + i * 1.5, 4 + i * 1.5, 0.05),
			at * CFrame.new(0, 0, 0.3 + i * 0.1),
			Props.Red,
			{
				Material = Enum.Material.Neon,
				Transparency = 1,
				Anchored = true,
				Shadow = false,
			}
		)
		part.Parent = lamps
		glow[i] = part
	end
	stage:Sound("Relay", 0.25)
	stage:Each(function(t)
		-- A tube that catches: on, off for a blink, on.
		local on = t >= 0.25 and not (t > 0.29 and t < 0.325)
		switch(on)
		for i, part in glow do
			part.Transparency = if on then 0.72 + 0.08 * i else 1
		end
	end)
end

-- Row after row, faster and faster.
local LID_SECONDS, LID_EASE = 0.88, 1.35
local function lidShare(t: number): number
	return math.clamp(t / LID_SECONDS, 0, 1) ^ LID_EASE
end

local function theLid(stage: Stage)
	stage:World("Lid")
	stage:Pose(1, "Frame", { From = 1 })
	everyVictim(stage, "LookUp")
	if not stage.Close then
		return
	end
	local folder = Instance.new("Folder")
	folder.Parent = stage.Folder
	stage.Maid:Add(folder)
	local dome = Dome.new({
		Radius = 31,
		Rows = LID_ROWS,
		Around = 26,
		Colors = { PURPLE, INK },
		Gap = 0.012,
		Thick = 1.4,
	}, folder)
	local middle = stage.Origin * CFrame.new(0, -0.2, -8)
	for row = 1, LID_ROWS + 1 do
		local at = LID_SECONDS * (row / (LID_ROWS + 1)) ^ (1 / LID_EASE)
		stage:Sound(if row > LID_ROWS then "SceneClackDeep" else "SceneClack", at)
		-- Every row comes down harder than the one before.
		stage:Shake(at, Vector3.new(0, 0.1 + 0.1 * row, 0), 0.14, if row % 2 == 0 then 0.7 else -0.7)
	end
	stage:Each(function(t)
		dome.Draw(middle, lidShare(t))
	end)
end

local function ringLight(stage: Stage)
	stage:World("Void")
	stage:Pose(1, "Host")
	stage:Rim(1, BRASS, { Side = 1, At = 0.24 })
	Air.motes(stage, Vector3.new(0, 5, 1), Vector3.new(12, 9, 8), { Color = Props.Cream, Count = 40, Size = 0.07 })
	stage:Sound("SceneHum", 0.16)
	if not stage.Close then
		return
	end
	local halo = Props.halo(stage.Folder, stage.Maid)
	local shadow = Build.part("Block", Vector3.new(14, 0.05, 9), stage.Origin * CFrame.new(0, 0.03, 0), Props.Cream, {
		Material = Enum.Material.Neon,
		Transparency = 1,
		Anchored = true,
		Shadow = false,
	})
	shadow.Parent = stage.Folder
	stage.Maid:Add(shadow)
	stage:Each(function(t)
		-- Flickers twice before it stays.
		local power = if t < 0.16
			then 0
			elseif t < 0.2 then 0.7
			elseif t < 0.24 then 0.15
			else Props.over((t - 0.24) / 0.2)
		halo(stage.Origin * CFrame.new(0, 5.6, 1.6), 3.5 + 0.12 * t, math.clamp(power, 0, 1))
		shadow.Transparency = 1 - 0.07 * math.clamp(power, 0, 1)
	end)
end

local function theStudio(stage: Stage)
	stage:Pose(1, "HostRests")
	everyVictim(stage, "LookAround")
	stage:Sound("SceneStudio", 0.12)
	local studio = Studio.at(stage.Origin.Position)
	if not (stage.Close and studio) then
		return
	end
	stage.SceneMaid:Add(function()
		Studio.light(studio, 1)
	end)
	stage:Each(function(t)
		Studio.light(studio, Props.smooth((t - 0.12) / (stage.Seconds * 0.62)))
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

local SLAMS = 0.42 -- seconds: the number is down
-- A window drops round everybody but him, and their number slams down on it.
local function twoThousand(stage: Stage)
	stage:Impact(SLAMS, Impacts.number({ Of = 2, Part = "Head" }))
	everyVictim(stage, "Trapped")
	stage:Rim(2, LILAC, { Side = -1 })
	stage:Shake(SLAMS, Vector3.new(0, 0.5, 0), 0.35, 3)
	stage:Sound("SceneNumber", SLAMS)
	if not stage.Close then
		return
	end
	local list = victims(stage)
	local windows: { Model } = {}
	for i in list do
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
		windows[i] = model
	end
	local digits = numbers(stage, stage.Maid, #list)
	local landed = false
	stage:Each(function(t)
		local lens = stage:Lens(t)
		for i, body in list do
			local feet = body.Root.Position - Vector3.new(0, 3, 0)
			local toward = Vector3.new(lens.X, feet.Y, lens.Z)
			local at = CFrame.lookAt(feet, toward)
			local down = Props.over(t / 0.24)
			windows[i]:PivotTo(at * CFrame.new(0, 16 * (1 - down), -0.6 - 0.2 * math.max(0, down - 1)))
			local slam = math.clamp((t - 0.3) / 0.12, 0, 1) ^ 2
			if t < 0.3 then
				digits[i]:Show("2000", nil)
			else
				digits[i]:Show(
					"2000",
					at * CFrame.new(0, 7.75 + 7 * (1 - slam) - 0.12 * math.max(0, 1 - (t - 0.42) * 12) * slam, -0.7)
				)
			end
			if slam >= 1 and not landed then
				Fx.squares(at * CFrame.new(0, 7.6, -0.8), 12, 12, Props.Cream)
				Fx.dust(feet, 4)
			end
		end
		landed = landed or t > 0.42
	end)
end

local function theLaw(stage: Stage)
	stage:Pose(1, "PointsUp")
	stage:Rim(1, BRASS, { Side = 1 })
	stage:Rim(2, LILAC, { Side = 1 })
	for step = 0, 4 do
		stage:Shake(0.36 + step * 0.055, Vector3.new(if step % 2 == 0 then 0.12 else -0.12, 0, 0), 0.08, 0.6)
	end
	everyVictim(stage, "Stare")
	stage:Sound("SceneTrombone", 0.42)
	stage:Sound("ScenePop", 0.5)
	local studio = Studio.at(stage.Origin.Position)
	if studio then
		Studio.say(studio, "EVERY\nMISTAKE\nCOSTS YOU", 3)
	end
	if not stage.Close then
		return
	end
	local list = victims(stage)
	local digits = numbers(stage, stage.Maid, #list)
	local params = (Characters.get("Gotham") :: any).Domain.Params
	local start, first = params.Start, params.FirstDrop
	stage:Each(function(t)
		local lens = stage:Lens(t)
		-- Falls in five steps, each one a knock.
		local steps = math.clamp(math.floor((t - 0.36) / 0.055) + 1, 0, 5)
		local value = start - first * steps / 5
		local jolt = if steps > 0 and steps < 5 then (if steps % 2 == 0 then 0.12 else -0.12) else 0
		for i, body in list do
			local over = body.Root.Position + Vector3.new(0, 3.7, 0)
			digits[i]:Tint(if steps > 0 then Color3.fromRGB(255, 176, 96) else Props.Cream)
			digits[i]:Show(value, CFrame.lookAt(over, lens.Position) * CFrame.new(jolt, 0, 0))
		end
	end)
end

return {
	["The frame"] = theFrame,
	["Through the frame"] = throughTheFrame,
	["On air"] = onAir,
	["The lid"] = theLid,
	["Ring light"] = ringLight,
	["The studio"] = theStudio,
	["Two thousand"] = twoThousand,
	["The law"] = theLaw,
}
