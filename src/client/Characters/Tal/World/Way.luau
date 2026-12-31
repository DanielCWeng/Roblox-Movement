--!strict
--[[
	Way: the one path out of the Deep Dark Forest. The trees step aside, a row of light squares runs in from outside, and at its end lies a
	round of light just wide enough for one: over it hangs a 1. Whoever stands in it alone sees the ring round them close; with two
	in it the 1 goes dark and nothing moves. Its owner sees a dotted line a moment before anybody else.
]]

local Bodies = require("../../../Bodies")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Digits = require("../../../Model/Digits")
local Doubles = require("../../../Scenes/Doubles")
local Forest = require("./Forest")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local RunService = game:GetService("RunService")

type Way = { Stop: () -> (), Held: (seconds: number?) -> (), Middle: Vector3 }

local RULES: any = (Characters.get("Tal").Domain :: any).Params.Path
local NEON = Enum.Material.Neon
local DAY = Color3.fromRGB(255, 238, 190) -- out there it is morning
local OUTSIDE = 64 -- studs from the middle: where the wood begins
local SQUARES, WIDE = 7, 3.4
local RING = 20 -- pieces of the ring that closes
local GATE_HIGH, SHAFT_HIGH = 22, 34
local OPENS = 0.45 -- seconds
local ONE_HIGH, ONE_UP = 2.6, 8.4

local Way = {}

local ways: { [Instance]: Way } = {}

local function clear(folder: Instance)
	local way = ways[folder]
	if way then
		ways[folder] = nil
		way.Stop()
	end
end
Way.clear = clear

local function spotOf(center: CFrame, angle: number): CFrame
	return center * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -RULES.Studs)
end

local function isHidden(): boolean
	local mine = Bodies.mine()
	return mine ~= nil and Doubles.isCovered(mine)
end

-- For its owner alone: where it will be.
function Way.soon(folder: Instance, center: CFrame, angle: number)
	clear(folder)
	local at = spotOf(center, angle)
	local dots: { BasePart } = {}
	for i = 1, 8 do
		dots[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Brass, Material = NEON })
	end
	local began = os.clock()
	local link = RunService.RenderStepped:Connect(function()
		local t = os.clock() - began
		for i, dot in dots do
			local size = 1.1 + 0.3 * math.sin(t * 9 - i)
			dot.Size = Vector3.new(size, 0.08, size)
			dot.CFrame = if isHidden()
				then Pool.Away
				else at * CFrame.new(0, 0.1, -(i - 1) * 3.6) * CFrame.Angles(0, math.pi / 4, 0)
		end
	end)
	ways[folder] = {
		Middle = at.Position,
		Held = function() end,
		Stop = function()
			link:Disconnect()
			for _, dot in dots do
				Pool.give(dot)
			end
		end,
	}
end

-- It is lit for everybody.
function Way.open(folder: Instance, center: CFrame, angle: number)
	clear(folder)
	local forest = Forest.of(folder)
	if forest then
		Forest.part(forest, angle)
	end
	local at = spotOf(center, angle)
	local taken: { BasePart } = {}
	local function take(kind: any, color: Color3, clear_: number?): BasePart
		local part = Pool.take(kind, Vector3.one * 0.05, Pool.Away, {
			Color = color,
			Material = NEON,
			Transparency = clear_,
		})
		table.insert(taken, part)
		return part
	end
	local squares, ring = {}, {}
	for i = 1, SQUARES do
		squares[i] = take("Block", if i % 2 == 0 then DAY else Look.Paper)
	end
	for i = 1, RING do
		ring[i] = take("Block", Look.Brass)
	end
	local pool = take("Cylinder", DAY, 0.35)
	local shaft = take("Cylinder", DAY, 0.86)
	local gate, sill = take("Block", DAY), take("Block", Look.Paper, 0.5)
	local one = Digits.new(1, ONE_HIGH, Look.Ember, folder)
	local began, since, holds = os.clock(), nil :: number?, 1
	local long = (OUTSIDE - RULES.Studs - RULES.Radius) / SQUARES

	local link = RunService.RenderStepped:Connect(function()
		local now = os.clock()
		local t = now - began
		if isHidden() then
			for _, part in taken do
				part.CFrame = Pool.Away
			end
			one:Show(1, nil)
			return
		end
		-- From outside inwards: the light comes to them.
		for i, square in squares do
			local up = math.clamp((t - (SQUARES - i) * 0.05) / 0.15, 0, 1)
			square.Size = Vector3.new(math.max(0.05, WIDE * up), 0.1, long - 0.25)
			square.CFrame = at * CFrame.new(0, 0.07, -RULES.Radius - (i - 0.5) * long)
		end
		local grown = math.clamp((t - 0.3) / OPENS, 0, 1)
		grown = 1 - (1 - grown) ^ 3
		local across = math.max(0.05, 2 * RULES.Radius * grown)
		pool.Size, pool.CFrame =
			Vector3.new(0.12, across, across), at * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, 0, math.pi / 2)
		shaft.Size = Vector3.new(SHAFT_HIGH, across * 0.94, across * 0.94)
		shaft.CFrame = at * CFrame.new(0, SHAFT_HIGH / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
		local tall = math.max(0.05, GATE_HIGH * grown)
		gate.Size, gate.CFrame = Vector3.new(6, tall, 0.4), at * CFrame.new(0, tall / 2, -(OUTSIDE - RULES.Studs) - 6)
		sill.Size = Vector3.new(9, tall * 1.1, 0.4)
		sill.CFrame = at * CFrame.new(0, tall * 0.55, -(OUTSIDE - RULES.Studs) - 6.6)
		local share = if since then math.clamp((now - since) / holds, 0, 1) else 0
		for i, bit in ring do
			local isLit = i / RING <= share
			local turn = (i - 0.5) / RING * math.pi * 2
			bit.Color = if isLit then Look.Ember else Look.Brass
			bit.Size = Vector3.new(1.15 * grown, if isLit then 0.9 else 0.24, 0.3)
			bit.CFrame = at * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0.15, -RULES.Radius * grown)
		end
		local camera = workspace.CurrentCamera
		if camera then
			local over = at.Position + Vector3.new(0, ONE_UP + math.sin(t * 3) * 0.25, 0)
			one:Show(1, CFrame.lookAlong(over, Look.flat(camera.CFrame.Position - over)))
		end
	end)
	Look.sound("PathOpens", at.Position)
	ways[folder] = {
		Middle = at.Position,
		Held = function(seconds)
			since, holds = if seconds then os.clock() else nil, seconds or 1
			if seconds then
				Look.sound("ScenePiece", at.Position, { Volume = 0.6, Pitch = 1.3 })
			end
		end,
		Stop = function()
			link:Disconnect()
			for _, part in taken do
				Pool.give(part)
			end
			one.Model:Destroy()
			if forest then
				Forest.part(forest, nil)
			end
		end,
	}
end

-- seconds: somebody is alone in the light, and has to stay for so long. nil: nobody, or two.
function Way.held(folder: Instance, seconds: number?)
	local way = ways[folder]
	if way then
		way.Held(seconds)
	end
end

function Way.shut(folder: Instance)
	local way = ways[folder]
	if way then
		Look.sound("PathShuts", way.Middle)
		Fx.dust(way.Middle, 6)
	end
	clear(folder)
end

-- Somebody is out.
function Way.used(folder: Instance)
	local way = ways[folder]
	if not way then
		return
	end
	local middle = way.Middle
	clear(folder)
	Look.sound("OutOfTheWood", middle)
	Fx.star(middle + Vector3.new(0, 3, 0), 9, DAY)
	Fx.ring(Fx.down(middle), 16, 0.4, DAY)
	Look.puff(middle + Vector3.new(0, 3, 0), 5, 0.6, DAY)
end

return Way
