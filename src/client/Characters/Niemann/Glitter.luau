--!strict
-- Glitter: what follows him around: square confetti, photographers, a spotlight from nowhere.

local Build = require("../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Fx = require("../../Fx/Fx")
local Paper = require("../../Fx/Paper")
local Pool = require("../../Fx/Pool")
local Timeline = require("../../Fx/Timeline")

local PLAIN = Characters.get("Niemann").Colors
local NEON = Enum.Material.Neon
local OVER_HEADS = 6.8 -- studs

local Glitter = {}

Glitter.Gold = Build.rgb(PLAIN.Main)
Glitter.Raspberry = Build.rgb(PLAIN.Accent)
Glitter.Violet = Color3.fromRGB(104, 62, 190)
Glitter.Night = Build.rgb(PLAIN.Ink)
Glitter.Ivory = Color3.fromRGB(246, 238, 222)

local PAPERS = { Glitter.Gold, Glitter.Raspberry, Glitter.Gold, Glitter.Violet, Glitter.Ivory }
local random = Random.new()

function Glitter.flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 0.01 then f.Unit else -Vector3.zAxis
end

-- Squares of paper that fly along the direction `at` looks in and take their time to come down.
function Glitter.confetti(at: CFrame, count: number, speed: number, spread: number?)
	local wide = spread or 0.6
	for i = 1, count do
		local way = (at.LookVector + random:NextUnitVector() * wide).Unit
		Paper.throw({
			At = at.Position + random:NextUnitVector() * 0.5,
			Velocity = way * speed * random:NextNumber(0.5, 1.2),
			Size = Vector3.new(0.34, 0.03, 0.34) * random:NextNumber(0.7, 1.3),
			Color = PAPERS[i % #PAPERS + 1],
			Flutter = 0.9,
			Rest = 1.4,
		})
	end
end

-- Heavy gold squares: what is left of a board.
function Glitter.splinters(at: CFrame, count: number, speed: number)
	for i = 1, count do
		Paper.throw({
			At = (at * CFrame.new(random:NextNumber(-2, 2), random:NextNumber(-2.5, 2.5), 0)).Position,
			Velocity = (at.LookVector + random:NextUnitVector() * 0.7) * speed * random:NextNumber(0.5, 1.2),
			Size = Vector3.new(0.9, 0.14, 0.9) * random:NextNumber(0.6, 1.2),
			Color = if i % 3 == 0 then Glitter.Night else Glitter.Gold,
			Flutter = 0.2,
			Rest = 0.8,
		})
	end
end

-- Somebody takes a picture.
function Glitter.flashbulb(at: Vector3, size: number?)
	Fx.star(at, size or 3, Color3.fromRGB(255, 252, 240))
end

--[[
	A light from above: a square on the floor and a beam that narrows upwards. at: on the floor. Returns a function that
	moves it, and one that switches it off. height 0: only the square, for cameras that would look at the beam from below.
]]
function Glitter.spotlight(at: CFrame, width: number, height: number): ((CFrame, number) -> (), () -> ())
	local layers: { { Part: BasePart, Share: number } } = {}
	for i = 1, if height > 0 then 3 else 0 do
		local part =
			Pool.take("Block", Vector3.one, Pool.Away, { Color = Color3.fromRGB(255, 232, 170), Material = NEON })
		part.Transparency = 0.9
		table.insert(layers, { Part = part, Share = 1.1 - i * 0.35 })
	end
	local floor = Pool.take("Block", Vector3.one, Pool.Away, { Color = Glitter.Gold, Material = NEON })
	local function place(where: CFrame, brightness: number)
		floor.Size = Vector3.new(width, 0.06, width)
		floor.CFrame = where * CFrame.new(0, 0.05, 0)
		floor.Transparency = 1 - 0.45 * brightness
		-- The beam ends over their heads: it may not lie like fog on whoever stands in it.
		for i, layer in layers do
			local tall = height * (0.55 + 0.15 * i)
			layer.Part.Size = Vector3.new(width * layer.Share, tall, width * layer.Share)
			layer.Part.CFrame = where * CFrame.new(0, OVER_HEADS + tall / 2, 0)
			layer.Part.Transparency = 1 - 0.035 * brightness
		end
	end
	place(at, 1)
	local isOff = false
	return place,
		function()
			if not isOff then
				isOff = true
				Pool.give(floor)
				for _, layer in layers do
					Pool.give(layer.Part)
				end
			end
		end
end

-- One that comes on, stays and goes out by itself.
function Glitter.spot(at: CFrame, width: number, seconds: number)
	local place, off = Glitter.spotlight(at, width, 16)
	Timeline.add(seconds, function(t)
		place(at, math.min(1, t * 12, (1 - t) * 5))
	end, off)
end

return Glitter
