--!strict
--[[
	Lamps: "Fights On", for everybody to see. Small brass lanterns that stand on the floor behind his heels, one more for each step
	he is behind; the server says how many with the attribute "Lamps". They come along when he walks, a little late.
]]

local Bodies = require("../../Bodies")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Doubles = require("../../Scenes/Doubles")
local Hands = require("../../Moves/Hands")
local Pool = require("../../Fx/Pool")
local RunService = game:GetService("RunService")

local BRASS = Color3.fromRGB(176, 118, 56)
local PLACES = { Vector3.new(1.9, 0, 1.7), Vector3.new(-1.9, 0, 1.7), Vector3.new(0, 0, 2.7) } -- from his feet
local FOLLOWS = 9 -- share of the way per second
local LIGHTS_SECONDS = 0.25
local LEAVES_BEHIND = 14 -- studs: farther than that and they are simply there

local Lamps = {}

type Lamp = { Base: BasePart, Flame: BasePart, Cap: BasePart, At: Vector3?, Lit: number }

-- One lantern: also for his scenes and emotes. Place it with `place`, size 1 is a hand high.
function Lamps.new(flame: Color3): Lamp
	return {
		Base = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = BRASS, Material = Enum.Material.Metal }),
		Flame = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = flame, Material = Enum.Material.Neon }),
		Cap = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = BRASS, Material = Enum.Material.Metal }),
		At = nil,
		Lit = 0,
	}
end

function Lamps.place(lamp: Lamp, at: CFrame, size: number)
	lamp.Base.Size, lamp.Base.CFrame = Vector3.new(0.62, 0.16, 0.62) * size, at * CFrame.new(0, 0.08 * size, 0)
	lamp.Flame.Size, lamp.Flame.CFrame = Vector3.new(0.34, 0.42, 0.34) * size, at * CFrame.new(0, 0.37 * size, 0)
	lamp.Cap.Size = Vector3.new(0.5, 0.12, 0.5) * size
	lamp.Cap.CFrame = at * CFrame.new(0, 0.64 * size, 0)
end

function Lamps.away(lamp: Lamp)
	Pool.give(lamp.Base)
	Pool.give(lamp.Flame)
	Pool.give(lamp.Cap)
end

local function draw(body: ClientTypes.Body, lamps: { Lamp }, flame: Color3, dt: number)
	local count = (body.Model:GetAttribute("Lamps") :: number?) or 0
	if Doubles.isCovered(body) then
		count = 0
	end
	local feet, look = Hands.feet(body), body.Root.CFrame.LookVector
	local own = CFrame.lookAlong(feet, Vector3.new(look.X, 0, look.Z))
	for i, offset in PLACES do
		local lamp = lamps[i]
		if i > count then
			if lamp then
				lamp.Lit -= dt / LIGHTS_SECONDS
				if lamp.Lit <= 0 then
					Lamps.away(lamp)
					lamps[i] = nil
				end
			end
		elseif lamp then
			lamp.Lit = math.min(1, lamp.Lit + dt / LIGHTS_SECONDS)
		else
			lamps[i] = Lamps.new(flame)
		end
		lamp = lamps[i]
		if lamp then
			local goal = (own * CFrame.new(offset)).Position
			local from = lamp.At or goal
			local at = if (goal - from).Magnitude > LEAVES_BEHIND
				then goal
				else from:Lerp(goal, 1 - math.exp(-FOLLOWS * dt))
			at = Vector3.new(at.X, goal.Y, at.Z)
			lamp.At = at
			-- Lands with a little too much, like everything that is set down here.
			local size = math.max(0.02, lamp.Lit * (1 + 0.5 * (1 - lamp.Lit)))
			Lamps.place(lamp, own.Rotation + at, size)
		end
	end
end

-- Only for fighters: mannequins and doubles have none. The body is known a moment after it is dressed.
function Lamps.follow(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors)
	local flame = Build.lighter(colors.Accent, 0.35)
	local lamps: { [number]: Lamp } = {}
	local mine: ClientTypes.Body?
	maid:Connect(RunService.RenderStepped, function(dt: number)
		if not mine and not model:GetAttribute("Lamps") then
			return
		end
		if not mine then
			for _, body in Bodies.all() do
				if body.Model == model and body.Id > 0 then
					mine = body
				end
			end
		end
		if mine then
			draw(mine, lamps :: any, flame, dt)
		end
	end)
	maid:Add(function()
		for _, lamp in lamps do
			Lamps.away(lamp)
		end
		table.clear(lamps)
	end)
end

return Lamps
