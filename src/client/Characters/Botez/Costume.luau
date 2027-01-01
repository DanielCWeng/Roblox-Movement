--!strict
--[[
	The Queen Sisters' clothes. Every body of theirs wears both outfits and shows one: the attribute Style says whose it is
	right now, so a clap only has to change that. Little Sister: pink hoodie, two braids, a big headset. Big Sister: long dark waves
	over one shoulder, a teal bomber jacket, a card up her sleeve. docs/v3/characters/botez.md
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Elder = require("./Outfits/Elder")
local Face = require("../../Model/Face")
local Locks = require("./Locks")
local Younger = require("./Outfits/Younger")

local SLIM = { UpperArm = 0.82, LowerArm = 0.78, Hand = 0.72, UpperLeg = 0.86, LowerLeg = 0.82, Foot = 0.8 }
local BROWS = { Younger = Color3.fromRGB(74, 46, 34), Elder = Color3.fromRGB(34, 25, 28) }
local METAL = Enum.Material.Metal
local IRIS = Color3.fromRGB(84, 52, 30)

local Costume = {}

Costume.Skin = { 238, 200, 172 }
Costume.Piece = "Queen"

local function isOwn(part: BasePart, style: string): boolean
	local whose = part:GetAttribute("Of")
	return whose == nil or whose == style
end

local function paint(part: BasePart, style: string)
	part.Transparency = if isOwn(part, style) and not part:GetAttribute("Off") then 0 else 1
end

local function styleOf(model: Instance): string
	return if model:GetAttribute("Style") == "Elder" then "Elder" else "Younger"
end

function Costume.Dress(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	local pieces: { [string]: Instance } = {}
	local worn: { BasePart } = {}

	for _, side in { "Left", "Right" } do
		for name, share in SLIM :: { [string]: number } do
			local limb = limbs[side .. name] :: BasePart
			limb.Size = Vector3.new(limb.Size.X * share, limb.Size.Y, limb.Size.Z * share)
		end
	end
	local waist = limbs.LowerTorso :: BasePart
	waist.Size = Vector3.new(waist.Size.X * 0.88, waist.Size.Y, waist.Size.Z * 0.94)

	-- The two outfits, each with the colours the limbs have under it.
	local cloth: { [string]: { [string]: Color3 } } = {}
	for whose, outfit in { Younger = Younger, Elder = Elder } :: { [string]: any } do
		cloth[whose] = outfit.Dress(function(limb, size, where, color, options)
			local to = limbs[limb] :: BasePart
			local o: any = options or {}
			local part = Build.part(o.Shape or "Block", size, to.CFrame * where, color, {
				Name = o.Name,
				Material = o.Material,
				Reflectance = if o.Material == METAL then 0.1 else 0,
			})
			part:SetAttribute("Of", whose)
			part:SetAttribute("Off", o.Off)
			part.Parent = model
			Build.weld(to, part)
			if o.Name then
				pieces[o.Name] = part
			end
			table.insert(worn, part)
			return part
		end, colors)
	end
	for name, part in
		Face.build(model, { Brow = BROWS.Younger, BrowWidth = 0.92, BrowHeight = 0.78, Iris = IRIS, EyeWidth = 1.08 })
	do
		pieces[name] = part
	end

	local function wear()
		local style = styleOf(model)
		for limb, color in cloth[style] do
			limbs[limb].Color = color
		end
		for _, name in { "FaceBrowL", "FaceBrowR" } do
			(pieces[name] :: BasePart).Color = BROWS[style]
		end
		for _, part in worn do
			paint(part, style)
		end
	end
	maid:Connect(model:GetAttributeChangedSignal("Style"), wear)
	wear()
	Locks.lay(model, Vector3.zero, 0)
	Locks.wear(model, maid)
	return pieces
end

-- Puts something they wear on or away. It stays that way when they change.
function Costume.show(body: ClientTypes.Body, name: string, on: boolean)
	local piece = body.Costume[name]
	if piece and piece:IsA("BasePart") then
		piece:SetAttribute("Off", if on then nil else true)
		paint(piece, styleOf(body.Model))
	end
end

-- Little Sister's boxing gloves. They are for joking about.
function Costume.gloves(body: ClientTypes.Body, on: boolean)
	for name in body.Costume do
		if string.sub(name, 1, 5) == "Glove" then
			Costume.show(body, name, on)
		end
	end
end

-- Awakened: the piping on both of them shines.
local function shine(body: ClientTypes.Body, on: boolean)
	for name, piece in body.Costume do
		if string.sub(name, 1, 4) == "Glow" and piece:IsA("BasePart") then
			piece.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
end

function Costume.Awaken(body: ClientTypes.Body)
	shine(body, true)
end

function Costume.Calm(body: ClientTypes.Body)
	shine(body, false)
end

return Costume
