--!strict
--[[
	Their punches. Little Sis: a short row of bars jumps out of her glove, like a meter that hits the red. Big Sis: one long
	clean ribbon behind her heel. And whatever lands on the beat rings.
]]

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local LEAD = 2 -- frames before the contact
local TRAIL_SECONDS = 0.13
local WIDE = Vector3.new(0, 0.42, 0)

-- Bars across the way a fist goes, the tallest where it is now.
local function burst(at: CFrame, count: number, high: number)
	for i = 1, count do
		local part = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 3 == 0 then Look.Paper else Look.Pink,
			Material = Enum.Material.Neon,
		})
		local far = i / count
		Timeline.add(0.17, function(t)
			local tall = high * (1 - far * 0.6) * math.sin(math.pi * math.min(1, 0.35 + t * 0.65)) + 0.04
			part.Size = Vector3.new(0.12, tall, 0.12)
			part.CFrame = at * CFrame.new(0, 0, -0.5 - far * 3.2 * Look.out(t + 0.3))
		end, function()
			Pool.give(part)
		end, i * 0.012)
	end
end

local function fist(side: string, count: number, high: number, up: boolean?): ClientTypes.Effect
	return function(cue)
		local body = cue.Body
		cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 9) - LEAD))
		Fx.trail(Hands.limb(body, side .. "Hand"), -WIDE, WIDE, Look.Pink, TRAIL_SECONDS, cue.Maid)
		cue:Wait(LEAD)
		local way = if up then CFrame.Angles(math.rad(70), 0, 0) else CFrame.identity
		burst(CFrame.new(Hands.at(body, side)) * body.Root.CFrame.Rotation * way, count, high)
	end
end

local function kick(side: string, wide: number, both: boolean?): ClientTypes.Effect
	return function(cue)
		local body = cue.Body
		cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 10) - LEAD * 2))
		local foot = Hands.limb(body, side .. "Foot")
		local span = Vector3.new(0, 0, wide)
		Fx.trail(foot, -span, span, Look.Teal, TRAIL_SECONDS * 1.5, cue.Maid)
		if both then
			Fx.trail(foot, -span * 0.4, span * 0.4, Look.Paper, TRAIL_SECONDS, cue.Maid)
		end
	end
end

local function downslamLands(cue: Cue)
	if cue.Victim then
		local floor = Hands.feet(cue.Victim)
		Fx.crack(floor, 5)
		Fx.dust(floor, 5)
		Look.ring(floor, 2, 6.5, 0.28, { High = 1.8, Count = 20 })
	end
end

-- Hit as the ring shut: the bars stand up round whoever took it, and one clear note.
local function onBeat(cue: Cue)
	local victim = cue.Victim
	if victim then
		Look.ring(Hands.feet(victim) + Vector3.new(0, 1.4, 0), 1.8, 4, 0.24, { High = 2.4, Count = 14 })
		Fx.star(victim.Root.Position + Vector3.new(0, 1, 0), 3.2, Look.Paper)
		Look.sound("OnBeat", victim.Root)
	end
end

return {
	["M1_1:Younger"] = fist("Left", 4, 0.9),
	["M1_2:Younger"] = fist("Right", 4, 1),
	["M1_3:Younger"] = fist("Left", 5, 1.2),
	["M1_4:Younger"] = fist("Right", 7, 1.7, true),
	["M1_Uppercut:Younger"] = fist("Right", 7, 1.7, true),
	["M1_Downslam:Younger"] = fist("Right", 6, 1.6),
	["M1_1:Elder"] = kick("Right", 0.5),
	["M1_2:Elder"] = kick("Right", 0.6),
	["M1_3:Elder"] = kick("Right", 0.7),
	["M1_4:Elder"] = kick("Right", 0.9, true),
	["M1_Uppercut:Elder"] = kick("Right", 0.9, true),
	["M1_Downslam:Elder"] = kick("Right", 0.9, true),
	M1_DownslamHit = downslamLands,
	OnBeat = onBeat,
}
