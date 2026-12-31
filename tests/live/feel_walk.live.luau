--[[
	The feet, jumps, dashes in the air, vaults and what the server thinks of them (docs/v3/FEEL.md, sections 2, 3, 10 and 12).
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local FRAME = 1 / 60

return function(T: any)
	local function speed(side: any, t: number): number
		return side:covered("own", t - 3 * FRAME, t) / (3 * FRAME)
	end

	local function top(side: any, from: number, to: number): number
		local best = 0
		for _, one in side.own do
			if one.t >= from and one.t <= to then
				best = math.max(best, one.at.Y)
			end
		end
		return best
	end

	local function corrections(side: any): number
		local count = 0
		for _, entry in side.messages do
			count += if entry.m.Kind == "Correct" then 1 else 0
		end
		return count
	end

	T.describe("the feet", function()
		for _, ping in { 0, 0.2 } do
			T.it(`start, sprint and stop as fast as written, {ping * 1000} ms`, function()
				local duel = Duel.new({ ping = ping, distance = 90, lock = true })
				local a = duel.a
				a:script("0.1 W:1.2")
				duel:run(2)
				local moved
				for _, one in a.own do
					moved = moved or (one.at.Z < -1e-3 and one.t)
				end
				T.truthy(moved - 0.1 <= 2 * FRAME, `first step after {moved - 0.1} s`)
				T.near(speed(a, 0.32), Feel.Walk.Speed, 1)
				T.near(speed(a, 0.8), Feel.Walk.SprintSpeed, 1)
				T.near(speed(a, 1.65), 0, 0.5)
				T.eq(corrections(a), 0)
				T.near(a.seen[#a.seen].at.Z, a.own[#a.own].at.Z, 0.1, "seen by B")
				T.eq(duel:problems(), "")
			end)
		end

		T.it("a punch slows them down and gives the sprint back", function()
			local duel = Duel.new({ ping = 0.08, distance = 90, lock = true })
			local a = duel.a
			a:script("0.1 W:3, 1 M1")
			duel:run(3)
			T.near(speed(a, 0.95), Feel.Walk.SprintSpeed, 1)
			T.near(speed(a, 1.36), Feel.Walk.Speed * Feel.SpeedDuring.M1, 2, "in the punch")
			T.near(speed(a, 2.6), Feel.Walk.SprintSpeed, 1, "afterwards")
		end)

		T.it("fighters don't walk through each other for long, and never get stuck", function()
			local duel = Duel.new({ ping = 0.08, distance = 8, lock = true })
			duel.a:script("0.1 W:1.5")
			duel:run(1.7)
			T.truthy(duel.a.own[#duel.a.own].at.Z < -12, "A is stuck")
		end)
	end)

	T.describe("jumping", function()
		T.it("is as high as written, answers at once and can be held", function()
			local duel = Duel.new({ ping = 0.2, distance = 90 })
			local a = duel.a
			a:script("0.1 Space, 1 Space:1")
			duel:run(2.2)
			-- The viewer steps 60 times per second and adds a third of a stud to every jump; Roblox steps more finely.
			T.near(top(a, 0, 0.9) - 3, 4.9, 0.5)
			T.truthy(a:at("own", 0.1 + 3 * FRAME).at.Y > 3.3, "late")
			-- Held: jumps again on landing.
			T.truthy(top(a, 1.75, 2.0) > 4, "didn't jump again")
			T.eq(corrections(a), 0)
		end)
		T.it("a press just before landing counts", function()
			local duel = Duel.new({ distance = 90 })
			local a = duel.a
			a:script(`0.1 Space, {0.1 + 0.45 - 5 * FRAME} Space`)
			duel:run(1)
			T.truthy(top(a, 0.65, 0.9) > 6, "no second jump")
		end)
		T.it("keeps the speed of a sprint", function()
			local duel = Duel.new({ distance = 90, lock = true })
			local a = duel.a
			a:script("0.1 W:1.6, 1 Space")
			duel:run(1.4)
			T.near(speed(a, 1.3), Feel.Walk.SprintSpeed, 1.5)
			T.truthy(a:at("own", 1.3).at.Y > 4, "not in the air")
		end)
		T.it("allows one dash", function()
			for _, ping in { 0, 0.2 } do
				local duel = Duel.new({ ping = ping, distance = 90 })
				local a = duel.a
				a:script("0.1 Space, 0.25 Q+D, 0.42 Q+W")
				duel:run(1.4)
				T.truthy(a:at("own", 0.4).kind == "DashSide", "no dash in the air")
				local kinds = {}
				for _, one in a.own do
					if one.kind and one.at.Y > 4 then
						kinds[one.kind] = true
					end
				end
				T.falsy(kinds.DashFront, "a second dash in the same jump")
				T.eq(corrections(a), 0)
				T.eq(duel:problems(), "")
			end
		end)
	end)

	T.describe("obstacles", function()
		local function run(height: number): any
			local duel = Duel.new({ ping = 0.08, distance = 200, lock = true })
			for _, machine in { duel.stage.server, duel.a.player.client } do
				local block = machine.globals.Instance.new("Part")
				block.Name = "Ledge"
				block.Anchored = true
				block.Size = roblox.Vector3.new(20, height, 4)
				block.CFrame = roblox.CFrame.new(0, height / 2, -30)
				block.Parent = machine:service("Workspace")
			end
			duel.a:script("0.1 W:2.4")
			duel:run(2.6)
			T.eq(duel:problems(), "")
			T.eq(corrections(duel.a), 0)
			return duel.a
		end
		T.it("a sprint goes over a low one", function()
			local a = run(4)
			T.truthy(a.own[#a.own].at.Z < -34, "stopped")
		end)
		T.it("pulls itself up a higher one", function()
			local a = run(8)
			T.truthy(top(a, 0, 2.6) > 10.5, `only {top(a, 0, 2.6)}`)
		end)
		T.it("and stops at a wall", function()
			local a = run(14)
			T.truthy(a.own[#a.own].at.Z > -28.5, "through the wall")
			T.truthy(top(a, 0, 2.6) < 5, "up the wall")
		end)
	end)

	T.describe("what the place makes of them", function()
		-- Plays while A is moved about, on which screens?
		local function acted(duel: any, script: string, seconds: number): (boolean, boolean)
			local own, other = false, false
			duel.a:script(script)
			for _ = 1, math.ceil(seconds / FRAME) do
				duel:run(FRAME)
				for _, side in { duel.a, duel.b } do
					local playing = duel.stage
						:module(side.player, "Anim.Animator")
						.isPlaying(side.modules.Bodies.get(duel.a.fighter.Id), "Action")
					own, other = own or (playing and side == duel.a), other or (playing and side == duel.b)
				end
			end
			T.eq(duel:problems(), "")
			return own, other
		end
		local function onTower(): any
			local duel = Duel.new({ ping = 0.08, distance = 60, lock = true })
			for _, machine in { duel.stage.server, duel.a.player.client, duel.b.player.client } do
				local block = machine.globals.Instance.new("Part")
				block.Anchored = true
				block.Size = roblox.Vector3.new(20, 20, 20)
				block.CFrame = roblox.CFrame.new(0, 10, 0)
				block.Parent = machine:service("Workspace")
			end
			duel.stage.server.scheduler:spawn(function()
				duel.stage:module("server", "Fight.Fighters").place(duel.a.fighter, roblox.CFrame.new(0, 20, -6))
			end)
			duel:run(0.5)
			return duel
		end
		T.it("a high landing on the run is a roll, for everybody to see, and costs no speed", function()
			local duel = onTower()
			local own, other = acted(duel, "0.1 W:2", 1.6)
			T.truthy(own, "no roll on the own screen")
			T.truthy(other, "no roll on the other one")
			T.truthy(speed(duel.a, duel:now()) > Feel.Walk.Speed, "stopped by the landing")
		end)
		T.it("and standing it takes a moment", function()
			local duel = onTower()
			duel.a:script("0.1 W:0.45")
			duel:run(1.5)
			duel.a:script("0 W:1")
			local before = duel.a:at("own", duel:now()).at
			local down
			for _, one in duel.a.own do
				down = down or (one.at.Y < 3.1 and one.t > 0.6 and one.t)
			end
			T.truthy(down, `still at {before}`)
			T.near(duel.a:covered("own", down + 2 * FRAME, down + 9 * FRAME), 0, 0.4, "studs while crouching")
		end)
		T.it("a hop and a climb are drawn on both screens", function()
			for _, height in { 4, 8 } do
				local duel = Duel.new({ ping = 0.08, distance = 200, lock = true })
				for _, machine in { duel.stage.server, duel.a.player.client, duel.b.player.client } do
					local block = machine.globals.Instance.new("Part")
					block.Anchored = true
					block.Size = roblox.Vector3.new(20, height, 4)
					block.CFrame = roblox.CFrame.new(0, height / 2, -20)
					block.Parent = machine:service("Workspace")
				end
				local own, other = acted(duel, "0.1 W:1.6", 1.8)
				T.truthy(own, `nothing on the own screen at {height}`)
				T.truthy(other, `nothing on the other screen at {height}`)
			end
		end)
	end)

	T.describe("a body that really cheats", function()
		local Parts = require("../../tools/viewer/lib/Parts")

		-- A client that writes its own place in every frame, whatever the server says.
		local function insists(seconds: number, place: (t: number) -> any): any
			local duel = Duel.new({ ping = 0.08, distance = 200 })
			local a = duel.a
			duel:run(0.5)
			a.player:stand(roblox.Vector3.new(0, 3, 0))
			local root = a.player:root()
			for i = 1, math.round(seconds / FRAME / 2) do
				Parts.move(root, place(i * 2 * FRAME))
				root.AssemblyLinearVelocity = roblox.Vector3.zero
				duel:run(2 * FRAME)
			end
			return a
		end

		T.it("is put back", function()
			local duel = Duel.new({ ping = 0.08, distance = 200 })
			local a = duel.a
			duel:run(0.5)
			a.player:stand(roblox.Vector3.new(0, 3, 0))
			Parts.move(a.player:root(), roblox.CFrame.new(0, 3, 150))
			duel:run(1.5)
			T.truthy(corrections(a) > 0, "nobody noticed")
			T.truthy(math.abs(a.own[#a.own].at.Z) < 40, "still there")
		end)

		T.it("and again, if it doesn't listen", function()
			local a = insists(3, function()
				return roblox.CFrame.new(0, 3, 150)
			end)
			T.truthy(corrections(a) >= 3, `put back only {corrections(a)} times`)
		end)

		T.it("can't stay in the air", function()
			local a = insists(5.5, function(t)
				return roblox.CFrame.new(math.sin(t) * 8, 8, 0)
			end)
			T.truthy(corrections(a) >= 1, "it flies about and nobody minds")
		end)
	end)
end
