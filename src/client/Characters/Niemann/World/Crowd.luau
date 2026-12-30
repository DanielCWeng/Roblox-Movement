--!strict
--[[
	Crowd: the people in the seats left and right of the stage, as shapes against the light. They bob while the show is on, jump
	up when something lands, and take pictures.
]]

local Build = require("../../../Model/Build")
local Glitter = require("../Glitter")

type Person = { Parts: { BasePart }, At: CFrame, Phase: number }
export type Crowd = { Center: CFrame, People: { Person }, Stands: { { Part: BasePart, At: CFrame } }, Up: number }

local ROWS, ROW_DEEP, ROW_HIGH = 3, 4.6, 3.4
local FIRST = 70 -- studs from the middle to the first row
local ARC = math.rad(50) -- half of what a stand covers
local TONES = { Color3.fromRGB(64, 40, 116), Color3.fromRGB(84, 46, 120), Color3.fromRGB(48, 32, 96) }
local HEAD = CFrame.new(0, 2.2, 0)

local Crowd = {}

function Crowd.new(folder: Instance, center: CFrame, simple: boolean, side: number?, rest: (number) -> ()): Crowd
	local crowd: Crowd = { Center = center, People = {}, Stands = {}, Up = 0 }
	if simple then
		return crowd
	end
	local function add(shape: Build.Shape, size: Vector3, at: CFrame, color: Color3, neon: boolean?): BasePart
		local part = Build.part(shape, size, center * at, color, {
			Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		return part
	end
	local seats, benches = 9, 5
	for wing = -1, 1, 2 do
		for row = 0, ROWS - 1 do
			local out, high = FIRST + row * ROW_DEEP, -4 + row * ROW_HIGH
			for i = 0, benches - 1 do
				local turn = wing * math.pi / 2 + ((i + 0.5) / benches * 2 - 1) * ARC
				local at = CFrame.Angles(0, turn, 0) * CFrame.new(0, high, out)
				if side and at.Position.Z * side < 0 then
					continue
				end
				local long = 2 * out * math.tan(ARC / benches) + 0.5
				local bench = add("Block", Vector3.new(long, 1, ROW_DEEP), at, Glitter.Night)
				local edge = at * CFrame.new(0, 0.6, -ROW_DEEP / 2)
				table.insert(crowd.Stands, { Part = bench, At = at })
				table.insert(crowd.Stands, {
					Part = add("Block", Vector3.new(long, 0.3, 0.3), edge, Glitter.Raspberry, true),
					At = edge,
				})
			end
			for i = 0, seats - 1 do
				local turn = wing * math.pi / 2 + ((i + 0.5 + row % 2 * 0.4) / seats * 2 - 1) * ARC
				local at = CFrame.Angles(0, turn, 0) * CFrame.new(0, high + 2, out)
				if side and at.Position.Z * side < 0 then
					continue
				end
				local tone = TONES[(i * 2 + row) % #TONES + 1]
				table.insert(crowd.People, {
					Parts = {
						add("Block", Vector3.new(3, 3, 1.4), at, tone),
						add("Ball", Vector3.one * 2, at * HEAD, tone),
					},
					At = at,
					Phase = (i * 0.37 + row * 0.61) % 1,
				})
			end
			rest(28)
		end
	end
	return crowd
end

-- time: seconds, any clock. loud: 0 they sit still, 1 they are on their feet.
function Crowd.move(crowd: Crowd, time: number, loud: number)
	local parts, frames = {}, {}
	for _, person in crowd.People do
		local wave = math.max(0, math.sin((time * (1.2 + loud) + person.Phase) * math.pi * 2))
		local at = crowd.Center * person.At * CFrame.new(0, wave * (0.25 + 1.1 * loud), 0)
		table.insert(parts, person.Parts[1])
		table.insert(frames, at)
		table.insert(parts, person.Parts[2])
		table.insert(frames, at * HEAD)
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- Somebody in the seats takes a picture.
function Crowd.flash(crowd: Crowd, count: number)
	for _ = 1, count do
		local person = crowd.People[math.random(1, math.max(1, #crowd.People))]
		if person then
			Glitter.flashbulb((crowd.Center * person.At * CFrame.new(0, 1.6, -1.6)).Position, 5)
		end
	end
end

function Crowd.fall(crowd: Crowd, seconds: number)
	local down = CFrame.new(0, -70 * seconds * seconds, 0)
	for _, person in crowd.People do
		person.Parts[1].CFrame = crowd.Center * down * person.At
		person.Parts[2].CFrame = crowd.Center * down * person.At * HEAD
	end
	for _, stand in crowd.Stands do
		stand.Part.CFrame = crowd.Center * down * stand.At
	end
end

function Crowd.cut(crowd: Crowd, side: number, seam: number)
	local function shown(at: CFrame): number
		return if (at.Position.Z - seam) * side > 0 then 0 else 1
	end
	for _, person in crowd.People do
		for _, part in person.Parts do
			part.Transparency = shown(person.At)
		end
	end
	for _, stand in crowd.Stands do
		stand.Part.Transparency = shown(stand.At)
	end
end

return Crowd
