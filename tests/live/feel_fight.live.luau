--[[
	Punches, knockback, blocks, parries, dodges and getting up on two machines (docs/v3/FEEL.md, sections 4, 5, 6, 10 and 12).
	A punches, B is punched. Times in the scripts are seconds; contact times are looked up in what the machines heard.
]]

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local FRAME = 1 / 60
local FIRST = Feel.M1.Hits[1]
local STRING = "0.1 M1:2.2"

local function hits(side: any, outcome: string?): { any }
	local list = {}
	for _, entry in side.messages do
		if entry.m.Kind == "Hit" and (not outcome or entry.m.Outcome == outcome) then
			table.insert(list, entry)
		end
	end
	return list
end

local function movesOf(list: { any }): string
	local names = {}
	for _, entry in list do
		table.insert(names, entry.m.Move)
	end
	return table.concat(names, " ")
end

local function apart(a: any, b: any): number
	return math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2)
end

local function quiet(T: any, duel: any)
	T.eq(duel:problems(), "")
	for _, side in { duel.a, duel.b } do
		for _, entry in side.messages do
			T.truthy(entry.m.Kind ~= "Correct", `{side.name} was put back at {entry.t}`)
		end
	end
end

local function theString(T: any, ping: number, lock: boolean)
	T.describe(`the string at {ping * 1000} ms, lock {if lock then "on" else "off"}`, function()
		local duel = Duel.new({ ping = ping, lock = lock, distance = 5 })
		local a, b = duel.a, duel.b
		local flashes = {}
		duel.stage:module(a.player, "Control.Predict").Expected = function(_, move)
			table.insert(flashes, { t = duel:now(), move = move })
		end
		a:script(STRING)
		duel:run(4.2)

		T.it("lands all four", function()
			T.eq(movesOf(hits(a, "Hit")), "M1_1 M1_2 M1_3 M1_4")
			T.eq(b.fighter.State.hp, 100 - 14)
		end)
		T.it("shows the own hit 11 frames after the press, whatever the ping", function()
			T.truthy(flashes[1], "no expected hit")
			T.near((flashes[1].t - 0.1) / FRAME, FIRST.Startup, 2)
			T.eq(#flashes, 4)
		end)
		T.it("throws B to the same place on all three machines", function()
			local own, server, seen = b.own[#b.own].at, b.server[#b.server].at, b.seen[#b.seen].at
			T.truthy(apart(own, server) < 1, `own {own}, server {server}`)
			T.truthy(apart(seen, server) < 1, `seen {seen}, server {server}`)
			local thrown = hits(b)[4].t
			local from = b:at("own", thrown).at
			T.near(apart(from, own), Feel.M1.Finishers.Launcher.Launch.Distance, 1.5)
		end)
		T.it("shows A a smooth flight", function()
			local thrown = hits(a)[4].t + Feel.M1.Hits[4].Stop * FRAME
			local old
			for _, step in b:speeds("seen", thrown + 3 * FRAME, thrown + 0.3) do
				if old then
					-- A quarter of a stud, once: that is when the late body starts to move under the picture.
					T.truthy(math.abs(step.speed - old) * FRAME <= 0.35, `{step.t}: from {old} to {step.speed}`)
				end
				old = step.speed
			end
		end)
		T.it("moves nobody by force and breaks nothing", function()
			quiet(T, duel)
		end)
	end)
end

-- One punch at 0.3 s; B does something `early` seconds before it touches them on their own screen.
local function defended(ping: number, action: string, early: number): any
	local contact = 0.3 + ping / 2 + FIRST.Startup * FRAME + ping / 2
	local duel = Duel.new({ ping = ping, distance = 5 })
	duel.a:script("0.3 M1")
	duel.b:script(`{contact - early} {action}`)
	duel:run(2.6) -- a parry may be shown in a cut of its own (Fight/Cuts, Answer): its message comes after that
	return duel
end

return function(T: any)
	T.describe("punches", function()
		for _, ping in { 0, 0.08, 0.2 } do
			for _, lock in { false, true } do
				theString(T, ping, lock)
			end
		end

		T.it("at 200 ms and 40 ms of jitter, hits 2 to 4 can't be blocked or dodged", function()
			for _, button in { "F:2.5", "Q+D" } do
				local duel = Duel.new({ ping = 0.2, jitter = 0.04, distance = 5 })
				duel.a:script(STRING)
				-- From the first hit on, over and over, as people do.
				local script = {}
				for i = 0, if button == "Q+D" then 20 else 0 do
					table.insert(script, `{0.55 + i * 0.08} {button}`)
				end
				duel.b:script(table.concat(script, ", "))
				duel:run(3.2)
				local got = movesOf(hits(duel.a, "Hit"))
				T.eq(got, "M1_1 M1_2 M1_3 M1_4", button)
				quiet(T, duel)
			end
		end)
	end)

	T.describe("defence", function()
		for _, ping in { 0, 0.08, 0.2 } do
			local name = `{ping * 1000} ms`
			T.it(`a parry pressed 4 frames before contact on the own screen works, {name}`, function()
				local duel = defended(ping, "F:0.3", 4 * FRAME)
				T.eq(#hits(duel.b, "Parried"), 1)
				T.eq(duel.b.fighter.State.hp, 100)
				T.truthy(duel.a.fighter.State.stunKind == "Parried", "A isn't staggered")
				quiet(T, duel)
			end)
			T.it(`a press long before is a block, {name}`, function()
				local duel = defended(ping, "F:0.6", 14 * FRAME)
				T.eq(#hits(duel.b, "Blocked"), 1)
				T.eq(#hits(duel.b, "Parried"), 0)
				quiet(T, duel)
			end)
			T.it(`a press too late is a hit, {name}`, function()
				local duel = defended(ping, "F:0.3", -8 * FRAME)
				T.eq(#hits(duel.b, "Hit"), 1)
				T.eq(#hits(duel.b, "Parried"), 0)
				T.eq(duel.b.fighter.State.hp, 97)
			end)
			T.it(`a side dash 5 frames before contact dodges and slows both, {name}`, function()
				local duel = defended(ping, "Q+D", 5 * FRAME)
				local dodged = hits(duel.b, "Dodged")
				T.eq(#dodged, 1)
				T.truthy(dodged[1].m.Perfect, "not perfect")
				T.eq(duel.b.fighter.State.hp, 100)
				T.near(apart(duel.b.own[1].at, duel.b.own[#duel.b.own].at), Feel.Dash.Side.Distance, 1.2)
				T.truthy(apart(duel.b.seen[#duel.b.seen].at, duel.b.own[#duel.b.own].at) < 0.5, "A sees B elsewhere")
				quiet(T, duel)
			end)
		end

		T.it("a string into a held block costs nothing and gives B the first turn", function()
			local duel = Duel.new({ ping = 0.08, distance = 5 })
			duel.a:script("0.3 M1")
			duel.b:script("0.1 F:0.6, 0.72 M1")
			duel:run(1.6)
			T.eq(#hits(duel.a, "Blocked"), 1)
			T.eq(duel.b.fighter.State.hp, 100)
			T.eq(duel.a.fighter.State.hp, 97, "A should be hit while still recovering")
		end)
	end)

	T.describe("on the floor", function()
		for _, ping in { 0, 0.08, 0.2 } do
			T.it(`the clock escape gets B up at once, {ping * 1000} ms`, function()
				local duel = Duel.new({ ping = ping, distance = 5 })
				duel.a:script(STRING)
				duel:run(2.0 + ping)
				local thrown = hits(duel.b)[4]
				T.truthy(thrown, "no fourth hit")
				duel.b:script("0.35 Q+D")
				duel:run(1.6)
				local dashed
				for _, one in duel.b.own do
					dashed = dashed or (one.kind == "DashSide" and one.t)
				end
				T.truthy(dashed, "no dash")
				T.falsy(duel.b.fighter.State.dead)
				T.truthy(duel.b.fighter.Clock.time < Feel.Clock.StartSeconds - 3, "it cost nothing")
				T.falsy(duel.b.modules.Own.isDown(), "still down on the own screen")
				T.truthy(apart(duel.b.seen[#duel.b.seen].at, duel.b.own[#duel.b.own].at) < 0.6, "A sees B elsewhere")
				quiet(T, duel)
			end)
		end

		T.it("without an escape B stands up by itself and can act", function()
			local duel = Duel.new({ ping = 0.08, distance = 5 })
			duel.a:script(STRING)
			duel:run(3.6)
			duel.b:script("0.1 M1")
			duel:run(0.4)
			T.eq(duel.b:at("own", duel:now()).cast, "M1_1")
			T.falsy(duel.b.modules.Overlay.isLimp(duel.b.modules.Bodies.mine()), "still limp")
		end)
	end)

	T.describe("the fourth hit", function()
		T.it("becomes the uppercut while jump is held, and A rises too", function()
			for _, ping in { 0, 0.2 } do
				local duel = Duel.new({ ping = ping, distance = 5 })
				duel.a:script("0.1 M1:2.2, 1.15 Space:1")
				duel:run(3.4)
				local list = hits(duel.a, "Hit")
				T.eq(list[4] and list[4].m.Move, "M1_Uppercut")
				local top, topA = 0, 0
				for _, one in duel.b.own do
					top = math.max(top, one.at.Y)
				end
				for _, one in duel.a.own do
					topA = math.max(topA, one.at.Y)
				end
				T.near(top - 3, Feel.M1.Finishers.Uppercut.Launch.Height, 1.5, "B's height")
				T.near(topA - 3, Feel.M1.Finishers.Uppercut.Rise, 2, "A's height")
				quiet(T, duel)
			end
		end)
	end)
end
