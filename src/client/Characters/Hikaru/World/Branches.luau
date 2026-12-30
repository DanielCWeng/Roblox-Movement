--!strict
--[[
	Branches: trees of variations. A line of play goes up out of the floor as an arrow and splits, and every line splits again.
	The best line of each tree is white, the others are mint and get fainter. They grow, and light climbs up in them.
]]

local Build = require("../../../Model/Build")
local Look = require("../Look")

type Segment = {
	Part: BasePart,
	Head: { BasePart }?,
	From: CFrame, -- where it begins, up is where it grows to
	Long: number,
	Wide: number,
	Level: number,
	Color: Color3,
}
export type Tree = { Segments: { Segment }, Levels: number, Lit: number, Phase: number }

local NEON = Enum.Material.Neon
local BRIGHT = Color3.fromRGB(196, 255, 246)
local THINNER, SHORTER, DIMMER = 0.68, 0.8, 0.24
local HEAD = 2.6 -- width of an arrow's head against its shaft
local LEVELS_PER_SECOND = 9

local Branches = {}

local function part(folder: Instance, shape: Build.Shape, color: Color3): BasePart
	local made = Build.part(shape, Vector3.one * 0.05, CFrame.new(0, -500, 0), color, {
		Material = NEON,
		Anchored = true,
		Shadow = false,
	})
	made.Parent = folder
	return made
end

-- at: its foot, seen from the side its CFrame looks to. levels: how often it splits.
function Branches.tree(
	folder: Instance,
	at: CFrame,
	height: number,
	levels: number,
	heads: boolean,
	random: Random
): Tree
	local tree: Tree = { Segments = {}, Levels = levels, Lit = 0, Phase = random:NextNumber(0, 6) }
	local function grow(from: CFrame, long: number, wide: number, level: number, best: boolean)
		local color = if best then Look.Paper else Look.Mint:Lerp(Look.Night, math.clamp((level - 1) * DIMMER, 0, 0.75))
		local isTip = level == levels
		table.insert(tree.Segments, {
			Part = part(folder, "Block", color),
			Head = if heads and isTip then { part(folder, "Wedge", color), part(folder, "Wedge", color) } else nil,
			From = from,
			Long = long,
			Wide = wide,
			Level = level,
			Color = color,
		})
		if isTip then
			return
		end
		local spread = random:NextNumber(16, 25) - level * 1.5
		local good = if best then random:NextInteger(0, 1) * 2 - 1 else 0
		for side = -1, 1, 2 do
			-- The best line bends less than what it leaves behind.
			local bend = if side == good then spread * 0.45 else spread
			grow(
				from * CFrame.new(0, long, 0) * Build.turn(0, 0, side * bend),
				long * SHORTER * random:NextNumber(0.85, 1.12),
				wide * THINNER,
				level + 1,
				side == good
			)
		end
	end
	local total = (1 - SHORTER ^ levels) / (1 - SHORTER)
	grow(at, height / total, 1.7, 1, true)
	Branches.grow(tree, 1)
	return tree
end

-- share: 0 nothing, 1 all of it. Level after level.
function Branches.grow(tree: Tree, share: number)
	for _, one in tree.Segments do
		local own = math.clamp(share * tree.Levels - one.Level + 1, 0, 1)
		local long = math.max(0.05, one.Long * own)
		local hidden = own <= 0
		one.Part.Size = Vector3.new(one.Wide, long, one.Wide)
		one.Part.CFrame = if hidden then CFrame.new(0, -500, 0) else one.From * CFrame.new(0, long / 2, 0)
		local head = one.Head
		if head then
			local half, tall = one.Wide * HEAD, one.Wide * HEAD * 1.7
			for i, side in head do
				side.Size = Vector3.new(one.Wide * 0.8, tall, half)
				side.CFrame = if hidden
					then CFrame.new(0, -500, 0)
					else one.From * CFrame.new((i - 1.5) * half, long + tall / 2, 0) * Build.turn(
						0,
						if i == 1 then 90 else -90,
						0
					)
			end
		end
	end
end

-- Called every frame: one level after the other lights up for a moment.
function Branches.pulse(tree: Tree, now: number)
	local lit = math.floor((now + tree.Phase) * LEVELS_PER_SECOND) % (tree.Levels * 3)
	if lit == tree.Lit then
		return
	end
	tree.Lit = lit
	for _, one in tree.Segments do
		local color = if one.Level == lit then BRIGHT else one.Color
		if one.Part.Color ~= color then
			one.Part.Color = color
		end
	end
end

return Branches
