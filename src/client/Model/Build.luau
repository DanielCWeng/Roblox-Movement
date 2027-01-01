--!strict
--[[
	Build: makes parts and joins them. For pieces, props, costumes, scenery: everything that is drawn and
	nothing that anybody could bump into. Sizes in studs, turns in degrees.
]]

local Build = {}

export type Shape = "Block" | "Ball" | "Cylinder" | "Wedge" | "CornerWedge"
export type Options = {
	Material: Enum.Material?,
	Transparency: number?,
	Reflectance: number?,
	Name: string?,
	Shadow: boolean?,
	Anchored: boolean?,
}

local NO_SHADOW_UNDER = 0.4

local CLASSES: { [string]: string } = { Wedge = "WedgePart", CornerWedge = "CornerWedgePart" }

-- Nothing bumps into it, weighs it or finds it, and what is small throws no shadow.
function Build.drawnOnly(part: BasePart)
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CastShadow = math.max(part.Size.X, part.Size.Y, part.Size.Z) >= NO_SHADOW_UNDER
end

-- A drawn part: no collision, no mass, no queries.
function Build.part(shape: Shape, size: Vector3, at: CFrame, color: Color3, options: Options?): BasePart
	local o: Options = options or {}
	local part: any
	if CLASSES[shape] then
		part = Instance.new(CLASSES[shape] :: any)
	elseif shape == "Ball" and not (size.X == size.Y and size.Y == size.Z) then
		part = Instance.new("Part") -- a Roblox ball is always round; a mesh on a block isn't
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	else
		local plain = Instance.new("Part")
		plain.Shape = (Enum.PartType :: any)[shape]
		part = plain
	end
	part.Name = o.Name or shape
	part.Size = size
	part.CFrame = at
	part.Color = color
	part.Material = o.Material or Enum.Material.SmoothPlastic
	part.Transparency = o.Transparency or 0
	part.Reflectance = o.Reflectance or 0
	part.Anchored = o.Anchored == true
	Build.drawnOnly(part)
	if o.Shadow ~= nil then
		part.CastShadow = o.Shadow
	end
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	return part
end

-- An upright cylinder; `at` is its middle. Roblox lays cylinders along X.
function Build.disc(width: number, height: number, at: CFrame, color: Color3, options: Options?): BasePart
	return Build.part(
		"Cylinder",
		Vector3.new(height, width, width),
		at * CFrame.Angles(0, 0, math.pi / 2),
		color,
		options
	)
end

function Build.turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

-- Holds `part` to `to` where the two are now. A Weld and not a WeldConstraint: its C0 can be changed afterwards, while
-- writing the CFrame of a constrained part would drag the whole body along.
function Build.weld(to: BasePart, part: BasePart)
	local weld = Instance.new("Weld")
	weld.Part0 = to
	weld.Part1 = part
	weld.C0 = to.CFrame:ToObjectSpace(part.CFrame)
	weld.Parent = part
end

-- Moves something welded to another place on what holds it.
function Build.move(part: BasePart, offset: CFrame)
	local weld = part:FindFirstChildOfClass("Weld")
	if weld then
		weld.C0 = offset
	end
end

--[[
	Collects parts around a point into one model. Its PrimaryPart "Root" is a small invisible block at that point, so the
	model can be placed with PivotTo. The root is anchored: a loose one would fall a little further between any two frames.
	Whoever hangs it on a body uses Build.attach.
]]
function Build.model(name: string, parts: { BasePart }): Model
	local model = Instance.new("Model")
	model.Name = name
	local root = Build.part(
		"Block",
		Vector3.one * 0.1,
		CFrame.identity,
		Color3.new(),
		{ Name = "Root", Transparency = 1, Anchored = true }
	)
	root.Parent = model
	model.PrimaryPart = root
	for _, part in parts do
		part.Parent = model
		Build.weld(root, part)
	end
	return model
end

-- Puts a model from Build.model onto a limb: at is where its root goes, seen from the limb.
function Build.attach(model: Model, limb: BasePart, at: CFrame)
	local root = model.PrimaryPart :: BasePart
	model:PivotTo(limb.CFrame * at)
	model.Parent = limb.Parent
	Build.weld(limb, root)
	root.Anchored = false
end

function Build.rgb(color: { number }): Color3
	return Color3.fromRGB(color[1], color[2], color[3])
end

-- Lighter and darker the way ART.md wants it: towards Ivory and towards Ink, never towards grey.
local IVORY, INK = Color3.fromRGB(242, 232, 213), Color3.fromRGB(39, 48, 74)
function Build.lighter(color: Color3, share: number): Color3
	return color:Lerp(IVORY, share)
end
function Build.darker(color: Color3, share: number): Color3
	return color:Lerp(INK, share)
end

return Build
