--!strict
--[[
	HitboxView: draws the shapes of all hits near the player while they are active, for training. Owner: CORE_KIT.
	Wind-up pale, active bright. A projectile's shape is its own size around the shot.
]]

local Build = require("../Model/Build")
local Casts = require("./Casts")
local Bodies = require("../Bodies")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Types = require("@game/ReplicatedStorage/Shared/Types")

local NEAR = 60
local PALE, BRIGHT = 0.88, 0.6
local SKY = Build.rgb(Config.Art.Colors.Sky)
local FLAG = Build.rgb(Config.Art.Colors.Flag)

local HitboxView = {}

local isOn = false
local boxes: { [Casts.Playing]: BasePart } = {}
local folder: Folder?

local function box(shape: any): (Enum.PartType, Vector3, CFrame)
	if shape.Kind == "Box" then
		local s, o = shape.Size, shape.Offset
		return Enum.PartType.Block, Vector3.new(s[1], s[2], s[3]), CFrame.new(o[1], o[2], o[3])
	elseif shape.Kind == "Sphere" then
		local o = shape.Offset or { 0, 0, 0 }
		return Enum.PartType.Ball, Vector3.one * shape.Radius * 2, CFrame.new(o[1], o[2], o[3])
	elseif shape.Kind == "Line" then
		return Enum.PartType.Block,
			Vector3.new(shape.Width, shape.Height, shape.Length),
			CFrame.new(0, 0, -shape.Length / 2)
	end
	-- A cone is shown as the wedge it covers on the floor: a box as wide as its far end.
	local wide = 2 * shape.Radius * math.sin(math.rad(math.min(shape.Degrees, 180) / 2))
	return Enum.PartType.Block, Vector3.new(wide, shape.Height, shape.Radius), CFrame.new(0, 0, -shape.Radius / 2)
end

local function shapeAt(move: Types.Move, frame: number): Types.Shape?
	local first = move.Hits and move.Hits[1]
	local found = (move.Hit and move.Hit.Shape) or (first and first.Shape)
	for _, hit in move.Hits or {} :: { Types.Hit } do
		if hit.Shape and frame > move.Startup + (hit.At or 0) then
			found = hit.Shape
		end
	end
	return found
end

local function clear()
	for _, part in boxes do
		part:Destroy()
	end
	table.clear(boxes)
end

function HitboxView.set(on: boolean)
	isOn = on
	clear()
end

local function draw(playing: Casts.Playing, shape: Types.Shape, active: boolean)
	local part = boxes[playing]
	local kind, size, offset = box(shape)
	if not part then
		local made = Instance.new("Part")
		made.Anchored, made.CanCollide, made.CanQuery, made.CanTouch = true, false, false, false
		made.CastShadow = false
		made.Material = Enum.Material.Neon
		folder = folder or Instance.new("Folder")
		assert(folder).Name = "Hitboxes"
		assert(folder).Parent = workspace
		made.Parent = folder
		boxes[playing] = made
		part = made
	end
	(part :: Part).Shape = kind
	part.Size = size
	part.CFrame = playing.Body.Root.CFrame * offset
	part.Color = if active then FLAG else SKY
	part.Transparency = if active then BRIGHT else PALE
end

function HitboxView.step()
	if not isOn then
		return
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	local seen: { [Casts.Playing]: boolean } = {}
	for _, body in Bodies.all() do
		local playing = Casts.of(body)
		if playing and (body.Root.Position - eye).Magnitude < NEAR then
			local frame = Casts.frame(playing)
			local phase = MovePhase.at(playing.Move, frame)
			local shape = shapeAt(playing.Move, frame)
			if shape and (phase == "Startup" or phase == "Active") then
				seen[playing] = true
				draw(playing, shape, phase == "Active")
			end
		end
	end
	for playing, part in boxes do
		if not seen[playing] then
			part:Destroy()
			boxes[playing] = nil
		end
	end
end

return HitboxView
