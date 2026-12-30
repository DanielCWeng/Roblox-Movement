--!strict
-- Three Hundred?!, shot by shot. The rook as big as a house is in the world for everybody.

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
local HOUSE = 24 -- studs
local HIT_AT = 0.35 -- into "The rook"; the damage lands with it
local SPOT = Vector3.new(0, 0, -5) -- where the victim lies, seen from him
local REVEAL_FOV = { 44, 40 }

local function freeze(stage: Stage)
	stage:Impact(0.06, Impacts.hit(1, "RightHand"))
	stage:World("Paper")
	stage:Pose(1, "M1_4", { From = 0.24, Speed = 0.12, Fade = 0 })
	stage:Pose(2, "Struck", { From = 0.08, Speed = 0.15, Fade = 0 })
	stage:Sound("SceneStop")
end

-- 2000 runs down to 300, slower and slower, and stays there for half a second in which nobody says anything.
local function theReveal(stage: Stage)
	stage:World("Room")
	stage:Pose(1, "Reveal")
	stage:Sound("SceneRattle", 0.12)
	stage:Sound("SceneRattle", 0.42)
	stage:Sound("SceneNumber", 0.74)
	if not stage.Close then
		return
	end
	local webcam = Props.webcam(stage.Folder, stage.Maid)
	local digits = Digits.new(4, 0.13, Props.Cream, stage.Folder, Color3.fromRGB(52, 38, 84), Props.Ink)
	stage.Maid:Add(digits.Model)
	stage:Each(function(t)
		local lens = stage:Lens(t)
		local fov = REVEAL_FOV[1] + (REVEAL_FOV[2] - REVEAL_FOV[1]) * (t / stage.Seconds) ^ 2
		webcam(lens, fov, 0.2 + 0.8 * Props.over(t / 0.16))
		local u = math.clamp((t - 0.12) / 0.6, 0, 1)
		local value = 2000 - 1700 * (1 - (1 - u) ^ 2.2)
		value = if u >= 1 then 300 else math.floor(value / 7) * 7
		digits:Tint(if u >= 1 then Color3.fromRGB(255, 120, 104) else Props.Cream)
		local jump = if u >= 1 then 1 + 0.35 * math.max(0, 1 - (t - 0.72) * 9) else 1
		-- Turned round: a number is read from the side it looks to.
		digits:Show(
			value,
			lens
				* CFrame.new(0, -math.tan(math.rad(fov / 2)) * 0.56, -0.96 + 0.1 * (jump - 1))
				* CFrame.Angles(0, math.pi, 0)
		)
	end)
end

local function house(stage: Stage): Model
	local rook = Pieces.piece("Rook", HOUSE, { Color = IVORY, Trim = INK })
	rook.Parent = stage.Folder
	return rook
end

local function lookUp(stage: Stage)
	stage:Pose(1, "Idle")
	stage:Pose(2, "LookUp")
	stage:Sound("SceneFalling")
	local spot = stage.Origin * CFrame.new(if stage.Close then Vector3.zero else SPOT)
	stage.Maid:Add(Fx.square(spot * CFrame.new(0, 0.1, 0), HOUSE * 0.56, stage.Seconds, INK, { Hold = 0.1 }))
	if not stage.Close then
		return -- seen from outside it only falls in the next shot
	end
	local rook = house(stage)
	stage.Maid:Add(rook)
	stage:Each(function(t)
		local u = t / stage.Seconds
		rook:PivotTo(spot * CFrame.new(0, 150 * (1 - u) ^ 1.2 + 9, 0) * CFrame.Angles(0, u * 0.6, 0))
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
	stage:Pose(1, "Winces")
	stage:Pose(2, "LookUp", { From = 0.6 })
	stage:Sound("SceneHouse", HIT_AT)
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
	Fx.dust(at.Position, 16)
	Fx.debris(at.Position, 20, 24)
end

local BREAKS_AT = 0.16

local function getOuttaHere(stage: Stage)
	stage:Pose(1, "GetOut")
	stage:Sound("SceneBreaks", BREAKS_AT)
	stage:Sound("SceneLaugh", 0.2)
	local rook = stage.Memory.House :: Model?
	if not rook then
		return
	end
	-- On his own screen it stands behind him, so that he can turn his back to it.
	local at = if stage.Close
		then stage.Origin * CFrame.new(-7, 0, 20) * CFrame.Angles(0, 0.4, 0)
		else stage.Origin * CFrame.new(SPOT)
	local broken = false
	stage:Each(function(t)
		if t < BREAKS_AT then
			rook:PivotTo(at * CFrame.Angles(0, 0, math.sin(t * 90) * 0.006))
		elseif not broken then
			broken = true
			stage.Memory.House = nil
			breakRook(rook, at)
		end
	end)
end

-- In the short version the rook is still there, right where the camera wants to go.
local function handBack(stage: Stage)
	local rook = stage.Memory.House :: Model?
	if rook then
		stage.Memory.House = nil
		stage:Sound("SceneBreaks")
		breakRook(rook, stage.Origin * CFrame.new(SPOT))
	end
end

return {
	Freeze = freeze,
	["The reveal"] = theReveal,
	["Look up"] = lookUp,
	["The rook"] = theRook,
	["Get outta here"] = getOuttaHere,
	["Hand back"] = handBack,
}
