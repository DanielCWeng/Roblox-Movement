--!nonstrict
--[[
	Gait: makes a walk or a run out of a few numbers. Owner: CORE_KIT. Feet are planted on the floor and pushed off by the
	toes; hips, chest and arms follow. Every character has their own numbers, that's what makes a walk a character.
]]

local Clip = require("./Clip")
local Posture = require("./Posture")

export type Gait = {
	Stride: number, -- studs per two steps
	Reach: number, -- how far a foot goes in front of the hips
	Lift: number, -- how high it comes up behind
	Lean: number, -- forward is positive here
	Height: number?, -- of the hips, negative = lower
	Bounce: number, -- studs up and down
	Twist: number, -- degrees the hips turn with the legs; the chest turns the other way
	Sway: number?, -- degrees the hips tip from side to side
	Width: number?, -- between the feet
	Float: number?, -- share of a step with no foot on the floor, for runs
	Arms: { number }, -- swing forward, swing back, out to the side, elbow bend
	Hands: Posture.Description?, -- fixed hands instead of swinging arms (in pockets, on a hip)
	Head: number?, -- degrees of nodding
	Look: { number }?,
	Face: string?,
}

local KEYS = 8
local FRAMES = 32

local Gait = {}

local function foot(p: number, g: Gait, side: number): { number }
	p %= 1
	local down = 0.5 * (1 - (g.Float or 0))
	local reach, x = g.Reach, (g.Width or 1) * 0.5 * side
	if p < down then
		local t = p / down
		local pitch = if t < 0.25 then 20 * (1 - t / 0.25) elseif t > 0.6 then -42 * ((t - 0.6) / 0.4) else 0
		return { x, -reach + 2 * reach * t, 0, pitch, -4 * side }
	end
	local t = (p - down) / (1 - down)
	local lift = g.Lift * math.sin(math.pi * t ^ 0.75)
	local pitch = if t < 0.5 then -42 - 26 * math.sin(math.pi * t * 2) else -42 + 62 * ((t - 0.5) / 0.5)
	return { x, reach * math.cos(math.pi * t), lift, pitch, -4 * side }
end

function Gait.new(g: Gait): any
	local keys = {}
	local swing, back, out, bend = g.Arms[1], g.Arms[2], g.Arms[3], g.Arms[4]
	for i = 0, KEYS - 1 do
		local p = i / KEYS
		local wave = math.cos(p * math.pi * 2) -- 1: the left foot is in front
		local bob = -math.cos(p * math.pi * 4 - 0.6)
		local description: Posture.Description = {
			Root = {
				-g.Lean * 0.45,
				-g.Twist * wave,
				(g.Sway or 0) * math.sin(p * math.pi * 2),
				0,
				(g.Height or -0.12) + g.Bounce * bob,
				0,
			},
			Waist = { -g.Lean * 0.55, g.Twist * 1.9 * wave, -(g.Sway or 0) * 0.7 * math.sin(p * math.pi * 2) },
			Look = g.Look or { (g.Head or 0) * bob, 0, 0 },
			LeftFoot = foot(p, g, -1),
			RightFoot = foot(p + 0.5, g, 1),
		}
		local function arm(forward: number, side: number): { number }
			local angle = if forward > 0 then swing * forward else back * -forward * -1
			return { angle, 0, out * side, bend + 14 * forward }
		end
		description.LeftArm = arm(-wave, -1)
		description.RightArm = arm(wave, 1)
		if g.Hands then
			description = Posture.with(description, g.Hands)
		end
		table.insert(keys, { p * FRAMES, description, "Spline" })
	end
	return Clip.new(FRAMES, keys, { Looped = true, Stride = g.Stride, Face = g.Face })
end

return Gait
