--!strict
--[[
	The Flock, for as long as it lasts: eight of them stay with it. While it stands they walk about at its feet, look for crumbs and
	stare at everybody; when it runs they fly behind its shoulders. When it dashes they are late, and it doesn't wait.
]]

local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Flock = require("../Flock")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local RunService = game:GetService("RunService")

local BIRDS, SIZE = 8, 0.95
local RUNS = 7 -- studs per second from which they fly
local SOFT = 5 -- how quickly they get where they want to be

local function aura(cue: ClientTypes.Cue)
	local body = cue.Body
	for _, side in { "Left", "Right" } do
		local hand = Hands.limb(body, side .. "Hand")
		Fx.trail(hand, Vector3.new(0, -0.9, 0), Vector3.new(0, -1.5, 0), Look.Orange, 0.26, cue.Maid)
	end
	local count = math.ceil(BIRDS * math.max(0.5, cue.Detail))
	local flock = Flock.new(count, SIZE, if cue.Detail < 0.6 then "Plain" else "Fine")
	cue.Maid:Add(flock.Give)
	local places: { Vector3 } = {}
	local air: { number } = {} -- 0 on the floor, 1 flying
	for i = 1, count do
		places[i] = body.Root.Position + Vector3.new(math.sin(i * 2.4) * 14, 12 + i, math.cos(i * 2.4) * 14)
		air[i] = 1
	end
	cue.Maid:Connect(RunService.RenderStepped, function(dt: number)
		local now = Bodies.time(body)
		local hidden = Doubles.isCovered(body)
		local velocity = body.Root.AssemblyLinearVelocity
		local fast = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > RUNS or math.abs(velocity.Y) > RUNS
		local feet = Hands.feet(body)
		local flat = CFrame.lookAlong(feet, Look.flat(body.Root.CFrame.LookVector))
		for i = 1, count do
			local goal: CFrame
			if fast then
				local side = if i % 2 == 0 then 1 else -1
				local row = math.floor((i + 1) / 2)
				goal = flat
					* CFrame.new(side * (1.4 + row * 0.8), 3 + row * 0.5 + 0.3 * math.sin(now * 5 + i), 1 + row * 1.1)
			else
				local round = i / count * math.pi * 2 + math.floor(now * 0.4 + i * 0.3) * 0.7
				goal = CFrame.new(feet)
					* CFrame.Angles(0, round, 0)
					* CFrame.new(0, Flock.Stands * SIZE, -2.7 - (i % 3) * 0.7)
			end
			local way = goal.Position - places[i]
			local u = 1 - math.exp(-SOFT * (1 - i * 0.05) * dt)
			places[i] += way * u
			air[i] += ((if fast or way.Magnitude > 2.5 then 1 else 0) - air[i]) * math.min(1, dt * 7)
			if hidden then
				flock.Hide(i)
				continue
			end
			local flies = air[i] > 0.4
			local ahead = Look.flat(if way.Magnitude > 0.4 then way else flat.LookVector)
			flock.Put(
				i,
				CFrame.lookAlong(places[i], ahead) * CFrame.Angles(if flies then 0.15 else 0, 0, 0),
				if flies then Flock.flap(now, i, 30) else nil,
				if flies then 0 else Flock.nod(now, i)
			)
		end
		flock.Show()
	end)
end

return { Aura = aura }
