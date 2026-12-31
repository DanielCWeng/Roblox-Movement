--!strict
--[[
	Bubble: what he thinks about while he ought to be thinking about his move: how one gets a hippopotamus out of a marsh. A jack, a lever,
	a rope with a helicopter on it. The hippopotamus stays. The cloud turns to whoever looks at it.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Props = require("../Props")

type Cue = ClientTypes.Cue

local ENDLESS = 60 * 60 * 10 -- frames of an emote that goes on until somebody ends it
local ROUND = 360 -- of the pose
local IDEAS = { { From = 60, To = 126 }, { From = 132, To = 198 }, { From = 204, To = 270 } }
local STEEL, ROPE = Color3.fromRGB(120, 132, 138), Color3.fromRGB(196, 164, 110)
local AT = Vector3.new(0, 4.9, 0) -- over his head
local HIPPO = 0.42

local at, turn = CFrame.new, Build.turn

-- Discs that make a cloud: x, y, size. It is seen from -z.
local CLOUD = {
	{ 0, 0, 4.4 },
	{ -1.9, -0.2, 3.2 },
	{ 1.9, -0.1, 3.4 },
	{ -1, 1.1, 2.8 },
	{ 1.1, 1.2, 3 },
	{ -2.7, 0.5, 2 },
	{ 2.9, 0.6, 2 },
}
local TAIL = { { -1.1, -2.7, 0.8 }, { -0.7, -3.4, 0.5 } }

local function model(name: string, parts: { BasePart }): Model
	return Build.model(name, parts)
end

local function cloud(): Model
	local parts = {}
	for i, disc in CLOUD do
		for layer = 0, 1 do -- a dark rim, and the paper on it
			local wide = disc[3] + (1 - layer) * 0.26
			table.insert(
				parts,
				Build.part(
					"Cylinder",
					Vector3.new(0.06, wide, wide),
					at(disc[1], disc[2], 0.3 - layer * 0.12 - i * 0.002) * turn(0, 90, 0),
					if layer == 0 then Look.Ink else Look.Paper,
					{ Shadow = false }
				)
			)
		end
	end
	for _, disc in TAIL do
		table.insert(
			parts,
			Build.part(
				"Cylinder",
				Vector3.new(0.06, disc[3], disc[3]),
				at(disc[1], disc[2], 0.2) * turn(0, 90, 0),
				Look.Paper,
				{ Shadow = false }
			)
		)
	end
	table.insert(
		parts,
		Build.part("Block", Vector3.new(4.6, 0.55, 0.5), at(0, -1.25, -0.1), Look.Mud, { Shadow = false })
	)
	table.insert(
		parts,
		Build.part("Block", Vector3.new(3.2, 0.3, 0.6), at(0.2, -0.95, -0.12), Look.Mud, { Shadow = false })
	)
	return model("Cloud", parts)
end

-- Each idea is drawn round the same spot, the mud under the hippopotamus.
local function jack(): Model
	local parts = {}
	for i = -1, 1, 2 do
		table.insert(
			parts,
			Build.part("Block", Vector3.new(1.1, 0.13, 0.2), at(0, 0.3, -0.9) * turn(0, 0, 32 * i), STEEL, {})
		)
		table.insert(
			parts,
			Build.part("Block", Vector3.new(1.1, 0.13, 0.2), at(0, 0.8, -0.9) * turn(0, 0, 32 * i), STEEL, {})
		)
	end
	table.insert(parts, Build.part("Block", Vector3.new(1.2, 0.14, 0.4), at(0, 1.12, -0.9), Look.Ember, {}))
	table.insert(parts, Build.part("Block", Vector3.new(1.3, 0.14, 0.4), at(0, 0, -0.9), Look.Ember, {}))
	table.insert(parts, Build.part("Block", Vector3.new(1.1, 0.1, 0.1), at(1, 0.55, -0.9), STEEL, {}))
	return model("Jack", parts)
end

local function lever(): Model
	return model("Lever", {
		Build.part("Block", Vector3.new(5, 0.17, 0.26), at(0.5, 0.75, -0.9) * turn(0, 0, 16), ROPE, {}),
		Build.part("Wedge", Vector3.new(0.4, 0.7, 0.5), at(0.95, 0.4, -0.9) * turn(0, 90, 0), Look.Ember, {}),
		Build.part("Wedge", Vector3.new(0.4, 0.7, 0.5), at(1.45, 0.4, -0.9) * turn(0, -90, 0), Look.Ember, {}),
	})
end

local function helicopter(): Model
	return model("Helicopter", {
		Build.part("Block", Vector3.new(0.07, 1.5, 0.07), at(0, 1.9, -0.7), ROPE, {}),
		Build.part("Ball", Vector3.new(1.5, 0.85, 0.7), at(0, 2.95, -0.7), Look.Ember, {}),
		Build.part("Ball", Vector3.new(0.6, 0.5, 0.74), at(-0.5, 3, -0.72), Look.Moon, {}),
		Build.part("Block", Vector3.new(1.3, 0.18, 0.14), at(1.2, 3.05, -0.7), Look.Coal, {}),
		Build.part("Block", Vector3.new(0.1, 0.6, 0.12), at(1.8, 3.15, -0.7), STEEL, {}),
		Build.part("Block", Vector3.new(0.08, 0.3, 0.08), at(0, 3.5, -0.7), STEEL, {}),
	})
end

local Bubble = {}

function Bubble.hippo(cue: Cue)
	local folder = workspace:FindFirstChild("Effects")
	local paper = Look.put(cloud(), cue.Maid)
	local ideas = { Look.put(jack(), cue.Maid), Look.put(lever(), cue.Maid), Look.put(helicopter(), cue.Maid) }
	local rotor =
		Build.part("Block", Vector3.new(2.6, 0.06, 0.16), Pool.Away, STEEL, { Anchored = true, Shadow = false })
	rotor.Parent = folder
	cue.Maid:Add(rotor)
	local hippo = Props.hippo(HIPPO)
	hippo.Model.Parent = folder
	cue.Maid:Add(hippo.Model)
	Look.sound("Bubbles", cue.Body.Root, { Volume = 0.4 })
	cue.Maid:Add(Hands.draw(cue.Body, ENDLESS, function(frame)
		local camera = workspace.CurrentCamera
		local head = Hands.limb(cue.Body, "Head").Position
		local middle = head + AT
		local eye = if camera then camera.CFrame.Position else middle - Vector3.zAxis
		local face = CFrame.lookAlong(middle, Look.flat(eye - middle))
		local grown = math.min(1, frame / 12)
		if grown < 1 then
			face *= CFrame.new(0, -1.5 * (1 - grown), 0)
		end
		paper:PivotTo(face)
		local now = frame % ROUND
		local strain, which = 0, 0
		for i, idea in IDEAS do
			if now >= idea.From and now < idea.To then
				which = i
				strain = math.clamp((now - idea.From - 14) / 20, 0, 1)
					* (1 - math.clamp((now - idea.To + 10) / 8, 0, 1))
			end
		end
		local mud = face * CFrame.new(0, -1.05, 0)
		for i, one in ideas do
			local appears = if which == i then math.min(1, (now - IDEAS[i].From) / 8) else 0
			local shakes = 0.04 * strain * math.sin(now * 1.3)
			one:PivotTo(if which == i then mud * CFrame.new(shakes, 0.5 * (1 - appears), 0) else Pool.Away)
		end
		rotor.CFrame = if which == 3
			then mud * CFrame.new(0, 3.68, -0.7) * CFrame.Angles(0, now * 0.9, 0)
			else Pool.Away
		-- In profile, up to its chest. It comes up by a hand's breadth, and goes back.
		local up = 0.3 * strain
		local yawns = if which == 0 and now > 300
			then math.sin(math.clamp((now - 300) / 44, 0, 1) * math.pi) * 0.5
			else 0
		hippo.Place(mud * CFrame.new(0.5, -0.75 + up, -0.45) * CFrame.Angles(0, math.rad(62), 0), yawns)
	end))
	cue:Wait(ENDLESS)
end

return Bubble
