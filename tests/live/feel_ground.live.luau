--[[
	Stairs, ramps and edges: feet and dashes stay on the floor (docs/v3/FEEL.md, sections 2 and 3).
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local FRAME = 1 / 60
local FEET = 3 -- the root of a standing fighter is this high
local HIGH = 10
local Vector3, CFrame = roblox.Vector3, roblox.CFrame

return function(T: any)
	local function block(duel: any, size: any, cframe: any)
		for _, machine in { duel.stage.server, duel.a.player.client, duel.b.player.client } do
			local part = machine.globals.Instance.new("Part")
			part.Anchored = true
			part.Size = size
			part.CFrame = cframe
			part.Parent = machine:service("Workspace")
		end
	end

	-- Ten steps of one stud from z on, up or down.
	local function stairs(duel: any, z: number, down: boolean): number
		for i = 1, HIGH do
			local height = if down then HIGH - i + 1 else i
			block(duel, Vector3.new(20, height, 1.5), CFrame.new(0, height / 2, z - (i - 0.5) * 1.5))
		end
		return z - HIGH * 1.5
	end

	local function ramp(degrees: number): (any, number, boolean) -> number
		return function(duel, z, down)
			local length = HIGH / math.sin(math.rad(degrees))
			local flat = length * math.cos(math.rad(degrees))
			local slope = CFrame.new(0, HIGH / 2, z - flat / 2)
				* CFrame.Angles(math.rad(if down then -degrees else degrees), 0, 0)
			block(duel, Vector3.new(20, 1, length), slope * CFrame.new(0, -0.5, 0))
			return z - flat
		end
	end

	local WAYS = {
		{ Name = "stairs", Build = stairs },
		{ Name = "a ramp of 20 degrees", Build = ramp(20) },
		{ Name = "a ramp of 40 degrees", Build = ramp(40) },
	}

	-- A goes up or down it. Gives back the fight and how far the feet were ever off the floor.
	local function along(
		build: (any, number, boolean) -> number,
		down: boolean,
		script: string,
		seconds: number
	): (any, number)
		local duel = Duel.new({ ping = 0.08, distance = 200, lock = true })
		if down then
			block(duel, Vector3.new(20, HIGH, 14), CFrame.new(0, HIGH / 2, -1))
			build(duel, -8, true)
			duel.stage.server.scheduler:spawn(function()
				duel.stage:module("server", "Fight.Fighters").place(duel.a.fighter, CFrame.new(0, HIGH, 0))
			end)
		else
			local ends = build(duel, -8, false)
			block(duel, Vector3.new(20, HIGH, 60), CFrame.new(0, HIGH / 2, ends - 30))
		end
		duel:run(0.4)
		local ground = duel.stage:module("server", "Body.Ground")
		local start = duel:now()
		local most = 0
		duel.a:script(script)
		for _ = 1, math.ceil(seconds / FRAME) do
			duel:run(FRAME)
			local at = duel.a.own[#duel.a.own].at
			local floor = ground.under(at, 60)
			most = math.max(most, at.Y - FEET - floor.Y)
			T.falsy(duel.a.modules.Movement.isAirborne(), `in the air at {at}`)
			T.truthy(duel.a.modules.Motion.kind() ~= "Vault", `climbs instead of walking at {at}`)
		end
		T.eq(duel:problems(), "")
		duel.start = start
		return duel, most
	end

	for _, way in WAYS do
		for _, down in { false, true } do
			local name = `{if down then "down" else "up"} {way.Name}`
			T.it(`a sprint {name} stays on the ground and keeps its speed`, function()
				local duel, most = along(way.Build, down, "0.05 W:1.6", 1.6)
				T.truthy(most <= Feel.Walk.StepDown, `{most} studs over the floor`)
				T.near(duel.a:covered("own", duel.start + 0.8, duel.start + 1.5) / 0.7, Feel.Walk.SprintSpeed, 2.5)
			end)
			T.it(`a front dash {name} goes as far as on the flat, and isn't a leap`, function()
				local duel, most = along(way.Build, down, "0.05 Q+W", 0.7)
				T.truthy(most <= 1.4, `{most} studs over the floor`)
				T.near(duel.a:covered("own", duel.start, duel:now()), Feel.Dash.Front.Distance + 0.5, 1)
			end)
		end
	end

	T.it("over a real edge a dash flies on and then falls", function()
		local duel = Duel.new({ ping = 0.08, distance = 200, lock = true })
		block(duel, Vector3.new(20, HIGH, 14), CFrame.new(0, HIGH / 2, -1))
		duel.stage.server.scheduler:spawn(function()
			duel.stage:module("server", "Fight.Fighters").place(duel.a.fighter, CFrame.new(0, HIGH, 0))
		end)
		duel:run(0.4)
		local start = duel:now()
		duel.a:script("0.05 Q+W")
		duel:run(0.35)
		T.truthy(duel.a.modules.Movement.isAirborne(), "still on the ground?")
		T.truthy(duel.a:at("own", start + 0.25).at.Y > HIGH + 1, "pulled down")
		duel:run(0.8)
		T.near(duel.a.own[#duel.a.own].at.Y, FEET, 0.15)
		T.eq(duel:problems(), "")
	end)

	T.describe("on the other screen", function()
		local WALL = -11 -- the side of it that A and B see
		for _, ping in { 0.08, 0.2 } do
			for what, script in
				{ ["a back dash"] = "0.1 Q+S", ["a front dash"] = "0.1 look:0, 0.3 Q+W", ["a throw"] = "" }
			do
				T.it(`{what} ends at a wall, {ping * 1000} ms`, function()
					local duel = Duel.new({ ping = ping, distance = 5, lock = true })
					block(duel, Vector3.new(40, 30, 4), CFrame.new(0, 15, WALL - 2))
					local b = duel.b
					b:script(script)
					duel.a:script(if script == "" then "0.1 M1:2.2" else "")
					duel:run(3)
					for _, one in b.seen do
						T.truthy(one.at.Z > WALL + 0.6, `{WALL - one.at.Z} studs into the wall at {one.t}`)
					end
					T.near(b.seen[#b.seen].at.Z, b.own[#b.own].at.Z, 0.05)
				end)
			end
		end
		for _, way in WAYS do
			for _, down in { false, true } do
				T.it(`a dash {if down then "down" else "up"} {way.Name} has its feet on the floor`, function()
					local duel = along(way.Build, down, "0.05 Q+W", 0.9)
					local ground = duel.stage:module("server", "Body.Ground")
					for _, one in duel.a.seen do
						if one.t > duel.start then
							local floor = ground.under(one.at + Vector3.new(0, 5, 0), 60)
							T.near(one.at.Y - FEET - floor.Y, 0, 1.5, `feet over the floor at {one.t}`)
						end
					end
				end)
			end
		end
	end)

	T.it("the server knows who is thrown into a wall, once and when it happens", function()
		for _, wall in { true, false } do
			local duel = Duel.new({ ping = 0.08, distance = 5, lock = true })
			if wall then
				block(duel, Vector3.new(40, 30, 4), CFrame.new(0, 15, -14))
			end
			local heard = {}
			duel.stage:module("server", "Body.WallHits").Hit:Connect(function(hit)
				table.insert(heard, { t = duel:now(), hit = hit })
			end)
			duel.a:script("0.1 M1:2.2")
			duel:run(3)
			T.eq(#heard, if wall then 1 else 0)
			if wall then
				T.eq(heard[1].hit.Victim, duel.b.fighter)
				T.near(heard[1].hit.At.Z, -12, 0.05)
				local arrives = duel.b:first("own", function(one)
					return one.at.Z < -10.9
				end)
				-- Their own screen flies it half a ping later.
				T.near(heard[1].t, arrives - 0.04, 0.06)
			end
			T.eq(duel:problems(), "")
		end
	end)

	T.it("a floor that moves takes them along, standing, walking, dashing and in a jump", function()
		local SPEED = 40
		local duel = Duel.new({ ping = 0.08, distance = 200, lock = true })
		duel.stage:module("server", "Body.MoveBudget").forgive(duel.a.fighter, 60) -- as the owner of the moving floor has to
		local floor = duel.a.player.client.globals.Instance.new("Part")
		floor.Anchored = true
		floor.Size = Vector3.new(60, 0.5, 60)
		floor.CFrame = CFrame.new(0, 0.25, 0)
		floor.Parent = duel.a.player.client:service("Workspace")
		local ridden = 0
		local function ride(seconds: number): number
			local before = duel.a.own[#duel.a.own].at.X - ridden
			for _ = 1, math.ceil(seconds / FRAME) do
				ridden += SPEED * FRAME
				floor.CFrame = CFrame.new(ridden, 0.25, 0)
				duel:run(FRAME)
			end
			return duel.a.own[#duel.a.own].at.X - ridden - before
		end
		duel:run(0.3)
		ride(0.2)
		T.near(ride(0.5), 0, 0.3, "standing")
		duel.a:script("0 D:0.5")
		T.near(ride(0.7), Feel.Walk.Speed * 0.5, 1.5, "walking")
		duel.a:script("0 Q+D")
		T.near(ride(0.7), Feel.Dash.Side.Distance + 0.5, 1, "dashing")
		duel.a:script("0 Space")
		T.near(ride(0.7), 0, 0.5, "jumping")
		T.eq(duel:problems(), "")
	end)

	T.it("nobody turns to, stops at or flashes on somebody behind a wall", function()
		local duel = Duel.new({ ping = 0.08, distance = 6 })
		block(duel, Vector3.new(4, 20, 1), CFrame.new(0, 10, -3))
		local flashes = 0
		duel.stage:module(duel.a.player, "Control.Predict").Expected = function()
			flashes += 1
		end
		duel.a:script("0 look:25, 0.2 M1")
		duel:run(0.6)
		T.near(Duel.turn(duel.a.own[#duel.a.own].yaw, 25), 0, 5, "should look where the camera does")
		T.eq(flashes, 0)
		T.eq(duel.b.fighter.State.hp, 100)
		T.eq(duel:problems(), "")
	end)
end
