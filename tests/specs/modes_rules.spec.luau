-- The pure rules around the fight: levels, rating, tasks, duels, payouts, tips, settings.

local Blame = require("../../src/shared/Core/Blame")
local Config = require("../../src/shared/Config")
local DuelScore = require("../../src/shared/Core/DuelScore")
local Levels = require("../../src/shared/Core/Levels")
local Payout = require("../../src/shared/Core/Payout")
local Rating = require("../../src/shared/Core/Rating")
local Roster = require("../Roster")
local SettingValue = require("../../src/shared/Core/SettingValue")
local Tasks = require("../../src/shared/Core/Tasks")
local Tips = require("../../src/shared/Core/Tips")

local Game = Config.Game

return function(T)
	T.describe("Levels", function()
		T.it("cost 200 + 40 n", function()
			local level, into, cost = Levels.of(0, Game.Xp)
			T.eq(level, 1)
			T.eq(into, 0)
			T.eq(cost, 240)
			T.eq(Levels.of(239, Game.Xp), 1)
			T.eq(Levels.of(240, Game.Xp), 2)
			level, into, cost = Levels.of(240 + 280 + 5, Game.Xp)
			T.eq(level, 3)
			T.eq(into, 5)
			T.eq(cost, 320)
		end)
		T.it("ranks begin exactly at their number", function()
			for i, rank in Game.Ranks do
				T.eq(Levels.rank(rank.At, Game.Ranks), i)
				if i > 1 then
					T.eq(Levels.rank(rank.At - 1, Game.Ranks), i - 1)
				end
			end
		end)
	end)

	T.describe("Rating", function()
		local rules = Game.Duel.Rating
		T.it("is even between equals", function()
			T.eq(Rating.change(1000, 1000, 1, 0, rules), 16)
			T.eq(Rating.change(1000, 1000, 0, 0, rules), -16)
			T.eq(Rating.change(1000, 1000, 0.5, 0, rules), 0)
			T.eq(Rating.change(1000, 1000, 1, 30, rules), 8)
		end)
		T.it("rewards the outsider and always the winner", function()
			T.truthy(Rating.change(1000, 1400, 1, 0, rules) > 28)
			T.eq(Rating.change(2400, 1000, 1, 100, rules), 1)
			T.eq(Rating.change(1000, 1400, 0.5, 0, rules) > 0, true)
		end)
		T.it("stops at the floor", function()
			T.eq(Rating.change(105, 105, 0, 0, rules), -5)
			T.eq(Rating.change(100, 100, 0, 0, rules), 0)
		end)
	end)

	T.describe("Tasks", function()
		T.it("three different ones a day, the same for everybody, and all within a round", function()
			local days = #Game.Tasks // Game.TasksPerDay
			for round = 6000, 6100 do
				local seen, count = {}, 0
				for day = round * days, round * days + days - 1 do
					local today = Tasks.of(day, Game.Tasks, Game.TasksPerDay)
					local again = Tasks.of(day, Game.Tasks, Game.TasksPerDay)
					T.eq(#today, 3)
					for i, job in today do
						T.eq(again[i], job)
						T.falsy(seen[job.Id], `{job.Id} twice`)
						seen[job.Id] = true
						count += 1
					end
				end
				T.eq(count, days * Game.TasksPerDay)
			end
		end)
		T.it("the days aren't all alike", function()
			local seen = {}
			for day = 20000, 20200 do
				for _, job in Tasks.of(day, Game.Tasks, 3) do
					seen[job.Id] = (seen[job.Id] or 0) + 1
				end
			end
			for _, job in Game.Tasks do
				T.truthy((seen[job.Id] or 0) > 30, `{job.Id} came {seen[job.Id]} times in 201 days`)
			end
		end)
		T.it("counts sums, bests and keys, and pays once", function()
			local today = {
				{ Id = "Knockouts", Text = "", Goal = 2 },
				{ Id = "Characters", Text = "", Goal = 2 },
				{ Id = "Streak", Text = "", Goal = 4 },
			}
			local saved = { Day = 1, Progress = {}, Paid = {} }
			local function count(id, amount, key): string?
				local _, done = Tasks.count(saved, today, id, amount, key)
				return if done then done.Id else nil
			end
			T.eq(count("Knockouts", 1), nil)
			T.eq(count("Knockouts", 1), "Knockouts")
			T.eq(count("Knockouts", 1), nil)
			T.eq(count("Characters", 1, "Gotham"), nil)
			T.eq(count("Characters", 1, "Gotham"), nil)
			T.eq(count("Characters", 1, "Magnus"), "Characters")
			T.eq(count("Streak", 3), nil)
			T.eq(count("Streak", 2), nil)
			T.eq(Tasks.progress(saved, today[3]), 3)
			T.eq(count("Streak", 4), "Streak")
			T.eq(count("Dodges", 1), nil)
			Tasks.turn(saved, 2)
			T.eq(Tasks.progress(saved, today[1]), 0)
			T.eq(#saved.Paid, 0)
		end)
	end)

	T.describe("Duel score", function()
		local rules = Game.Duel
		T.it("two rounds win", function()
			local score = DuelScore.new()
			T.falsy(DuelScore.decides(score, 1, rules))
			T.eq(DuelScore.round(score, 1, rules), "Next")
			T.truthy(DuelScore.decides(score, 1, rules))
			T.falsy(DuelScore.decides(score, 2, rules))
			T.eq(DuelScore.round(score, 2, rules), "Next")
			local over, who = DuelScore.round(score, 2, rules)
			T.eq(over, "Won")
			T.eq(who, 2)
			T.eq(score.Round, 3)
		end)
		T.it("a drawn round is played again, the second one ends it", function()
			local score = DuelScore.new()
			T.eq(DuelScore.round(score, nil, rules), "Next")
			T.eq(DuelScore.round(score, 1, rules), "Next")
			T.eq(DuelScore.round(score, nil, rules), "Drawn")
		end)
	end)

	T.describe("Blame", function()
		T.it("adds up by person and by move, and forgets", function()
			local ledger = {}
			Blame.note(ledger, "A", "M1_1", 5, 0, 15)
			Blame.note(ledger, "A", "TheRook", 20, 3, 15)
			Blame.note(ledger, "B", "M1_1", 30, 10, 15)
			Blame.note(ledger, "A", "M1_1", 4, 12, 15)
			local people = Blame.people(ledger, 12, 15)
			T.eq(people[1].By, "B")
			T.eq(people[2].Amount, 29)
			T.eq(people[2].Last, 12)
			T.eq(Blame.moves(ledger, "A", 12, 15)[1].Move, "TheRook")
			T.eq(Blame.moves(ledger, nil, 12, 15)[1].Amount, 39)
			T.eq(#Blame.people(ledger, 20, 9), 1)
			Blame.note(ledger, "A", "M1_1", 1, 16, 15)
			T.eq(#ledger, 4)
		end)
	end)

	T.describe("Payout", function()
		T.it("five full ones in ten minutes, then a tenth, then full again", function()
			local times = {}
			for i = 1, 5 do
				T.eq(Payout.share(times, i, Game.Xp), 1)
			end
			T.eq(Payout.share(times, 6, Game.Xp), 0.1)
			T.eq(Payout.share(times, 602, Game.Xp), 1)
			T.eq(Payout.share(times, 602, Game.Xp), 0.1)
		end)
	end)

	T.describe("Tips", function()
		local texts = Game.KnockoutCard.Tips
		T.it("the first that fits, never twice in a row", function()
			local facts = { FromBehind = true, Attackers = 2, Escape = 7.9 }
			T.eq(Tips.pick(facts, nil, texts), "FromBehind")
			local id, text = Tips.pick(facts, "FromBehind", texts)
			T.eq(id, "Escape")
			T.eq(text, "You had 7 s on your clock. Dash while you're down.")
			T.eq(Tips.pick({ Attackers = 1 }, nil, texts), nil)
		end)
		T.it("every rule has its text", function()
			for id, facts in
				{
					GuardBroken = { GuardBroken = true, Attackers = 1 },
					FromBehind = { FromBehind = true, Attackers = 1 },
					CantBlock = { CantBlock = "The Pin", Attackers = 1 },
					Escape = { Escape = 9, Attackers = 1 },
					Awakening = { AwakeningReady = true, Attackers = 1 },
					Whiff = { Whiff = "THE ROOOOK!", Attackers = 1 },
					TwoAttackers = { Attackers = 2 },
				} :: { [string]: any }
			do
				local got, text = Tips.pick(facts, nil, texts)
				T.eq(got, id)
				T.truthy(text and #text < 90, text)
			end
		end)
	end)

	T.describe("Setting values", function()
		local byId = {}
		for _, setting in Config.Settings do
			byId[setting.Id] = setting
		end
		T.it("every default is allowed", function()
			for id, setting in byId do
				T.truthy(SettingValue.check(setting, setting.Default) ~= nil, id)
			end
		end)
		T.it("refuses what isn't in the list", function()
			local function bad(id: string, value: any)
				T.eq(SettingValue.check(byId[id], value), nil, `{id} = {tostring(value)}`)
			end
			bad("Volume", 1.2)
			bad("Volume", -1)
			bad("Volume", 0 / 0)
			bad("Volume", math.huge)
			bad("Volume", "loud")
			bad("Volume", {})
			bad("Scenes", "Never")
			bad("ShiftLock", 1)
			bad("ButtonPlaces", { M1 = { 1, 2000 } })
			bad("ButtonPlaces", { M1 = "left" })
			bad("ButtonPlaces", { { 1, 2 } })
			bad("ButtonPlaces", "none")
			bad("ButtonPlaces", { M1 = { 0 / 0, 1 } })
			T.eq(SettingValue.check(byId.ButtonPlaces, { M1 = { 850.4, 720 } }).M1[1], 850)
		end)
	end)

	T.describe("What the game gives", function()
		T.it("the lesson's steps, partners and joinable emotes exist", function()
			for _, step in Game.Tutorial.Steps do
				T.truthy(table.find(Config.Practice.Dummy.Modes, step.Dummy), step.Id)
			end
			T.truthy(Roster.All[Game.Tutorial.Character].Moves[Game.Tutorial.SkillMove])
			for _, partner in Game.LonelyServer.Partners do
				T.truthy(Roster.All[partner.Character], partner.Character)
			end
			for _, step in Config.Practice.Sparring.Ladder do
				T.truthy(Config.Practice.Sparring.Difficulties[step], step)
			end
			local emotes = {}
			for _, good in Config.Goods do
				emotes[good.Id] = good.Kind == "Emote" or nil
			end
			for _, character in Roster.All do
				for _, emote in character.Emotes or {} do
					emotes[emote.Id] = true
				end
			end
			for id in Game.Emotes.Joinable do
				T.truthy(emotes[id], id)
			end
		end)
		T.it("no two titles share an id", function()
			local seen = {}
			local function add(id: string)
				T.falsy(seen[id], id)
				seen[id] = true
			end
			for _, rank in Game.Ranks do
				add(rank.Name)
			end
			for _, title in Game.Titles do
				add(title.Id)
			end
			for _, character in Roster.All do
				for _, title in character.Titles or {} do
					add(title.Id)
				end
			end
		end)
	end)
end
