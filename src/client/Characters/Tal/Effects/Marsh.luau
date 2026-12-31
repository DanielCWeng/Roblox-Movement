--!strict
--[[
	Out of the Marsh: the floor turns to mud, it bubbles, there are two ears. Then all of it, with its mouth open. It chews, looks round,
	and goes down again. Where the mud is, it will be: the ring closes in the frame in which it bites.
]]

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Pool = require("../../../Fx/Pool")
local Props = require("../Props")

type Cue = ClientTypes.Cue

local SIZE, SMALL = 1.12, 0.62 -- of the animal, and of the last one of the family
local RISES, HOLDS, SINKS = 4, 12, 12 -- frames: up, chewing, down again
local DEEP = 6.5 -- studs under the floor it comes from
local EARS_FROM = 0.45 -- of the wait: from here on one sees who it is
local EARS = 2.7 -- studs out of the mud with only ears and eyes
local BUBBLES, REEDS = 7, 7
-- Smooth, it mirrored the sky and lay there like a sheet of steel.
local MUD = { Color = Look.Mud, Material = Enum.Material.Mud }
local WET = Color3.fromRGB(52, 46, 34)
local REED = Color3.fromRGB(74, 112, 66)

local random = Random.new()

local function splash(at: Vector3, radius: number)
	local count = if Look.isSimple(at) then 8 else 20
	for i = 1, count do
		local turn = i / count * math.pi * 2
		local out = Vector3.new(math.cos(turn), 0, math.sin(turn))
		local side = random:NextNumber(0.35, 0.9)
		Paper.throw({
			At = at + out * radius * 0.5,
			Velocity = out * random:NextNumber(6, 16) + Vector3.new(0, random:NextNumber(22, 40), 0),
			Size = Vector3.new(side, side, side * 0.6),
			Color = if i % 3 == 0 then WET else Look.Mud,
			Rest = 0.5,
		})
	end
end

local function marsh(cue: Cue)
	local wait, radius = cue.Data.Frames :: number, cue.Data.Radius :: number
	local scale = if cue.Data.Small then SMALL else SIZE
	local floor = cue.At
	local middle = floor.Position + Vector3.new(0, 0.1, 0)
	local parts: { BasePart } = {}
	local function take(kind: Pool.Kind, look: Pool.Look): BasePart
		local part = Pool.take(kind, Vector3.one * 0.05, Pool.Away, look)
		table.insert(parts, part)
		return part
	end
	cue.Maid:Add(function()
		for _, part in parts do
			Pool.give(part)
		end
	end)
	local pool, wet = take("Cylinder", MUD), take("Cylinder", { Color = WET, Material = Enum.Material.Mud })
	local isSimple = Look.isSimple(middle)
	local bubbles, reeds = {}, {}
	for i = 1, if isSimple then 3 else BUBBLES do
		local turn, out = random:NextNumber(0, math.pi * 2), radius * 0.6 * math.sqrt(random:NextNumber())
		bubbles[i] = {
			Part = take("Ball", { Color = Color3.fromRGB(128, 112, 74) }),
			At = middle + Vector3.new(math.cos(turn) * out, 0, math.sin(turn) * out),
			Phase = random:NextNumber(),
			Size = random:NextNumber(0.6, 1.3),
		}
	end
	for i = 1, if isSimple then 0 else REEDS do
		local turn = i / REEDS * math.pi * 2 + random:NextNumber(-0.3, 0.3)
		reeds[i] = {
			Part = take("Block", { Color = REED }),
			At = middle + Vector3.new(math.cos(turn), 0, math.sin(turn)) * radius * random:NextNumber(0.86, 1),
			Tall = random:NextNumber(1.2, 2.6),
			Lean = random:NextNumber(-0.25, 0.25),
		}
	end
	local hippo = Props.hippo(scale)
	Look.put(hippo.Model, cue.Maid)
	-- It looks at whoever has called it, over whoever is in the way.
	local facing = CFrame.lookAlong(middle, -Look.flat(floor.LookVector))
	cue.Maid:Add(
		Fx.square(CFrame.lookAlong(middle, floor.LookVector), radius * 1.7, wait / 60, Look.Ember, { Danger = true })
	)
	Look.sound("Bubbles", middle)

	local whole = wait + RISES + HOLDS + SINKS
	cue.Maid:Add(Hands.draw(cue.Body, whole, function(frame)
		local goes = math.clamp((frame - wait - RISES - HOLDS) / SINKS, 0, 1)
		local wide = radius * 2 * math.min(1, 1 - (1 - math.min(1, frame / 12)) ^ 3) * (1 - goes ^ 3)
		local lying = CFrame.new(middle) * CFrame.Angles(0, 0, math.pi / 2)
		pool.Size, pool.CFrame = Vector3.new(0.12, wide, wide), lying
		wet.Size, wet.CFrame = Vector3.new(0.14, wide * 0.66, wide * 0.66), lying
		for _, bubble in bubbles do
			local t = (frame / 22 + bubble.Phase) % 1
			local size = bubble.Size * math.sin(t * math.pi * 0.5) * (if t > 0.9 or wide < radius then 0 else 1)
			bubble.Part.Size = Vector3.one * math.max(0.05, size)
			bubble.Part.CFrame = CFrame.new(bubble.At + Vector3.new(0, size * 0.2, 0))
		end
		for _, reed in reeds do
			local tall = math.max(0.05, reed.Tall * math.min(1, frame / 10) * (1 - goes))
			reed.Part.Size = Vector3.new(0.14, tall, 0.14)
			reed.Part.CFrame = CFrame.new(reed.At)
				* CFrame.Angles(0, 0, reed.Lean + 0.08 * math.sin(frame * 0.2))
				* CFrame.new(0, tall / 2, 0)
		end
		local up, gape, turn = -DEEP, 0, 0
		if frame < wait then
			local ears = math.clamp((frame / wait - EARS_FROM) / 0.2, 0, 1)
			up = -DEEP + EARS * ears + 0.1 * math.sin(frame * 0.5)
			turn = 0.25 * math.sin(frame * 0.18) * ears
		elseif frame < wait + RISES then
			local t = (frame - wait) / RISES
			up, gape = -DEEP + EARS + (DEEP - EARS) * (1 - (1 - t) ^ 2), 1
		elseif frame < wait + RISES + HOLDS then
			-- Snap, and then it chews.
			local since = frame - wait - RISES
			gape = if since < 5 then 1 - since / 5 else 0.16 * math.abs(math.sin((since - 5) * 0.6))
			up = 0.3 * math.sin(since * 0.4)
		else
			up, turn = -DEEP * goes ^ 1.5, 0.3 * math.sin(goes * 5)
		end
		hippo.Place(facing * CFrame.new(0, (up - 0.6) * scale, 1.2 * scale) * CFrame.Angles(0, turn, 0), gape)
	end, function()
		hippo.Model:PivotTo(Pool.Away)
	end))
	cue:Wait(wait)
	splash(middle, radius)
	Look.lands(middle, radius)
	Look.sound(if scale == SMALL then "LittleHippo" else "Hippo", middle)
end

-- He does the pulling: one line from his hands to the floor, so that one knows whose animal that is.
local function pulls(cue: Cue)
	cue:Wait(4)
	Look.sound("RollsUpSleeves", cue.Body.Root)
	cue:Wait(16)
	Fx.dust(Hands.feet(cue.Body), 2.5)
	cue:Wait((if cue.Move then cue.Move.Startup else 32) - 20)
	Fx.squares(CFrame.lookAlong(Hands.between(cue.Body), Vector3.yAxis), 6, 14, Look.Ember)
	Fx.dust(Hands.feet(cue.Body), 3)
end

return { Marsh = marsh, Hippo = pulls, HippoFamily = pulls }
