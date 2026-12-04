--[[
	ArenaBuilder: builds the practice arena ("the Studio") at server start from Config.Arena.
	A chessboard floor, black-and-gold walls, four giant rook towers in the corners, studio lights and a big
	screen. Pure decoration plus the floor; nothing here affects combat rules.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Vec = require(Shared.Util.Vec)

local ArenaBuilder = {}

local A = Config.Arena

local function part(props: { [string]: any }, parent: Instance): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

local function rookTower(position: Vector3, parent: Instance)
	local model = Instance.new("Model")
	model.Name = "RookTower"
	local black, gold = Vec.color(A.Black), Vec.color(A.Gold)
	local base = part({
		Name = "Base",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(4, 16, 16),
		CFrame = CFrame.new(position + Vector3.new(0, 2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = black,
		Material = Enum.Material.SmoothPlastic,
	}, model)
	part({
		Name = "Trim",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1, 16.6, 16.6),
		CFrame = base.CFrame * CFrame.new(2.2, 0, 0),
		Color = gold,
		Material = Enum.Material.Metal,
	}, model)
	part({
		Name = "Body",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(22, 12, 12),
		CFrame = CFrame.new(position + Vector3.new(0, 15, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = black,
		Material = Enum.Material.SmoothPlastic,
	}, model)
	part({
		Name = "Crown",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(3, 15, 15),
		CFrame = CFrame.new(position + Vector3.new(0, 27.5, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = black,
		Material = Enum.Material.SmoothPlastic,
	}, model)
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		part({
			Name = "Battlement",
			Size = Vector3.new(3.4, 3, 3.4),
			CFrame = CFrame.new(position + Vector3.new(math.cos(a) * 6, 30.5, math.sin(a) * 6)),
			Color = gold,
			Material = Enum.Material.Metal,
		}, model)
	end
	model.Parent = parent
end

function ArenaBuilder.build(): Vector3
	local folder = Instance.new("Folder")
	folder.Name = "Arena"
	local size = A.Size
	local n = A.SquaresPerSide
	local sq = size / n
	local half = size / 2
	local black, white, gold = Vec.color(A.Black), Vec.color(A.White), Vec.color(A.Gold)

	-- Chessboard floor (top surface at y = 0).
	local floor = Instance.new("Model")
	floor.Name = "Floor"
	for x = 0, n - 1 do
		for z = 0, n - 1 do
			part({
				Name = "Square",
				Size = Vector3.new(sq, 2, sq),
				Position = Vector3.new(-half + sq * (x + 0.5), -1, -half + sq * (z + 0.5)),
				Color = if (x + z) % 2 == 0 then white else black,
				Material = Enum.Material.SmoothPlastic,
				Reflectance = 0.05,
			}, floor)
		end
	end
	-- A wider dark base under the board so falling off the edge isn't possible.
	part({
		Name = "Base",
		Size = Vector3.new(size + 40, 2, size + 40),
		Position = Vector3.new(0, -2.5, 0),
		Color = black,
		Material = Enum.Material.Slate,
	}, floor)
	floor.Parent = folder

	-- Walls with a gold trim line.
	local walls = Instance.new("Model")
	walls.Name = "Walls"
	local h = A.WallHeight
	for _, spec in {
		{ Vector3.new(0, h / 2, -half - 1), Vector3.new(size + 4, h, 2) },
		{ Vector3.new(0, h / 2, half + 1), Vector3.new(size + 4, h, 2) },
		{ Vector3.new(-half - 1, h / 2, 0), Vector3.new(2, h, size + 4) },
		{ Vector3.new(half + 1, h / 2, 0), Vector3.new(2, h, size + 4) },
	} do
		part({ Name = "Wall", Position = spec[1], Size = spec[2], Color = black, Material = Enum.Material.SmoothPlastic }, walls)
		part({
			Name = "Trim",
			Position = spec[1] + Vector3.new(0, -h / 2 + 3, 0),
			Size = spec[2] * Vector3.new(1, 0, 1) + Vector3.new(0.4, 0.6, 0.4),
			Color = gold,
			Material = Enum.Material.Neon,
		}, walls)
	end
	walls.Parent = folder

	-- Corner rook towers.
	for _, c in { Vector3.new(-1, 0, -1), Vector3.new(1, 0, -1), Vector3.new(-1, 0, 1), Vector3.new(1, 0, 1) } do
		rookTower(c * (half - 12), folder)
	end

	-- The "stream screen" on the far wall.
	local screen = part({
		Name = "StreamScreen",
		Size = Vector3.new(48, 22, 1),
		Position = Vector3.new(0, h / 2 + 2, -half + 0.6),
		Color = Color3.fromRGB(12, 12, 16),
		Material = Enum.Material.SmoothPlastic,
	}, folder)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Back
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 20
	sg.Parent = screen
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "THE STUDIO\n<font size=\"60\" color=\"#D4AF37\">practice room</font>"
	label.RichText = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextSize = 110
	label.Parent = sg

	-- Studio lights.
	for _, p in { Vector3.new(-40, h - 2, -40), Vector3.new(40, h - 2, -40), Vector3.new(-40, h - 2, 40), Vector3.new(40, h - 2, 40) } do
		local lamp = part({
			Name = "Lamp",
			Size = Vector3.new(3, 1, 3),
			Position = p,
			Color = Vec.color(A.LightColor),
			Material = Enum.Material.Neon,
			CanCollide = false,
		}, folder)
		local light = Instance.new("PointLight")
		light.Range = 60
		light.Brightness = 1.5
		light.Color = Vec.color(A.LightColor)
		light.Parent = lamp
	end

	-- Spawn platform styling.
	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if spawn then
		spawn.Color = gold
		spawn.Material = Enum.Material.Metal
		spawn.Transparency = 0
		spawn.CanCollide = true
		local decal = spawn:FindFirstChildOfClass("Decal")
		if decal then
			decal:Destroy()
		end
	end

	-- Atmosphere.
	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local atmo = Instance.new("Atmosphere")
		atmo.Density = 0.25
		atmo.Haze = 1
		atmo.Color = Color3.fromRGB(60, 52, 40)
		atmo.Parent = Lighting
	end

	folder.Parent = workspace
	return Vector3.zero
end

return ArenaBuilder
