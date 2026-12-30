--!strict
-- StormPawn: a knee-high pawn with antennae, two feet and an opinion. Six of them are a storm.

local Build = require("../../Model/Build")
local Paint = require("./Paint")
local Pieces = require("../../Model/Pieces")

export type Stance = {
	Step: number?, -- radians: which foot is in front
	Reach: number?, -- studs a foot goes forward
	Hop: number?, -- studs off the floor
	Pitch: number?,
	Roll: number?,
	Squash: number?, -- 1 is as built; less is flatter and wider
	Swing: number?, -- of the antennae, radians
}
export type StormPawn = {
	Model: Model,
	Pose: (self: StormPawn, feet: CFrame, stance: Stance?) -> (),
	Fade: (self: StormPawn, share: number) -> (),
}

local FEET = 0.1 -- share of the height
local StormPawn = {}

function StormPawn.new(height: number, detail: number, parent: Instance?): StormPawn
	local model = Instance.new("Model")
	model.Name = "StormPawn"
	local piece = Pieces.piece("Pawn", height * (1 - FEET), { Color = Paint.Bone, Trim = Paint.Leaf, Detail = 0.4 })
	piece.Parent = model
	local function part(shape: Build.Shape, size: Vector3, color: Color3, neon: boolean?): BasePart
		local made = Build.part(shape, size, CFrame.identity, color, {
			Anchored = true,
			Material = if neon then Enum.Material.Neon else nil,
			Shadow = false,
		})
		made.Parent = model
		return made
	end
	local feet = {}
	for i = 1, 2 do
		feet[i] = part("Ball", Vector3.new(0.2, 0.15, 0.32) * height, Paint.Indigo)
	end
	local springs, tips, eyes = {}, {}, {}
	for i = 1, 2 do
		springs[i] = part("Block", Vector3.new(0.035, 0.24, 0.035) * height, Paint.Indigo)
		tips[i] = part("Ball", Vector3.one * 0.12 * height, Paint.Green, true)
		if detail > 0.5 then
			eyes[i] = part("Ball", Vector3.new(0.055, 0.1, 0.03) * height, Paint.Night)
		end
	end
	local all = {}
	for _, thing in model:GetDescendants() do
		if thing:IsA("BasePart") and thing.Name ~= "Root" then
			table.insert(all, thing)
		end
	end
	model.Parent = parent or workspace:FindFirstChild("Effects")

	local shown = 0
	return {
		Model = model,
		Pose = function(_, at, stance)
			local s: Stance = stance or {}
			local step, reach = s.Step or 0, s.Reach or 0
			local ground = at * CFrame.new(0, s.Hop or 0, 0)
			for i, foot in feet do
				local side = if i == 1 then -1 else 1
				local ahead = math.sin(step) * side * reach
				local up = math.max(0, math.cos(step) * side) * reach * 0.6
				foot.CFrame = ground * CFrame.new(side * 0.13 * height, up + 0.07 * height, ahead)
			end
			local body = ground
				* CFrame.new(0, FEET * height * (s.Squash or 1), 0)
				* CFrame.Angles(math.rad(s.Pitch or 0), 0, math.rad(s.Roll or 0))
			piece:PivotTo(body)
			local head = body * CFrame.new(0, 0.78 * height * (1 - FEET), 0)
			for i = 1, 2 do
				local side = if i == 1 then -1 else 1
				local root = head
					* CFrame.new(side * 0.08 * height, 0.14 * height, 0)
					* CFrame.Angles(s.Swing or 0, 0, -side * 0.42)
				springs[i].CFrame = root * CFrame.new(0, 0.12 * height, 0)
				tips[i].CFrame = root * CFrame.new(0, 0.26 * height, 0)
				if eyes[i] then
					eyes[i].CFrame = head * CFrame.new(side * 0.075 * height, 0.02 * height, -0.165 * height)
				end
			end
		end,
		Fade = function(_, share)
			if share ~= shown then
				shown = share
				for _, thing in all do
					thing.Transparency = share
				end
			end
		end,
	}
end

return StormPawn
