--!strict
--[[
	Pool: the parts effects are drawn with. Making and destroying hundreds of parts a second would stutter,
	so they are kept and lent out. Whoever takes one gives it back; what is not in use waits at Pool.Away.
	What belongs to other people's fights is lent out half seen through (Whose). View/ClearView thins what hides a fighter.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Whose = require("./Whose")

export type Kind = "Block" | "Ball" | "Cylinder" | "Wedge"
export type Look = {
	Color: Color3,
	Material: Enum.Material?,
	Transparency: number?,
	Skin: boolean?, -- lies on a body like paint: it hides nobody, whatever ClearView may think
}

local KEEP = 220 -- of each kind; more than that are destroyed when they come back
local QUIET = 1 - Config.Art.ClearView.OthersOpacity
local NEON, NEON_INK = Enum.Material.Neon, Config.Art.ClearView.NeonInk
local INK = Color3.fromRGB(table.unpack(Config.Art.Colors.Ink))

local Pool = {
	Given = nil :: ((BasePart) -> ())?, -- told about every part that comes back; View/ClearView listens
}

-- Far above the map, out of everyone's sight. Not below it: whatever falls that deep is destroyed by the engine.
Pool.Away = CFrame.new(0, 20000, 0)

local free: { [string]: { BasePart } } = { Block = {}, Ball = {}, Cylinder = {}, Wedge = {} }
local kindOf: { [BasePart]: Kind } = {}
local out: { BasePart } = {} -- all that are lent out
local placeOf: { [BasePart]: number } = {} -- and where each of them stands in that list

local shapes: { [BasePart]: { BasePart } } = {}
local skins: { [BasePart]: boolean? } = {}
local keeps: { [BasePart]: number? } = {}
local keep: number? = nil -- of what is being taken just now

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
	kindOf[part] = kind -- before anybody hears of it: ClearView asks
	part.Parent = folder
	return part
end

function Pool.take(kind: Kind, size: Vector3, at: CFrame, look: Look): BasePart
	local part = table.remove(free[kind]) or make(kind)
	table.insert(out, part)
	placeOf[part] = #out
	part.Size = size
	part.CFrame = at
	part.Color = if look.Material == NEON then look.Color:Lerp(INK, NEON_INK) else look.Color
	part.Material = look.Material or Enum.Material.SmoothPlastic
	part.Transparency = look.Transparency or 0
	skins[part] = if look.Skin then true else nil
	keeps[part] = keep
	part.LocalTransparencyModifier = if Whose.isQuiet() then QUIET else 0
	return part
end

function Pool.give(part: BasePart)
	local kind, place = kindOf[part], placeOf[part]
	if not kind or not place then
		return -- not one of ours, or given back already
	end
	local last = out[#out]
	out[place], placeOf[last] = last, place
	out[#out], placeOf[part], shapes[part] = nil, nil, nil
	if Pool.Given then
		Pool.Given(part)
	end
	if #free[kind] >= KEEP then
		kindOf[part] = nil
		part:Destroy()
	else
		part.CFrame = Pool.Away
		part.Transparency = 1
		table.insert(free[kind], part)
	end
end

-- Makes some for later, until `count` of a kind lie ready, but only so many at once. True: that is all of them.
function Pool.stock(kind: Kind, count: number, atOnce: number): boolean
	local list = free[kind]
	for _ = 1, math.min(atOnce, count - #list) do
		local part = make(kind)
		part.CFrame = Pool.Away
		part.Transparency = 1
		table.insert(list, part)
	end
	return #list >= count
end

-- How many parts are drawn right now. Fx draws less when this gets high.
function Pool.used(): number
	return #out
end

-- The parts themselves, for whoever looks through all of them every frame. Not to be changed.
function Pool.out(): { BasePart }
	return out
end

-- These parts draw one thing together (a star, a frame): View/ClearView thins them out as one. They are given back together.
function Pool.join(parts: { BasePart })
	for _, part in parts do
		shapes[part] = parts
	end
end

function Pool.shapeOf(part: BasePart): { BasePart }?
	return shapes[part]
end

function Pool.isSkin(part: BasePart): boolean
	return skins[part] == true
end

-- Whatever `draw` takes keeps at least this share of its opacity: a thin blade that ClearView may dim but not wipe out.
function Pool.keeping(share: number, draw: () -> ()): ()
	local before = keep
	keep = share
	draw()
	keep = before
end

function Pool.keepOf(part: BasePart): number
	return keeps[part] or 0
end

function Pool.owns(part: Instance): boolean
	return kindOf[part :: any] ~= nil
end

return Pool
