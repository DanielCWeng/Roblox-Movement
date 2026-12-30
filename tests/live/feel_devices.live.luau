--[[
	Gamepad, touch and menus, and bodies nobody holds a controller for (docs/v3/FEEL.md, sections 7 and 9).
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local Vector3 = roblox.Vector3

return function(T: any)
	local function client(duel: any, name: string): any
		return duel.stage:module(duel.a.player, name)
	end

	-- Calls into a client module as if from one of its scripts.
	local function on(duel: any, fn: () -> ())
		duel.a.player.client.scheduler:spawn(fn)
	end

	T.describe("gamepad", function()
		T.it("punches, blocks, dashes and jumps with its own buttons", function()
			local duel = Duel.new({ ping = 0.08, distance = 90 })
			local a = duel.a
			a:script("0.1 ButtonR2, 1 ButtonL2:0.5, 2 ButtonB, 3 ButtonA")
			duel:run(3.4)
			T.eq(a:at("own", 0.2).cast, "M1_1")
			T.eq(a:at("own", 2.1).kind, "DashFront")
			T.truthy(a:at("own", 3.2).at.Y > 5, "no jump")
			T.eq(client(duel, "Control.Input").device(), "Gamepad")
			T.eq(client(duel, "Control.Input").label("M1"), "RT")
			T.eq(duel:problems(), "")
		end)
		T.it("R3 locks on to an enemy, keeps them in view, and lets go", function()
			local duel = Duel.new({ ping = 0.08, distance = 20 })
			local a, b = duel.a, duel.b
			a:script("0.1 look:15, 0.2 ButtonR3, 3 ButtonR3")
			b:script("1 lock:on, 1.2 D:1.2")
			duel:run(2.8)
			local from, to = a.own[#a.own].at, b.seen[#b.seen].at
			local bearing = math.deg(math.atan2(-(to.X - from.X), -(to.Z - from.Z)))
			T.truthy(math.abs(bearing) > 25, `B has hardly moved: {bearing}`)
			T.near(Duel.turn(a.own[#a.own].camera, bearing), 0, 8, "camera")
			T.near(Duel.turn(a.own[#a.own].yaw, bearing), 0, 8, "body")
			T.truthy(client(duel, "Control.LockOn").target(), "not locked on")
			duel:run(0.6)
			T.falsy(client(duel, "Control.LockOn").target(), "still locked on")
			T.falsy(client(duel, "Control.ShiftLock").isOn(), "the lock should be as it was before")
		end)
	end)

	T.describe("touch", function()
		T.it("the drawn buttons do what the keys do, with a wider cone", function()
			local duel = Duel.new({ ping = 0.08, distance = 7 })
			local input = client(duel, "Control.Input")
			duel.a:script("0.1 look:75")
			duel:run(0.3)
			client(duel, "Control.Aim").Device = "Touch"
			on(duel, function()
				input.press("M1", true)
			end)
			duel:run(0.15)
			on(duel, function()
				input.press("M1", false)
			end)
			T.eq(duel.a.own[#duel.a.own].cast, "M1_1")
			T.near(Duel.turn(duel.a.own[#duel.a.own].yaw, 0), 0, 5, "should turn to B")
			duel:run(0.8)
			T.eq(duel.b.fighter.State.hp, 97)
		end)
	end)

	T.describe("a menu", function()
		T.it("lets go of everything, frees the mouse, and gives the lock back", function()
			local duel = Duel.new({ ping = 0.08, distance = 90, lock = true })
			local a, input = duel.a, client(duel, "Control.Input")
			local mouse = a.player.client:service("UserInputService")
			a:script("0.1 W:3, 0.2 F:3")
			duel:run(0.8)
			T.truthy(duel.a.fighter.Guard.blocking, "should block")
			T.eq(tostring(mouse.MouseBehavior), "Enum.MouseBehavior.LockCenter")
			on(duel, function()
				input.hold("Menu", true)
			end)
			duel:run(0.5)
			T.falsy(duel.a.fighter.Guard.blocking, "still blocks")
			T.near(a:covered("own", duel:now() - 0.1, duel:now()), 0, 0.05, "still walks")
			T.eq(tostring(mouse.MouseBehavior), "Enum.MouseBehavior.Default")
			a:script("0 M1, 0.05 Q")
			duel:run(0.3)
			T.eq(a.own[#a.own].cast, nil)
			on(duel, function()
				input.hold("Menu", false)
			end)
			duel:run(0.2)
			T.eq(tostring(mouse.MouseBehavior), "Enum.MouseBehavior.LockCenter")
			T.eq(duel:problems(), "")
		end)
	end)

	T.describe("a dummy", function()
		local function withDummy(ping: number): (any, any)
			local duel = Duel.new({ ping = ping, distance = 90 })
			local fighters = duel.stage:module("server", "Fight.Fighters")
			local dummy
			duel.stage.server.scheduler:spawn(function()
				dummy = fighters.spawn({
					Character = "Gotham",
					Name = "Dummy",
					At = roblox.CFrame.new(0, 0, -5) * roblox.CFrame.Angles(0, math.pi, 0),
				})
			end)
			duel:run(0.5)
			return duel, dummy
		end
		local function press(duel: any, dummy: any, button: string, move: any?)
			local intake = duel.stage:module("server", "Body.InputIntake")
			duel.stage.server.scheduler:spawn(function()
				local look = Vector3.new(0, 0, 1)
				intake.press(dummy, button, true, {
					Look = look,
					Point = dummy.Root.Position + look * 50,
					Move = move or Vector3.zero,
					Locked = false,
					Target = nil,
				})
			end)
		end

		T.it("takes a string, flies, gets up", function()
			for _, ping in { 0, 0.2 } do
				local duel, dummy = withDummy(ping)
				duel.a:script("0.1 M1:2.2")
				local from
				for _ = 1, 4 * 60 do
					duel:run(1 / 60)
					from = from or (dummy.Model:GetAttribute("Downed") and dummy.Root.Position)
				end
				T.eq(dummy.State.hp, 86)
				T.near(from.Z - dummy.Root.Position.Z, Feel.M1.Finishers.Launcher.Launch.Distance, 0.7)
				T.falsy(dummy.Model:GetAttribute("Downed"))
				T.eq(duel:problems(), "")
			end
		end)
		T.it("punches and dashes by the same rules as a player", function()
			local duel, dummy = withDummy(0.08)
			press(duel, dummy, "M1")
			duel:run(0.6)
			T.eq(duel.a.fighter.State.hp, 97)
			local before = dummy.Root.Position
			press(duel, dummy, "Dash", Vector3.new(1, 0, 0))
			duel:run(0.2)
			duel.stage:module("server", "Body.Puppets").steer(dummy, Vector3.zero)
			duel:run(1)
			T.near(math.abs(dummy.Root.Position.X - before.X), Feel.Dash.Side.Distance, 1)
			T.near(dummy.Root.Position.Z, before.Z, 0.5)
		end)
		T.it("walks where it is told", function()
			local duel, dummy = withDummy(0)
			local puppets = duel.stage:module("server", "Body.Puppets")
			puppets.steer(dummy, Vector3.new(-1, 0, 0))
			duel:run(1)
			T.truthy(dummy.Root.Position.X < -15, `only to {dummy.Root.Position.X}`)
			puppets.steer(dummy, Vector3.zero)
			duel:run(0.5)
			T.truthy(dummy.Root.AssemblyLinearVelocity.Magnitude < 0.5)
		end)
	end)
end
