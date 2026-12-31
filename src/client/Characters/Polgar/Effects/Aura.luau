--!strict
--[[
	Twelve and a Half, for as long as it lasts: the ends of the scarf leave a line in the air, a thread runs round her feet,
	and every point she has scored so far is a knot on it. At twelve and a half it is a whole circle, in brass.
]]

local Bodies = require("../../../Bodies")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local RunService = game:GetService("RunService")

local GOAL: number = (Characters.get("Polgar").Awakening.Params :: any).Goal
local ENDS = { "ScarfLeft6", "ScarfRight5" }
local RADIUS, TURNS = 2.5, 0.35 -- studs; rounds in a second
local KNOTS = 13

local function aura(cue: ClientTypes.Cue)
	local body = cue.Body
	for i, name in ENDS do
		local plate = body.Costume[name]
		if plate and plate:IsA("BasePart") then
			local half = Vector3.new(plate.Size.X / 2, 0, 0)
			Fx.trail(plate, -half, half, if i == 1 then Look.Red else Look.Brass, 0.34, cue.Maid)
		end
	end
	local look = { Color = Look.Red, Material = Enum.Material.Neon }
	local arcs, knots = {}, {}
	for i = 1, KNOTS do
		arcs[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, look)
		knots[i] =
			Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Paper, Material = Enum.Material.Neon })
	end
	cue.Maid:Add(function()
		for i = 1, KNOTS do
			Pool.give(arcs[i])
			Pool.give(knots[i])
		end
	end)
	local long = 2 * math.pi * RADIUS / KNOTS
	local heard = (body.Model:GetAttribute("Rounds") :: number?) or 0
	cue.Maid:Connect(RunService.RenderStepped, function()
		local score = (body.Model:GetAttribute("Rounds") :: number?) or 0
		local full = score >= GOAL
		if score > heard then
			Look.sound(if full then "ScoreFull" elseif score - heard >= 1 then "ScoreOne" else "ScoreHalf", body.Root)
		end
		heard = score
		local hidden = Doubles.isCovered(body)
		local middle = CFrame.new(Hands.feet(body) + Vector3.new(0, 0.14, 0))
			* CFrame.Angles(0, Bodies.time(body) * TURNS * math.pi * 2, 0)
		for i = 1, KNOTS do
			-- The last piece stays half, like the last point.
			local share = math.clamp(score - (i - 1), 0, 1)
			local at = middle * CFrame.Angles(0, (i - 1) / KNOTS * math.pi * 2, 0) * CFrame.new(0, 0, -RADIUS)
			local arc, knot = arcs[i], knots[i]
			if hidden or share <= 0 then
				arc.CFrame, knot.CFrame = Pool.Away, Pool.Away
				continue
			end
			arc.Size = Vector3.new(long * share, 0.08, if full then 0.22 else 0.12)
			arc.Color = if full then Look.Brass else Look.Red
			arc.CFrame = at * CFrame.new(-long * (share - 1) / 2, 0, 0)
			knot.Size = Vector3.one * (if share >= 1 then 0.3 else 0.18)
			knot.CFrame = at * CFrame.Angles(0, math.pi / 4, 0)
		end
	end)
end

return { Aura = aura }
