--[[
	The second jump: how high, how soon, where to, when not, and what the server makes of it (docs/v3/FEEL.md, sections 2 and 10).
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local FRAME = 1 / 60
local Air = Feel.Jump.Air
local GRAVITY = 196.2
local FIRST, SECOND = Feel.Jump.Power ^ 2 / 2 / GRAVITY, Air.Power ^ 2 / 2 / GRAVITY
local FAST, SLOW, BAD = { ping = 0 }, { ping = 0.2 }, { ping = 0.2, jitter = 0.04, loss = 0.05 }
local LINES = { { "0 ms", FAST }, { "200 ms", SLOW }, { "200 ms, 40 of jitter, 5 % lost", BAD } }

local function top(side: any, from: number, to: number, list: string?): number
	local best = 0
	for _, one in side[list or "own"] do
		if one.t >= from and one.t <= to then
			best = math.max(best, one.at.Y - 3)
		end
	end
	return best
end

local function count(side: any, kind: string, fighter: any?): number
	local n = 0
	for _, entry in side.messages do
		n += if entry.m.Kind == kind and (not fighter or entry.m.Fighter == fighter.Id) then 1 else 0
	end
	return n
end

return function(T: any)
	local function new(options: any): any
		local o = table.clone(options)
		o.distance = o.distance or 90
		return Duel.new(o)
	end
	local function clean(duel: any)
		T.eq(duel:problems(), "")
		T.eq(count(duel.a, "Correct"), 0, "A was put back")
		T.eq(count(duel.b, "Correct"), 0, "B was put back")
	end
	local function jumps(duel: any): number
		return count(duel.b, "AirJump", duel.a.fighter)
	end

	T.describe("the second jump", function()
		for _, line in LINES do
			T.it(`answers in the same frame, goes up as high as written, once, {line[1]}`, function()
				local duel = new(line[2])
				local a = duel.a
				a:script("0.1 Space, 0.35 Space, 0.6 Space, 0.7 Space")
				duel:run(1.6)
				local before, after = a:at("own", 0.35 - FRAME), a:at("own", 0.35 + 1.5 * FRAME)
				T.truthy(before.velocity.Y < 5, `still rising at {before.velocity.Y}`)
				T.truthy(after.velocity.Y > Air.Power * 0.85, `only {after.velocity.Y} after a frame`)
				-- The viewer adds a third of a stud to every jump.
				T.near(top(a, 0.35, 0.8), before.at.Y - 3 + SECOND, 0.7)
				T.eq(jumps(duel), 1, "what B heard")
				T.near(top(a, 0.35, 1, "seen"), top(a, 0.35, 0.8), 0.8, "what B saw")
				clean(duel)
			end)
		end

		T.it("ends a long fall, at any height, and the landing is a soft one", function()
			for _, line in LINES do
				local duel = new(line[2])
				duel.stage.server.scheduler:spawn(function()
					duel.stage:module("server", "Fight.Fighters").place(duel.a.fighter, roblox.CFrame.new(0, 95, 0))
				end)
				duel:run(line[2].ping + 0.2)
				local falls = duel:now()
				duel.a:script("0.3 Space")
				duel:run(1.6)
				T.truthy(duel.a:at("own", falls + 0.29).velocity.Y < -40, "isn't falling")
				T.truthy(duel.a:at("own", falls + 0.32).velocity.Y > 30, "went on falling")
				T.eq(jumps(duel), 1)
				clean(duel)
			end
		end)

		T.it("turns the flight where the stick points", function()
			local duel = new({ ping = 0.08, lock = true })
			local a = duel.a
			a:script("0.1 W:1.3, 1.2 Space, 1.41 A:0.6, 1.45 Space")
			duel:run(2)
			local before, after = a:at("own", 1.42), a:at("own", 1.5)
			T.near(before.velocity.Z, -Feel.Walk.SprintSpeed, 2)
			T.truthy(after.velocity.X < -Feel.Walk.SprintSpeed * 0.6, `sideways only {after.velocity.X}`)
			local back = new({ ping = 0.08, lock = true })
			back.a:script("0.1 W:1.3, 1.2 Space, 1.41 S:0.6, 1.45 Space")
			back:run(2)
			T.truthy(back.a:at("own", 1.5).velocity.Z > 5, "a jump back doesn't go back")
			clean(duel)
			clean(back)
		end)
	end)

	T.describe("the button", function()
		T.it("held from the first jump on spends nothing, and hops on at the floor", function()
			local duel = new(SLOW)
			duel.a:script("0.1 Space:1.3")
			duel:run(1.7)
			T.eq(jumps(duel), 0)
			T.truthy(top(duel.a, 0, 1.7) < FIRST + 0.7)
			T.truthy(top(duel.a, 0.62, 1.1) > 4, "no hop")
			clean(duel)
		end)
		T.it("pressed just before landing is a jump from the ground, and the second one is still there", function()
			for _, line in LINES do
				local duel = new(line[2])
				-- The first jump lands about 0.46 s after the press.
				duel.a:script(`0.1 Space, {0.1 + 0.46 - 3 * FRAME} Space, 0.8 Space`)
				duel:run(1.7)
				T.truthy(top(duel.a, 0.6, 0.8) > FIRST - 0.6, "the jump from the ground is missing")
				T.eq(jumps(duel), 1, "at 0.8 s")
				T.truthy(top(duel.a, 0.8, 1.2) > FIRST + 2, "no second one after it")
				clean(duel)
			end
		end)
		T.it("tapped on and on never gives a third one, and nobody is put back", function()
			for _, line in LINES do
				local duel = new(line[2])
				local keys = { "0.1 W:7" }
				for i = 1, 34 do
					table.insert(keys, `{0.2 + i * 0.19} Space`)
				end
				duel.a:script(table.concat(keys, ", "))
				duel:run(7)
				T.truthy(top(duel.a, 0, 7) < FIRST + SECOND + 0.9, `as high as {top(duel.a, 0, 7)}`)
				T.truthy(jumps(duel) > 4, `only {jumps(duel)} heard`)
				clean(duel)
			end
		end)
	end)

	T.describe("with the dash", function()
		for name, script in
			{
				["dash first"] = "0.1 Space, 0.25 Q+D, 0.6 Space, 0.8 Space",
				["jump first"] = "0.1 Space, 0.3 Space, 0.42 Q+D, 0.75 Space",
			}
		do
			T.it(`one of each: {name}`, function()
				for _, line in LINES do
					local duel = new(line[2])
					duel.a:script(script)
					duel:run(2)
					local dashed = duel.a:first("own", function(one)
						return one.kind == "DashSide" and one.at.Y > 4
					end)
					T.truthy(dashed, "no dash in the air")
					T.eq(jumps(duel), 1)
					clean(duel)
				end
			end)
		end
	end)

	T.describe("not", function()
		T.it("while blocking", function()
			local duel = new(FAST)
			duel.a:script("0.1 Space, 0.2 F:0.4, 0.32 Space")
			duel:run(1.2)
			T.eq(jumps(duel), 0)
			clean(duel)
		end)
		T.it("while stunned, and a hit in the air doesn't give it back", function()
			local duel = new({ ping = 0.08, distance = 5 })
			duel.b:script("0.1 Space, 0.24 Space, 0.42 Space")
			duel.a:script("0.16 M1")
			duel:run(1.2)
			T.eq(count(duel.a, "AirJump", duel.b.fighter), 1)
			clean(duel)
			local other = new({ ping = 0.08, distance = 5 })
			other.a:script("0.1 M1")
			other.b:script("0.12 Space, 0.4 Space, 0.45 Space")
			other:run(1)
			T.eq(other.b.fighter.State.hp, 97, "the punch should land")
			T.eq(count(other.a, "AirJump", other.b.fighter), 0, "out of a stun")
			clean(other)
		end)
	end)

	T.describe("with the punches", function()
		T.it("the recovery of a light one may be left with it", function()
			local light = new(SLOW)
			light.a:script("0.1 Space, 0.12 M1, 0.45 Space")
			light:run(1.4)
			T.eq(jumps(light), 1)
			clean(light)
		end)
		T.it("the slam reaches the floor from as high as both jumps go, and has to be waited out", function()
			for _, line in LINES do
				local o = table.clone(line[2])
				o.distance = 4.5
				local duel = new(o)
				local a, b = duel.a, duel.b
				a:script("0.1 M1:1.0, 1.16 Space, 1.38 Space, 1.66 M1, 1.95 Space")
				duel:run(2.6)
				T.truthy(b.fighter.State.hp <= 100 - 3 - 3 - 4 - 4, `the slam missed: {b.fighter.State.hp} left`)
				T.eq(jumps(duel), 1)
				T.eq(count(a, "Correct"), 0, "A was put back")
			end
		end)
	end)

	T.it("whoever jumps a third time all the same is put back", function()
		for _, line in LINES do
			local duel = new(line[2])
			local a = duel.a
			local own = a.modules.Own
			a:script("0.1 Space, 0.32 Space, 0.54 Space, 0.76 Space")
			for _ = 1, 100 do
				duel:run(FRAME)
				own.AirJumps = 0 -- a client that doesn't count
			end
			duel:run(1)
			T.truthy(count(a, "Correct") >= 1, `nobody noticed, {line[1]}`)
			T.eq(jumps(duel), 1, `shown, {line[1]}`)
		end
	end)
end
