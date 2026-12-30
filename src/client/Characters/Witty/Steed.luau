--!strict
--[[
	Steed: the ghost knight. A chess piece that has grown four short legs and a tail of squares and is very proud of them.
	The loyal one, the one he throws and rides, and the ones under the grass in his domain are all this one, in different sizes.
]]

local Build = require("../../Model/Build")
local Paint = require("./Paint")
local Pieces = require("../../Model/Pieces")

export type Stance = {
	Gallop: number?, -- radians: where the legs are
	Reach: number?, -- degrees they swing
	Pitch: number?, -- degrees, nose up is positive
	Roll: number?,
	Tuck: number?, -- 0 to 1: legs pulled up, for jumps
	Squash: number?, -- 1 is as built
}
export type Steed = {
	Model: Model,
	Height: number,
	Pose: (self: Steed, feet: CFrame, stance: Stance?) -> (),
	Fade: (self: Steed, share: number) -> (), -- 0 as it is, 1 gone
}

local LEGS = 0.27 -- share of the height
local PIECE = 0.8
local GLASS = 0.12
local TAIL = 3
local FRONT = { 1, -1, -1, 1 } -- diagonal pairs move together, as a trot does

local Steed = {}

function Steed.new(height: number, parent: Instance?, simple: boolean?): Steed
	local model = Instance.new("Model")
	model.Name = "Steed"
	local piece = Pieces.piece("Knight", height * PIECE, {
		Color = Paint.Ghost,
		Trim = Paint.Indigo,
		Material = Enum.Material.Neon,
		Detail = if simple then 0.4 else 1,
	})
	piece.Parent = model
	local legs, hoofs, tail = {}, {}, {}
	local width = height * 0.085
	local function part(shape: Build.Shape, size: Vector3, color: Color3, material: Enum.Material?): BasePart
		local made =
			Build.part(shape, size, CFrame.identity, color, { Anchored = true, Material = material, Shadow = false })
		made.Parent = model
		return made
	end
	for i = 1, 4 do
		legs[i] = part("Block", Vector3.new(width, height * LEGS, width), Paint.Ghost, Enum.Material.Neon)
		hoofs[i] = part("Block", Vector3.new(width * 1.35, height * 0.075, width * 1.6), Paint.Indigo)
	end
	for i = 1, TAIL do
		tail[i] = part("Block", Vector3.one * height * (0.13 - 0.025 * i), Paint.Leaf, Enum.Material.Neon)
	end

	local all: { { Part: BasePart, Own: number } } = {}
	for _, thing in model:GetDescendants() do
		if thing:IsA("BasePart") and thing.Name ~= "Root" then
			local ghostly = thing.Material == Enum.Material.Neon
			thing.Transparency = if ghostly then GLASS else 0
			thing.CastShadow = false
			table.insert(all, { Part = thing, Own = thing.Transparency })
		end
	end
	model.Parent = parent or workspace:FindFirstChild("Effects")

	local shown = 0
	return {
		Model = model,
		Height = height,
		Pose = function(_, feet, stance)
			local s: Stance = stance or {}
			local gallop, reach, tuck = s.Gallop or 0, s.Reach or 0, s.Tuck or 0
			local hips = height * LEGS * (1 - 0.35 * tuck) * (s.Squash or 1)
			local body = feet * CFrame.new(0, hips, 0) * CFrame.Angles(math.rad(s.Pitch or 0), 0, math.rad(s.Roll or 0))
			piece:PivotTo(body)
			for i = 1, 4 do
				local side, ahead = if i % 2 == 1 then -1 else 1, if i <= 2 then -1 else 1
				local swing = math.sin(gallop + (if FRONT[i] > 0 then 0 else math.pi)) * reach
				local lift = math.max(0, math.cos(gallop + (if FRONT[i] > 0 then 0 else math.pi))) * reach / 90
				local fold = tuck * ahead * 48
				local hip = body
					* CFrame.new(side * height * 0.11, 0.02, ahead * height * 0.11)
					* CFrame.Angles(math.rad(swing + fold), 0, 0)
				local long = height * LEGS * (1 - 0.3 * lift - 0.25 * tuck) * (s.Squash or 1)
				legs[i].Size = Vector3.new(width, long, width)
				legs[i].CFrame = hip * CFrame.new(0, -long / 2, 0)
				hoofs[i].CFrame = hip * CFrame.new(0, -long + height * 0.03, -width * 0.15)
			end
			local at = body * CFrame.new(0, height * 0.1, height * 0.2)
			for i, square in tail do
				local sway = math.sin(gallop * 0.5 - i * 0.7) * 0.35
				at *= CFrame.Angles(0.5 - 0.25 * i + sway * 0.4, sway, 0) * CFrame.new(0, 0, height * 0.1)
				square.CFrame = at * CFrame.Angles(0, 0, i * 0.5)
			end
		end,
		Fade = function(_, share)
			if share == shown then
				return
			end
			shown = share
			for _, one in all do
				one.Part.Transparency = one.Own + (1 - one.Own) * math.clamp(share, 0, 1)
			end
		end,
	}
end

return Steed
