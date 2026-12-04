--[[
	Pieces: chess-piece models built from parts (rook, pawn, knight, king) for projectiles, ghosts, trails and the
	checkmate topple.
	All pieces are anchored, non-colliding, and stand upright with their base at the model's pivot.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local Pieces = {}

local function cyl(model: Model, name: string, height: number, diameter: number, y: number, color: Color3, material: Enum.Material, transparency: number): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(height, diameter, diameter)
	p.CFrame = CFrame.new(0, y + height / 2, 0) * CFrame.Angles(0, 0, math.rad(90))
	p.Color = color
	p.Material = material
	p.Transparency = transparency
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = model
	return p
end

local function box(model: Model, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, transparency: number): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Transparency = transparency
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = model
	return p
end

local function finish(model: Model, base: BasePart): Model
	model.PrimaryPart = base
	-- Pivot at the bottom centre of the piece.
	model.WorldPivot = CFrame.new(0, 0, 0)
	return model
end

-- Total height of the rook at scale 1 (base plate to merlon tops).
function Pieces.rookHeight(): number
	local S = Config.Rook.Shape
	return S.BasePlate.H + S.Flare.H + S.Collar.H + S.Body.H + S.Neck.H + S.Crown.H + S.Merlons.H
end

-- A Staunton-style rook (Config.Rook.Shape), base at the model's pivot. Bottom to top: base plate, tapered flare,
-- collar ring, tapered body (narrower at the bottom), neck ring, crown with a shallow hollow, six merlons.
-- Tapers are stacked thin slices, too fine to see as steps from the gameplay camera.
function Pieces.rook(scale: number, color: Color3, material: Enum.Material?, transparency: number?): Model
	local S = Config.Rook.Shape
	local m = Instance.new("Model")
	m.Name = "Rook"
	local mat = material or Enum.Material.Metal
	local tr = transparency or 0
	local y = 0

	local base = cyl(m, "BasePlate", S.BasePlate.H * scale, S.BasePlate.D * scale, y, color, mat, tr)
	y += S.BasePlate.H * scale

	local function taper(name: string, spec: any)
		local h = spec.H * scale / spec.Slices
		for i = 1, spec.Slices do
			local alpha = (i - 0.5) / spec.Slices
			local d = (spec.DBottom + (spec.DTop - spec.DBottom) * alpha) * scale
			cyl(m, name .. i, h, d, y, color, mat, tr)
			y += h
		end
	end

	taper("Flare", S.Flare)
	cyl(m, "Collar", S.Collar.H * scale, S.Collar.D * scale, y, color, mat, tr)
	y += S.Collar.H * scale
	taper("Body", S.Body)
	cyl(m, "Neck", S.Neck.H * scale, S.Neck.D * scale, y, color, mat, tr)
	y += S.Neck.H * scale

	-- Crown: a solid drum, then a rim ring around a shallow hollow (its floor is shaded darker so it reads as a recess).
	local C = S.Crown
	local floorH = (C.H - C.RecessDepth) * scale
	cyl(m, "Crown", floorH, C.D * scale, y, color, mat, tr)
	y += floorH
	local outerR = C.D / 2 * scale
	local rimDepth = C.RimThickness * scale
	local innerD = (C.D - 2 * C.RimThickness) * scale
	local shade = Config.Rook.RecessShade
	local dark = Color3.new(color.R * shade, color.G * shade, color.B * shade)
	cyl(m, "Recess", 0.02 * scale, innerD, y, dark, mat, tr)
	local rimH = C.RecessDepth * scale
	local segW = 2 * outerR * math.tan(math.pi / C.RimSegments) + 0.02 * scale
	for i = 0, C.RimSegments - 1 do
		local a = i / C.RimSegments * math.pi * 2
		local r = outerR - rimDepth / 2
		box(
			m,
			"Rim",
			Vector3.new(segW, rimH, rimDepth),
			CFrame.new(0, y + rimH / 2, 0) * CFrame.Angles(0, -a, 0) * CFrame.new(0, 0, -r),
			color,
			mat,
			tr
		)
	end
	y += rimH

	-- Battlements: merlons evenly spaced around the rim, with clear gaps between them.
	local M = S.Merlons
	for i = 0, M.Count - 1 do
		local a = (i + 0.5) / M.Count * math.pi * 2
		local r = outerR - M.Depth * scale / 2
		box(
			m,
			"Merlon",
			Vector3.new(M.Width * scale, M.H * scale, M.Depth * scale),
			CFrame.new(0, y + M.H * scale / 2, 0) * CFrame.Angles(0, -a, 0) * CFrame.new(0, 0, -r),
			color,
			mat,
			tr
		)
	end
	return finish(m, base)
end

function Pieces.pawn(scale: number, color: Color3, material: Enum.Material?, transparency: number?): Model
	local m = Instance.new("Model")
	m.Name = "Pawn"
	local mat = material or Enum.Material.Neon
	local tr = transparency or 0
	local base = cyl(m, "Base", 0.5 * scale, 2.2 * scale, 0, color, mat, tr)
	cyl(m, "Body", 1.8 * scale, 1.1 * scale, 0.5 * scale, color, mat, tr)
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.one * 1.4 * scale
	head.CFrame = CFrame.new(0, 2.8 * scale, 0)
	head.Color = color
	head.Material = mat
	head.Transparency = tr
	head.Anchored = true
	head.CanCollide = false
	head.CanQuery = false
	head.CanTouch = false
	head.CastShadow = false
	head.Parent = m
	return finish(m, base)
end

function Pieces.knight(scale: number, color: Color3, material: Enum.Material?, transparency: number?): Model
	local m = Instance.new("Model")
	m.Name = "Knight"
	local mat = material or Enum.Material.Neon
	local tr = transparency or 0
	local base = cyl(m, "Base", 0.5 * scale, 2.2 * scale, 0, color, mat, tr)
	box(m, "Neck", Vector3.new(1.0, 2.0, 1.2) * scale, CFrame.new(0, 1.5 * scale, 0.2 * scale) * CFrame.Angles(math.rad(-15), 0, 0), color, mat, tr)
	box(m, "Head", Vector3.new(0.9, 0.9, 1.8) * scale, CFrame.new(0, 2.5 * scale, -0.5 * scale) * CFrame.Angles(math.rad(-25), 0, 0), color, mat, tr)
	box(m, "Ear", Vector3.new(0.4, 0.6, 0.4) * scale, CFrame.new(0, 3.1 * scale, 0.1 * scale), color, mat, tr)
	return finish(m, base)
end

-- A king (the checkmate topple): base, tapered body, collar, crown and a cross on top.
function Pieces.king(scale: number, color: Color3, material: Enum.Material?, transparency: number?): Model
	local m = Instance.new("Model")
	m.Name = "King"
	local mat = material or Enum.Material.SmoothPlastic
	local tr = transparency or 0
	local base = cyl(m, "Base", 0.45 * scale, 2.4 * scale, 0, color, mat, tr)
	cyl(m, "Flare", 0.3 * scale, 2.0 * scale, 0.45 * scale, color, mat, tr)
	local y = 0.75 * scale
	local slices = 8
	for i = 0, slices - 1 do
		local t = i / (slices - 1)
		local d = (1.6 - 0.6 * t) * scale
		cyl(m, "Body" .. i, 0.36 * scale, d, y, color, mat, tr)
		y += 0.36 * scale
	end
	cyl(m, "Collar", 0.18 * scale, 1.5 * scale, y, color, mat, tr)
	y += 0.18 * scale
	cyl(m, "Crown", 0.55 * scale, 1.25 * scale, y, color, mat, tr)
	y += 0.55 * scale
	box(m, "CrossV", Vector3.new(0.28, 0.9, 0.28) * scale, CFrame.new(0, y + 0.45 * scale, 0), color, mat, tr)
	box(m, "CrossH", Vector3.new(0.75, 0.26, 0.28) * scale, CFrame.new(0, y + 0.55 * scale, 0), color, mat, tr)
	return finish(m, base)
end

-- Move every part's transparency towards 1 over `seconds`, then destroy.
function Pieces.fadeOut(model: Model, seconds: number)
	local TweenService = game:GetService("TweenService")
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			TweenService:Create(p, TweenInfo.new(seconds), { Transparency = 1 }):Play()
		end
	end
	task.delay(seconds + 0.05, function()
		model:Destroy()
	end)
end

return Pieces
