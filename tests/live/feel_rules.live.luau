--[[
	The rest of the rules between two people: the front dash strike, the chase, cancels, the downslam, the Simul burst, the input
	buffer, being held and being placed (docs/v3/FEEL.md, sections 3, 4, 5, 9 and 10).
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local FRAME = 1 / 60
local Vector3 = roblox.Vector3

local function count(side: any, test: (any) -> boolean): number
	local n = 0
	for _, entry in side.messages do
		n += if test(entry.m) then 1 else 0
	end
	return n
end

local function outcome(side: any, move: string): string?
	for _, entry in side.messages do
		if entry.m.Kind == "Hit" and entry.m.Move == move then
			return entry.m.Outcome
		end
	end
	return nil
end

-- When the own body was first and last in that move or motion.
local function during(side: any, field: string, name: string): (number?, number?)
	local first, last
	for _, one in side.own do
		if one[field] == name then
			first = first or one.t
			last = one.t
		end
	end
	return first, last
end

return function(T: any)
	local function clean(duel: any)
		T.eq(duel:problems(), "")
		for _, side in { duel.a, duel.b } do
			T.eq(
				count(side, function(m)
					return m.Kind == "Correct"
				end),
				0,
				`{side.name} was put back`
			)
		end
	end

	T.describe("the front dash", function()
		for _, ping in { 0, 0.08, 0.2 } do
			T.it(`stops in front of them and strikes, {ping * 1000} ms`, function()
				local duel = Duel.new({ ping = ping, distance = 18 })
				duel.a:script("0.1 Q")
				duel:run(1.5)
				T.eq(outcome(duel.a, "DashStrike"), "Hit")
				T.eq(duel.b.fighter.State.hp, 100 - Feel.Dash.Front.Strike.Damage)
				local gap = math.abs(duel.a.own[#duel.a.own].at.Z - duel.b.own[#duel.b.own].at.Z)
				T.near(gap, Feel.Dash.Front.StopShort, 0.3)
				for _, one in duel.a.seen do
					T.truthy(
						one.at.Z > -18 + Feel.Dash.Front.StopShort - 0.4,
						`inside B on their own screen at {one.t}`
					)
				end
				clean(duel)
			end)
			T.it(`leaves A open when it is blocked, {ping * 1000} ms`, function()
				local duel = Duel.new({ ping = ping, distance = 18 })
				duel.b:script("0 F:1.2")
				duel.a:script("0.2 Q+W")
				duel:run(1.5)
				T.eq(outcome(duel.a, "DashStrike"), "Blocked")
				T.eq(duel.b.fighter.State.hp, 100)
				clean(duel)
			end)
		end
		T.it("into nothing covers its whole way and ends in a longer recovery", function()
			local duel = Duel.new({ ping = 0.08, distance = 90 })
			duel.a:script("0.1 Q")
			duel:run(1.5)
			local first, last = during(duel.a, "cast", "DashStrike")
			T.truthy(first, "no strike")
			local whiff = Feel.Dash.Front.Strike.Active + Feel.Dash.Front.Strike.WhiffRecovery
			T.near((last - first) / FRAME, whiff, 2)
			clean(duel)
		end)
	end)

	T.it("a runner is chased while the front dash isn't ready", function()
		for _, ping in { 0, 0.2 } do
			local duel = Duel.new({ ping = ping, distance = 12 })
			duel.b:script("0.1 look:0, 0.2 W:2.5")
			-- The strike of the first dash holds the runner until 1.4; with a slow line they are seen to run half a second later.
			duel.a:script("0.1 lock:on, 0.2 Q+W, 0.2 W:2.5, 1.9 Q+W")
			duel:run(2.6)
			T.truthy(during(duel.a, "kind", "DashChase"), `no chase at {ping} s`)
			clean(duel)
		end
	end)

	T.describe("cancels", function()
		T.it("a side dash cancels the first frames of a punch, not the later ones", function()
			for _, ping in { 0, 0.2 } do
				local early = Duel.new({ ping = ping, distance = 5 })
				early.a:script(`0.1 M1, {0.1 + 4 * FRAME} Q+D`)
				early:run(1)
				T.truthy((during(early.a, "kind", "DashSide") or 9) < 0.1 + 7 * FRAME, "no cancel")
				T.eq(early.b.fighter.State.hp, 100, "the punch still landed")
				clean(early)
				local late = Duel.new({ ping = ping, distance = 5 })
				late.a:script(`0.1 M1, {0.1 + 9 * FRAME} Q+D`)
				late:run(1)
				T.eq(late.b.fighter.State.hp, 97, "the punch should land")
				clean(late)
			end
		end)
	end)

	T.describe("the downslam", function()
		T.it("comes after a jump, goes through a block and reaches the floor", function()
			for _, ping in { 0, 0.2 } do
				local duel = Duel.new({ ping = ping, distance = 5 })
				-- Out of the third punch into a jump, and the fourth on the way down.
				duel.a:script("0.1 M1:1.5, 1.68 Space, 1.92 M1")
				duel.b:script("0 F:2.5")
				duel:run(2.6)
				T.eq(outcome(duel.a, "M1_Downslam"), "GuardBreak", `at {ping} s`)
				T.near(duel.a.own[#duel.a.own].at.Y, 3, 0.2)
				clean(duel)
			end
		end)
		T.it("drives people onto the floor, not into it", function()
			for _, ping in { 0, 0.2 } do
				local duel = Duel.new({ ping = ping, distance = 5 })
				duel.a:script("0.1 M1:1.35, 1.32 Space, 1.66 M1")
				duel:run(3.6)
				T.eq(outcome(duel.a, "M1_Downslam"), "Hit", `at {ping} s`)
				for _, one in duel.b.own do
					T.truthy(one.at.Y > 2.9, `B is {3 - one.at.Y} studs in the floor at {one.t}`)
				end
				clean(duel)
			end
		end)
	end)

	T.it("a full guard breaks", function()
		local duel = Duel.new({ ping = 0.08, distance = 5 })
		duel.b.fighter.Guard.meter = 95
		duel.b.fighter.Guard.meterUpdatedAt = duel.b.fighter.Guard.meterUpdatedAt + 1000
		duel.b:script("0 F:1.5")
		duel.a:script("0.3 M1")
		duel:run(0.9)
		T.eq(outcome(duel.a, "M1_1"), "GuardBreak")
		T.eq(duel.b.fighter.State.stunKind, "GuardBreak")
		T.falsy(duel.b.modules.Predict.isBlocking(), "the arms are still up on the own screen")
	end)

	T.it("two enemies at once open the Simul burst, which gets you out of a stun", function()
		local duel = Duel.new({ ping = 0.08, distance = 5 })
		local fighters = duel.stage:module("server", "Fight.Fighters")
		local intake = duel.stage:module("server", "Body.InputIntake")
		-- B is new here and hasn't said yet whether they want the lesson: nobody without a player may hit them till then.
		duel.stage:module("server", "Modes.Town").Forbids.Offer = nil
		local third
		duel.stage.server.scheduler:spawn(function()
			third = fighters.spawn({
				Character = "Gotham",
				Name = "Third",
				At = roblox.CFrame.new(0, 0, -12.5) * roblox.CFrame.Angles(0, math.pi, 0),
			})
		end)
		duel:run(0.3)
		duel.a:script("0.05 M1")
		duel.stage.server.scheduler:spawn(function()
			intake.press(third, "M1", true, {
				Look = Vector3.new(0, 0, 1),
				Point = duel.b.fighter.Root.Position,
				Move = Vector3.zero,
				Locked = false,
				Target = duel.b.fighter,
			})
		end)
		duel:run(0.5)
		T.truthy(duel.b.fighter.State.hp <= 94, `B has {duel.b.fighter.State.hp}`)
		local hurt = duel.b.fighter.State.hp
		duel.b:script("0 Q+D")
		duel:run(1.2)
		T.truthy(during(duel.b, "kind", "DashSide"), "no burst")
		T.truthy(duel.b.fighter.State.hp > hurt, "no health back")
		T.truthy(third.Root.Position.Z < -16, `the others aren't pushed away: {third.Root.Position}`)
		T.eq(duel:problems(), "")
	end)

	T.describe("the buffer", function()
		T.it("keeps a press through the end of a stun", function()
			for _, ping in { 0, 0.2 } do
				local duel = Duel.new({ ping = ping, distance = 5 })
				duel.a:script("0.1 M1")
				duel:run(0.3 + ping)
				local free
				duel.b:script(`{0.3 + FRAME * (Feel.M1.Hits[1].Stun - 20)} M1`)
				duel:run(1.3)
				for _, one in duel.b.own do
					free = free or (one.cast == "M1_1" and one.t)
				end
				T.truthy(free, `forgotten at {ping} s`)
				T.eq(duel.a.fighter.State.hp, 97, "B's punch should land")
				clean(duel)
			end
		end)
		T.it("keeps a dash through the end of a punch", function()
			local duel = Duel.new({ ping = 0.08, distance = 90 })
			duel.a:script(`0.1 M1, {0.1 + 16 * FRAME} Q+D`)
			duel:run(1)
			local at = during(duel.a, "kind", "DashSide")
			T.near(((at or 0) - 0.1) / FRAME, 25, 2)
			clean(duel)
		end)
	end)

	T.describe("what the server does to a body", function()
		T.it("held: it stays where it is, whatever is pressed", function()
			local duel = Duel.new({ ping = 0.08, distance = 90 })
			local tell = duel.stage:module("server", "Fight.Tell")
			local function hold(by: number?)
				duel.stage.server.scheduler:spawn(function()
					tell.body(duel.a.fighter, { Kind = "Held", By = by })
				end)
			end
			hold(duel.b.fighter.Id)
			duel.a:script("0.2 W:0.8, 0.4 Q+D, 0.6 M1")
			duel:run(1)
			T.near(duel.a:covered("own", 0.15, 1), 0, 0.1)
			hold(nil)
			duel.a:script("0.1 W:0.5")
			duel:run(0.6)
			T.truthy(duel.a:covered("own", 1, 1.6) > 4, "still held")
		end)
		T.it("placed: it stands there, and the camera looks where it looks", function()
			for _, lock in { true, false } do
				local duel = Duel.new({ ping = 0.08, distance = 90, lock = lock })
				local fighters = duel.stage:module("server", "Fight.Fighters")
				duel.stage.server.scheduler:spawn(function()
					fighters.place(
						duel.a.fighter,
						roblox.CFrame.new(40, 3, 10) * roblox.CFrame.Angles(0, math.rad(70), 0)
					)
				end)
				duel:run(0.6)
				local own = duel.a.own[#duel.a.own]
				T.near(own.at.X, 40, 0.3)
				T.near(own.at.Z, 10, 0.3)
				T.near(Duel.turn(own.yaw, 70), 0, 5, "body")
				T.near(Duel.turn(own.camera, 70), 0, 5, "camera")
				clean(duel)
			end
		end)
	end)
end
