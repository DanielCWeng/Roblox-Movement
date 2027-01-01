--!strict
--[[
	Big Sister: a teal bomber jacket open over a white tee, dark jeans, white trainers, and long, very dark waves which all fall
	over one shoulder. A card looks out of her sleeve.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Locks = require("../Locks")
local Younger = require("./Younger")

local HAIR = Color3.fromRGB(46, 33, 38)
local TEE = Color3.fromRGB(250, 248, 244)
local JEANS = Color3.fromRGB(44, 50, 78)
local RIB = Color3.fromRGB(34, 40, 56)
local SHOE = Color3.fromRGB(246, 246, 248)
local BRASS = Color3.fromRGB(226, 178, 96)
local FABRIC, METAL = Enum.Material.Fabric, Enum.Material.Metal

local at, turn = CFrame.new, Build.turn

local Elder = {}

function Elder.Dress(add: Younger.Add, colors: ClientTypes.CostumeColors): { [string]: Color3 }
	local teal, pink = colors.Accent, colors.Main
	local light, deep = Build.lighter(teal, 0.22), Build.darker(teal, 0.26)

	-- The jacket: short, round at the shoulders, open, with a ribbed collar and hem.
	for side = -1, 1, 2 do
		add("UpperTorso", Vector3.new(0.62, 1.4, 0.16), at(0.74 * side, 0.08, -0.52) * turn(0, 0, -4 * side), teal)
		add("UpperTorso", Vector3.new(0.16, 1.4, 1.14), at(1.0 * side, 0.08, 0), teal)
		add("UpperTorso", Vector3.new(0.07, 1.36, 0.06), at(0.43 * side, 0.08, -0.6) * turn(0, 0, -4 * side), BRASS, {
			Material = METAL,
		})
		add("UpperTorso", Vector3.new(0.34, 0.24, 0.14), at(0.34 * side, 0.72, -0.5) * turn(0, 0, -34 * side), RIB)
		add("UpperTorso", Vector3.new(0.62, 0.2, 0.2), at(0.76 * side, -0.66, -0.52), RIB)
	end
	add("UpperTorso", Vector3.new(2.1, 1.4, 0.18), at(0, 0.08, 0.52), teal)
	add("UpperTorso", Vector3.new(2.1, 0.2, 1.1), at(0, -0.66, 0.08), RIB)
	add("UpperTorso", Vector3.new(1.2, 0.26, 0.24), at(0, 0.82, 0.4), RIB)
	-- Her own queen on the back, the other way round: a crown that hangs.
	for i = -1, 1 do
		add(
			"UpperTorso",
			Vector3.new(0.13, if i == 0 then 0.6 else 0.48, 0.05),
			at(-0.34 * i, 0.12, 0.62) * turn(0, 0, 11 * i),
			pink,
			{ Name = `GlowQueen{i}` }
		)
	end
	add("UpperTorso", Vector3.new(0.82, 0.13, 0.05), at(0, -0.22, 0.62), pink, { Name = "GlowQueenBand" })
	add("UpperTorso", Vector3.new(0.92, 0.36, 0.08), at(0, -0.66, -0.5), TEE, { Material = FABRIC })
	-- A small brass queen on a chain.
	add("UpperTorso", Vector3.new(0.14, 0.14, 0.06), at(0, 0.36, -0.55) * turn(0, 0, 45), BRASS, { Material = METAL })

	add("LowerTorso", Vector3.new(1.86, 0.16, 1.02), at(0, 0.1, 0), RIB)
	add("LowerTorso", Vector3.new(0.24, 0.17, 0.06), at(0, 0.1, -0.53), BRASS, { Material = METAL })

	for _, sideName in { "Left", "Right" } do
		local side = if sideName == "Left" then -1 else 1
		add(`{sideName}UpperArm`, Vector3.new(0.94, 1.2, 0.94), at(0.02 * side, 0.02, 0), teal)
		add(
			`{sideName}UpperArm`,
			Vector3.new(0.05, 0.9, 0.26),
			at(0.5 * side, 0, 0),
			light,
			{ Name = `GlowSleeve{side}` }
		)
		add(`{sideName}LowerArm`, Vector3.new(0.88, 0.56, 0.88), at(0, 0.18, 0), teal)
		add(`{sideName}LowerArm`, Vector3.new(0.76, 0.2, 0.76), at(0, -0.2, 0), RIB)
		add(`{sideName}LowerLeg`, Vector3.new(0.88, 0.14, 0.88), at(0, -0.36, 0), Build.lighter(JEANS, 0.3))
		add(`{sideName}UpperLeg`, Vector3.new(0.05, 1.08, 0.08), at(0.44 * side, 0, 0), Build.lighter(JEANS, 0.18))
		add(`{sideName}Foot`, Vector3.new(0.86, 0.32, 1.28), at(0, 0.03, -0.13), SHOE)
		add(`{sideName}Foot`, Vector3.new(0.9, 0.1, 1.34), at(0, -0.13, -0.13), Build.darker(SHOE, 0.2))
		add(`{sideName}Foot`, Vector3.new(0.88, 0.14, 0.24), at(0, 0.1, 0.42), teal)
	end
	-- The card up her sleeve.
	add(
		"RightLowerArm",
		Vector3.new(0.06, 0.52, 0.36),
		at(0.42, -0.24, -0.1) * turn(14, 0, 0),
		TEE,
		{ Name = "SleeveCard" }
	)
	-- Two fields of a board on it, straight: on its corner a square would be a suit.
	for i = -1, 1, 2 do
		add(
			"RightLowerArm",
			Vector3.new(0.07, 0.11, 0.11),
			at(0.425, -0.32 + 0.055 * i, -0.12 + 0.055 * i) * turn(14, 0, 0),
			pink,
			{ Name = "SleeveCardMark" }
		)
	end

	-- Hair: high at the parting, all of it over to her right, one wave down the other cheek.
	local shine = Build.lighter(HAIR, 0.12)
	add("Head", Vector3.new(1.42, 1.06, 1.42), at(0.04, 0.27, 0.1), HAIR, { Shape = "Ball" })
	add("Head", Vector3.new(1.42, 1.4, 1), at(0, -0.06, 0.34), HAIR, { Shape = "Ball" })
	add("Head", Vector3.new(0.94, 0.3, 0.32), at(0.14, 0.56, -0.43) * turn(12, 0, -13), HAIR)
	add("Head", Vector3.new(0.66, 0.14, 0.16), at(0.2, 0.61, -0.54) * turn(12, 0, -16), shine)
	add("Head", Vector3.new(0.34, 0.24, 0.3), at(-0.42, 0.5, -0.4) * turn(10, 0, 40), HAIR)
	add("Head", Vector3.new(0.88, 0.24, 0.7), at(0.16, 0.62, -0.1) * turn(4, 0, -13), HAIR)
	add("Head", Vector3.new(0.42, 0.22, 0.66), at(-0.38, 0.56, -0.1) * turn(4, 0, 36), HAIR)
	add("Head", Vector3.new(0.24, 1.16, 0.66), at(0.6, -0.08, 0.06), HAIR)
	add("Head", Vector3.new(0.24, 1.08, 0.66), at(-0.58, 0.09, 0.09), HAIR)
	add("Head", Vector3.new(0.16, 0.6, 0.2), at(-0.58, 0.02, -0.34) * turn(4, 0, -5), shine)
	add("Head", Vector3.new(0.1, 0.26, 0.26), at(-0.68, -0.26, -0.02), BRASS, { Shape = "Cylinder", Material = METAL })
	Locks.waves(add, HAIR, shine)

	return {
		UpperTorso = TEE,
		LowerTorso = JEANS,
		LeftUpperArm = teal,
		RightUpperArm = teal,
		LeftLowerArm = deep,
		RightLowerArm = deep,
		LeftUpperLeg = JEANS,
		RightUpperLeg = JEANS,
		LeftLowerLeg = JEANS,
		RightLowerLeg = JEANS,
		LeftFoot = SHOE,
		RightFoot = SHOE,
	}
end

return Elder
