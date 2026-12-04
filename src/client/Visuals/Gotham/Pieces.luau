--[[
	Pieces: simple chess-piece models built from parts (rook, pawn, knight) for projectiles, ghosts and trails.
	All pieces are anchored, non-colliding, and stand upright with their base at the model's pivot.
]]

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

function Pieces.rook(scale: number, color: Color3, material: Enum.Material?, transparency: number?): Model
	local m = Instance.new("Model")
	m.Name = "Rook"
	local mat = material or Enum.Material.Metal
	local tr = transparency or 0
	local base = cyl(m, "Base", 0.6 * scale, 2.6 * scale, 0, color, mat, tr)
	cyl(m, "Body", 2.2 * scale, 1.8 * scale, 0.6 * scale, color, mat, tr)
	cyl(m, "Crown", 0.5 * scale, 2.4 * scale, 2.8 * scale, color, mat, tr)
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2
		box(m, "Battlement", Vector3.one * 0.6 * scale, CFrame.new(math.cos(a) * 0.85 * scale, 3.6 * scale, math.sin(a) * 0.85 * scale), color, mat, tr)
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
