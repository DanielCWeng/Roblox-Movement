--[[
	How other people's bodies are animated on your screen, where their floor has to be guessed (Anim/Locomotion).
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")
local Roster = require("../Roster")

local FRAME = 1 / 60
local RISE = 10
local MOST_DEGREES = 30 -- in a sixtieth of a second, for any joint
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
		T.it("no head rolls over on its way from one pose to the next", function()
			local duel = Duel.new({ ping = 0 })
			local characters = duel.stage:module(duel.a.player, "Client.Characters")
			local found = {}
			for _, id in Roster.Ids do
				for name, anim in characters.part(id, "Poses") or {} do
					for i = 2, #anim.Keyframes do
						local before, after = anim.Keyframes[i - 1].Pose.Neck, anim.Keyframes[i].Pose.Neck
						if before and after then
							-- The same turn written the other way round (Anim/Clip) must not be the nearer one.
							local way, other = 0, 0
							for axis, angle in { after[1] + 180, 180 - after[2], after[3] + 180 } do
								way += math.abs(after[axis] - before[axis])
								other += math.abs((angle - before[axis] + 180) % 360 - 180)
							end
							if other < way - 1 then
								table.insert(found, `{id} {name}, key {i}`)
							end
						end
					end
				end
			end
			T.eq(table.concat(found, "\n"), "")
		end)

		T.it("everybody has one way to have lost: the scene Defeat or the emote Lose", function()
			local duel = Duel.new({ ping = 0 })
			local characters = duel.stage:module(duel.a.player, "Client.Characters")
			for _, id in Roster.Ids do
				local scene, emote = Roster.All[id].Scenes.Defeat ~= nil, characters.part(id, "Emotes").Lose ~= nil
				T.truthy(scene ~= emote, `{id}: {if scene then "both" else "neither"}`)
			end
		end)

		T.it("somebody who sprints up a ramp runs and doesn't fall", function()
			for _, slope in { 20, 35 } do
				local seen = jumpingPose("0.05 W:1.1", 1.1, slope)
				T.truthy(seen < 0.35, `{seen} of the jumping pose at {slope} degrees`)
			end
		end)

		-- The top of a jump and the landing: no arm or leg may be somewhere else from one frame to the next.
		T.it("a jump is one movement, on both screens", function()
			for _, who in { "a", "b" } do
				local duel = Duel.new({ ping = 0.08, distance = 200, lock = true })
				local locomotion = duel.stage:module(duel[who].player, "Anim.Locomotion")
				local pose = locomotion.pose
				local before, worst, where = nil, 0, ""
				locomotion.pose = function(state, body, dt, ...)
					local result = pose(state, body, dt, ...)
					if body.Id == duel.a.fighter.Id and dt > 0 then
						for joint, now in result do
							local was = before and before[joint]
							for axis = 1, if was then 3 else 0 do
								-- People further away are only posed every second frame.
								local turned = math.abs((now[axis] - was[axis] + 180) % 360 - 180) * FRAME / dt
								if turned > worst then
									worst, where =
										turned,
										`{joint}, axis {axis}, {math.round(state.AirFor * 60)} frames in the air`
								end
							end
						end
						before = result
					end
					return result
				end
				duel:run(0.4)
				before, worst = nil, 0
				duel.a:script("0.05 Space")
				duel:run(1.1)
				T.truthy(worst <= MOST_DEGREES, `on {who}'s screen {math.round(worst)} degrees in one frame: {where}`)
			end
		end)

		T.it("somebody who jumps is seen to jump", function()
			local seen = jumpingPose("0.05 Space", 0.8)
			T.truthy(seen > 0.8, `only {seen}`)
		end)
	end)
end
