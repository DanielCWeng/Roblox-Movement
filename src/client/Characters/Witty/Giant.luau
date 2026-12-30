--!strict
--[[
	Giant: the Big King. A dark wooden king with two green eyes, a brass cross he can take off like a hat, and two hands that
	have never been seen attached to anything. Built once, posed by numbers; the fight, the awakening scene and the shadow at
	his friend's feet use the same one. Everything is in shares of the height; the origin is the floor under his base.
]]

local Build = require("../../Model/Build")
local Paint = require("./Paint")
local Pieces = require("../../Model/Pieces")

export type Stance = {
	Lean: number?, -- degrees, forward is positive: he tips over the rim of his base
	Roll: number?, -- degrees, over the right rim is positive
	Turn: number?, -- degrees
	Lift: number?, -- studs
	Squash: number?, -- 1 is as built, lower is shorter and wider
	LeftHand: CFrame?, -- in shares of the height, from the floor under him
	RightHand: CFrame?,
	Cross: CFrame?, -- likewise; without it the cross sits on his head
	Crooked: number?, -- degrees the cross leans where it sits
	Eyes: number?, -- 0 closed, 1 open
	Look: { number }?, -- where the pupils go: right, up, each -1 to 1
}
export type Giant = {
	Model: Model,
	Height: number,
	Pose: (self: Giant, feet: CFrame, stance: Stance?) -> (),
	Tint: (self: Giant, share: number) -> (), -- 1: all of him white, for the moment he is hit
	Fade: (self: Giant, share: number) -> (), -- 1: gone, on this screen only
}

local WOOD, WOOD_LIGHT = Color3.fromRGB(76, 62, 118), Color3.fromRGB(128, 112, 176)
local BRASS = Color3.fromRGB(233, 184, 84)
local STOUT = 1.36 -- wider than a king from the box
local RIM = 0.19 * STOUT -- half the width of the base
local EYE_AT, EYE_APART, FACE = 0.6, 0.06, 0.106 -- of the height: up, sideways, forward
local REST = {
	Left = CFrame.new(-0.29, 0.36, -0.06) * Build.turn(0, 12, 8),
	Right = CFrame.new(0.29, 0.36, -0.06) * Build.turn(0, -12, -8),
}

local Giant = {}
Giant.Rest = REST

-- A mitten: the palm looks to the middle, the fingers down.
local function hand(height: number, side: number): Model
	local h = height
	local parts = {
		Build.part("Ball", Vector3.new(0.085, 0.125, 0.13) * h, CFrame.identity, WOOD),
		Build.disc(0.115 * h, 0.03 * h, CFrame.new(0, 0.07 * h, 0), BRASS),
		Build.disc(0.095 * h, 0.03 * h, CFrame.new(0, 0.092 * h, 0), WOOD_LIGHT),
		Build.part(
			"Ball",
			Vector3.new(0.045, 0.085, 0.045) * h,
			CFrame.new(-side * 0.025 * h, -0.015 * h, -0.065 * h) * Build.turn(38, 0, 0),
			WOOD
		),
	}
	for i = -1, 1 do
		table.insert(
			parts,
			Build.part(
				"Ball",
				Vector3.new(0.05, 0.085, 0.042) * h,
				CFrame.new(-side * 0.012 * h, -0.065 * h, i * 0.041 * h) * Build.turn(0, 0, -side * 16),
				WOOD_LIGHT
			)
		)
	end
	return Build.model(if side < 0 then "LeftHand" else "RightHand", parts)
end

local function crossOf(height: number): Model
	local h = height
	return Build.model("Cross", {
		Build.part("Ball", Vector3.one * 0.045 * h, CFrame.new(0, 0.012 * h, 0), BRASS),
		Build.part("Block", Vector3.new(0.034, 0.17, 0.034) * h, CFrame.new(0, 0.1 * h, 0), BRASS),
		Build.part("Block", Vector3.new(0.125, 0.036, 0.036) * h, CFrame.new(0, 0.118 * h, 0), BRASS),
	})
end

function Giant.new(height: number, parent: Instance?): Giant
	local model = Instance.new("Model")
	model.Name = "BigKing"
	local king = Pieces.piece("King", height, { Color = WOOD, Trim = BRASS, Material = Enum.Material.Wood })
	local turned: { { Part: BasePart, At: CFrame, Size: Vector3 } } = {}
	for _, part in king:GetChildren() do
		-- The piece has a small cross of its own; his can be taken off.
		if part:IsA("BasePart") and part.Name ~= "Root" and part.Position.Y <= 0.93 * height then
			local size = part.Size
			local wide = (part :: any).Shape == Enum.PartType.Cylinder -- they lie on their side: X is up
			table.insert(turned, {
				Part = part,
				At = part.CFrame,
				Size = if wide then Vector3.new(size.X, size.Y * STOUT, size.Z * STOUT) else size,
			})
		end
	end
	for _, one in turned do
		local weld = one.Part:FindFirstChildOfClass("Weld")
		if weld then
			weld:Destroy()
		end
		one.Part.Anchored = true
		one.Part.Parent = model
	end
	king:Destroy()
	local eyes: { BasePart }, pupils: { BasePart } = {}, {}
	local function loose(shape: Build.Shape, size: Vector3, color: Color3, neon: boolean): BasePart
		local part = Build.part(shape, size * height, CFrame.identity, color, {
			Anchored = true,
			Shadow = false,
			Material = if neon then Enum.Material.Neon else nil,
		})
		part.Parent = model
		return part
	end
	for i = 1, 2 do
		eyes[i] = loose("Ball", Vector3.new(0.068, 0.084, 0.036), Paint.Green, true)
		pupils[i] = loose("Ball", Vector3.new(0.03, 0.04, 0.014), Paint.Night, false)
	end
	local brow = loose("Block", Vector3.new(0.21, 0.022, 0.05), WOOD_LIGHT, false)
	local moustache: { BasePart } = {}
	for i = 1, 2 do
		moustache[i] = loose("Wedge", Vector3.new(0.024, 0.036, 0.095), Paint.Bone, false)
	end
	local cross, left, right = crossOf(height), hand(height, -1), hand(height, 1)
	cross.Parent, left.Parent, right.Parent = model, model, model
	model.Parent = parent or workspace:FindFirstChild("Effects")

	local solid: { { Part: BasePart, Color: Color3 } } = {}
	for _, thing in model:GetDescendants() do
		if thing:IsA("BasePart") and thing.Name ~= "Root" then
			table.insert(solid, { Part = thing, Color = thing.Color })
		end
	end
	local function scaled(at: CFrame): CFrame
		return CFrame.new(at.Position * height) * at.Rotation
	end

	local tinted, faded = 0, 0
	return {
		Model = model,
		Height = height,
		Pose = function(_, feet, stance)
			local s: Stance = stance or {}
			local lean, roll = math.rad(s.Lean or 0), math.rad(s.Roll or 0)
			local rim = RIM * height
			local floor = feet * CFrame.new(0, s.Lift or 0, 0) * CFrame.Angles(0, math.rad(s.Turn or 0), 0)
			-- He never sinks into the ground: he turns over the edge of his foot.
			local over = Vector3.new(
				if roll > 0 then rim elseif roll < 0 then -rim else 0,
				0,
				if lean > 0 then -rim elseif lean < 0 then rim else 0
			)
			local body = floor * CFrame.new(over) * CFrame.Angles(-lean, 0, -roll) * CFrame.new(-over)
			local tall = s.Squash or 1
			local wide = 1 / math.sqrt(tall)
			for _, one in turned do
				local size, place = one.Size, one.At
				one.Part.Size = if one.Part:IsA("Part") and one.Part.Shape == Enum.PartType.Cylinder
					then Vector3.new(size.X * tall, size.Y * wide, size.Z * wide)
					else size
				one.Part.CFrame = body * CFrame.new(place.Position * Vector3.new(wide, tall, wide)) * place.Rotation
			end
			local open = s.Eyes or 1
			local look = s.Look or { 0, 0 }
			for i, eye in eyes do
				local side = if i == 1 then -1 else 1
				local at = body
					* CFrame.new(Vector3.new(side * EYE_APART, EYE_AT * tall, -FACE * wide) * height)
					* CFrame.Angles(0, -side * 0.35, 0)
				eye.Size = Vector3.new(0.068, math.max(0.006, 0.084 * open), 0.036) * height
				eye.CFrame = at
				pupils[i].CFrame = at * CFrame.new(Vector3.new(0.014 * look[1], 0.018 * look[2], -0.013) * height)
				pupils[i].Transparency = if open > 0.4 then 0 else 1
				moustache[i].CFrame = body
					* CFrame.new(Vector3.new(side * 0.046, EYE_AT * tall - 0.078, -FACE * wide - 0.012) * height)
					* CFrame.Angles(0, -side * math.pi / 2, 0)
					* CFrame.Angles(math.rad(-10), 0, 0)
			end
			brow.CFrame = body
				* CFrame.new(Vector3.new(0, EYE_AT * tall + 0.062 + 0.008 * look[2], -FACE * wide) * height)
			cross:PivotTo(
				if s.Cross
					then floor * scaled(s.Cross)
					else body * CFrame.new(0, 0.92 * height * tall, 0) * CFrame.Angles(
						0,
						0,
						math.rad(s.Crooked or 0)
					)
			)
			left:PivotTo(floor * scaled(s.LeftHand or REST.Left))
			right:PivotTo(floor * scaled(s.RightHand or REST.Right))
		end,
		Tint = function(_, share)
			if share ~= tinted then
				tinted = share
				for _, one in solid do
					one.Part.Color = one.Color:Lerp(Paint.Bone, share)
				end
			end
		end,
		Fade = function(_, share)
			if share ~= faded then
				faded = share
				for _, one in solid do
					one.Part.LocalTransparencyModifier = share
				end
			end
		end,
	}
end

return Giant
