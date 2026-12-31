-- The second jump: its arithmetic, how high the server lets anybody come, and that everybody has one of their own.

local fs = require("@lune/fs")

local AirJump = require("../../src/shared/Core/AirJump")
local Feel = require("../../src/shared/Config/Feel")
local Punches = require("../../src/shared/Core/Punches")
local RiseAllowance = require("../../src/shared/Core/RiseAllowance")
local Roster = require("../Roster")

local Air = Feel.Jump.Air
local GRAVITY = 196.2
local DT = 1 / 60
local RULES = {
	First = AirJump.height(Feel.Jump.Power, GRAVITY),
	Second = AirJump.height(Air.Power, GRAVITY),
	Climb = 9,
	Slack = 2,
	GraceSeconds = 0.6,
	MemorySeconds = 0.35,
	LiftSeconds = 1.5,
}

local function noWall(): boolean
	return false
end
local function wall(): boolean
	return true
end

-- Goes up by so many studs in so many seconds; the worst that was said on the way.
local function rise(
	state: any,
	from: number,
	seconds: number,
	studs: number,
	hasWall: (() -> boolean)?
): (string, number)
	local steps = math.ceil(seconds / DT)
	local worst = "Fine"
	for i = 1, steps do
		local said = RiseAllowance.step(state, from + i * DT, studs / steps, false, hasWall or noWall)
		if said == "TooHigh" or worst == "Fine" then
			worst = said
		end
	end
	return worst, from + steps * DT
end

return function(T)
	T.describe("The second jump: arithmetic", function()
		T.it("is 80 to 90 % of the first, and higher than anybody can climb", function()
			local share = RULES.Second / RULES.First
			T.truthy(share >= 0.8 and share <= 0.9, `{share}`)
			T.truthy(RULES.First + RULES.Second > Feel.Vault.MaxClimbHeight)
		end)
		T.it("goes on as it was without a stick", function()
			local x, z = AirJump.turned(3, -20, 0, 0, 16)
			T.eq(x, 3)
			T.eq(z, -20)
		end)
		T.it("turns a good part of the flight, and is never faster than before", function()
			local x, z = AirJump.turned(0, -26, 1, 0, 16)
			T.near(x, 26 * Air.TurnShare, 1e-6)
			T.near(z, -26 * (1 - Air.TurnShare), 1e-6)
			for i = 0, 36 do
				local angle = i / 36 * math.pi * 2
				local a, b = AirJump.turned(0, -26, math.sin(angle), math.cos(angle), 16)
				T.truthy(math.sqrt(a * a + b * b) <= 26 + 1e-6)
			end
		end)
		T.it("from a stand it goes at a walk", function()
			local x = AirJump.turned(0, 0, 1, 0, 16)
			T.near(x, 16 * Air.TurnShare, 1e-6)
		end)
		T.it("a press just before landing waits for the ground, but never longer than it is kept", function()
			local frames = Air.LandingFrames / 60
			T.truthy(AirJump.waitsForGround(frames - DT, 1))
			T.falsy(AirJump.waitsForGround(frames + DT, 1))
			T.falsy(AirJump.waitsForGround(frames - DT, 0))
			T.falsy(AirJump.waitsForGround(math.huge, 1))
		end)
	end)

	T.describe("The second jump: how high the server lets them come", function()
		T.it("one jump, and a second one that was said", function()
			local state = RiseAllowance.new(RULES)
			local said, now = rise(state, 0, 0.22, RULES.First)
			T.eq(said, "Fine")
			T.truthy(RiseAllowance.again(state, now))
			said, now = rise(state, now, 0.2, RULES.Second)
			T.eq(said, "Fine")
			T.falsy(RiseAllowance.again(state, now), "a third one")
		end)
		T.it("the word may come late, but not never", function()
			local state = RiseAllowance.new(RULES)
			local said, now = rise(state, 0, 0.4, RULES.First + RULES.Second)
			T.eq(said, "Watching")
			T.truthy(RiseAllowance.again(state, now + 0.2))
			T.eq(RiseAllowance.step(state, now + 1, 0, false, noWall), "Fine")
			local silent = RiseAllowance.new(RULES)
			rise(silent, 0, 0.4, RULES.First + RULES.Second)
			T.eq(RiseAllowance.step(silent, 1.2, 0, true, noWall), "TooHigh", "a landing wiped it out")
		end)
		T.it("a third one is too high however it is said", function()
			local state = RiseAllowance.new(RULES)
			RiseAllowance.again(state, 0.2)
			RiseAllowance.again(state, 0.4)
			rise(state, 0, 0.6, RULES.First + 2 * RULES.Second)
			T.eq(RiseAllowance.step(state, 1.4, 0, false, noWall), "TooHigh")
		end)
		T.it("the floor gives both back", function()
			local state = RiseAllowance.new(RULES)
			local now = 0
			for _ = 1, 5 do
				local said
				said, now = rise(state, now, 0.22, RULES.First)
				T.eq(said, "Fine")
				T.truthy(RiseAllowance.again(state, now))
				said, now = rise(state, now, 0.2, RULES.Second)
				T.eq(said, "Fine")
				now += 0.35
				RiseAllowance.step(state, now, -9, true, noWall)
			end
		end)
		T.it("beside a wall one may pull oneself up, but not after a second jump", function()
			local state = RiseAllowance.new(RULES)
			T.eq((rise(state, 0, 0.5, 9, wall)), "Fine")
			T.eq((rise(RiseAllowance.new(RULES), 0, 0.5, 9)), "Watching")
			local used = RiseAllowance.new(RULES)
			RiseAllowance.again(used, 0)
			T.eq((rise(used, 0, 0.7, RULES.First + RULES.Second + 5, wall)), "Watching")
		end)
		T.it("whoever the server throws up may be up there", function()
			local state = RiseAllowance.new(RULES)
			RiseAllowance.lift(state, 0, 14)
			T.eq((rise(state, 0, 0.5, 14)), "Fine")
		end)
	end)

	T.it("light punches may be left with it, what ends in the air has to be waited out", function()
		for id, character in Roster.All do
			for _, name in { "M1_1", "M1_2", "M1_3" } do
				T.eq(Punches.get(character, name).AirJump, true, `{id} {name}`)
			end
			for _, name in { "M1_4", "M1_Uppercut", "M1_Downslam", "DashStrike" } do
				T.falsy(Punches.get(character, name).AirJump, `{id} {name}`)
			end
			for name, move in character.Moves do
				T.falsy(move.AirJump, `{id} {name}: say so in the docs if a skill may`)
			end
		end
	end)
	T.it("the slam reaches the floor from as high as both jumps go", function()
		for id, character in Roster.All do
			local slam = Punches.get(character, "M1_Downslam")
			local dive
			for _, motion in slam.Motion do
				dive = if motion.Kind == "Dive" then motion else dive
			end
			local studs = dive.Speed * (slam.Active + slam.Startup + 1 - dive.At) / 60
			T.truthy(studs >= RULES.First + RULES.Second, `{id}: {studs} studs`)
		end
	end)

	T.it("every character has a second jump of their own: a pose, something under the feet, a sound", function()
		for id in Roster.All do
			local folder = `src/client/Characters/{id}`
			for _, part in { "Poses", "Effects" } do
				T.truthy(fs.isFile(`{folder}/{part}/AirJump.luau`), `{id} has no {part}/AirJump`)
				T.truthy(
					string.find(fs.readFile(`{folder}/{part}/init.luau`), "@self/AirJump", 1, true),
					`{id}: {part}`
				)
			end
			T.truthy(string.find(fs.readFile(`{folder}/Sounds.luau`), "\tAirJump = ", 1, true), `{id} makes no sound`)
		end
	end)
end
