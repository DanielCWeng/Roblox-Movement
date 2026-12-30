--[[
	Which way the body points: the table of docs/v3/FEEL.md, section 7, with the shift lock on, off, and switched in the
	middle of a move. A does it all; B stands far away unless a test needs somebody to aim at.
	Directions are in degrees to the left of -z, as the camera's.
]]

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local FRAME = 1 / 60
local OFF = 5 -- degrees that nobody sees

return function(T: any)
	local function play(options: any, script: string, seconds: number, theirs: string?): any
		local duel = Duel.new(options)
		duel.a:script(script)
		duel.b:script(theirs or "")
		duel:run(seconds)
		T.eq(duel:problems(), "")
		return duel.a
	end

	local function faces(side: any, t: number, yaw: number, what: string?)
		T.near(
			Duel.turn(side:at("own", t).yaw, yaw),
			0,
			OFF,
			`{what or "body"} at {t} s: {side:at("own", t).yaw}, not {yaw}`
		)
	end

	T.describe("lock on", function()
		T.it("standing, walking, sprinting and jumping, the body follows the camera", function()
			local a = play(
				{ lock = true, distance = 90 },
				"0.1 look:90, 0.5 A:0.3, 0.7 look:30, 1.0 S:0.4, 1.2 look:-60, 1.6 W:1.2, 2.4 look:20, 3 Space, 3.2 look:100",
				3.6
			)
			faces(a, 0.3, 90, "standing")
			faces(a, 0.6, 90, "walking left")
			faces(a, 0.95, 30, "walking left, turned")
			faces(a, 1.15, 30, "walking back")
			faces(a, 1.4, -60, "walking back, turned")
			faces(a, 2.3, -60, "sprinting")
			faces(a, 2.6, 20, "sprinting, turned")
			faces(a, 3.4, 100, "in the air")
		end)
		T.it("walking back is slower, and only forwards becomes a sprint", function()
			local a = play({ lock = true, distance = 90 }, "0.1 S:1, 1.6 D:1, 3 W:1", 4)
			local function speed(t: number): number
				return a:covered("own", t - 0.1, t) / 0.1
			end
			T.near(speed(1), Feel.Walk.BackwardsSpeed, 0.7)
			T.near(speed(2.5), Feel.Walk.Speed, 0.7)
			T.near(speed(3.9), Feel.Walk.SprintSpeed, 0.7)
		end)
		T.it("first person counts as the lock", function()
			local a = play({ distance = 90 }, "0.1 zoom:0.5, 0.4 look:70, 0.8 S:0.5", 1.2)
			faces(a, 0.7, 70, "standing")
			faces(a, 1.2, 70, "walking back")
		end)
	end)

	T.describe("lock off", function()
		T.it("standing keeps the direction, walking looks where it goes", function()
			local a = play({ distance = 90 }, "0.1 look:90, 0.6 W:0.5, 1.4 D:0.5, 2.2 S:0.5", 3)
			faces(a, 0.5, 0, "standing")
			faces(a, 1.1, 90, "W")
			faces(a, 1.9, 0, "D")
			faces(a, 2.7, -90, "S")
		end)
		T.it("sprints in any direction", function()
			local a = play({ distance = 90 }, "0.1 D:1", 1)
			T.near(a:covered("own", 0.9, 1) / 0.1, Feel.Walk.SprintSpeed, 1)
		end)
		T.it("a block follows the camera and never shows its back, also walking backwards", function()
			local a = play({ distance = 90 }, "0.1 F:1.2, 0.3 S:0.9, 0.7 look:50", 1.2)
			faces(a, 0.6, 0)
			faces(a, 1, 50)
		end)
	end)

	for _, lock in { true, false } do
		T.describe(`attacks, lock {if lock then "on" else "off"}`, function()
			T.it("go where the camera looks, there within 4 frames", function()
				local a = play({ lock = lock, distance = 90 }, "0.1 D:0.3, 0.5 look:140, 0.5 M1", 1)
				T.truthy(a:at("own", 0.6).cast == "M1_1", "no punch")
				faces(a, 0.5 + 5.5 * FRAME, 140)
			end)
			T.it("follow the camera in the wind-up, and turn slowly while they can hit", function()
				local a = play({ lock = lock, distance = 90 }, "0.1 M1, 0.2 look:40, 0.3 look:160", 0.5)
				local active = 0.1 + Feel.M1.Hits[1].Startup * FRAME
				faces(a, active - FRAME, 40, "wind-up")
				local from, to = a:at("own", active + 0.5 * FRAME).yaw, a:at("own", active + 2.5 * FRAME).yaw
				T.truthy(math.abs(Duel.turn(from, to)) <= 180 * 3 * FRAME + 1, `{from} to {to} in the active frames`)
			end)
			T.it("being hit takes the turning away", function()
				local duel = Duel.new({ lock = lock, distance = 5 })
				duel.a:script("0.1 M1")
				duel.b:script("0.4 look:90, 0.4 D:0.2")
				duel:run(0.7)
				T.truthy(duel.b.fighter.State.hp < 100, "not hit")
				faces(duel.b, 0.65, 180, "stunned")
			end)
		end)
	end

	T.describe("soft targeting, lock off", function()
		-- B stands at -z; the camera looks 40 degrees past them.
		T.it("a punch turns to an enemy near the middle of the screen", function()
			local a = play({ distance = 6 }, "0.1 look:40, 0.5 M1", 0.7)
			faces(a, 0.6, 0)
		end)
		T.it("but not to one outside the cone, nor with the lock on", function()
			faces(play({ distance = 6 }, "0.1 look:80, 0.5 M1", 0.7), 0.6, 80)
			faces(play({ distance = 6, lock = true }, "0.1 look:40, 0.5 M1", 0.7), 0.6, 40)
		end)
		T.it("the direction you hold wins over the camera", function()
			-- Looking 90 degrees to the left with D held means straight at B.
			local a = play({ distance = 7 }, "0.1 look:90, 0.5 D:0.3, 0.52 M1", 0.7)
			faces(a, 0.62, 0)
		end)
	end)

	T.describe("switching the lock", function()
		local first = Feel.M1.Hits[1]
		local phases = {
			{ Name = "wind-up", At = 0.1 + 4 * FRAME },
			{ Name = "active frames", At = 0.1 + (first.Startup + 1) * FRAME },
			{ Name = "recovery", At = 0.1 + (first.Startup + first.Active + 4) * FRAME },
		}
		for _, phase in phases do
			for _, on in { true, false } do
				T.it(`{if on then "on" else "off"} in the {phase.Name} doesn't disturb the punch`, function()
					local a = play(
						{ lock = not on, distance = 90 },
						`0 look:50, 0.1 M1, {phase.At} lock:{if on then "on" else "off"}, 0.8 look:-20, 1.4 S:0.4`,
						1.8
					)
					for t = 0.1 + 5 * FRAME, 0.1 + 20 * FRAME, FRAME do
						faces(a, t, 50, "punching")
					end
					faces(a, 1.2, if on then -20 else 50, "afterwards")
					faces(a, 1.75, if on then -20 else 160, "walking back")
				end)
			end
		end
		T.it("in the middle of a side dash the path goes on", function()
			for _, on in { true, false } do
				local a = play({ lock = not on, distance = 90 }, `0.1 Q+D, 0.2 lock:{if on then "on" else "off"}`, 0.8)
				T.near(a:covered("own", 0, 0.8), Feel.Dash.Side.Distance, 1)
				T.near(a:at("own", 0.8).at.Z, 0, 0.5)
				faces(a, 0.35, 0, "dashing")
			end
		end)
	end)
end
