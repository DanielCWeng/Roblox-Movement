-- What client and server must judge alike about a press that can't work this very moment, and when a scene lets go.

local Config = require("../../src/shared/Config")
local FighterState = require("../../src/shared/Core/FighterState")
local MoveClass = require("../../src/shared/Core/MoveClass")
local Roster = require("../Roster")
local SceneRules = require("../../src/shared/Core/SceneRules")
local SharedScenes = require("../../src/client/Scenes/SharedScenes")

local FRAME = 1 / 60
local BACK = Config.Fight.Scenes.HandBack

local function move(fields: any): any
	local made = { Name = "", Kind = "Strike", Startup = 10, Active = 4, Recovery = 20 }
	for key, value in fields do
		made[key] = value
	end
	return made
end

return function(T)
	T.describe("How long a press has to wait", function()
		T.it("for the end of a stun, or of getting up", function()
			local state = FighterState.new(100)
			T.eq(FighterState.freeIn(state, 0), 0)
			FighterState.applyStun(state, 0, 0.5, "Hitstun")
			T.near(FighterState.freeIn(state, 0.2), 0.3, 1e-6)
			FighterState.startRagdoll(state, 0, 1, 0.25, 0.5, true)
			T.near(FighterState.freeIn(state, 0.2), 1.05, 1e-6)
			T.truthy((FighterState.canAct(state, 0.2 + FighterState.freeIn(state, 0.2))))
		end)
		T.it("for ever, in a scene or knocked out", function()
			local state = FighterState.new(100)
			FighterState.lock(state, 0, 5)
			T.eq(FighterState.freeIn(state, 1), math.huge)
			state = FighterState.new(1)
			FighterState.takeDamage(state, 5)
			T.eq(FighterState.freeIn(state, 1), math.huge)
		end)
		T.it("for the end of the running move", function()
			local running, wanted = move({}), move({})
			T.eq(MoveClass.roomIn(wanted, "Skill", running, 30, true, 0), 5)
			T.eq(MoveClass.roomIn(wanted, "Skill", running, 30, true, 7), 12)
			T.eq(MoveClass.roomIn(wanted, "Skill", running, 40, true, 0), 0)
		end)
		T.it("shorter, where the running move may be left after a hit", function()
			local running = move({ Chain = { From = 18, Into = { "Skill" } } })
			T.eq(MoveClass.roomIn(move({}), "Skill", running, 12, true, 0), 6)
			T.eq(MoveClass.roomIn(move({}), "Skill", running, 12, false, 0), 23)
			T.eq(MoveClass.roomIn(move({}), "Dash", running, 12, true, 0), 23)
			T.eq(MoveClass.roomIn(move({ Params = { CutsInto = { "Startup" } } }), "Skill", running, 5, false, 0), 0)
		end)
	end)

	T.describe("Takeback", function()
		T.it("needs a wind-up that hasn't hit", function()
			T.falsy(MoveClass.canTakeBack(nil, 0, false))
			T.truthy(MoveClass.canTakeBack(move({}), 10, false))
			T.falsy(MoveClass.canTakeBack(move({}), 11, false))
			T.falsy(MoveClass.canTakeBack(move({}), 5, true))
			T.falsy(MoveClass.canTakeBack(move({ Kind = "Domain" }), 5, false))
		end)
	end)

	-- The buttons have to work from the first frame on in which the player has the camera back, and not before.
	T.describe("Every scene lets go", function()
		local function check(where: string, timing: any, scene: any)
			local shots = scene.Shots
			local last = shots[#shots]
			local at = timing.Full - (if last.From then 0 else last.Seconds)
			T.near(SceneRules.returnAt(timing, false, BACK), at, FRAME, `{where}, full`)
			if not timing.Cut then
				local part = scene.Short[#scene.Short]
				at = timing.Short - (if shots[part.Shot].From then 0 else part.Seconds)
				T.near(SceneRules.returnAt(timing, true, BACK), at, FRAME, `{where}, short`)
			end
		end
		T.it("when its last shot brings the camera home", function()
			for id, character in Roster.All do
				for name, timing in character.Scenes do
					check(`{id}.{name}`, timing, Roster.Scenes[id][name])
				end
			end
			for name, timing in Config.Fight.Scenes.Shared do
				check(name, timing, SharedScenes[name])
			end
		end)
	end)
end
