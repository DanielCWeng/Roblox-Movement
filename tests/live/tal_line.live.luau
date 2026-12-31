--[[
	Tal on a slow line: 200 ms there and back for both. His pieces lie at the same place on both machines, he stands where his piece
	lay, and whoever sees a move of his coming and answers it like a person, REACTS seconds after it was on their screen, is all right.
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local PING = 0.2
local REACTS = 0.22 -- seconds from seeing to pressing
local PRESS = 0.2
local CHIP = 3 -- health a block may cost

return function(T: any)
	local duel: any
	local landed: { string } = {}

	-- Tal at 0, 0 and somebody `studs` ahead of him, both as good as new. Everything that lands is written down as "MoveId Outcome".
	local function meet(studs: number, enemy: string?)
		if not duel then
			duel = Duel.new({ ping = PING, characters = { "Tal", "Gotham" }, distance = studs })
			duel.cast:onServer(function()
				duel.stage:module("server", "Events").HitLanded:Connect(function(blow)
					table.insert(landed, `{blow.MoveId} {blow.Outcome}`)
				end)
				local fighters = duel.stage:module("server", "Fight.Fighters")
				for _, fighter in table.clone(fighters.all()) do
					if not fighter.Player then
						fighters.remove(fighter) -- the king of the Board stands in the way of things
					end
				end
			end)
		end
		local places = {
			{ duel.a, "Tal", CFrame.new() },
			{ duel.b, enemy or "Gotham", CFrame.new(0, 0, -studs) * CFrame.Angles(0, math.pi, 0) },
		}
		for _, place in places do
			local side, character, at = table.unpack(place)
			duel.cast:become(side.player, "Fischer", at) -- somebody else for a moment: then every button is ready again
			side.fighter = duel.cast:become(side.player, character, at)
		end
		duel:run(1)
		duel.a.player:aim(Vector3.new(0, 3, -100))
		duel.b.player:aim(Vector3.new(0, 3, 100))
		duel:run(0.3)
		duel:watch()
		table.clear(landed)
	end

	local function corrections(side: any): number
		local count = 0
		for _, entry in side.messages do
			count += if entry.m.Kind == "Correct" then 1 else 0
		end
		return count
	end

	-- Runs on until `side` has heard that the move has begun, and then for as long as a person needs to do something about it.
	local function sees(side: any, moveId: string)
		for _ = 1, 240 do
			for _, entry in side.messages do
				if entry.m.Kind == "Start" and entry.m.Move == moveId then
					duel:run(REACTS)
					return
				end
			end
			duel:run(1 / 60)
		end
		error(`{side.name} never sees {moveId}: {Duel.text(side)}`)
	end

	local function count(wanted: string): number
		local found = 0
		for _, one in landed do
			found += if one == wanted then 1 else 0
		end
		return found
	end

	local function lost(side: any): number
		return side.fighter.State.maxHp - side.fighter.State.hp
	end

	T.describe("Tal at 200 ms", function()
		T.it("a present, and it comes home through them", function()
			meet(14)
			duel.a:script(`{PRESS} One, {PRESS + 0.9} R`)
			duel:run(2.4)
			T.eq(count("SmallPresent Hit"), 1, table.concat(landed, ", "))
			T.eq(count("ComeBack Hit"), 1, table.concat(landed, ", "))
			T.eq(corrections(duel.a), 0, "corrections")
			T.eq(duel:problems(), "")
		end)

		T.it("he stands where his piece lay, on both machines", function()
			meet(14)
			duel.a:script(`{PRESS} One, {PRESS + 0.9} Three`)
			duel:run(2.4)
			local now = duel:now()
			local own, server = duel.a:at("own", now).at, duel.a:at("server", now).at
			assert(own.Z < -16, `he is at {own}`)
			assert((own - server).Magnitude < 2, `{(own - server).Magnitude} studs apart`)
			T.eq(corrections(duel.a), 0, "corrections")
			T.eq(duel:problems(), "")
		end)

		T.it("the hippo brings them to him, and their own machine agrees", function()
			meet(20)
			duel.a:script(`{PRESS} Two`)
			duel:run(3)
			T.eq(count("Hippo Hit"), 1, table.concat(landed, ", "))
			local now = duel:now()
			local own, server = duel.b:at("own", now).at, duel.b:at("server", now).at
			assert(own.Z > -13, `they are at {own}`)
			assert((own - server).Magnitude < 2, `{(own - server).Magnitude} studs apart`)
			T.eq(corrections(duel.b), 0, "corrections")
			T.eq(duel:problems(), "")
		end)

		T.it("the stare holds whoever goes on looking", function()
			meet(18)
			duel.a:script(`{PRESS} Four`)
			duel:run(2)
			T.eq(count("Stare Hit"), 1, table.concat(landed, ", "))
			T.eq(duel:problems(), "")
		end)

		T.it("whoever turns the view away in time isn't held", function()
			meet(18)
			duel.a:script(`{PRESS} Four`)
			sees(duel.b, "Stare")
			duel.b.player:aim(Vector3.new(0, 3, -200))
			duel:run(2)
			T.eq(count("Stare Hit"), 0, table.concat(landed, ", "))
			T.eq(lost(duel.b), 0)
			T.eq(duel:problems(), "")
		end)

		for _, answer in
			{
				{ What = "the present is blocked", Studs = 18, Keys = "One", Move = "SmallPresent", Answer = "F:1" },
				{ What = "one steps out of its way", Studs = 26, Keys = "One", Move = "SmallPresent", Answer = "Q+D" },
				{ What = "one dashes off the mud", Studs = 18, Keys = "Two", Move = "Hippo", Answer = "Q+D" },
				{ What = "one walks off the mud", Studs = 18, Keys = "Two", Move = "Hippo", Answer = "D:0.6" },
			}
		do
			T.it(answer.What, function()
				meet(answer.Studs)
				duel.a:script(`{PRESS} {answer.Keys}`)
				sees(duel.b, answer.Move)
				duel.b:script(`0 {answer.Answer}`)
				duel:run(2.4)
				-- A blow whose answer was on the way already is taken back (Body/LateDefence): what counts is what is left of them.
				assert(lost(duel.b) <= CHIP, `{lost(duel.b)} health lost: {table.concat(landed, ", ")}`)
				T.eq(duel:problems(), "")
			end)
		end
	end)
end
