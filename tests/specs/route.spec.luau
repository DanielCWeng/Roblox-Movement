local Combos = require("../../src/shared/Combos")
local FirstCombo = require("../../src/shared/Core/FirstCombo")
local ComboCue = require("../../src/shared/Core/ComboCue")
local ComboWalk = require("../../src/shared/Core/ComboWalk")
local Feel = require("../../src/shared/Config/Feel")
local MoveClass = require("../../src/shared/Core/MoveClass")
local Punches = require("../../src/shared/Core/Punches")
local Roster = require("../Roster")
local Route = require("../../src/shared/Core/Route")

return function(T)
	local function walk(id: string, steps: { string })
		local route = Route.new(Roster.All[id], steps)
		for i, step in steps do
			Route.blow(route, (string.gsub(step, "^P(%d)$", "M1_%1")), true, i * 0.5, 2)
			T.eq(route.Done, i, `step {i}`)
		end
		T.truthy(route.Finished)
		T.eq(route.Damage, #steps * 2)
	end

	T.describe("Route", function()
		for id, routes in Combos do
			T.it(`{id}: every combo can be walked to its end, and so can the first one`, function()
				for _, combo in routes do
					walk(id, combo.Steps)
				end
				walk(id, FirstCombo.of(Roster.All[id]))
			end)
		end

		T.it("a combo breaks at the step where it broke", function()
			local route = Route.new(Roster.All.Gotham, { "P1", "P2", "P3", "KnightFork", "P1" })
			Route.blow(route, "M1_1", true, 1)
			Route.blow(route, "M1_2", true, 1.3)
			Route.blow(route, "M1_2", true, 1.3)
			T.eq(route.Done, 2, "the same step again is its second hit")
			Route.blow(route, "TheRook", true, 1.6)
			T.eq(route.Broke, 3)
			T.eq(route.Done, 0)
			Route.blow(route, "M1_1", true, 2)
			T.eq(route.Broke, nil)
			Route.wait(route, 9)
			T.eq(route.Broke, 2, "waited too long")
			Route.blow(route, "M1_1", true, 10)
			Route.blow(route, "M1_2", false, 10.3)
			T.eq(route.Broke, 2, "blocked")
		end)

		T.it("the last blow's second hit belongs to it, the next punch starts anew", function()
			local route = Route.new(Roster.All.Gotham, { "P1", "KnightFork" })
			Route.blow(route, "M1_1", true, 1, 3)
			Route.blow(route, "KnightFork", true, 1.4, 2)
			Route.blow(route, "KnightFork", true, 1.5, 5)
			T.truthy(route.Finished)
			T.eq(route.Damage, 10)
			Route.blow(route, "M1_1", true, 2, 3)
			T.eq(route.Finished, false)
			T.eq(route.Damage, 3)
		end)

		T.it("it is done to one body: hitting another one begins again", function()
			local route = Route.new(Roster.All.Gotham, { "P1", "P2", "P3" })
			Route.blow(route, "M1_1", true, 1, 3, 7)
			Route.blow(route, "M1_2", true, 1.3, 3, 8)
			T.eq(route.Done, 0)
			Route.blow(route, "M1_1", true, 1.6, 3, 8)
			T.eq(route.Done, 1)
		end)

		T.it("a finished one is forgotten after a while and can be walked again", function()
			local route = Route.new(Roster.All.Gotham, { "P1" })
			Route.blow(route, "M1_1", true, 1)
			T.truthy(route.Finished)
			Route.wait(route, 1.5)
			T.truthy(route.Finished)
			Route.wait(route, 9)
			T.eq(route.Finished, false)
			T.eq(route.Broke, nil)
		end)
	end)

	T.describe("The first combo", function()
		for id, character in Roster.All do
			T.it(`{id}: three punches, and what ends it knocks them down`, function()
				local combo = FirstCombo.of(character)
				T.truthy(#combo == 8 or #combo == 4, `{#combo} steps`)
				for i = 1, 3 do
					T.eq(combo[i], `P{i}`)
				end
				T.truthy(ComboWalk.spare(character, combo) >= 2, "frames to spare")
				local last = combo[#combo]
				if last ~= "P4" then
					local move: any = character.Moves[last]
					local hit = if move.Hits then move.Hits[#move.Hits] else move.Hit
					T.truthy(hit.Down, last)
				end
				for _, step in combo do
					T.truthy(ComboWalk.button(character, step), step)
				end
			end)
		end
	end)

	T.describe("The button that lights up", function()
		local gotham = Roster.All.Gotham
		local combo = FirstCombo.of(gotham)
		local skill = combo[4]
		local function cue(done: number, changes: { [string]: any }): string?
			local route = Route.new(gotham, combo)
			route.Done = done
			local view: any = {
				HeldFrames = 60,
				CanAct = true,
				Reaches = function()
					return true
				end,
				IsReady = function()
					return true
				end,
			}
			for key, value in changes do
				view[key] = value
			end
			return ComboCue.step(route, view, 12)
		end
		local third = Punches.of(gotham).M1_3
		local function punching(frame: number): any
			return { MoveId = "M1_3", Move = third, Frame = frame, HasHit = true }
		end

		T.it("the first punch as soon as somebody is near enough, not before", function()
			T.eq(cue(0, { HeldFrames = 0 }), "P1")
			T.eq(
				cue(0, {
					Reaches = function()
						return false
					end,
				}),
				nil
			)
		end)
		T.it("the skill once the punch before it lets go, a little early", function()
			local whole = third.Startup + third.Active + third.Recovery
			T.eq(cue(3, { Running = punching(whole - 5) }), skill)
			T.eq(cue(3, { Running = punching(1) }), nil)
		end)
		T.it(
			"nothing while they would be out of their stun by then, or the skill cools down, or one lies there",
			function()
				T.eq(cue(3, { HeldFrames = 2 }), nil)
				T.eq(
					cue(3, {
						IsReady = function(step)
							return step ~= skill
						end,
					}),
					nil
				)
				T.eq(cue(3, { CanAct = false }), nil)
			end
		)
		T.it("nothing while that very blow is on its way, or it is all done", function()
			T.eq(cue(3, { Running = { MoveId = skill, Move = gotham.Moves[skill], Frame = 1, HasHit = false } }), nil)
			T.eq(cue(#combo, {}), nil)
		end)
	end)

	T.describe("What a missed skill costs", function()
		T.it("blows of one's own body leave one open longer, never by more than the most", function()
			for id, character in Roster.All do
				for moveId, move in character.Moves do
					local extra = MoveClass.missed(moveId, move)
					T.truthy(extra >= 0 and extra <= Feel.Miss.MostFrames, `{id}.{moveId}`)
				end
				for moveId, move in Punches.of(character) do
					T.eq(MoveClass.missed(moveId, move), 0, `{id}.{moveId}: punches have their own rules`)
				end
			end
			local rook = Roster.All.Gotham.Moves.TheRook
			T.truthy(MoveClass.missed("TheRook", rook) > 0)
		end)
	end)
end
