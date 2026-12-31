--!strict
--[[
	HairBack: the back of a head, which is what a player sees of their own fighter all evening. Short locks lie over each other like
	tiles, from the crown down to the neck, and every second one is a little lighter. Each costume says how long and how wild.
		HairBack.lay({ Head = head, Into = model, Dark = HAIR, Light = HAIR_LIGHT })
]]

local Build = require("./Build")

export type Cut = {
	Head: BasePart,
	Into: Instance, -- where the parts go
	Dark: Color3,
	Light: Color3,
	Size: number?, -- of the whole head, 1 for everybody of the usual size
	Wild: number?, -- degrees that the locks stand off and lie askew; default 8
	Lower: number?, -- studs further down the neck
}

type Row = { Y: number, Z: number, Lean: number, Height: number, Locks: { { number } } } -- a lock: x, width

-- From the crown down. The rows are staggered like tiles.
local ROWS: { Row } = {
	{ Y = 0.6, Z = 0.5, Lean = 38, Height = 0.4, Locks = { { -0.34, 0.42 }, { 0.06, 0.46 }, { 0.4, 0.34 } } },
	{ Y = 0.28, Z = 0.645, Lean = 9, Height = 0.44, Locks = { { -0.42, 0.34 }, { -0.1, 0.4 }, { 0.28, 0.44 } } },
	{ Y = -0.08, Z = 0.63, Lean = -7, Height = 0.4, Locks = { { -0.3, 0.44 }, { 0.12, 0.42 }, { 0.42, 0.3 } } },
}
local THICK = 0.2
local ASKEW = { 1, -0.7, 0.5, -1, 0.8 }

local HairBack = {}

function HairBack.lay(cut: Cut)
	local size, wild, lower = cut.Size or 1, cut.Wild or 8, cut.Lower or 0
	local count = 0
	for i, row in ROWS do
		for _, lock in row.Locks do
			count += 1
			local askew = ASKEW[count % #ASKEW + 1]
			local where = CFrame.new(lock[1] * size, (row.Y - lower * (i - 1) / 2) * size, row.Z * size)
				* Build.turn(-row.Lean - wild * 0.4, lock[1] * 34, askew * wild)
			local part = Build.part(
				"Block",
				Vector3.new(lock[2], row.Height, THICK) * size,
				cut.Head.CFrame * where,
				if count % 2 == 0 then cut.Light else cut.Dark
			)
			part.Name = "Lock"
			part.Parent = cut.Into
			Build.weld(cut.Head, part)
		end
	end
end

return HairBack
