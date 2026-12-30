--[[
	How other people's bodies are animated on your screen, where their floor has to be guessed (Anim/Locomotion).
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")

local FRAME = 1 / 60
local RISE = 10
local Vector3, CFrame = roblox.Vector3, roblox.CFrame

return function(T: any)
	-- A plays the script; gives back how much of the jumping pose B sees on A at most (0 to 1).
	local function jumpingPose(script: string, seconds: number, slope: number?): number
		local duel = Duel.new({ ping = 0.08, distance = 200, lock = true })
		if slope then
			local length = RISE / math.sin(math.rad(slope))
			local flat = length * math.cos(math.rad(slope))
			local top = CFrame.new(0, RISE / 2, -8 - flat / 2) * CFrame.Angles(math.rad(slope), 0, 0)
			for _, machine in { duel.stage.server, duel.a.player.client, duel.b.player.client } do
				local part = machine.globals.Instance.new("Part")
				part.Anchored = true
				part.Size = Vector3.new(20, 1, length)
				part.CFrame = top * CFrame.new(0, -0.5, 0)
				part.Parent = machine:service("Workspace")
			end
		end
		local seen = 0
		local locomotion = duel.stage:module(duel.b.player, "Anim.Locomotion")
		local pose = locomotion.pose
		local height = nil
		locomotion.pose = function(state, body, dt, ...)
			if body.Id ~= duel.a.fighter.Id or dt <= 0 then
				return pose(state, body, dt, ...)
			end
			-- The viewer walks up a slope without upward speed; Roblox has it, so we work it out from the way covered.
			local root = body.Root
			local speed = root.AssemblyLinearVelocity
			local climbing = (root.Position.Y - (height or root.Position.Y)) / dt
			height = root.Position.Y
			root.AssemblyLinearVelocity = Vector3.new(speed.X, climbing, speed.Z)
			local result = pose(state, body, dt, ...)
			root.AssemblyLinearVelocity = speed
			seen = math.max(seen, state.Air)
			return result
		end
		duel:run(0.4)
		seen = 0
		duel.a:script(script)
		for _ = 1, math.ceil(seconds / FRAME) do
			duel:run(FRAME)
		end
		T.eq(duel:problems(), "")
		return seen
	end

	T.describe("live animation", function()
		T.it("somebody who sprints up a ramp runs and doesn't fall", function()
			for _, slope in { 20, 35 } do
				local seen = jumpingPose("0.05 W:1.1", 1.1, slope)
				T.truthy(seen < 0.35, `{seen} of the jumping pose at {slope} degrees`)
			end
		end)

		T.it("somebody who jumps is seen to jump", function()
			local seen = jumpingPose("0.05 Space", 0.8)
			T.truthy(seen > 0.8, `only {seen}`)
		end)
	end)
end
