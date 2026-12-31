-- The Pigeon's own pure rules: who slips on crumbs, and how the flock runs after the bread.
local Config = require("../../src/shared/Config")
local Crumbs = require("../../src/shared/Core/Crumbs")
local Pigeon = require("../../src/shared/Characters/Pigeon")
local Roster = require("../Roster")

local MESS = Pigeon.Moves.Mess.Params
local PARK = Pigeon.Domain.Params
local WALK = Config.Feel.Walk

return function(T)
	T.describe("Pigeon: a mess on the board", function()
		T.it("walking is safe for everybody, sprinting for nobody", function()
			for id, character in Roster.All do
				local walk, sprint = character.Walk or WALK.Speed, character.Sprint or WALK.SprintSpeed
				T.falsy(Crumbs.slips(MESS, walk, walk, sprint, false, 0), `{id} walks`)
				T.truthy(Crumbs.slips(MESS, sprint * 0.97, walk, sprint, false, 0), `{id} sprints`)
			end
		end)
		T.it("a dash always slips, and nobody in the air does", function()
			T.truthy(Crumbs.slips(MESS, 3, 17, 27, true, 0))
			T.falsy(Crumbs.slips(MESS, 40, 17, 27, true, 3))
		end)
	end)

	T.describe("Pigeon: the flock in the park", function()
		local function after(speed: number, seconds: number): boolean
			local x, z, holderZ, pecks = 0, 24, 0, false
			for i = 1, seconds * 60 do
				holderZ -= speed / 60
				local near
				x, z, near = Crumbs.follow(PARK, x, z, 0, holderZ, i / 60, 1 / 60)
				pecks = pecks or near
			end
			return pecks
		end
		T.it("catches whoever walks and nobody who sprints, for as long as a fight allows", function()
			for id, character in Roster.All do
				T.truthy(after(character.Walk or WALK.Speed, 6), `{id} walks away from it`)
				T.falsy(after(character.Sprint or WALK.SprintSpeed, 9), `{id} is caught at a sprint`)
			end
		end)
		T.it("nobody keeps the bread for nothing: in the end it is faster than any sprint", function()
			T.truthy(Crumbs.speed(PARK, Pigeon.Domain.Seconds) > WALK.SprintSpeed - 1)
			T.eq(Crumbs.speed(PARK, -1), PARK.FlockSpeed)
		end)
		T.it("stops short of them", function()
			local x, z, near = Crumbs.follow(PARK, 0, 3, 0, 0, 0, 1)
			T.near(z, PARK.FlockGap, 0.001)
			T.eq(x, 0)
			T.eq(near, true)
		end)
		T.it("one bread for every two, and a floor that closes in", function()
			T.eq(Crumbs.breads(PARK, 1), 1)
			T.eq(Crumbs.breads(PARK, 2), 1)
			T.eq(Crumbs.breads(PARK, 5), 3)
			T.eq(Crumbs.floor(PARK, 0), PARK.FloorFrom)
			T.eq(Crumbs.floor(PARK, 2), PARK.FloorTo)
		end)
	end)

	T.describe("Pigeon: nobody hangs in the air", function()
		T.it("comes down by itself within a second", function()
			for _, name in { "TakeOff", "TheSky" } do
				local move = Pigeon.Moves[name]
				T.truthy(move.Startup + move.Active <= 60, name)
				T.truthy(Pigeon.Moves[move.Params.Into], `{name} leads nowhere`)
				T.eq(move.Params.Into, move.Again.Move)
			end
		end)
		T.it("a strut can be hit for most of its way", function()
			for _, name in { "Strut", "VictoryLap" } do
				local move = Pigeon.Moves[name]
				local safe, whole = move.IFrames.To - move.IFrames.From, move.Startup + move.Active
				T.truthy(safe / whole <= 0.42, `{name}: {safe} of {whole} frames`)
			end
		end)
	end)
end
