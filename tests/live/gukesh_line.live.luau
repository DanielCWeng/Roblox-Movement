--[[
	Gukesh on a slow line: 200 ms there and back for both. What he counts is what he gets, he stands where his king stood on both
	machines, and whoever sees a move of his coming and answers it like a person, REACTS seconds after it was on their screen, is all right.
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local PING = 0.2
local REACTS = 0.22 -- seconds from seeing to pressing
local PRESS = 0.2
local CHIP = 5 -- health a block of all five costs: a quarter of 4 x 2 and of the last one, which grows with each move counted

return function(T: any)
	local duel: any
	local landed: { string } = {}

	-- Gukesh at 0, 0 and somebody `studs` ahead of him, both as good as new. Everything that lands is written down as "MoveId Outcome".
	local function meet(studs: number, enemy: string?)
		if not duel then
			duel = Duel.new({ ping = PING, characters = { "Gukesh", "Gotham" }, distance = studs })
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
			{ duel.a, "Gukesh", CFrame.new() },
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

	-- Runs on until `side` has heard a message for which `test` is true, and then for as long as a person needs to press something.
	local function sees(duel: any, side: any, what: string, test: (any) -> boolean)
		for _ = 1, 240 do
			for _, entry in side.messages do
				if test(entry.m) then
					duel:run(REACTS)
					return
				end
			end
			duel:run(1 / 60)
		end
		error(`{side.name} never sees {what}: {Duel.text(side)}`)
	end
	local function begins(moveId: string): (any) -> boolean
		return function(message)
			return message.Kind == "Start" and message.Move == moveId
		end
	end
	local function shows(cue: string): (any) -> boolean
		return function(message)
			return message.Kind == "Show" and message.Cue == cue
		end
	end

	local function count(landed: { string }, wanted: string): number
		local found = 0
		for _, one in landed do
			found += if one == wanted then 1 else 0
		end
		return found
	end

	T.describe("Gukesh at 200 ms", function()
		T.it("as many blows as he has counted", function()
			meet(10)
			duel.a:script(`{PRESS} Two:1.2`)
			duel:run(3.4)
			local counted = 0
			for _, entry in duel.a.messages do
				if shows("Deeper")(entry.m) then
					counted = math.max(counted, entry.m.Data.Count)
				end
			end
			assert(counted >= 3 and counted <= 5, `{counted} counted in 1.2 s`)
			T.eq(count(landed, "FiveBlows Hit"), counted, table.concat(landed, ", "))
			T.eq(corrections(duel.a), 0, "corrections")
			T.eq(duel:problems(), "")
		end)

		T.it("he stands where his king stood, on both machines", function()
			meet(14)
			duel.a:script(`{PRESS} Three, {PRESS + 0.95} Three`)
			duel:run(2.4)
			T.eq(count(landed, "KingGoes Hit"), 1)
			T.eq(count(landed, "KingHere Hit"), 1, table.concat(landed, ", "))
			local now = duel:now()
			local own, server = duel.a:at("own", now).at, duel.a:at("server", now).at
			assert(own.Z < -7, `he is at {own}`)
			assert((own - server).Magnitude < 2, `{(own - server).Magnitude} studs apart`)
			T.eq(corrections(duel.a), 0, "corrections")
			T.eq(duel:problems(), "")
		end)

		T.it("Eyes Closed answers a slam he has seen begin", function()
			meet(9, "Magnus")
			duel.b:script(`{PRESS} One`)
			sees(duel, duel.a, "the slam", begins("TableSlam"))
			duel.a:script("0 Four")
			duel:run(1.6)
			T.eq(count(landed, "TableSlam Countered"), 1, table.concat(landed, ", "))
			T.eq(count(landed, "TheAnswer Hit"), 1, table.concat(landed, ", "))
			T.eq(duel:problems(), "")
		end)

		for _, answer in
			{
				{ What = "The Long Line is blocked", Studs = 16, Keys = "One", Move = "LongLine", Answer = "F:1" },
				{ What = "one steps off The Long Line", Studs = 20, Keys = "One", Move = "LongLine", Answer = "Q+D" },
				{ What = "the king is blocked", Studs = 16, Keys = "Three", Move = "KingGoes", Answer = "F:1.4" },
				{
					What = "one walks out of the king's way",
					Studs = 18,
					Keys = "Three",
					Move = "KingGoes",
					Answer = "D:0.8",
				},
				{
					What = "all five moves are blocked",
					Studs = 16,
					Keys = "Two:1.8",
					Move = "FiveDeep",
					Answer = "F:3",
				},
				{ What = "whoever waits before closed eyes is safe", Studs = 7, Keys = "Four", Move = "EyesClosed" },
			}
		do
			T.it(answer.What, function()
				meet(answer.Studs)
				duel.a:script(`{PRESS} {answer.Keys}`)
				sees(duel, duel.b, answer.Move, begins(answer.Move))
				if answer.Answer then
					duel.b:script(`0 {answer.Answer}`)
				end
				duel:run(3)
				-- A blow whose answer was on the way already is taken back (Body/LateDefence): what counts is what is left of them.
				local state = duel.b.fighter.State
				local lost = state.maxHp - state.hp
				assert(lost <= CHIP, `{lost} health lost: {table.concat(landed, ", ")}`)
				T.eq(duel:problems(), "")
			end)
		end

		T.it("he sits: one runs up and punches him out of it", function()
			meet(14)
			duel.a:script(`{PRESS} Two:1.8`)
			sees(duel, duel.b, "FiveDeep", begins("FiveDeep"))
			duel.b:script("0 W:1, 0.35 M1, 0.5 M1, 0.65 M1, 0.8 M1")
			duel:run(2.6)
			T.eq(count(landed, "FiveBlows Hit"), 0, table.concat(landed, ", "))
			assert(#landed > 0, "nobody hit anybody")
		end)

		T.it("the third light: a dash leaves the square", function()
			meet(16)
			duel.a:script(`{PRESS} R`)
			sees(duel, duel.b, "the lights", shows("LightsOn"))
			duel.b:script("0 M1, 0.6 M1, 1.2 F:0.1")
			sees(duel, duel.b, "the square", shows("SquareCloses"))
			duel.b:script("0 Q+S")
			duel:run(1.4)
			T.eq(count(landed, "ThreeAhead Hit"), 0, table.concat(landed, ", "))
		end)

		T.it("the third light: whoever stays is struck", function()
			meet(16)
			duel.a:script(`{PRESS} R`)
			sees(duel, duel.b, "the lights", shows("LightsOn"))
			duel.b:script("0 M1, 0.6 M1, 1.2 F:0.1")
			duel:run(3)
			T.eq(count(landed, "ThreeAhead Hit"), 1, table.concat(landed, ", "))
		end)
	end)
end
