--!strict
--[[
	Rook: the brass rook he gives up all the time: unfolds from squares, is carried, stands, falls over, falls apart.
]]

local Build = require("../../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../../Fx/Fx")
local Paper = require("../../Fx/Paper")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")
local Timeline = require("../../Fx/Timeline")

local BRASS = Build.rgb(Config.Art.Colors.Brass)
local LIGHT = Color3.fromRGB(255, 226, 158)
local INK = Color3.fromRGB(43, 30, 74)
local HIDDEN = Pool.Away

local Rook = {}

Rook.Brass = BRASS
Rook.Light = LIGHT

local random = Random.new()

function Rook.make(height: number, maid: any?, parent: Instance?): Model
	local model = Pieces.piece("Rook", height, { Color = BRASS, Trim = INK })
	model:PivotTo(HIDDEN)
	model.Parent = parent or workspace:FindFirstChild("Effects")
	if maid then
		maid:Add(model)
	end
	return model
end

-- Squares that fly together at a point which may move: draw(share 0..1, where). Give them back with `over`.
function Rook.squares(count: number, reach: number): ((share: number, where: CFrame, height: number) -> (), () -> ())
	local parts, from, to, turns = {}, {}, {}, {}
	for i = 1, count do
		parts[i] = Pool.take("Block", Vector3.one * 0.1, HIDDEN, {
			Color = if i % 3 == 0 then LIGHT else BRASS,
			Material = Enum.Material.Neon,
		})
		from[i] = random:NextUnitVector() * reach * random:NextNumber(0.6, 1)
		to[i] = Vector3.new(random:NextNumber(-0.25, 0.25), i / count, random:NextNumber(-0.25, 0.25))
		turns[i] = random:NextNumber(-3, 3)
	end
	return function(share, where, height)
		for i, part in parts do
			local u = math.clamp(share * 1.4 - (i / count) * 0.4, 0, 1)
			u = 1 - (1 - u) ^ 3
			local at = where * CFrame.new(to[i] * Vector3.new(height, height, height) + from[i] * (1 - u))
			part.Size = Vector3.new(1, 0.14, 1) * (height * 0.2) * (0.4 + 0.6 * u)
			part.CFrame = at * CFrame.Angles(turns[i] * (1 - u), turns[i], 0)
			part.Transparency = if share >= 1 then 1 else 0.05
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
		table.clear(parts)
	end
end

-- Falls apart into squares and chips.
function Rook.shatter(at: CFrame, height: number, count: number?, color: Color3?)
	local many = count or 22
	for i = 1, many do
		local up = (i - 0.5) / many * height
		local side = Vector3.new(math.sin(i * 2.4), 0.3 + (i % 3) * 0.4, math.cos(i * 2.4))
		Paper.throw({
			At = (at * CFrame.new(0, up, 0)).Position + side * height * 0.1,
			Velocity = side * (6 + i % 6),
			Size = Vector3.new(0.3 + (i % 4) * 0.14, 0.14, 0.3 + (i % 3) * 0.16) * (height / 5),
			Color = if i % 4 == 0 then LIGHT else (color or BRASS):Lerp(Color3.new(0, 0, 0), (i % 5) * 0.07),
			Material = Enum.Material.Wood,
			Flutter = 0.2,
			Rest = 0.9,
		})
	end
end

--[[
	Stands where it has landed, tips over sideways, lies, and falls apart. at: its foot. Takes the model over.
	stands, lies: seconds.
]]
function Rook.topple(model: Model, at: CFrame, height: number, stands: number, lies: number)
	local tip = 0.42
	local total = stands + tip + lies
	local radius = height * 0.2
	local last = at
	local fell = false
	Timeline.add(total, function(t)
		local now = t * total
		local u = math.clamp((now - stands) / tip, 0, 1)
		local over = if u < 0.75 then (u / 0.75) ^ 2.3 else 1 - 0.08 * math.sin((u - 0.75) / 0.25 * math.pi)
		last = at * CFrame.new(radius, 0, 0) * CFrame.Angles(0, 0, -over * math.pi / 2) * CFrame.new(-radius, 0, 0)
		model:PivotTo(last)
		if u >= 0.75 and not fell then
			fell = true
			Fx.dust((at * CFrame.new(height * 0.5, 0, 0)).Position, height * 0.6)
		end
	end, function()
		model:Destroy()
		Rook.shatter(last, height)
	end)
end

-- Dust in a square and not in a circle: that is what a rook leaves.
function Rook.squareDust(at: Vector3, side: number)
	for i = -1, 1 do
		for k = -1, 1 do
			if i ~= 0 or k ~= 0 then
				Fx.dust(at + Vector3.new(i, 0, k) * side / 2, side * 0.32)
			end
		end
	end
end

return Rook
