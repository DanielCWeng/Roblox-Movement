--!strict
-- Three Hundred?!, shot by shot. The rook as big as a house is in the world for everybody.

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Digits = require("../../../Model/Digits")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Props = require("./Props")
local Rook = require("../Rook")

type Stage = ClientTypes.Stage

local IVORY = Color3.fromRGB(243, 234, 214)
local INK = Color3.fromRGB(43, 30, 74)
local BRASS = Color3.fromRGB(255, 205, 104)
local VIOLET = Color3.fromRGB(150, 104, 255)
local HOUSE = 34 -- studs
local READS_AT = 0.88 -- the number stands still, into "The reveal"
local HIT_AT = 0.3 -- into "The rook"; the damage lands with it
local SPOT = Vector3.new(0, 0, -5) -- where the victim lies, seen from him

-- 2000 runs down to 300, slower and slower. Then a man who can't believe it, and nobody says anything.
local function theReveal(stage: Stage)
	stage:World("Room")
	stage:Pose(1, "Reveal", { Speed = 0.86 })
	stage:Rim(1, VIOLET, { Side = -1 })
	stage:Shake(READS_AT, Vector3.new(0, 0.12, 0), 0.3, 3)
	stage:Sound("SceneRattle", 0.14)
	stage:Sound("SceneRattle", 0.46)
	stage:Sound("SceneNumber", READS_AT)
	if not stage.Close then
		return
	end
	local webcam = Props.webcam(stage.Folder, stage.Maid)
	local digits = Digits.new(4, 0.13, Props.Cream, stage.Folder, Color3.fromRGB(52, 38, 84), Props.Ink)
	stage.Maid:Add(digits.Model)
	stage:After(function(t, lens, fov)
		webcam(lens, fov, 0.2 + 0.8 * Props.over(t / 0.18))
		local u = math.clamp((t - 0.14) / (READS_AT - 0.16), 0, 1)
		local value = 2000 - 1700 * (1 - (1 - u) ^ 2.4)
		value = if u >= 1 then 300 else math.floor(value / 7) * 7
		digits:Tint(if u >= 1 then Color3.fromRGB(255, 120, 104) else Props.Cream)
		local jump = if u >= 1 then math.max(0, 1 - (t - READS_AT) * 6) else 0
		local tall = math.tan(math.rad(fov / 2))
		-- Turned round: a number is read from the side it looks to. It keeps its size when the lens crashes in.
		digits:Show(
			value,
			lens * CFrame.new(0, -tall * 0.6, -0.96 * 0.404 / tall + 0.05 * jump) * CFrame.Angles(0, math.pi, 0)
		)
	end)
end

local function house(stage: Stage): Model
	local rook = Pieces.piece("Rook", HOUSE, { Color = IVORY, Trim = INK })
	-- Somebody will look at it from below: the sole has a rim and a square, or it would only be a dark hole in the sky.
	local foot = rook:GetPivot()
	for layer, ring in { { 0.54, BRASS }, { 0.49, INK }, { 0.24, BRASS }, { 0.19, INK } } :: { { any } } do
		Build.disc(HOUSE * ring[1], 0.2, foot * CFrame.new(0, -0.06 * layer, 0), ring[2], { Anchored = true }).Parent =
			rook
	end
	rook.Parent = stage.Folder
	return rook
end

-- The shadow comes first, then the wind it pushes down, then the thing itself, until its sole is the whole picture.
local function lookUp(stage: Stage)
	stage:Pose(1, "Idle")
	stage:Pose(2, "LookUp", { Speed = 0.8 })
	stage:Sound("SceneFalling", 0.2)
	stage:Swell(0, stage.Seconds - 0.03)
	local spot = stage.Origin * CFrame.new(if stage.Close then Vector3.zero else SPOT)
	stage.Maid:Add(Fx.square(spot * CFrame.new(0, 0.1, 0), HOUSE * 0.56, stage.Seconds, INK, { Hold = 0.1 }))
	if not stage.Close then
		return -- seen from outside it only falls in the next shot
	end
	stage:Rim(2, IVORY, { Side = 1, Width = 0.06 })
	Air.motes(
		stage,
		Vector3.new(0, 6, 0),
		Vector3.new(16, 14, 16),
		{ Wind = Vector3.new(2, -16, 1), Count = 40, Size = 0.16 }
	)
	Air.dust(stage, 0.45 * stage.Seconds, Vector3.zero, 11, { Seconds = 0.9, Count = 26, Size = 1.6, Up = 0.3 })
	local dark = Instance.new("ColorCorrectionEffect")
	dark.Name = "FxTint"
	dark.Parent = game:GetService("Lighting")
	stage.Maid:Add(dark)
	local rook = house(stage)
	stage.Maid:Add(rook)
	stage:Each(function(t)
		local u = math.min(1, t / stage.Seconds)
		rook:PivotTo(spot * CFrame.new(0, 150 * (1 - u) ^ 1.35 + 3.4, 0) * CFrame.Angles(0, u * 0.7, 0))
		dark.Brightness = -0.16 * Props.smooth(u * 1.6)
		dark.Contrast = 0.2 * u
		dark.Saturation = -0.4 * u
	end)
end

local function impact(at: CFrame)
	Fx.impact(CFrame.lookAlong(at.Position + Vector3.new(0, 1.5, 0), Vector3.yAxis), "Heavy", Rook.Brass)
	Fx.crack(at.Position, 26)
	Fx.debris(at.Position, 34, 44)
	Fx.ring(Fx.down(at.Position + Vector3.new(0, 0.5, 0)), 52, 0.45, IVORY)
	Rook.squareDust(at.Position, 22)
	Rook.squareDust(at.Position, 34)
end

local function theRook(stage: Stage)
	stage:Slow(HIT_AT - 0.09, 0.2, 0.15) -- it hangs right over them, and there isn't a sound
	stage:Impact(HIT_AT, Impacts.slam(SPOT))
	stage:Pose(1, "Winces")
	stage:Pose(1, "GetOut", { At = HIT_AT + 0.45, Fade = 0.2 })
	stage:Pose(2, "LookUp", { From = 0.6 })
	stage:Shake(HIT_AT, Vector3.new(0, 1.1, 0), 0.6, 2)
	stage:Rim(1, BRASS, { Side = 1, Width = 0.1 })
	stage:Grade({ Contrast = 0.24, Saturation = -0.05, Brightness = -0.07 })
	Air.shatter(stage, HIT_AT, SPOT, 5.6)
	Air.dust(stage, HIT_AT, SPOT, 17, { Count = 34, Size = 2.6, Seconds = 1.4 })
	Air.shock(stage, HIT_AT, SPOT, 30, IVORY)
	stage:Blow("SceneHouse", HIT_AT)
	stage:Sound("SceneLaugh", HIT_AT + 0.75)
	local spot = stage.Origin * CFrame.new(SPOT)
	local rook = house(stage)
	stage.Maid:Add(Fx.square(spot * CFrame.new(0, 0.1, 0), HOUSE * 0.56, HIT_AT, INK, { Hold = 0.05 }))
	stage.Memory.House = rook
	stage.SceneMaid:Add(rook)
	-- The floor jumps in a ring, square by square.
	local tiles: { { Part: BasePart, At: CFrame, Delay: number, High: number } } = {}
	for ring = 0, 1 do
		local count = 12 + ring * 6
		for i = 1, count do
			local out = 10.5 + ring * 4.4
			local part = Pool.take("Block", Vector3.new(3.4, 1, 3.4), Pool.Away, {
				Color = if (i + ring) % 2 == 0 then IVORY else Color3.fromRGB(150, 116, 214),
			})
			stage.Maid:Add(function()
				Pool.give(part)
			end)
			table.insert(tiles, {
				Part = part,
				At = spot * CFrame.Angles(0, i / count * math.pi * 2, 0) * CFrame.new(0, -0.45, -out),
				Delay = ring * 0.05,
				High = 6.5 - ring * 1.6,
			})
		end
	end
	local hit = false
	stage:Each(function(t)
		local u = math.clamp(t / HIT_AT, 0, 1)
		rook:PivotTo(spot * CFrame.new(0, 60 * (1 - u ^ 1.6), 0) * CFrame.Angles(0, 0.4, 0))
		if u >= 1 and not hit then
			hit = true
			stage:Place(2, CFrame.new(0, -60, 0)) -- the rook stands there now
			impact(spot)
		end
		for _, tile in tiles do
			local own = math.clamp((t - HIT_AT - tile.Delay) / 0.42, 0, 1)
			tile.Part.CFrame = if t < HIT_AT
				then Pool.Away
				else tile.At * CFrame.new(0, 4 * tile.High * own * (1 - own), -own * 2) * CFrame.Angles(
					-own * math.pi,
					0,
					0
				)
		end
	end)
end

local function breakRook(rook: Model, at: CFrame)
	rook:PivotTo(Pool.Away)
	Rook.shatter(at, HOUSE, 60, IVORY)
	Fx.dust(at.Position, 9)
	Fx.debris(at.Position, 20, 24)
end

-- The rook stands right where the camera wants to go.
local function handBack(stage: Stage)
	local rook = stage.Memory.House :: Model?
	if rook then
		stage.Memory.House = nil
		stage:Sound("SceneBreaks")
		breakRook(rook, stage.Origin * CFrame.new(SPOT))
	end
end

return {
	["The reveal"] = theReveal,
	["Look up"] = lookUp,
	["The rook"] = theRook,
	["Hand back"] = handBack,
}
