--!strict
--[[
	Bird: the Pigeon's head. Two orange eyes on the sides, lids that do the work of brows, a beak that opens, and eight ways to
	look at somebody. The kit's faces are made for eyes in front (Model/Face), so it brings its own: Face.show asks for it.
	Everything hangs on the head by its name, so copies of the body in scenes change their faces too.
]]

local Build = require("../../Model/Build")

type Expression = {
	Eye: number, -- height of the open eye, 1 = round
	Size: number, -- of the whole eye
	Pupil: number, -- studs
	Lid: number, -- how far it hangs down, 0 to 1
	Tilt: number, -- degrees of the lid: more than 0 is stern, less is worried
	Beak: number, -- degrees it is open
	Below: number?, -- the lower lid comes up as well: how far
}

local EYE = 0.44 -- studs across
local ROUND, UP = 54, 0.09 -- degrees from the middle of the face, studs over the middle of the head
local OUT = 0.6 -- studs from the middle of the head
local BEAK = CFrame.new(0, -0.1, -0.58)

local EXPRESSIONS: { [string]: Expression } = {
	-- Mild contempt is how it looks when nothing is going on.
	Calm = { Eye = 1, Size = 1, Pupil = 0.2, Lid = 0.24, Tilt = 5, Beak = 0 },
	Fierce = { Eye = 1, Size = 1, Pupil = 0.15, Lid = 0.42, Tilt = 24, Beak = 4 },
	Shout = { Eye = 1, Size = 1.08, Pupil = 0.15, Lid = 0.26, Tilt = 20, Beak = 34 },
	Hurt = { Eye = 0.2, Size = 1.05, Pupil = 0, Lid = 0, Tilt = -20, Beak = 18 },
	Shock = { Eye = 1.05, Size = 1.4, Pupil = 0.12, Lid = 0, Tilt = -8, Beak = 26 },
	Smug = { Eye = 1, Size = 1, Pupil = 0.2, Lid = 0.52, Tilt = -5, Beak = 0 },
	Shut = { Eye = 0.12, Size = 1, Pupil = 0, Lid = 0, Tilt = 4, Beak = 0 },
	Grin = { Eye = 1, Size = 1, Pupil = 0.22, Lid = 0.16, Tilt = -10, Beak = 14, Below = 0.4 },
	Mutter = { Eye = 1, Size = 1, Pupil = 0.18, Lid = 0.3, Tilt = 2, Beak = 13 },
	Thin = { Eye = 1, Size = 1, Pupil = 0.16, Lid = 0.46, Tilt = 12, Beak = 0 },
}

local at, turn = CFrame.new, Build.turn

local Bird = {}

-- The place of an eye on the round side of the head, looking outwards. side: -1 left, 1 right.
local function socket(side: number): CFrame
	return CFrame.Angles(0, math.rad(-ROUND * side), 0) * at(0, UP, -OUT)
end

-- Every part of the face with this expression, seen from the middle of the head.
local function layout(name: string): { [string]: { Size: Vector3, At: CFrame, Shown: boolean } }
	local e = EXPRESSIONS[name] or EXPRESSIONS.Calm
	local wide = EYE * e.Size
	local high = wide * e.Eye
	local list = {}
	for side = -1, 1, 2 do
		local letter = if side < 0 then "L" else "R"
		local place = socket(side)
		-- Seen from outside, the front of the head is on the other hand for each eye: stern lids fall towards the beak.
		local tilt = turn(0, 0, e.Tilt * side)
		local open = e.Eye > 0.3
		list["FaceRing" .. letter] = {
			Size = Vector3.new(wide + 0.13, high + 0.13, 0.12),
			At = place * tilt,
			Shown = true,
		}
		list["FaceEye" .. letter] = {
			Size = Vector3.new(wide, high, 0.16),
			At = place * (if open then CFrame.identity else tilt) * at(0, 0, -0.02),
			Shown = open,
		}
		list["FacePupil" .. letter] = {
			Size = Vector3.new(e.Pupil, e.Pupil * 1.1, 0.08),
			At = place * at(0, 0, -0.09),
			Shown = open,
		}
		list["FaceGlint" .. letter] = {
			Size = Vector3.one * math.max(0.03, e.Pupil * 0.36),
			At = place * at(-0.045 * side, 0.055, -0.125),
			Shown = open and e.Pupil > 0.1,
		}
		local lid = high * e.Lid
		list["FaceBrow" .. letter] = {
			Size = Vector3.new(wide + 0.15, math.max(0.05, lid), 0.25),
			At = place * tilt * at(0, high / 2 - lid / 2 + 0.03, -0.005),
			Shown = open and e.Lid > 0,
		}
		local below = high * (e.Below or 0)
		list["FaceLid" .. letter] = {
			Size = Vector3.new(wide + 0.12, math.max(0.05, below), 0.24),
			At = place * at(0, -high / 2 + below / 2 - 0.03, -0.005),
			Shown = open and below > 0,
		}
	end
	list.FaceBeak = {
		Size = Vector3.new(0.27, 0.17, 0.5),
		At = BEAK * turn(e.Beak * 0.35 - 7, 0, 0) * at(0, 0.03, -0.2),
		Shown = true,
	}
	list.FaceBeakTip = {
		Size = Vector3.new(0.17, 0.17, 0.2),
		At = BEAK * turn(e.Beak * 0.35 - 7, 0, 0) * at(0, -0.02, -0.45) * turn(-28, 0, 0),
		Shown = true,
	}
	list.FaceMouth = {
		Size = Vector3.new(0.2, 0.09, 0.44),
		At = BEAK * turn(-e.Beak * 0.8 - 7, 0, 0) * at(0, -0.09, -0.17),
		Shown = true,
	}
	list.FaceTongue = {
		Size = Vector3.new(0.13, 0.12, 0.3),
		At = BEAK * turn(-e.Beak * 0.25 - 7, 0, 0) * at(0, -0.03, -0.12),
		Shown = e.Beak > 8,
	}
	return list
end

-- Model/Face calls this instead of its own faces.
function Bird.show(model: Model, name: string)
	for partName, place in layout(name) do
		local part = model:FindFirstChild(partName)
		if part and part:IsA("BasePart") then
			part.Size = place.Size
			part.Transparency = if place.Shown then 0 else 1
			Build.move(part, place.At)
		end
	end
end

export type Paint = {
	Skin: Color3,
	Ring: Color3,
	Iris: Color3,
	Pupil: Color3,
	Beak: Color3,
	Cere: Color3,
	Tongue: Color3,
}

-- Puts the face on the head. Returns its parts by name.
function Bird.build(model: Model, paint: Paint): { [string]: Instance }
	local head = model:FindFirstChild("Head") :: BasePart
	local decal = head:FindFirstChildOfClass("Decal")
	if decal then
		decal:Destroy()
	end
	head:SetAttribute("FaceOf", "Pigeon")
	head:SetAttribute("Face", "Calm")
	local colors: { [string]: Color3 } = {
		FaceRing = paint.Ring,
		FaceEye = paint.Iris,
		FacePupil = paint.Pupil,
		FaceGlint = Color3.new(1, 1, 1),
		FaceBrow = paint.Skin,
		FaceLid = paint.Skin,
		FaceBeak = paint.Beak,
		FaceBeakTip = Build.darker(paint.Beak, 0.2),
		FaceMouth = Build.darker(paint.Beak, 0.12),
		FaceTongue = paint.Tongue,
	}
	local parts: { [string]: Instance } = {}
	for name, place in layout("Calm") do
		local kind = if colors[name] then name else string.sub(name, 1, -2)
		local block = kind == "FaceBrow" or kind == "FaceLid" or kind == "FaceMouth" or kind == "FaceBeakTip"
		local part = Build.part(if block then "Block" else "Ball", place.Size, head.CFrame * place.At, colors[kind], {
			Name = name,
			Shadow = false,
			Transparency = if place.Shown then 0 else 1,
		})
		part.Parent = model
		Build.weld(head, part)
		parts[name] = part
	end
	for side = -1, 1, 2 do
		local cere = Build.part(
			"Ball",
			Vector3.new(0.19, 0.15, 0.24),
			head.CFrame * BEAK * at(0.075 * side, 0.12, -0.08) * turn(-14, 0, 0),
			paint.Cere,
			{ Name = "Cere", Shadow = false }
		)
		cere.Parent = model
		Build.weld(head, cere)
	end
	return parts
end

return Bird
