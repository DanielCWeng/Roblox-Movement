local Config = require("../../src/shared/Config")
local Roster = require("../Roster")
local SharedScenes = require("../../src/client/Scenes/SharedScenes")

local EASES = { "In", "Out", "InOut", "Linear", "Hold", "Over" }
local OUTS = { "Cut", "Through", "Blend" }

-- Closer than this the camera is inside the figure: heads and shoulders reach about this far from the middle.
local BODY_RADIUS, BODY_HEIGHT = 1.2, 5.4

local function inside(camera, feet): boolean
	local x, y, z = camera[1] - feet[1], camera[2] - feet[2], camera[3] - feet[3]
	return y > 0 and y < BODY_HEIGHT and math.sqrt(x * x + z * z) < BODY_RADIUS
end

return function(T)
	local function checkStand(where: string, shot)
		for i, stand in shot.Stand or {} do
			if stand then
				local from, to = stand.At, stand.To or stand.At
				T.truthy(i <= 3 and #from == 3 and #to == 3, `{where}: figure {i}`)
				T.truthy(from[2] >= 0 and to[2] >= 0, `{where}: figure {i} is in the floor`)
				T.truthy(not inside(shot.From.Pos, from), `{where} starts inside figure {i}`)
				T.truthy(not inside((shot.To or shot.From).Pos, to), `{where} ends inside figure {i}`)
			end
		end
	end

	local function check(where: string, timing, scene)
		T.truthy(scene, `{where} has a length but no shots`)
		local full, windUp = 0, 0
		for i, shot in scene.Shots do
			full += shot.Seconds
			windUp += if shot.WindUp then shot.Seconds else 0
			T.truthy((shot.Keys or table.find(EASES, shot.Ease)) and table.find(OUTS, shot.Out), `{where} shot {i}`)
			T.truthy(shot.From or i == #scene.Shots, `{where}: only the last shot may have no camera`)
			checkStand(`{where} shot {i}`, shot)
			local last = 0
			for k, key in shot.Keys or {} do
				T.truthy(not shot.To, `{where} shot {i} has both To and Keys`)
				T.truthy(key.At > last and key.At <= shot.Seconds + 0.001, `{where} shot {i} stop {k} is at {key.At}`)
				last = key.At
			end
			for _, key in { shot.From, shot.To, table.unpack(shot.Keys or {}) } do
				T.truthy(key.Fov >= 10 and key.Fov <= 120, `{where} shot {i} field of view`)
				T.truthy(key.Pos[2] > 0, `{where} shot {i} is under the floor`)
			end
		end
		if timing.Cut then
			T.near(full, timing.Full, 0.001, `{where} full length`)
			T.truthy(full >= 0.5 and full <= if timing.Skit then 4.2 else 2.4, `{where} is no cut of a moment`)
			for name, at in timing.Marks do
				T.truthy(at <= full, `{where} mark {name}`)
			end
			return
		end
		local short = 0
		for _, part in scene.Short do
			T.truthy(scene.Shots[part.Shot], `{where}: short version shows shot {part.Shot}`)
			short += part.Seconds
		end
		T.near(full, timing.Full, 0.001, `{where} full length`)
		T.near(short, timing.Short, 0.001, `{where} short length`)
		T.near(windUp, timing.WindUp or 0, 0.001, `{where} wind-up`)
		T.truthy(full <= Config.Fight.Scenes.MaxSeconds, `{where} is too long`)
		T.truthy(short <= full, `{where}: short is longer than full`)
		for name, at in timing.Marks do
			T.truthy(at >= (timing.WindUp or 0) - 0.001 and at <= full, `{where} mark {name}`)
			T.truthy(timing.ShortMarks[name] and timing.ShortMarks[name] <= short, `{where} short mark {name}`)
		end
		if timing.Marks.Swap and timing.Marks.Rule and timing.Marks.Return then
			T.truthy(
				timing.Marks.Swap <= timing.Marks.Rule and timing.Marks.Rule <= timing.Marks.Return,
				`{where} order of marks`
			)
		end
	end

	for id, character in Roster.All do
		T.describe(`{id}'s scenes`, function()
			T.it("fit the lengths the server keeps", function()
				for name, timing in character.Scenes do
					check(`{id}.{name}`, timing, Roster.Scenes[id][name])
				end
				for name in Roster.Scenes[id] do
					T.truthy(character.Scenes[name], `{id}.{name} has shots but no length`)
				end
			end)
			T.it("include everything the character needs", function()
				T.truthy(character.Scenes.Awakening and character.Scenes.Finisher)
				T.truthy(if character.Domain then character.Scenes.Domain else character.Scenes.Ultimate)
			end)
		end)
	end
	T.describe("Shared scenes", function()
		T.it("fit the lengths the server keeps", function()
			for name, timing in Config.Fight.Scenes.Shared do
				check(name, timing, SharedScenes[name])
			end
		end)
	end)
	-- Somebody who sees a scene for the first time has to be able to follow it. docs/v3/CUTSCENES.md, section 1
	T.describe("The pace of the scenes", function()
		local LENGTHS = {
			Domain = { 7, 9 },
			Ultimate = { 7, 9 },
			Awakening = { 4, 5 },
			Finisher = { 4, 5.1 },
		}
		local MOST_SHOTS = { Domain = 6, Ultimate = 6, Awakening = 4, Finisher = 4 }
		local function eachScene(act: (where: string, name: string, timing: any, scene: any) -> ())
			for id, character in Roster.All do
				for name, timing in character.Scenes do
					act(`{id}.{name}`, name, timing, Roster.Scenes[id][name])
				end
			end
			for name, timing in Config.Fight.Scenes.Shared do
				act(name, name, timing, SharedScenes[name])
			end
		end
		T.it("gives every shot a second or more", function()
			eachScene(function(where, _, _, scene)
				for _, shot in scene.Shots do
					T.truthy(shot.Seconds >= 1 or shot.Name == "Hand back", `{where}: {shot.Name} is gone too soon`)
				end
			end)
		end)
		T.it("keeps to few shots and to the lengths of the page", function()
			eachScene(function(where, name, timing, scene)
				local shots = 0
				for _, shot in scene.Shots do
					shots += if shot.Name == "Hand back" then 0 else 1
				end
				if timing.Skit then
					T.truthy(shots <= 3, `{where} has {shots} shots`)
					T.truthy(timing.Full >= 2 and timing.Full <= 4.2, `{where} is {timing.Full} s`)
				elseif timing.Cut then
					T.eq(shots, 1, where)
					T.truthy(timing.Full >= 1 and timing.Full <= 1.6, `{where} is {timing.Full} s`)
				elseif LENGTHS[name] then
					local least, most = LENGTHS[name][1], LENGTHS[name][2]
					T.truthy(timing.Full >= least and timing.Full <= most, `{where} is {timing.Full} s`)
					T.truthy(timing.Short >= 2.4 and timing.Short <= 3.2, `{where} is {timing.Short} s in short`)
					T.truthy(shots <= MOST_SHOTS[name], `{where} has {shots} shots`)
				end
			end)
		end)
	end)
	T.describe("The domain wind-up", function()
		T.it("is the same for everyone and matches the move", function()
			for id, character in Roster.All do
				local timing = character.Scenes.Domain or character.Scenes.Ultimate
				local move = character.Moves.Domain or character.Moves[character.Ultimate]
				T.eq(timing.WindUp, Config.Fight.Domain.WindUpSeconds, id)
				T.near(move.Startup / Config.Feel.FPS, timing.WindUp, 0.001, id)
			end
		end)
	end)
end
