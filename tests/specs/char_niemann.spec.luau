-- Wild Card's pure modules, and that his data keeps the promises of docs/v3/characters/niemann.md.
local CardBag = require("../../src/shared/Core/CardBag")
local Flaps = require("../../src/shared/Core/Flaps")
local Niemann = require("../../src/shared/Characters/Niemann") :: any
local Paced = require("../../src/shared/Core/Paced")
local Scenes = require("../../src/client/Characters/Niemann/Scenes") :: any
local ShowRounds = require("../../src/shared/Core/ShowRounds")

local params = Niemann.Domain.Params

local function first(): number
	return 1
end

return function(T)
	T.describe("Wild Card's bag of cards", function()
		local ids = {}
		for _, card in Niemann.Passive.Params.Cards do
			table.insert(ids, card.Id)
		end

		T.it("has five, and every one comes up once before any comes back", function()
			T.eq(#ids, 5)
			local seed = 7
			local function pick(n: number): number
				seed = (seed * 1103515245 + 12345) % 2147483648
				return math.floor(seed / 65536) % n + 1
			end
			local bag = CardBag.new(ids)
			local last
			for _ = 1, 40 do
				local seen, count = {}, 0
				for _ = 1, 5 do
					local id = CardBag.draw(bag, pick)
					T.falsy(id == last, "the same card twice in a row")
					last = id
					count += if seen[id] then 0 else 1
					seen[id] = true
				end
				T.eq(count, 5)
			end
		end)
		T.it("doesn't change the list it was made from", function()
			local bag = CardBag.new(ids)
			CardBag.draw(bag, first)
			T.eq(#ids, 5)
		end)
		T.it("works with a single card", function()
			local bag = CardBag.new({ "Only" })
			T.eq(CardBag.draw(bag, first), "Only")
			T.eq(CardBag.draw(bag, first), "Only")
		end)
	end)

	T.describe("Wild Card's show", function()
		local function started(): ShowRounds.Show
			local show = ShowRounds.new(params)
			ShowRounds.begin(show, 100)
			return show
		end

		T.it("two different show moves win a round, and one round wins the show", function()
			local show = started()
			T.eq(ShowRounds.land(show, "FlickedPawn"), nil)
			T.eq(ShowRounds.land(show, "FlickedPawn"), nil, "the same one again")
			T.falsy(ShowRounds.isOver(show))
			T.eq(ShowRounds.land(show, "GrandEntrance"), "Won")
			T.truthy(ShowRounds.isOver(show))
			T.eq(ShowRounds.lamps(show), "W---")
			T.eq(ShowRounds.stop(show), nil, "it is decided")
		end)
		T.it("two stops win it for the others", function()
			local show = started()
			ShowRounds.land(show, "FlickedPawn")
			T.eq(ShowRounds.stop(show), nil)
			T.eq(ShowRounds.stop(show), "Lost")
			T.falsy(ShowRounds.isOver(show))
			ShowRounds.begin(show, 120)
			T.eq(ShowRounds.lamps(show), "LR--")
			T.eq(ShowRounds.stop(show), nil, "the count starts over")
			T.eq(ShowRounds.land(show, "FlickedPawn"), nil)
		end)
		T.it("the clock is on their side, and after the fourth it is over", function()
			local show = started()
			for round = 1, 4 do
				T.eq(show.Number, round)
				T.eq(ShowRounds.tick(show, show.EndsAt - 0.01), nil)
				T.eq(ShowRounds.tick(show, show.EndsAt), "Lost")
				T.eq(ShowRounds.tick(show, show.EndsAt + 1), nil, "only once")
				T.eq(ShowRounds.isOver(show), round == 4)
				if round < 4 then
					ShowRounds.begin(show, show.EndsAt + 2)
				end
			end
			T.eq(ShowRounds.lamps(show), "LLLL")
		end)
	end)

	T.describe("Wild Card's data", function()
		T.it("every show move says so on its button", function()
			for _, id in Niemann.Slots do
				T.truthy(table.find(Niemann.Moves[id].Labels, "SHOW MOVE"), id)
			end
		end)
		T.it("the silence after the tap is longer than the stun of it", function()
			for _, id in { "SpeaksForItself", "Louder" } do
				local p = Niemann.Moves[id].Params
				T.truthy(p.DelayFrames >= p.TapStun + 15, `{id}: they need time to do something about it`)
			end
		end)
		T.it("the ride ends inside its own armour and hits the whole way down", function()
			local move = Niemann.Moves.Rollercoaster
			local last = move.Motion[#move.Motion]
			T.eq(last.At + last.Frames, move.Startup + move.Active)
			T.eq(move.Armour.To, move.Startup + move.Active)
			for i = 2, #move.Motion do
				T.truthy(move.Motion[i].At > move.Motion[i - 1].At)
			end
		end)
		T.it("the tent is down before the camera is back on the map", function()
			for _, name in { "Awakening", "AwakeningEarly" } do
				local timing = Niemann.Scenes[name]
				T.truthy(timing.Marks.Out + 0.6 <= timing.Marks.Return + 0.001, name)
				T.truthy(timing.ShortMarks.Out + 0.6 <= timing.ShortMarks.Return + 0.001, name)
			end
		end)
		T.it("each result has its own words", function()
			local function lastWords(name: string): any
				local shots = Scenes[name].Shots
				return shots[#shots].Caption
			end
			T.falsy(lastWords("Round") == lastWords("RoundLost"))
			T.eq(#Scenes.Awakening.Shots, 6, "the reworded scene left the first one alone")
		end)
	end)

	T.describe("Wild Card's results board", function()
		T.it("starts with the old line and ends with the new one, however long they are", function()
			for _, pair in { { "ROUND 1", "ROUND 1 LOST" }, { "KNIGHT VISITOR", "BYE" }, { "", "WILD CARD" } } do
				T.eq(Flaps.text(pair[1], pair[2], 0), pair[1])
				T.eq(Flaps.text(pair[1], pair[2], 1), pair[2])
			end
		end)
		T.it("turns from the left, and a letter that stays the same doesn't turn", function()
			local half = Flaps.text("AAAAAAAAAA", "BBBBBBBBBB", 0.5)
			T.eq(half:sub(1, 1), "B")
			T.eq(half:sub(-1), "A")
			for step = 1, 9 do
				T.eq(Flaps.text("ROUND 1", "ROUND 2", step / 10):sub(1, 6), "ROUND ")
			end
		end)
		T.it("shows the same letters to everybody", function()
			T.eq(Flaps.text("BORED KING", "WILD CARD", 0.4), Flaps.text("BORED KING", "WILD CARD", 0.4))
		end)
	end)

	T.describe("The card that makes him faster", function()
		local plain = { Id = "Somebody", Sprint = 30 }

		T.it("changes how fast he is and nothing else", function()
			local fast = Paced.of(plain, 1.1, 16, 26)
			T.near(fast.Walk, 17.6)
			T.near(fast.Sprint, 33)
			T.eq(fast.Id, "Somebody")
			T.eq(plain.Walk, nil)
		end)
		T.it("gives the same copy every time, and himself at the ordinary speed", function()
			T.eq(Paced.of(plain, 1.1, 16, 26), Paced.of(plain, 1.1, 16, 26))
			T.eq(Paced.of(plain, 1, 16, 26), plain)
		end)
	end)
end
