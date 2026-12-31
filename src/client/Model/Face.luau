--!strict
--[[
	Face: brows, eyes and a mouth painted on the round toy head. A costume builds one with its own colours;
	the Animator changes the expression. Simple marks and never a portrait: many people, one toymaker. Who it is, one sees by
	the hair, the glasses, the beard, and by how the brows usually sit.
]]

local Build = require("./Build")

export type Look = {
	Brow: Color3, -- usually the colour of the hair
	BrowWidth: number?, -- 1 = normal
	BrowHeight: number?,
	BrowTilt: number?, -- degrees on top of every expression: more is sterner
	Iris: Color3?,
	EyeWidth: number?,
	EyeOut: number?, -- how far the eyes stand out, for glasses: they are painted on the lenses
	BrowUp: number?, -- how much higher the brows sit, for glasses
	Lid: Color3?, -- skin: half-closed eyes, for the bored
	LidShare: number?, -- how far the lids hang down, 0 to 1
	Mouth: Color3?, -- ink, if nothing is said
	MouthWidth: number?,
	Calm: string?, -- the expression that is worn instead of Calm
	Radius: number?, -- how far out the mouth sits, for beards
}

-- { x, y, turn } from the middle of the face, for the left side of the picture; the right side mirrors it.
type Expression = {
	Brow: { number },
	Eye: { number }, -- width, height, sideways look
	Mouth: { number }, -- x, y, width, height, turn
	Teeth: { number }?, -- y, width, height, inside the mouth
}

local HEAD_RADIUS = 0.6
local EYE_X, EYE_Y = 0.235, 0.06
local EBONY = Color3.fromRGB(30, 27, 34)
local IVORY = Color3.fromRGB(250, 243, 228)

-- Brow: x, y, slant in degrees: more than 0 is angry, less is worried.
local EXPRESSIONS: { [string]: Expression } = {
	Calm = { Brow = { 0.25, 0.3, 4 }, Eye = { 0.22, 0.28, 0 }, Mouth = { 0, -0.27, 0.26, 0.045, 0 } },
	Shout = {
		Brow = { 0.24, 0.27, 20 },
		Eye = { 0.24, 0.27, 0 },
		Mouth = { 0, -0.3, 0.4, 0.3, 0 },
		Teeth = { 0.1, 0.34, 0.07 },
	},
	Fierce = { Brow = { 0.23, 0.22, 20 }, Eye = { 0.24, 0.17, 0 }, Mouth = { 0, -0.29, 0.3, 0.05, 0 } },
	Hurt = {
		Brow = { 0.24, 0.27, -22 },
		Eye = { 0.24, 0.07, 0 },
		Mouth = { 0, -0.28, 0.36, 0.15, 0 },
		Teeth = { 0, 0.32, 0.1 },
	},
	Smug = { Brow = { 0.25, 0.29, 10 }, Eye = { 0.23, 0.17, 0.03 }, Mouth = { 0.07, -0.26, 0.28, 0.055, 14 } },
	Shut = { Brow = { 0.25, 0.27, 6 }, Eye = { 0.24, 0.045, 0 }, Mouth = { 0, -0.27, 0.18, 0.045, 0 } },
	-- Lips that move over words nobody hears. In turns with Calm.
	Mutter = { Brow = { 0.25, 0.32, 2 }, Eye = { 0.22, 0.26, 0 }, Mouth = { 0, -0.28, 0.17, 0.15, 0 } },
	-- A smile as thin as a pencil line, and eyes that take no part in it.
	Thin = { Brow = { 0.24, 0.25, 15 }, Eye = { 0.23, 0.15, 0 }, Mouth = { 0.03, -0.26, 0.4, 0.035, 5 } },
	-- For big moments: whites all round, brows on the way to the ceiling.
	Shock = {
		Brow = { 0.26, 0.42, -10 },
		Eye = { 0.29, 0.36, 0 },
		Mouth = { 0, -0.33, 0.24, 0.32, 0 },
	},
	Grin = {
		Brow = { 0.25, 0.32, -6 },
		Eye = { 0.22, 0.2, 0 },
		Mouth = { 0, -0.27, 0.42, 0.17, 0 },
		Teeth = { 0.02, 0.37, 0.1 },
	},
	-- With the eyes shut: somebody who can't help it.
	Laugh = {
		Brow = { 0.25, 0.34, 9 },
		Eye = { 0.25, 0.05, 0 },
		Mouth = { 0, -0.29, 0.42, 0.28, 0 },
		Teeth = { 0.08, 0.37, 0.1 },
	},
}

local Face = {}

-- Characters whose head is no toy head draw their own faces: by the attribute FaceOf of the head. Their Costume puts it here.
Face.Own = {} :: { [string]: (model: Model, name: string) -> () }

Face.Names = {} :: { string }
for name in EXPRESSIONS do
	table.insert(Face.Names, name)
end

-- A place on the round front of the head, looking outwards.
local function on(x: number, y: number, out: number): CFrame
	local angle = math.asin(math.clamp(x / HEAD_RADIUS, -1, 1))
	return CFrame.Angles(0, -angle, 0) * CFrame.new(0, y, -(HEAD_RADIUS + out))
end

type Layout = { [string]: { Size: Vector3, At: CFrame, Shown: boolean, Color: Color3? } }

local function number(head: Instance, name: string, otherwise: number): number
	local value = head:GetAttribute(name)
	return if type(value) == "number" then value else otherwise
end

-- Where everything is with this expression, seen from the middle of the head.
local function layout(head: Instance, name: string): Layout
	local calm = head:GetAttribute("Calm")
	local e = EXPRESSIONS[if name == "Calm" and type(calm) == "string" then calm else name] or EXPRESSIONS.Calm
	local browWidth, browHeight = number(head, "BrowWidth", 1), number(head, "BrowHeight", 1)
	local eyeOut, browUp = number(head, "EyeOut", 0), number(head, "BrowUp", 0)
	local browTilt, mouthWidth = number(head, "BrowTilt", 0), number(head, "MouthWidth", 1)
	local eyeWidth, lids, out = number(head, "EyeWidth", 1), number(head, "LidShare", 0), number(head, "MouthOut", 0)
	local list: Layout = {}
	for side = -1, 1, 2 do
		local letter = if side < 0 then "L" else "R"
		local raised = name == "Smug" and side > 0 -- one brow only
		local slant = (if raised then 14 else e.Brow[3]) + browTilt
		list["FaceBrow" .. letter] = {
			Size = Vector3.new(0.3 * browWidth, 0.085 * browHeight, 0.09),
			At = on(e.Brow[1] * side, e.Brow[2] + browUp + (if raised then 0.09 else 0), 0.02)
				* CFrame.Angles(0, 0, math.rad(slant * side)),
			Shown = true,
		}
		local width, height = e.Eye[1] * eyeWidth, e.Eye[2]
		local open = height > 0.1
		list["FaceEye" .. letter] = {
			Size = Vector3.new(width, height, 0.09),
			At = on(EYE_X * side, EYE_Y, eyeOut - 0.02),
			Shown = true,
			Color = if open then IVORY else EBONY, -- a closed eye is an ink line
		}
		local pupil = math.min(0.15, height * 0.75)
		list["FacePupil" .. letter] = {
			Size = Vector3.new(pupil * 0.8, pupil * 1.15, 0.05),
			At = on(EYE_X * side + e.Eye[3] - 0.015 * side, EYE_Y - 0.01, eyeOut + 0.022),
			Shown = open,
		}
		local lid = height * lids
		list["FaceLid" .. letter] = {
			Size = Vector3.new(width + 0.03, lid + 0.02, 0.11),
			At = on(EYE_X * side, EYE_Y + height / 2 - lid / 2 + 0.012, eyeOut - 0.008),
			Shown = open and lids > 0,
		}
	end
	local m = e.Mouth
	list.FaceMouth = {
		Size = Vector3.new(m[3] * mouthWidth, m[4], 0.09),
		At = on(m[1], m[2], out - 0.012) * CFrame.Angles(0, 0, math.rad(m[5])),
		Shown = true,
	}
	local t = e.Teeth or { 0, 0.1, 0.02 }
	list.FaceTeeth = {
		Size = Vector3.new(t[2] * mouthWidth, t[3], 0.07),
		At = on(m[1], m[2] + t[1], out + 0.012),
		Shown = e.Teeth ~= nil,
	}
	return list
end

-- Puts this expression on. Unknown names count as Calm.
function Face.show(model: Model, name: string)
	local head = model:FindFirstChild("Head")
	if not head or head:GetAttribute("Face") == name then
		return
	end
	local own = Face.Own[head:GetAttribute("FaceOf") :: any]
	if own then
		own(model, name)
		head:SetAttribute("Face", name)
		return
	end
	for partName, place in layout(head, name) do
		local part = head:FindFirstChild(partName)
		if part and part:IsA("BasePart") then
			part.Size = place.Size
			part.Transparency = if place.Shown then 0 else 1
			if place.Color then
				part.Color = place.Color
			end
			Build.move(part, place.At)
		end
	end
	head:SetAttribute("Face", name)
end

-- Paints a face on the model's head, Calm to begin with. Returns the parts by name.
function Face.build(model: Model, look: Look): { [string]: Instance }
	local head = model:FindFirstChild("Head") :: BasePart
	local decal = head:FindFirstChildOfClass("Decal")
	if decal then
		decal:Destroy()
	end
	head:SetAttribute("BrowWidth", look.BrowWidth or 1)
	head:SetAttribute("BrowHeight", look.BrowHeight or 1)
	head:SetAttribute("BrowTilt", look.BrowTilt or 0)
	head:SetAttribute("MouthWidth", look.MouthWidth or 1)
	head:SetAttribute("EyeWidth", look.EyeWidth or 1)
	head:SetAttribute("EyeOut", look.EyeOut or 0)
	head:SetAttribute("BrowUp", look.BrowUp or 0)
	head:SetAttribute("LidShare", look.LidShare or 0)
	head:SetAttribute("MouthOut", (look.Radius or HEAD_RADIUS) - HEAD_RADIUS)
	head:SetAttribute("Calm", look.Calm)
	head:SetAttribute("Face", "Calm")
	local colors: { [string]: Color3 } = {
		FaceBrow = look.Brow,
		FaceEye = IVORY,
		FacePupil = look.Iris or EBONY,
		FaceLid = look.Lid or head.Color,
		FaceMouth = look.Mouth or EBONY,
		FaceTeeth = IVORY,
	}
	local parts: { [string]: Instance } = {}
	for name, place in layout(head, "Calm") do
		local kind = if colors[name] then name else string.sub(name, 1, -2)
		local round = kind == "FaceEye" or kind == "FacePupil"
		local part = Build.part(
			if round then "Ball" else "Block",
			place.Size,
			head.CFrame * place.At,
			colors[kind],
			{ Name = name, Shadow = false, Transparency = if place.Shown then 0 else 1 }
		)
		Build.weld(head, part)
		part.Parent = head
		parts[name] = part
	end
	return parts
end

return Face
