--[[
	Anna on two machines with 200 ms between them and the server: up in the saddle and off again without a pull, a whole ride with
	bends in it, the string that ends in the cow, and what an answer has to be (a step aside, a block, a jump over the knights)
	works from the other end of the line.
]]

local roblox = require("@lune/roblox")

local Anna = require("../../src/shared/Characters/Anna")
local Duel = require("./Duel")

local Vector3 = roblox.Vector3

local PING, JITTER = 0.2, 0.02
local MOVES = Anna.Moves
local PRESS = 0.2
local REACTS = 0.25 -- seconds an ordinary hand needs

local function duel(distance: number): any
	local new = Duel.new({ ping = PING, jitter = JITTER, characters = { "Anna", "Gotham" }, distance = distance })
	-- Nobody else on the table: she aims at whoever is nearest to the sights.
	local fighters = new.stage:module("server", "Fight.Fighters")
	for _, fighter in table.clone(fighters.all()) do
		if not fighter.Player then
			new.cast:onServer(fighters.remove, fighter)
		end
	end
	new:run(0.6)
	new:watch()
	return new
end

local function heard(side: any, kind: string, test: ((any) -> boolean)?): number?
	for _, entry in side.messages do
		if entry.m.Kind == kind and (not test or test(entry.m)) then
			return entry.t
		end
	end
	return nil
end

local function corrections(side: any): number
	local count = 0
	for _, entry in side.messages do
		count += if entry.m.Kind == "Correct" then 1 else 0
	end
	return count
end

-- Runs until they see it, and as long again as a hand needs.
local function seesIt(d: any, test: (any) -> boolean)
	for _ = 1, 90 do
		d:run(1 / 60)
		if heard(d.b, "Start", test) then
			d:run(REACTS)
			return
		end
	end
	error("they never saw it: " .. Duel.text(d.b), 2)
end

return function(T: any)
	T.describe("the cow at 200 ms", function()
		T.it("up, a ride with bends in it, and off again: nobody is pulled back", function()
			local d = duel(60)
			d.a:script(`{PRESS} R, 0.9 W:2.2, 1.6 D:0.7, 2.4 A:0.6, 3.4 R`)
			d:run(PRESS + MOVES.HopOn.Startup / 60 + 0.12)
			T.eq(d.a.modules.Own.Slots[1], "Headbutt", "her buttons, on her own screen")
			d:run(2.4)
			T.eq(d.a.fighter.Style, "Riding")
			T.eq(corrections(d.a), 0, "corrections on the ride")
			d:run(1.6)
			T.eq(d.a.fighter.Style, nil)
			T.eq(d.a.modules.Own.Slots[1], "TheCow")
			T.eq(corrections(d.a), 0, "corrections")
			T.eq(d:problems(), "")
		end)

		T.it("three punches and the cow", function()
			local d = duel(5)
			d.a:script("0.2 M1:1.05, 1.45 One")
			d:run(3.4)
			T.truthy(
				heard(d.b, "Hit", function(m)
					return m.Move == "TheCow"
				end),
				"the cow came too late: " .. Duel.text(d.a)
			)
			T.eq(d:problems(), "")
		end)

		for _, answer in { "a step aside", "a block", "nothing" } do
			T.it(`{answer} against the cow`, function()
				local d = duel(20)
				local health = d.b.fighter.State.hp
				d.a:script(`{PRESS} One`)
				seesIt(d, function(m)
					return m.Move == "TheCow"
				end)
				if answer == "a step aside" then
					d.b:script("0 Q+D")
				elseif answer == "a block" then
					d.b:script("0 F:1.4")
				end
				d:run(2)
				if answer == "nothing" then
					T.truthy(d.b.fighter.State.hp < health - 5, "she ran past: " .. Duel.text(d.b))
				elseif answer == "a block" then
					T.truthy(d.b.fighter.State.hp > health - 2, `a block didn't help: {Duel.text(d.b)}`)
				else
					T.eq(d.b.fighter.State.hp, health, `a step aside didn't help: {Duel.text(d.b)}`)
				end
				T.eq(d:problems(), "")
			end)
		end

		T.it("a jump on their own screen saves them from the knights", function()
			local move = MOVES.TwoKnights
			-- When a knight is about to pass them, on their screen: half a ping after the server.
			local passes = 0.5 + PING + (move.Startup + move.Params.OutFrames + move.Params.StandFrames + 3) / 60
			for _, jumps in { true, false } do
				local d = duel(9)
				-- She turns to the right, so that they stand beside her, in the lane.
				d.a.player:aim(Vector3.new(100, 0, 0))
				d.a:script("0.05 W:0.1, 0.5 Three")
				if jumps then
					d.b:script(`{passes - 0.1} Space`)
				end
				local health = d.b.fighter.State.hp
				d:run(2.6)
				if jumps then
					T.eq(d.b.fighter.State.hp, health, "hit in the air: " .. Duel.text(d.b))
				else
					T.truthy(d.b.fighter.State.hp < health - 5, "they stood in the lane: " .. Duel.text(d.b))
				end
				T.eq(d:problems(), "")
			end
		end)

		T.it("Hop Off holds them long enough for a string", function()
			local d = duel(12)
			d.a:script(`{PRESS} R, 2.0 R, 2.35 W:0.5, 2.5 M1:1`)
			local health = d.b.fighter.State.hp
			d:run(4.4)
			local off = heard(d.b, "Hit", function(m)
				return m.Move == "HopOff"
			end)
			T.truthy(off, "the cow missed them: " .. Duel.text(d.b))
			T.truthy(
				heard(d.b, "Hit", function(m)
					return string.find(m.Move or "", "^M1_") ~= nil
				end),
				"no punch after it: " .. Duel.text(d.b)
			)
			T.truthy(d.b.fighter.State.hp < health - 6)
			T.eq(d:problems(), "")
		end)
	end)
end
