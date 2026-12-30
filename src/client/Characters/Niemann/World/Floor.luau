--!strict
--[[
	Floor: the stage itself. Violet squares with a gold star let into the middle, a rim of light bulbs, and a raspberry curtain
	that hangs into the night.
]]

local Build = require("../../../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Glitter = require("../Glitter")
local Marquee = require("../Marquee")

type Piece = { Part: BasePart, At: CFrame, Color: Color3 }
export type Floor = { Center: CFrame, Tiles: { Piece }, Rim: { Piece }, Bulbs: { BasePart }, Star: { Piece } }

local CELL, REACH = 10, Config.Fight.Domain.FloorRadius + 4
local SIDES = 24
local LIGHT, DARK = Color3.fromRGB(94, 62, 158), Color3.fromRGB(56, 34, 108)
local OFF = Color3.fromRGB(26, 17, 50)
local STAR_OUT, STAR_IN = 13, 5.4

local Floor = {}

function Floor.new(folder: Instance, center: CFrame, simple: boolean, side: number?, rest: (number) -> ()): Floor
	local floor: Floor = { Center = center, Tiles = {}, Rim = {}, Bulbs = {}, Star = {} }
	local function add(
		size: Vector3,
		at: CFrame,
		color: Color3,
		list: { Piece },
		neon: boolean?,
		shape: Build.Shape?
	): BasePart
		local part = Build.part(shape or "Block", size, center * at, color, {
			Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
			Reflectance = if neon then 0 else 0.05,
		})
		part.Parent = folder
		table.insert(list, { Part = part, At = at, Color = color })
		return part
	end
	-- On small devices the dark squares are one slab under the light ones.
	if simple then
		local deep = REACH * 2 / (if side then 2 else 1)
		add(Vector3.new(REACH * 2, 0.4, deep), CFrame.new(0, -0.3, (side or 0) * REACH / 2), DARK, floor.Tiles)
	end
	for x = -6, 6 do
		for z = -6, 6 do
			local at = Vector3.new(x * CELL, 0, z * CELL)
			local isLight = (x + z) % 2 == 0
			if at.Magnitude < REACH + 3 and not (side and z * side < 0) and (isLight or not simple) then
				add(
					Vector3.new(CELL - 0.1, 0.4, CELL - 0.1),
					CFrame.new(at.X, -0.22, at.Z),
					if isLight then LIGHT else DARK,
					floor.Tiles
				)
				rest(1)
			end
		end
	end
	if not side then
		local corners = {}
		for i = 0, 9 do
			local turn = i / 10 * math.pi * 2
			local out = if i % 2 == 0 then STAR_OUT else STAR_IN
			corners[i + 1] = Vector3.new(math.sin(turn) * out, 0.03, -math.cos(turn) * out)
		end
		for i, a in corners do
			local b = corners[i % 10 + 1]
			local size = Vector3.new(0.45, 0.08, (b - a).Magnitude + 0.3)
			add(size, CFrame.lookAt(a:Lerp(b, 0.5), b), Glitter.Gold, floor.Star, true)
		end
	end
	local length = 2 * REACH * math.tan(math.pi / SIDES) + 0.6
	for i = 0, SIDES - 1 do
		local turn = CFrame.Angles(0, (i + 0.5) / SIDES * math.pi * 2, 0)
		local out = turn * CFrame.new(0, 0, REACH + 1)
		if side and out.Position.Z * side < 0 then
			continue
		end
		add(Vector3.new(length, 1.2, 2.2), out * CFrame.new(0, -0.3, 0), Glitter.Gold, floor.Rim)
		add(
			Vector3.new(length, 13 + i % 2 * 3, 0.8),
			out * CFrame.new(0, -7.4 - i % 2 * 1.5, 0.4),
			if i % 2 == 0 then Glitter.Raspberry else Glitter.Violet,
			floor.Rim
		)
		for bulb = 0, if simple then 0 else 1 do
			local at = out * CFrame.new((bulb - 0.5) * length / 2, 0.7, 0)
			table.insert(floor.Bulbs, add(Vector3.one * 1.1, at, Marquee.Lit, floor.Rim, true, "Ball"))
		end
		rest(4)
	end
	return floor
end

-- share: 0 the lights are off, 1 on.
function Floor.light(floor: Floor, share: number)
	for _, tile in floor.Tiles do
		tile.Part.Color = OFF:Lerp(tile.Color, share)
	end
	for _, piece in floor.Star do
		piece.Part.Color = OFF:Lerp(piece.Color, share)
	end
	for _, bulb in floor.Bulbs do
		Marquee.light(bulb, share > 0.5, 0)
	end
end

-- The lights on the rim run round the stage.
function Floor.run(floor: Floor, step: number)
	for i, bulb in floor.Bulbs do
		Marquee.light(bulb, true, if (i - step) % 4 == 0 then 1 else 0)
	end
end

function Floor.fall(floor: Floor, seconds: number)
	for i, tile in floor.Tiles do
		local own = math.max(0, seconds - 0.12 - (1 - tile.At.Position.Magnitude / REACH) * 0.2)
		tile.Part.CFrame = floor.Center
			* CFrame.new(0, -90 * own * own, 0)
			* tile.At
			* CFrame.Angles(own * (i % 3 - 1) * 2, 0, own * (i % 2) * 2)
	end
	for _, list in { floor.Rim, floor.Star } do
		for _, piece in list do
			piece.Part.CFrame = floor.Center * CFrame.new(0, -70 * seconds * seconds, 0) * piece.At
		end
	end
end

function Floor.cut(floor: Floor, side: number, seam: number)
	for _, list in { floor.Tiles, floor.Rim } do
		for _, piece in list do
			piece.Part.Transparency = if (piece.At.Position.Z - seam) * side > -CELL / 2 then 0 else 1
		end
	end
end

return Floor
