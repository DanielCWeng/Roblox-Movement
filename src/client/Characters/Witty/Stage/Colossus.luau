--!strict
--[[
	Colossus: the Big King as large as he really is, under a dust sheet, somewhere behind the map. He looks at his friend
	first. Afterwards he ducks, and what comes up on the board is as much of him as fits.
]]

local Build = require("../../../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Giant = require("../Giant")
local Paint = require("../Paint")

export type Pose = {
	Up: number, -- 0 under the ground, 1 at his full height
	Bare: number, -- 0 covered, 1 the sheet is gone
	Eyes: number?,
	Look: { number }?,
	Lean: number?,
	Down: number?, -- studs he bends his knees, if he had any
}
export type Colossus = { Pose: (pose: Pose) -> (), Destroy: () -> () }

local HEIGHT = 92 -- studs
local BEHIND, OUTSIDE = 64, 64 -- behind his friend in the scene; outside the map for everybody else
local PLANKS = 22
local CLOTH, FOLD = Color3.fromRGB(226, 212, 184), Color3.fromRGB(196, 178, 150)

local Colossus = {}
Colossus.Height = HEIGHT

-- close: in the picture of a scene. Otherwise at the edge of the world, where he covers nobody.
function Colossus.place(origin: CFrame, close: boolean): CFrame
	if close then
		return origin * CFrame.new(0, 0, BEHIND)
	end
	local out = Paint.flat(origin.Position)
	local far = Config.Place.Table.HalfSize + OUTSIDE
	return CFrame.lookAlong(Vector3.new(out.X * far, origin.Position.Y, out.Z * far), -out)
end

-- A sheet hangs in folds: every second plank lies further in.
local function sheet(parent: Instance): { { Part: BasePart, At: CFrame, Turn: number } }
	local h = HEIGHT
	local list = {}
	local function add(shape: Build.Shape, size: Vector3, at: CFrame, color: Color3, turn: number)
		local part = Build.part(shape, size * h, CFrame.identity, color, {
			Anchored = true,
			Shadow = false,
			Material = Enum.Material.Fabric,
		})
		part.Parent = parent
		table.insert(list, { Part = part, At = CFrame.new(at.Position * h) * at.Rotation, Turn = turn })
	end
	for i = 1, PLANKS do
		local turn = i / PLANKS * math.pi * 2
		local isIn = i % 2 == 0
		local place = CFrame.Angles(0, turn, 0)
			* CFrame.new(0, 0.4, if isIn then -0.262 else -0.29)
			* Build.turn(9, 0, 0)
		add("Block", Vector3.new(0.1, 0.84 - 0.015 * (i % 3), 0.03), place, if isIn then FOLD else CLOTH, turn)
	end
	add("Ball", Vector3.new(0.46, 0.36, 0.46), CFrame.new(0, 0.8, 0), CLOTH, 0)
	add("Ball", Vector3.new(0.17, 0.34, 0.17), CFrame.new(0, 1, 0), FOLD, 0)
	return list
end

function Colossus.new(at: CFrame, parent: Instance): Colossus
	local giant = Giant.new(HEIGHT, parent)
	local cloth = Instance.new("Model")
	cloth.Name = "Sheet"
	cloth.Parent = parent
	local folds = sheet(cloth)
	return {
		Pose = function(pose)
			local lift = -(1 - pose.Up) * HEIGHT * 1.2 - (pose.Down or 0)
			local bare = pose.Bare
			-- Hands at his sides until the sheet is off.
			local tucked = 1 - math.clamp(bare * 1.6 - 0.6, 0, 1)
			giant:Pose(at, {
				Lift = lift,
				Eyes = pose.Eyes or 0,
				Look = pose.Look,
				Lean = pose.Lean,
				LeftHand = Giant.Rest.Left:Lerp(CFrame.new(-0.13, 0.3, 0), tucked),
				RightHand = Giant.Rest.Right:Lerp(CFrame.new(0.13, 0.3, 0), tucked),
			})
			for i, one in folds do
				-- It goes off to one side, the upper end first, and takes its folds along.
				local late = math.clamp(bare * 1.5 - (math.sin(one.Turn) * 0.5 + 0.5) * 0.5, 0, 1)
				local slide = late * late
				one.Part.CFrame = at
					* CFrame.new(0.55 * HEIGHT * late, lift - 1.25 * HEIGHT * slide, -0.12 * HEIGHT * late)
					* CFrame.Angles(0, 0, -1.1 * late)
					* one.At
					* CFrame.Angles(0.05 * math.sin(bare * 14 + i), 0, 0)
				one.Part.Transparency = if late >= 1 then 1 else 0
			end
		end,
		Destroy = function()
			giant.Model:Destroy()
			cloth:Destroy()
		end,
	}
end

return Colossus
