--!strict
--[[
	Figures: flat copies of a double's parts, all in one colour.
	As ink silhouettes with an edge they make impact frames; shifted a little and put behind the figure they are its rim light.
	Copies and not Highlights: those are missing on weak devices, and their line is always thin.
]]

local ClientTypes = require("../ClientTypes")
local Pool = require("../Fx/Pool")
local Quality = require("../Fx/Quality")

type Body = ClientTypes.Body

export type Role = "Body" | "Mark" | "Ink" -- skin and clothes; whites of eyes, open mouth; pupils and brows on top of them
type Copy = { Part: BasePart, Of: BasePart, Role: Role }
type Found = { Part: BasePart, Role: Role }
export type Figure = {
	Body: Body,
	Copies: { Copy },
	Shown: boolean,
	Missing: { Found },
	Folder: Instance,
	Maid: ClientTypes.Maid,
}

local NEON = Enum.Material.Neon
local LEAST = { High = 0.22, Low = 0.6 } -- studs: smaller costume parts don't change an outline
local MOST = { High = 46, Low = 26 }
local ROLES: { [string]: Role } = {
	FaceEyeL = "Mark",
	FaceEyeR = "Mark",
	FaceMouth = "Mark",
	FacePupilL = "Ink",
	FacePupilR = "Ink",
	FaceBrowL = "Ink",
	FaceBrowR = "Ink",
}
local SKIP: { [string]: boolean } = { FaceTeeth = true, FaceLidL = true, FaceLidR = true, HumanoidRootPart = true }

local Figures = {}

-- As good as invisible, but still drawn in pictures. What a costume hides for good (1) stays out of them too.
Figures.Aside = 0.999

local function copy(part: BasePart, parent: Instance): BasePart
	local made = part:Clone()
	for _, child in made:GetChildren() do
		if not child:IsA("SpecialMesh") then
			child:Destroy()
		end
	end
	if made:IsA("MeshPart") then
		made.TextureID = ""
	end
	made.Anchored = true
	made.CanCollide, made.CanQuery, made.CanTouch, made.CastShadow = false, false, false, false
	made.Material = NEON
	made.Reflectance = 0
	made.LocalTransparencyModifier = 0 -- the original may be out of the picture right now
	made.CFrame = Pool.Away
	made.Parent = parent
	return made
end

local function size(part: BasePart): number
	return part.Size.X * part.Size.Y + part.Size.Y * part.Size.Z + part.Size.Z * part.Size.X
end

-- The next copies of a figure, largest first.
function Figures.more(figure: Figure, count: number)
	for _ = 1, count do
		local next = table.remove(figure.Missing, 1)
		if not next then
			return
		end
		local made = copy(next.Part, figure.Folder)
		figure.Maid:Add(made)
		table.insert(figure.Copies, { Part = made, Of = next.Part, Role = next.Role })
	end
end

-- face: with eyes and mouth, for silhouettes; a rim light needs none.
-- later: makes no copy yet; whoever has the time for it calls Figures.more, a few in every frame.
function Figures.new(body: Body, parent: Instance, maid: ClientTypes.Maid, face: boolean, later: boolean?): Figure
	local level = if Quality.limits().Detail >= 0.6 then "High" else "Low"
	local least: number, most: number = (LEAST :: any)[level], (MOST :: any)[level]
	local found: { Found } = {}
	for _, item in body.Model:GetDescendants() do
		if not item:IsA("BasePart") or SKIP[item.Name] then
			continue
		end
		local role: Role = ROLES[item.Name] or "Body"
		local isFace = role ~= "Body"
		local widest = math.max(item.Size.X, item.Size.Y, item.Size.Z)
		if (isFace and face) or (not isFace and item.Transparency < 0.9 and widest >= least) then
			table.insert(found, { Part = item, Role = role })
		end
	end
	table.sort(found, function(a, b)
		local isA, isB = a.Role ~= "Body", b.Role ~= "Body"
		if isA ~= isB then
			return isA
		end
		return size(a.Part) > size(b.Part)
	end)
	for i = #found, most + 1, -1 do
		found[i] = nil
	end
	local figure: Figure = { Body = body, Copies = {}, Shown = false, Missing = found, Folder = parent, Maid = maid }
	if not later then
		Figures.more(figure, #found)
	end
	return figure
end

function Figures.hide(figure: Figure)
	if figure.Shown then
		figure.Shown = false
		for _, one in figure.Copies do
			one.Part.CFrame = Pool.Away
		end
	end
end

local function shown(part: BasePart): boolean
	return part.Transparency < 0.9 and part.LocalTransparencyModifier < 1 and part.Position.Y < 10000
end

-- The farthest part that is in front of the lens, in studs; nil: the figure isn't in the picture.
function Figures.farthest(figure: Figure, lens: CFrame): number?
	local far: number? = nil
	for _, one in figure.Copies do
		if shown(one.Of) then
			local depth = -lens:PointToObjectSpace(one.Of.Position).Z
			if depth > 0.1 then
				far = math.max(far or 0, depth)
			end
		end
	end
	return far
end

export type Colors = { Body: Color3, Mark: Color3?, Ink: Color3? }

--[[
	The whole figure shrunk towards the lens by `share`: it looks the same and lies in front of everything else.
	grow: studs added on every side, for the edge behind the ink. further: 1, or more for what lies behind.
	keep: only what lies this near to a place, so that no raised hand hides a face in a close-up.
]]
function Figures.flat(
	figure: Figure,
	lens: CFrame,
	share: number,
	colors: Colors,
	grow: number?,
	further: number?,
	keep: { At: Vector3, Studs: number }?
)
	figure.Shown = true
	local wide, k = (grow or 0) * 2, share * (further or 1)
	for _, one in figure.Copies do
		local color = if one.Role == "Mark" then colors.Mark elseif one.Role == "Ink" then colors.Ink else colors.Body
		local off = keep ~= nil and (one.Of.Position - keep.At).Magnitude > keep.Studs
		if not color or off or not shown(one.Of) then
			one.Part.CFrame = Pool.Away
			continue
		end
		local at = one.Of.CFrame
		one.Part.Size = (one.Of.Size + Vector3.one * wide) * k
		one.Part.CFrame = at.Rotation + (lens.Position + (at.Position - lens.Position) * k)
		one.Part.Color = color
		one.Part.Transparency = 0
	end
end

-- An edge of light: the same figure a little to the side the light comes from, just behind itself.
function Figures.rim(figure: Figure, lens: CFrame, side: number, wide: number, color: Color3, clear: number?)
	figure.Shown = true
	local shift = (lens.RightVector * side + lens.UpVector * 0.7) * wide
	for _, one in figure.Copies do
		if not shown(one.Of) then
			one.Part.CFrame = Pool.Away
			continue
		end
		local at = one.Of.CFrame
		local away = (at.Position - lens.Position).Unit * (wide * 2.5)
		one.Part.Size = one.Of.Size
		one.Part.CFrame = at + shift + away
		one.Part.Color = color
		one.Part.Transparency = clear or 0
	end
end

return Figures
