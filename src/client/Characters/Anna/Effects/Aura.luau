--!strict
--[[
	Full Herd, for as long as it lasts: two more of them walk behind her wherever she goes, their bells ring, and where they have
	been there are daisies.
]]

local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Doubles = require("../../../Scenes/Doubles")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Quality = require("../../../Fx/Quality")
local RunService = game:GetService("RunService")
local Stable = require("../Cow/Stable")
local Timeline = require("../../../Fx/Timeline")

local PLACES = { CFrame.new(-6.2, 0, 7.5), CFrame.new(6.4, 0, 8.5) }
local FLOWER_EVERY = 4.5 -- studs
local PETALS = 4
local RINGS_EVERY = 1.7 -- seconds
local STANDS_FOR = 2.6

local random = Random.new()

local function daisy(at: Vector3)
	local parts: { BasePart } = { Pool.take("Ball", Vector3.one * 0.05, Pool.Away, { Color = Look.Brass }) }
	for i = 1, PETALS do
		parts[i + 1] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Milk })
	end
	local turn, big = random:NextNumber(0, 6), random:NextNumber(0.8, 1.4)
	Timeline.add(STANDS_FOR, function(t)
		local s = big * Look.pop(t * 8) * math.clamp((1 - t) * 6, 0, 1)
		parts[1].Size = Vector3.one * math.max(0.02, 0.24 * s)
		parts[1].CFrame = CFrame.new(at + Vector3.new(0, 0.32 * s, 0))
		for i = 1, PETALS do
			parts[i + 1].Size = Vector3.new(0.26, 0.06, 0.34) * math.max(0.02, s)
			parts[i + 1].CFrame = CFrame.new(at + Vector3.new(0, 0.28 * s, 0))
				* CFrame.Angles(0, turn + i / PETALS * math.pi * 2, 0)
				* CFrame.new(0, 0, -0.26 * s)
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end)
end

local function aura(cue: ClientTypes.Cue)
	local body = cue.Body
	local herd: { Company.Trotter } = {}
	for i, place in PLACES do
		herd[i] = Company.trotter(Stable.take(), body.Root.CFrame * place)
	end
	cue.Maid:Add(function()
		for _, cow in herd do
			Stable.give(cow.Cow)
		end
	end)
	local last, ringsAt = body.Root.Position, 0
	cue.Maid:Connect(RunService.RenderStepped, function(dt: number)
		local seen = Quality.at(body.Root.Position) > 0
			and not Doubles.isCovered(body)
			and body.Model:GetAttribute("Hidden") ~= true
		for _, cow in herd do
			cow.Cow.Show(seen)
		end
		if not seen then
			return
		end
		local feet = Hands.feet(body)
		local here = CFrame.lookAlong(feet, Look.flat(body.Root.CFrame.LookVector))
		for i, cow in herd do
			Company.trot(cow, here * PLACES[i], feet.Y, dt, nil)
		end
		if (body.Root.Position - last).Magnitude > FLOWER_EVERY then
			last = body.Root.Position
			if math.abs(feet.Y - Look.floor(feet).Y) < 1 then
				daisy(Look.floor((here * CFrame.new(random:NextNumber(-1.8, 1.8), 0, 3)).Position))
			end
			if os.clock() > ringsAt then
				ringsAt = os.clock() + RINGS_EVERY
				Look.sound("HerdBell", herd[random:NextInteger(1, #herd)].At.Position)
			end
		end
	end)
end

return { Aura = aura }
