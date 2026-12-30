--!strict
--[[
	Tower: a hill of every king, rook and queen he has ever taken, and a crown on top of it. It can come up out of the lake,
	get one more piece, and come down.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Marble = require("../Marble")
local Quality = require("../../../Fx/Quality")

type Stone = { Model: Model, At: CFrame, High: number, Late: number }
export type Tower = { Base: CFrame, Stones: { Stone }, Core: { Stone }, Size: number, Risen: number, Gone: boolean }

-- Simple: fewer and bigger ones. Round: seen from every side, not only from the board.
type Look = { Simple: boolean?, Round: boolean? }

local WIDE, TALL = 46, 82 -- studs at the foot, and up to the crown
local UNDER = 26 -- how far below the board its foot stands
local MANY = 5 -- pieces per frame while building
local DEEP, BLACK = Color3.fromRGB(13, 13, 15), Color3.fromRGB(30, 29, 31)
local BRIGHT = Color3.fromRGB(214, 178, 92)
local OLD = Color3.fromRGB(136, 122, 94)

--[[
	The pieces of the hill are plainer than Model/Pieces: nobody comes near, and there are more than a hundred of them.
	{ shape, width, height, depth, x, y, z, tilt }, in shares of the height, from the foot up.
]]
local STONES: { { { any } } } = {
	{ -- rook
		{ "Disc", 0.5, 0.12, 0, 0, 0.06 },
		{ "Disc", 0.34, 0.6, 0, 0, 0.42 },
		{ "Disc", 0.47, 0.2, 0, 0, 0.8 },
		{ "Block", 0.5, 0.12, 0.13, 0, 0.94, 0 },
		{ "Block", 0.13, 0.12, 0.5, 0, 0.94, 0 },
	},
	{ -- queen
		{ "Disc", 0.44, 0.12, 0, 0, 0.06 },
		{ "Disc", 0.24, 0.66, 0, 0, 0.42 },
		{ "Disc", 0.4, 0.07, 0, 0, 0.74, 0, 0, true },
		{ "Disc", 0.34, 0.12, 0, 0, 0.84 },
		{ "Ball", 0.16, 0.16, 0.16, 0, 0.95, 0 },
	},
	{ -- king
		{ "Disc", 0.44, 0.12, 0, 0, 0.06 },
		{ "Disc", 0.25, 0.62, 0, 0, 0.4 },
		{ "Disc", 0.38, 0.07, 0, 0, 0.72, 0, 0, true },
		{ "Disc", 0.32, 0.1, 0, 0, 0.8 },
		{ "Block", 0.07, 0.2, 0.07, 0, 0.94, 0 },
		{ "Block", 0.19, 0.07, 0.07, 0, 0.94, 0 },
	},
	{ -- bishop
		{ "Disc", 0.42, 0.12, 0, 0, 0.06 },
		{ "Disc", 0.21, 0.56, 0, 0, 0.38 },
		{ "Disc", 0.34, 0.06, 0, 0, 0.66, 0, 0, true },
		{ "Ball", 0.27, 0.3, 0.27, 0, 0.82, 0 },
	},
	{ -- knight
		{ "Disc", 0.46, 0.14, 0, 0, 0.07 },
		{ "Block", 0.24, 0.62, 0.32, 0, 0.44, 0.02, 14 },
		{ "Block", 0.22, 0.24, 0.52, 0, 0.78, -0.12, -18 },
	},
}

local Tower = {}

local function out(t: number): number
	return 1 - (1 - t) ^ 3
end

-- Where its surface is, this high up. Steeper towards the top, like everything that was thrown on a heap for years.
local function widthAt(high: number): number
	return WIDE * (1 - high / TALL) ^ 1.25
end

local function crown(size: number): Model
	local parts = {}
	for i = 0, 7 do
		local turn = CFrame.Angles(0, i / 8 * math.pi * 2, 0)
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.new(3.4, 2, 0.7) * size,
				turn * CFrame.new(0, 1 * size, -3.6 * size),
				Marble.Gold,
				{
					Material = Enum.Material.Metal,
				}
			)
		)
		local tall = if i % 2 == 0 then 4.4 else 2.8
		for half = -1, 1, 2 do
			table.insert(
				parts,
				Build.part(
					"Wedge",
					Vector3.new(0.6, tall, 1.4) * size,
					turn
						* CFrame.new(0.7 * half * size, (2 + tall / 2) * size, -3.7 * size)
						* CFrame.Angles(0, math.rad(90 * half), 0),
					BRIGHT
				)
			)
		end
	end
	return Build.model("Crown", parts)
end
Tower.crown = crown

local function stone(kind: number, tall: number, color: Color3, trim: Color3): Model
	local parts = {}
	for _, p in STONES[kind] do
		local tint = if p[9] then trim else color
		if p[1] == "Disc" then
			table.insert(
				parts,
				Build.part(
					"Cylinder",
					Vector3.new(p[3], p[2], p[2]) * tall,
					CFrame.new(0, p[6] * tall, 0) * CFrame.Angles(0, 0, math.pi / 2),
					tint
				)
			)
		else
			table.insert(
				parts,
				Build.part(
					p[1],
					Vector3.new(p[2], p[3], p[4]) * tall,
					CFrame.new(p[5] * tall, p[6] * tall, p[7] * tall) * CFrame.Angles(math.rad(p[8] or 0), 0, 0),
					tint
				)
			)
		end
	end
	return Build.model("Stone", parts)
end

-- base: the middle of its foot, at the height of the board; it looks towards the board. share: smaller for a clash or a shell.
function Tower.build(folder: Instance, base: CFrame, maid: ClientTypes.Maid, size: number, look: Look?): Tower
	local round = look ~= nil and look.Round == true
	local simple = look ~= nil and look.Simple == true or Quality.limits().Detail < 0.6
	local arc = if round then math.pi * 2 else math.pi
	local tower: Tower = { Base = base, Stones = {}, Core = {}, Size = size, Risen = 1, Gone = false }
	maid:Add(function()
		tower.Gone = true
	end)
	local random = Random.new(2882)
	local low = -UNDER
	local function add(model: Model, at: CFrame, high: number, list: { Stone })
		model:PivotTo(base * at)
		model.Parent = folder
		table.insert(list, { Model = model, At = at, High = high, Late = random:NextNumber(0, 0.12) })
	end
	-- The dark inside, so that nobody sees through it: slabs that lie as crooked as everything else.
	local step = if simple then 14 else 10
	for high = 0, TALL - 14, step do
		local r = widthAt(high + 5) * 0.72 * size
		for turn = 0, 1 do
			local slab = Build.part("Block", Vector3.new(r * 2, (step + 5) * size, r * 1.5), CFrame.identity, DEEP, {
				Anchored = true,
				Shadow = false,
			})
			add(
				Build.model("Heap", { slab }),
				CFrame.new(0, (low + high + step / 2) * size, 0)
					* CFrame.Angles(random:NextNumber(-0.1, 0.1), high + turn * 1.3, random:NextNumber(-0.1, 0.1)),
				high / TALL,
				tower.Core
			)
		end
	end
	local count = 0
	local high = if simple then 12 else 9
	while high < TALL - 9 do
		local big = (if simple then 21 else 17) * (1 - 0.42 * high / TALL)
		local r = widthAt(high)
		local around = math.max(3, math.floor(arc * r / (big * (if simple then 0.6 else 0.44))))
		for i = 0, around - 1 do
			local turn = -arc / 2 + (i + 0.5) / around * arc + random:NextNumber(-0.08, 0.08)
			count += 1
			local pick = random:NextNumber()
			local color = if pick < 0.6 then Marble.Ivory elseif pick < 0.88 then BLACK else Marble.Gold
			local tall = big * random:NextNumber(0.75, 1.25)
			local piece = stone(
				random:NextInteger(1, #STONES),
				tall * size,
				if color == BLACK then color else color:Lerp(OLD, random:NextNumber(0, 0.5)),
				if color == Marble.Gold then Marble.Ivory else Marble.Gold
			)
			-- Most lie on the slope, any way they fell; some stick out of it.
			local lies = random:NextNumber() < 0.8
			local roll = random:NextNumber(-math.pi, math.pi)
			local at = CFrame.Angles(0, turn, 0)
				* CFrame.new(0, (low + high + random:NextNumber(-2, 2)) * size, -(r - 1) * size)
				* CFrame.Angles(math.rad(if lies then 34 else -30), 0, 0)
				* CFrame.Angles(0, 0, if lies then roll else roll * 0.15)
				* CFrame.new(0, -tall * 0.5 * size, 0)
			add(piece, at, high / TALL, tower.Stones)
			if count % MANY == 0 then
				task.wait()
			end
		end
		high += big * (if simple then 0.56 else 0.44)
	end
	add(crown(1.7 * size), CFrame.new(0, (low + TALL - 8) * size, 0) * CFrame.Angles(0.06, 0.2, 0.1), 1, tower.Stones)
	return tower
end

-- 0: nothing but water. 1: the whole hill, crown on top. The top comes first and pulls the rest up behind it.
function Tower.rise(tower: Tower, share: number)
	if tower.Gone or tower.Risen == share then
		return
	end
	tower.Risen = share
	local deep = (TALL + 14) * tower.Size
	for _, list in { tower.Core, tower.Stones } do
		for _, stone in list do
			local begins = (1 - stone.High) * 0.34 + (if list == tower.Core then 0 else stone.Late)
			local t = math.clamp((share - begins) / (1 - 0.34 - 0.12), 0, 1)
			local rattle = if t > 0 and t < 1 then math.sin(t * 60 + stone.Late * 90) * 0.05 * (1 - t) else 0
			stone.Model:PivotTo(
				tower.Base * CFrame.new(0, -deep * (1 - out(t)), 0) * stone.At * CFrame.Angles(rattle, 0, rattle)
			)
		end
	end
end

-- It comes down, from the top.
function Tower.fall(tower: Tower, seconds: number)
	for _, stone in tower.Stones do
		local now = math.max(0, seconds - (1 - stone.High) * 0.25)
		stone.Model:PivotTo(
			tower.Base
				* CFrame.new(0, -60 * now * now, -26 * now * tower.Size)
				* stone.At
				* CFrame.Angles(now * 3, now * (stone.Late * 20 - 1), 0)
		)
	end
	for _, stone in tower.Core do
		stone.Model:PivotTo(tower.Base * CFrame.new(0, -90 * seconds * seconds, 0) * stone.At)
	end
end

-- Where a piece that has just been taken ends up.
function Tower.top(tower: Tower): Vector3
	return (tower.Base * CFrame.new(0, (TALL - UNDER - 6) * tower.Size, 0)).Position
end

return Tower
