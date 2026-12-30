local DashChoice = require("../../src/shared/Core/DashChoice")
local Feel = require("../../src/shared/Config/Feel")
local MovePhase = require("../../src/shared/Core/MovePhase")
local Punches = require("../../src/shared/Core/Punches")
local Roster = require("../Roster")
local SoftTarget = require("../../src/shared/Core/SoftTarget")
local Turning = require("../../src/shared/Core/Turning")

local FRAME = 1 / 60

return function(T)
	T.describe("turning", function()
		T.it("takes the short way round", function()
			T.near(Turning.delta(math.rad(170), math.rad(-170)), math.rad(20), 1e-9)
			T.near(Turning.delta(math.rad(-170), math.rad(170)), math.rad(-20), 1e-9)
		end)
		T.it("a yaw and its direction mean the same", function()
			for degrees = -170, 170, 35 do
				local x, z = Turning.direction(math.rad(degrees))
				T.near(math.deg(Turning.of(x, z)), degrees, 1e-6)
			end
		end)
		T.it("a change of rule is eased, never a jump, and arrives", function()
			local state = Turning.new(0)
			local goal = math.rad(120)
			Turning.ease(state, goal, 6 * FRAME)
			local before = 0
			for _ = 1, 6 do
				local yaw = Turning.follow(state, goal, FRAME)
				T.truthy(math.deg(yaw - before) < 35, `{math.deg(yaw - before)} degrees in one frame`)
				before = yaw
			end
			T.near(before, goal, 1e-6)
		end)
		T.it("a limit is a limit", function()
			local state = Turning.new(0)
			for _ = 1, 30 do
				Turning.limited(state, math.rad(170), 180, FRAME)
			end
			T.near(math.deg(state.Yaw), 90, 1e-6)
		end)
	end)

	T.describe("soft targeting", function()
		local ahead, left = { Id = 1, X = 0, Z = -6 }, { Id = 2, X = -6, Z = 0 }
		local function pick(stickX: number, stickZ: number, cameraX: number, cameraZ: number): number?
			local found = SoftTarget.pick({ ahead, left }, stickX, stickZ, cameraX, cameraZ, 10, 60, 60)
			return found and found.Id
		end
		T.it("the held direction first, then the middle of the screen, then nobody", function()
			T.eq(pick(-1, 0, 0, -1), 2)
			T.eq(pick(0, 0, 0, -1), 1)
			T.eq(pick(0, 1, 0, -1), 1, "nobody where the stick points")
			T.eq(pick(0, 0, 0.7, 0.7), nil)
		end)
		T.it("prefers the one nearer to the middle over the nearer one", function()
			local near, middle = { Id = 1, X = 3, Z = -3 }, { Id = 2, X = 0, Z = -8 }
			local found = SoftTarget.inCone({ near, middle }, 0, -1, 10, 60)
			T.eq(found and found.Id, 2)
		end)
		T.it("doesn't reach further than its range", function()
			T.eq(SoftTarget.inCone({ { Id = 1, X = 0, Z = -11 } }, 0, -1, 10, 60), nil)
		end)
	end)

	T.describe("which dash", function()
		local function choose(changes: any): (string?, number, number, string)
			local s: any = {
				StickX = 0,
				StickZ = 0,
				LookX = 0,
				LookZ = -1,
				SideReady = true,
				FrontReady = true,
				ChaseReady = true,
				Runner = false,
			}
			for key, value in changes do
				s[key] = value
			end
			return DashChoice.choose(s)
		end
		T.it("comes from the stick as the camera sees it", function()
			T.eq((choose({})), "Front")
			T.eq((choose({ StickZ = -1 })), "Front")
			T.eq((choose({ StickZ = 1 })), "Back")
			T.eq((choose({ StickX = 1 })), "Side")
			T.eq((choose({ StickX = 1, LookX = 1, LookZ = 0 })), "Front")
			T.eq((choose({ StickX = -1, LookX = 1, LookZ = 0 })), "Back")
		end)
		T.it("goes exactly where the stick points", function()
			local _, x, z = choose({ StickX = 0.5, StickZ = 0 })
			T.near(x, 1, 1e-9)
			T.near(z, 0, 1e-9)
		end)
		T.it("chases a runner only while the front dash isn't ready", function()
			T.eq((choose({ Runner = true })), "Front")
			T.eq((choose({ Runner = true, FrontReady = false })), "Chase")
			local kind, _, _, meant = choose({ FrontReady = false })
			T.eq(kind, nil)
			T.eq(meant, "Front")
		end)
		T.it("side and back share a cooldown, the others have their own", function()
			T.eq(DashChoice.cooldown("Side"), DashChoice.cooldown("Back"))
			T.truthy(DashChoice.cooldown("Front") ~= DashChoice.cooldown("Side"))
			T.truthy(DashChoice.cooldown("Front") ~= DashChoice.cooldown("Chase"))
		end)
	end)

	T.describe("the phases of a move", function()
		local punch = Punches.get(Roster.All.Gotham, "M1_1") :: any
		T.it("frame 12 of the first punch is its first active one", function()
			T.eq(MovePhase.at(punch, 11), "Startup")
			T.eq(MovePhase.at(punch, 12), "Active")
			T.eq(MovePhase.at(punch, 15), "Recovery")
			T.eq(MovePhase.at(punch, 25), "Done")
			T.eq(MovePhase.length(punch), 24)
		end)
		T.it("walking is slower during it and free afterwards", function()
			T.near(MovePhase.share(punch, 5), Feel.SpeedDuring.M1, 1e-9)
			T.eq(MovePhase.share(punch, 25), 1)
			T.eq(MovePhase.facing(punch, 25), nil)
		end)
	end)
end
