--!strict
-- Eye: one eye of his that fills the picture. It opens, and its iris is the face of a clock whose hand begins to move.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Props = require("./Props")

local SKIN, SHADE = Color3.fromRGB(30, 40, 52), Color3.fromRGB(17, 24, 34) -- only the eye itself gives light
local WHITE = Color3.fromRGB(214, 236, 236)
local IRIS, PUPIL = Color3.fromRGB(30, 104, 104), Color3.fromRGB(4, 8, 12)
local IRIS_WIDE = 1.02
local OPENS, HAND_STARTS = 0.05, 0.3
local COVER = 0.62 -- studs a lid travels

local Eye = {}

-- at: the middle of the eye, looking away from the camera; +z is towards it.
function Eye.open(stage: ClientTypes.Stage, at: CFrame)
	local folder, maid = stage.Folder, stage.Maid
	local function add(
		shape: Build.Shape,
		size: Vector3,
		where: CFrame,
		color: Color3,
		glows: boolean?
	): (BasePart, CFrame)
		local part = Build.part(shape, size, at * where, color, {
			Material = if glows then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		maid:Add(part)
		return part, where
	end
	local function disc(wide: number, z: number, color: Color3, glows: boolean?): BasePart
		return (
			add("Cylinder", Vector3.new(0.02, wide, wide), CFrame.new(0, 0, z) * Build.turn(0, 90, 0), color, glows)
		)
	end
	add("Block", Vector3.new(4.4, 1.2, 0.04), CFrame.new(0, 0, -0.04), WHITE, true)
	-- The shadow the upper lid throws on the white.
	add("Block", Vector3.new(4.4, 0.16, 0.02), CFrame.new(0, 0.4, 0), WHITE:Lerp(Look.Night, 0.45), true)
	disc(IRIS_WIDE * 1.08, 0, PUPIL, true)
	disc(IRIS_WIDE, 0.012, IRIS, true)
	disc(IRIS_WIDE * 0.8, 0.024, Look.Mint:Lerp(IRIS, 0.45), true)
	disc(IRIS_WIDE * 0.5, 0.036, PUPIL, true)
	for i = 1, 12 do
		local long = if i % 3 == 0 then 0.13 else 0.08
		add(
			"Block",
			Vector3.new(if i % 3 == 0 then 0.045 else 0.025, long, 0.02),
			CFrame.new(0, 0, 0.05) * Build.turn(0, 0, i * 30) * CFrame.new(0, IRIS_WIDE * 0.47 - long / 2, 0),
			Look.Paper,
			true
		)
	end
	local hour = add("Block", Vector3.new(0.05, 0.22, 0.02), CFrame.identity, Look.Paper, true)
	local hand = add("Block", Vector3.new(0.028, 0.44, 0.02), CFrame.identity, Look.Amber, true)
	add("Block", Vector3.new(0.09, 0.09, 0.02), CFrame.new(-0.27, 0.27, 0.09), Color3.new(1, 1, 1), true)

	-- Two lids that lie before it, each with a line of lashes, and the corners.
	local lids: { { Part: BasePart, At: CFrame, Way: number } } = {}
	for way = -1, 1, 2 do
		local function lid(size: Vector3, where: CFrame, color: Color3)
			local part = add("Block", size, where, color)
			table.insert(lids, { Part = part, At = where, Way = way })
		end
		lid(Vector3.new(6, 3, 0.06), CFrame.new(0, way * 1.5, 0.14), SKIN)
		lid(Vector3.new(1.5, if way > 0 then 0.085 else 0.04, 0.1), CFrame.new(0, way * 0.03, 0.165), PUPIL)
		if way > 0 then
			lid(Vector3.new(2.7, 0.05, 0.08), CFrame.new(0, 0.32, 0.16), SHADE)
			lid(Vector3.new(3.2, 0.3, 0.12), CFrame.new(0.05, 1.02, 0.18) * Build.turn(0, 0, -5), PUPIL) -- the brow
		end
		for side = -1, 1, 2 do
			-- They hang over the ends of the opening, so that it runs out into two points.
			local slant, near = Build.turn(0, 0, side * way * -26.5), if way > 0 then 0.17 else 0.13
			lid(Vector3.new(2.6, 1.2, 0.03), CFrame.new(side * 1.47, way * 0.286, near) * slant, SKIN)
			local lash = CFrame.new(side * 1.22, way * -0.24, near + 0.016) * slant
			lid(Vector3.new(1.3, if way > 0 then 0.085 else 0.04, 0.02), lash, PUPIL)
		end
	end
	-- The light of the iris on the edge of the lids and on the bridge of the nose.
	for side = -1, 1, 2 do
		local glow = CFrame.new(side * 1.24, -0.31, 0.15) * Build.turn(0, 0, side * 26.5)
		local part = add("Block", Vector3.new(1.3, 0.035, 0.03), glow, Look.Mint:Lerp(SKIN, 0.35), true)
		table.insert(lids, { Part = part, At = glow, Way = -1 })
	end
	stage:Each(function(t)
		local open = Props.over((t - OPENS) / 0.16)
		if t < OPENS then
			open = 0
		end
		-- Wide for a moment, then it narrows.
		open -= 0.22 * Props.smooth((t - 0.32) / 0.2)
		for _, lid in lids do
			local reach = if lid.Way > 0 then COVER * 0.72 else COVER * 0.55
			lid.Part.CFrame = at * CFrame.new(0, lid.Way * reach * open, 0) * lid.At
		end
		local turn = if t < HAND_STARTS then 0 else math.floor((t - HAND_STARTS) / 0.05 + 1) * 30
		hand.CFrame = at * CFrame.new(0, 0, 0.075) * Build.turn(0, 0, -turn) * CFrame.new(0, 0.17, 0)
		hour.CFrame = at * CFrame.new(0, 0, 0.065) * Build.turn(0, 0, 62) * CFrame.new(0, 0.08, 0)
	end)
end

return Eye
