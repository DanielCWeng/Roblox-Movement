--!strict
--[[
	Little Sister: a pink hoodie a size too big, grey sweatpants, chunky trainers, brown hair parted in the middle with two light
	strands in front and a braid on either side, and the headset of somebody who has just come from the decks.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Locks = require("../Locks")

export type Options = { Name: string?, Shape: Build.Shape?, Material: Enum.Material?, Off: boolean? }
export type Add = (limb: string, size: Vector3, where: CFrame, color: Color3, options: Options?) -> BasePart

local HAIR = Color3.fromRGB(112, 70, 48)
local STRAND = Color3.fromRGB(224, 178, 122)
local SWEATS = Color3.fromRGB(150, 150, 166)
local SHOE = Color3.fromRGB(248, 246, 250)
local PHONES = Color3.fromRGB(48, 44, 62)
local GLOVE = Color3.fromRGB(214, 48, 60)
local FABRIC = Enum.Material.Fabric

local at, turn = CFrame.new, Build.turn

local Younger = {}

function Younger.Dress(add: Add, colors: ClientTypes.CostumeColors): { [string]: Color3 }
	local pink, teal = colors.Main, colors.Accent
	local light, deep = Build.lighter(pink, 0.3), Build.darker(pink, 0.24)

	-- The hoodie: wide at the hem, a pocket for both hands, the hood lying on her shoulders.
	add("UpperTorso", Vector3.new(2.08, 1.62, 1.16), at(0, -0.02, 0), pink, { Material = FABRIC })
	add("LowerTorso", Vector3.new(2.12, 0.34, 1.2), at(0, 0.14, 0), deep, { Material = FABRIC })
	add("UpperTorso", Vector3.new(1.24, 0.52, 0.12), at(0, -0.46, -0.6), light, { Material = FABRIC })
	for side = -1, 1, 2 do
		add("UpperTorso", Vector3.new(0.09, 0.44, 0.14), at(0.6 * side, -0.43, -0.6) * turn(0, 0, 24 * side), deep)
		-- Laces, one longer than the other.
		local long = if side < 0 then 0.52 else 0.4
		add("UpperTorso", Vector3.new(0.07, long, 0.06), at(0.2 * side, 0.52 - long / 2, -0.63), SHOE)
		add(
			"UpperTorso",
			Vector3.new(0.1, 0.1, 0.09),
			at(0.2 * side, 0.5 - long, -0.63),
			teal,
			{ Name = `GlowLace{side}` }
		)
	end
	add("UpperTorso", Vector3.new(0.5, 1.3, 1.3), at(0, 0.74, 0.16) * turn(0, 0, 90) * turn(0, 12, 0), pink, {
		Shape = "Cylinder",
		Material = FABRIC,
	})
	add("UpperTorso", Vector3.new(1.34, 0.5, 0.4), at(0, 0.56, 0.66) * turn(-10, 0, 0), pink, { Material = FABRIC })
	add("UpperTorso", Vector3.new(0.86, 0.3, 0.34), at(0, 0.24, 0.62) * turn(-10, 0, 0), deep, { Material = FABRIC })
	-- A queen in one stroke on her back: three points and a line.
	for i = -1, 1 do
		add(
			"UpperTorso",
			Vector3.new(0.13, if i == 0 then 0.58 else 0.46, 0.05),
			at(0.34 * i, -0.22, 0.6) * turn(0, 0, -11 * i),
			teal,
			{ Name = `GlowCrown{i}` }
		)
	end
	add("UpperTorso", Vector3.new(0.84, 0.13, 0.05), at(0, -0.5, 0.6), teal, { Name = "GlowCrownBand" })

	for _, sideName in { "Left", "Right" } do
		local side = if sideName == "Left" then -1 else 1
		add(`{sideName}UpperArm`, Vector3.new(0.92, 1.24, 0.92), at(0.02 * side, 0, 0), pink, { Material = FABRIC })
		add(`{sideName}LowerArm`, Vector3.new(0.88, 0.62, 0.88), at(0, 0.16, 0), pink, { Material = FABRIC })
		add(`{sideName}LowerArm`, Vector3.new(0.78, 0.22, 0.78), at(0, -0.24, 0), deep, { Material = FABRIC })
		-- Sweatpants, loose down to a tight cuff, with a stripe.
		add(`{sideName}UpperLeg`, Vector3.new(1.0, 1.2, 1.02), at(0, 0, 0), SWEATS, { Material = FABRIC })
		add(`{sideName}LowerLeg`, Vector3.new(0.98, 0.72, 1.0), at(0, 0.18, 0), SWEATS, { Material = FABRIC })
		add(
			`{sideName}LowerLeg`,
			Vector3.new(0.84, 0.2, 0.86),
			at(0, -0.28, 0),
			Build.darker(SWEATS, 0.3),
			{ Material = FABRIC }
		)
		add(`{sideName}UpperLeg`, Vector3.new(0.05, 1.1, 0.16), at(0.51 * side, 0, 0), light)
		-- Chunky trainers.
		add(`{sideName}Foot`, Vector3.new(0.94, 0.34, 1.36), at(0, 0.04, -0.14), SHOE)
		add(`{sideName}Foot`, Vector3.new(1.02, 0.16, 1.46), at(0, -0.12, -0.14), pink)
		add(`{sideName}Foot`, Vector3.new(0.97, 0.12, 0.4), at(0, 0.14, -0.42), teal)
		-- Boxing gloves, away until somebody asks for them.
		local hand = `{sideName}Hand`
		add(hand, Vector3.new(1.12, 1.06, 1.3), at(0, -0.12, -0.12), GLOVE, {
			Name = `Glove{sideName}`,
			Shape = "Ball",
			Off = true,
		})
		add(hand, Vector3.new(0.46, 0.6, 0.6), at(-0.44 * side, 0, -0.16), GLOVE, {
			Name = `Glove{sideName}Thumb`,
			Shape = "Ball",
			Off = true,
		})
		add(hand, Vector3.new(0.9, 0.34, 0.9), at(0, 0.38, 0), SHOE, { Name = `Glove{sideName}Cuff`, Off = true })
	end

	-- Hair: parted in the middle, two light strands beside the face.
	add("Head", Vector3.new(1.34, 0.96, 1.36), at(0, 0.27, 0.1), HAIR, { Shape = "Ball" })
	add("Head", Vector3.new(1.34, 1.24, 0.92), at(0, 0, 0.36), HAIR, { Shape = "Ball" })
	for side = -1, 1, 2 do
		add("Head", Vector3.new(0.62, 0.24, 0.3), at(0.3 * side, 0.5, -0.45) * turn(12, 0, -28 * side), HAIR)
		add("Head", Vector3.new(0.6, 0.22, 0.66), at(0.27 * side, 0.6, -0.1) * turn(4, 0, -16 * side), HAIR)
		add("Head", Vector3.new(0.24, 1.08, 0.74), at(0.56 * side, 0.07, 0.07), HAIR)
		add("Head", Vector3.new(0.17, 0.62, 0.19), at(0.52 * side, 0.12, -0.42) * turn(4, 0, 12 * side), STRAND)
		add("Head", Vector3.new(0.13, 0.42, 0.15), at(0.6 * side, -0.34, -0.4) * turn(0, 0, -3 * side), STRAND)
	end
	-- Behind, the parting goes on down to the neck, and what is combed away from it runs forward into the braids.
	local combed = Build.lighter(HAIR, 0.1)
	add("Head", Vector3.new(0.05, 0.86, 0.06), at(0, 0.2, 0.795), Build.darker(HAIR, 0.45))
	for side = -1, 1, 2 do
		for i = 0, 2 do
			local where = at(0.31 * side, 0.46 - 0.3 * i, 0.7 - 0.05 * math.abs(i - 1))
				* turn(8 - 12 * i, 30 * side, 26 * side)
			add("Head", Vector3.new(0.62, 0.3, 0.2), where, if i == 1 then combed else HAIR)
		end
	end
	Locks.braids(add, HAIR, teal)

	-- The headset, big enough to be seen from the other end of the town.
	for i = 0, 6 do
		local a = math.rad(-84 + i * 28)
		add(
			"Head",
			Vector3.new(0.42, 0.14, 0.3),
			at(math.sin(a) * 0.79, 0.1 + math.cos(a) * 0.79, 0.04) * CFrame.Angles(0, 0, -a),
			PHONES
		)
	end
	for side = -1, 1, 2 do
		local cup = at(0.76 * side, 0.02, 0.04)
		add("Head", Vector3.new(0.3, 0.76, 0.76), cup, PHONES, { Shape = "Cylinder" })
		add("Head", Vector3.new(0.09, 0.52, 0.52), cup * at(0.15 * side, 0, 0), teal, {
			Shape = "Cylinder",
			Name = if side < 0 then "GlowPhoneL" else "GlowPhoneR",
		})
	end

	return {
		UpperTorso = pink,
		LowerTorso = SWEATS,
		LeftUpperArm = pink,
		RightUpperArm = pink,
		LeftLowerArm = pink,
		RightLowerArm = pink,
		LeftUpperLeg = SWEATS,
		RightUpperLeg = SWEATS,
		LeftLowerLeg = SWEATS,
		RightLowerLeg = SWEATS,
		LeftFoot = SHOE,
		RightFoot = SHOE,
	}
end

return Younger
