--!strict
--[[
	Pool: the parts effects are drawn with. Owner: CORE_KIT. Making and destroying hundreds of parts a second would stutter,
	so they are kept and lent out. Whoever takes one gives it back; what is not in use waits at Pool.Away.
]]

export type Kind = "Block" | "Ball" | "Cylinder" | "Wedge"
export type Look = {
	Color: Color3,
	Material: Enum.Material?,
	Transparency: number?,
}

local KEEP = 220 -- of each kind; more than that are destroyed when they come back

local Pool = {}

-- Far above the map, out of everyone's sight. Not below it: whatever falls that deep is destroyed by the engine.
Pool.Away = CFrame.new(0, 20000, 0)

local free: { [string]: { BasePart } } = { Block = {}, Ball = {}, Cylinder = {}, Wedge = {} }
local kindOf: { [BasePart]: Kind } = {}
local used = 0

local folder = Instance.new("Folder")
folder.Name = "Effects"
folder.Parent = workspace

local function make(kind: Kind): BasePart
	local part: any
	if kind == "Wedge" then
		part = Instance.new("WedgePart")
	else
		part = Instance.new("Part")
		part.Shape = (Enum.PartType :: any)[kind]
	end
	part.Name = "Effect"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = folder
	kindOf[part] = kind
	return part
end

function Pool.take(kind: Kind, size: Vector3, at: CFrame, look: Look): BasePart
	local part = table.remove(free[kind]) or make(kind)
	used += 1
	part.Size = size
	part.CFrame = at
	part.Color = look.Color
	part.Material = look.Material or Enum.Material.SmoothPlastic
	part.Transparency = look.Transparency or 0
	return part
end

function Pool.give(part: BasePart)
	local kind = kindOf[part]
	if not kind then
		return
	end
	used -= 1
	if #free[kind] >= KEEP then
		kindOf[part] = nil
		part:Destroy()
	else
		part.CFrame = Pool.Away
		part.Transparency = 1
		table.insert(free[kind], part)
	end
end

-- How many parts are drawn right now. Fx draws less when this gets high.
function Pool.used(): number
	return used
end

return Pool
