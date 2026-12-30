--!strict
--[[
	Ship: the underside of the Mothership, which is all anybody ever sees of it. As above, so below: its windows are a board
	of eight by eight, right over the one in the grass. The square over the beam is the brightest.
]]

local Build = require("../../../Model/Build")
local Paint = require("../Paint")
local Quality = require("../../../Fx/Quality")

type Lamp = { Part: BasePart, X: number, Z: number, Row: number, Light: boolean, Lit: boolean }
export type Ship = {
	Light: (rows: number) -> (), -- so many of the eight rows are on; a fraction: that share of the next row
	Over: (at: Vector3) -> (), -- where the beam is: this window blazes
	Place: (at: CFrame) -> (), -- moves all of it; tipping over when the domain breaks
	Cut: (side: number, seam: number) -> (),
}

local HULL, HULL_DARK = Color3.fromRGB(66, 72, 128), Color3.fromRGB(42, 46, 92)
local RIB = Color3.fromRGB(92, 100, 160)
local OFF = Color3.fromRGB(30, 34, 66)
local BRIGHT, DIM = Color3.fromRGB(196, 236, 150), Color3.fromRGB(72, 150, 96)
local UP = 54 -- over the grass
local WIDE, HALF_WIDE = 112, 70 -- radius; of the half in a clash, which has to fit under the shared roof
local CELL, LAMP = 10, 8.4
local MANY = 26
local FEW = 0.6 -- below this detail every second rib and light is left out

local Ship = {}
Ship.Up = UP

-- atOnce: for a set of a scene, which has to be whole in its first picture.
function Ship.build(folder: Folder, center: CFrame, side: number?, atOnce: boolean?): Ship
	local made = 0
	local all: { { Part: BasePart, At: CFrame, Clear: number } } = {}
	local function add(shape: Build.Shape, size: Vector3, at: CFrame, color: Color3, neon: boolean?): BasePart
		local place = CFrame.new(0, UP, 0) * at
		local part = Build.part(shape, size, center * place, color, {
			Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		table.insert(all, { Part = part, At = place, Clear = 0 })
		made += 1
		if made >= MANY and not atOnce then
			made = 0
			task.wait()
		end
		return part
	end
	local wide = if side then HALF_WIDE else WIDE
	local few = Quality.limits().Detail < FEW
	if side then
		-- Half a disc, laid out of planks.
		for i = 0, 6 do
			local z = (i + 0.5) * 10
			local long = 2 * math.sqrt(math.max(1, wide * wide - z * z))
			add("Block", Vector3.new(long, 3, 10), CFrame.new(0, 3, side * z), if i % 2 == 0 then HULL else HULL_DARK)
		end
	else
		local lying = Build.turn(0, 0, 90)
		local steps: { { any } } = {
			{ wide, 12, HULL_DARK },
			{ wide - 9, 8.5, HULL },
			{ wide - 30, 5, HULL_DARK },
			{ 60, 2, HULL },
		}
		for i, step in steps do
			add(
				"Cylinder",
				Vector3.new(6 + i * 0.1, step[1] * 2, step[1] * 2),
				CFrame.new(0, step[2], 0) * lying,
				step[3]
			)
		end
		local ribs = if few then 12 else 24
		for i = 1, ribs do
			local turn = CFrame.Angles(0, i / ribs * math.pi * 2, 0)
			add("Block", Vector3.new(2.4, 1.6, 40), turn * CFrame.new(0, 3.2, -80) * Build.turn(-4.5, 0, 0), RIB)
		end
	end
	local around = (if side then 32 else 44) / (if few then 2 else 1)
	for i = 1, around do
		local turn = CFrame.Angles(0, i / around * math.pi * 2, 0)
		if not (side and turn.LookVector.Z * side < 0) then
			local size = Vector3.new(4.4, 1.6, 1.2)
			add("Block", size, turn * CFrame.new(0, if side then 2 else 9, -wide - 0.3), Paint.Green, true)
		end
	end
	local lamps: { Lamp } = {}
	for x = 0, 7 do
		for z = 0, 7 do
			local at = Vector3.new((x - 3.5) * CELL, if side then 1 else -1.4, (z - 3.5) * CELL)
			if side and at.Z * side < 0 then
				continue
			end
			local isBright = (x + z) % 2 == 0
			local part = add("Block", Vector3.new(LAMP, 1, LAMP), CFrame.new(at), OFF)
			-- The first row is the one behind the owner's guests.
			table.insert(lamps, { Part = part, X = at.X, Z = at.Z, Row = z, Light = isBright, Lit = false })
		end
	end

	local blazing: Lamp? = nil
	local function show(lamp: Lamp, lit: boolean)
		lamp.Lit = lit
		lamp.Part.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
		lamp.Part.Color = if not lit then OFF elseif lamp.Light then BRIGHT else DIM
	end
	return {
		Light = function(rows)
			for _, lamp in lamps do
				local wanted = lamp.Row + (lamp.X / CELL + 3.5) / 8 < rows
				if wanted ~= lamp.Lit then
					show(lamp, wanted)
				end
			end
		end,
		Over = function(at)
			local here = center:PointToObjectSpace(at)
			local best: Lamp?, least = nil, math.huge
			for _, lamp in lamps do
				local far = math.abs(lamp.X - here.X) + math.abs(lamp.Z - here.Z)
				if far < least then
					best, least = lamp, far
				end
			end
			if best ~= blazing then
				if blazing then
					show(blazing, blazing.Lit)
				end
				blazing = best
				if best and best.Lit then
					best.Part.Color = Color3.new(1, 1, 1)
				end
			end
		end,
		Place = function(at)
			for _, one in all do
				one.Part.CFrame = center * at * one.At
			end
		end,
		Cut = function(own, seam)
			for _, one in all do
				one.Part.Transparency = if (one.At.Position.Z - seam) * own > -1 then 0 else 1
			end
		end,
	}
end

return Ship
