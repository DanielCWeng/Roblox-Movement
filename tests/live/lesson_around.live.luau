--[[
	Everything around a lesson: skipping at every step, several learners at once, nobody who can disturb them, falling, leaving,
	what it pays and how often, when it is offered. The learners are guests (Crowd.luau); how it is to follow it on the screen:
	lesson.live.luau.
]]

local Config = require("../../src/shared/Config")
local Crowd = require("./Crowd")
local FighterState = require("../../src/shared/Core/FighterState")
local roblox = require("@lune/roblox")

local Game = Config.Game
local Vector3 = roblox.Vector3
local STEPS = 11
local OFTEN = 0.35 -- seconds between two presses of "Skip"
local QUICK = {
	"Game.Tutorial.WalkSeconds=2",
	"Game.Tutorial.ShowAfterSeconds=1",
	"Game.Tutorial.MaxSecondsPerStep=2",
	"Game.Tutorial.ShowSeconds=1",
}

return function(T)
	local function town(count: number, more: { [string]: any }?): (any, { any })
		local options = table.clone(more or {})
		options.guests = count
		local crowd = Crowd.new(options)
		for _, guest in crowd.guests do
			guest:enter("Gotham")
		end
		crowd:wait(0.4)
		for i, guest in crowd.guests do
			if not options.map then
				guest:stand(i * 8, 0)
			end
		end
		crowd:wait(Game.Spawn.ChangeOutOfCombatSeconds)
		return crowd, crowd.guests
	end
	local function clean(crowd: any)
		T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
	end
	local function learn(crowd: any, guest: any, id: string?)
		guest:ask("Learn", id or "Gotham")
		T.truthy(
			crowd:waitFor(4, function()
				return guest.state.Tutorial ~= nil
			end),
			`{guest.name} learns`
		)
		crowd:wait(0.2)
	end
	-- Everybody who only exists for a lesson: kings and doubles.
	local function extras(crowd: any): number
		local count = 0
		for _, fighter in crowd.fighters.all() do
			if not fighter.Player and string.find(fighter.Arena, "^Lesson") then
				count += 1
			end
		end
		return count
	end
	local function mayHurt(crowd: any, a: any, b: any): boolean
		return crowd:run(function()
			crowd.fighters.endProtection(a)
			crowd.fighters.endProtection(b)
			return crowd.fighters.canHurt(a, b)
		end)
	end
	local function isHome(crowd: any, guest: any)
		T.eq(guest.state.Tutorial, nil)
		T.eq(guest.state.Phase, "Playing")
		T.eq(guest:fighter().Arena, "Town")
		T.eq(guest:fighter().State.dead, false)
		T.eq(next(guest:fighter().Training), nil)
		T.eq(crowd:get("Modes.Town").isBusy(guest.player), false)
	end

	T.describe("The lesson", function()
		T.it("can be skipped step by step, and as a whole from every step", function()
			local crowd, guests = town(1)
			local guest = guests[1]
			local home = guest:fighter().Root.Position
			for last = 1, STEPS do
				learn(crowd, guest)
				for index = 1, last - 1 do
					T.eq(guest.state.Tutorial.Index, index)
					guest:ask("Lesson", "Next")
					T.truthy(
						crowd:waitFor(6, function()
							return guest.state.Tutorial.Index == index + 1
						end),
						`from step {index}`
					)
					crowd:wait(OFTEN)
				end
				guest:ask("Lesson", "Stop")
				crowd:wait(0.5)
				isHome(crowd, guest)
				T.eq(extras(crowd), 0, "king and double are gone")
				T.truthy((guest:fighter().Root.Position - home).Magnitude < 12, "back where they were")
				T.truthy((guest:fighter().Eval.value or 0) < Config.Fight.Eval.Max, "no gift is taken into the town")
			end
			clean(crowd)
		end)

		T.it("stopped in the middle of the awakening it ends all the same", function()
			local crowd, guests = town(1)
			local guest = guests[1]
			learn(crowd, guest)
			while guest.state.Tutorial.Step ~= "Awaken" do
				guest:ask("Lesson", "Next")
				crowd:wait(OFTEN)
			end
			crowd:wait(0.3)
			guest:press("Awaken")
			T.truthy(crowd:waitFor(2, function()
				return crowd:get("Fight.Awakenings").isAwake(guest:fighter())
			end))
			crowd:wait(0.3)
			guest:ask("Lesson", "Stop")
			crowd:wait(1)
			isHome(crowd, guest)
			T.eq(crowd:get("Fight.Awakenings").isAwake(guest:fighter()), false)
			clean(crowd)
		end)

		T.it("is over by itself for somebody who does nothing, and pays nothing for that", function()
			local crowd, guests = town(1, { set = table.clone(QUICK) })
			local guest = guests[1]
			local before = guest.state.Profile.Pawns
			learn(crowd, guest, "Magnus")
			local seen, shown = {}, {}
			T.truthy(crowd:waitFor(120, function()
				local told = guest.state.Tutorial
				if told then
					seen[told.Index], shown[told.Index] = true, shown[told.Index] or told.Watch
				end
				return told == nil
			end))
			for index = 1, STEPS + 1 do
				T.truthy(seen[index], `step {index}`)
				-- nobody has to be shown how to walk, and the last ones come by themselves
				T.truthy(shown[index] or index == 1 or index >= 10, `step {index} was shown`)
			end
			crowd:wait(0.3)
			isHome(crowd, guest)
			T.eq(guest.state.Profile.Lessons.Magnus, "Done")
			T.eq(guest.state.Profile.TutorialDone, false)
			T.eq(guest.state.Profile.Pawns, before)
			clean(crowd)
		end)

		T.it("pays once, whatever else they learn", function()
			local crowd, guests = town(1)
			local guest = guests[1]
			local before = guest.state.Profile.Pawns
			for nth, id in { "Gotham", "Gotham", "Tal" } do
				learn(crowd, guest, id)
				crowd:get("Modes.Lesson").of(guest.player).Own = STEPS -- as if they had done it all
				for _ = 1, STEPS do
					guest:ask("Lesson", "Next")
					crowd:wait(OFTEN)
				end
				T.truthy(crowd:waitFor(8, function()
					return guest.state.Tutorial == nil
				end))
				crowd:wait(0.4)
				T.eq(guest.state.Profile.TutorialDone, true)
				T.eq(guest.state.Profile.Pawns, before + Game.Pawns.Tutorial, `after lesson {nth}`)
			end
			clean(crowd)
		end)
	end)

	T.describe("Learners and others", function()
		T.it("several learn at once, each on a board of their own, and nobody reaches them", function()
			local crowd, guests = town(4)
			local a, b, c, other = guests[1], guests[2], guests[3], guests[4]
			learn(crowd, a, "Gotham")
			learn(crowd, b, "Tal")
			learn(crowd, c, "Gotham")
			T.eq(extras(crowd), 3)
			local arenas = {}
			for _, guest in { a, b, c } do
				local arena = guest:fighter().Arena
				T.falsy(arenas[arena], "two on one board")
				arenas[arena] = true
				T.eq(mayHurt(crowd, other:fighter(), guest:fighter()), false)
				T.eq(mayHurt(crowd, guest:fighter(), other:fighter()), false)
			end
			T.eq(mayHurt(crowd, a:fighter(), b:fighter()), false)
			other:ask("Duel", a.id)
			crowd:wait(0.5)
			T.eq(a.state.Duel, nil, "no duel into the middle of it")
			a:ask("Lesson", "Next")
			crowd:wait(0.4)
			T.eq(a.state.Tutorial.Index, 2)
			T.eq(b.state.Tutorial.Index, 1)
			crowd:leave(c)
			crowd:wait(0.6)
			T.eq(extras(crowd), 2, "their king left with them")
			a:ask("Lesson", "Stop")
			b:ask("Lesson", "Stop")
			crowd:wait(0.5)
			T.eq(extras(crowd), 0)
			learn(crowd, a, "Tal")
			T.eq(a.state.Tutorial.Character, "Tal", "and the boards are there for the next ones")
			clean(crowd)
		end)

		T.it("whoever is knocked out or falls off is put back on the board, at the same step", function()
			local crowd, guests = town(1)
			local guest = guests[1]
			learn(crowd, guest)
			guest:ask("Lesson", "Next")
			crowd:wait(0.4)
			local learner = guest:fighter()
			local arena = learner.Arena
			crowd:run(function()
				crowd.fighters.endProtection(learner)
				crowd.health.take(learner, math.huge, "OffTheMap", true)
				crowd.health.fall(learner, nil, "OffTheMap")
			end)
			crowd:wait(1)
			T.eq(guest.state.Phase, "Playing", "no K.O. card")
			T.eq(guest.state.Tutorial.Index, 2)
			T.truthy(guest:fighter() ~= learner and not guest:fighter().State.dead)
			T.eq(guest:fighter().Arena, arena)
			T.eq(guest:session().Falls, 0)
			clean(crowd)
		end)

		T.it("wherever one stands on the board, and wherever one looks, the king comes within reach", function()
			local crowd, guests = town(1, { set = { "Game.Tutorial.ShowAfterSeconds=999" } })
			local guest = guests[1]
			learn(crowd, guest)
			while guest.state.Tutorial.Step ~= "Guard" do
				guest:ask("Lesson", "Next")
				crowd:wait(OFTEN)
			end
			local learner = guest:fighter()
			local king
			for _, fighter in crowd.fighters.all() do
				if not fighter.Player and fighter.Arena == learner.Arena then
					king = fighter
				end
			end
			local middle = crowd:get("World.LessonBoards").middle(1)
			local rim = Config.Place.DuelBoards.Size / 2 - 1.5
			for _, at in { { 0, 1 }, { 1, 0 }, { 1, 1 }, { -1, -1 }, { 0, 0 } } do
				for _, looks in { { 0, -1 }, { 0, 1 }, { 1, 0 } } do
					local here = middle + Vector3.new(at[1], 0, at[2]) * rim
					learner.Aim.Look = Vector3.new(looks[1], 0, looks[2])
					guest:stand(here.X, here.Z, here + learner.Aim.Look)
					T.truthy(
						crowd:waitFor(6, function()
							local far = king.Root.Position - learner.Root.Position
							return (learner.Root.Position - here).Magnitude < 5
								and far.Magnitude <= Game.Tutorial.King.StrikeStuds
						end),
						`at {at[1]} {at[2]}, looking {looks[1]} {looks[2]}`
					)
				end
			end
			clean(crowd)
		end)

		T.it(
			"the block: whoever dashes away is told nothing, the king strikes again, and only a block counts",
			function()
				local crowd, guests = town(1, { set = { "Game.Tutorial.ShowAfterSeconds=999" } })
				local guest = guests[1]
				learn(crowd, guest)
				while guest.state.Tutorial.Step ~= "Guard" do
					guest:ask("Lesson", "Next")
					crowd:wait(OFTEN)
				end
				local learner, king = guest:fighter(), nil
				local outcomes = {}
				crowd:get("Events").HitLanded:Connect(function(blow)
					if blow.Victim == learner then
						king = blow.Attacker
						table.insert(outcomes, blow.Outcome)
					end
				end)
				local now = crowd.fighters.time(learner)
				FighterState.addIFrames(learner.State, now, now + 20, "Side", true)
				T.truthy(
					crowd:waitFor(15, function()
						return #outcomes >= 3
					end),
					`he struck {#outcomes} times`
				)
				T.eq(table.concat(outcomes, " ", 1, 3), "Dodged Dodged Dodged")
				local after = guest.state.Tutorial
				T.eq(after.Step, "Guard")
				T.eq(after.Done, false)
				T.eq(after.Why, nil)
				FighterState.clearIFrames(learner.State, "Side")
				crowd:wait(0.2)
				guest:press("Block", king)
				T.truthy(
					crowd:waitFor(6, function()
						local lesson = guest.state.Tutorial
						return lesson ~= nil and (lesson.Step ~= "Guard" or lesson.Done)
					end),
					"a block ends the step"
				)
				clean(crowd)
			end
		)

		T.it("begins out of a fight with clockwork, but not out of one with a player", function()
			local crowd, guests = town(2, { lonely = true, map = true, set = { "Game.LonelyServer.AfterSeconds=0" } })
			local a, b = guests[1], guests[2]
			local partner
			T.truthy(crowd:waitFor(25, function()
				for _, fighter in crowd.fighters.all() do
					if string.find(fighter.Name, "^Clockwork") and fighter.Root.Position.Magnitude < 120 then
						partner = fighter
					end
				end
				return partner ~= nil
			end))
			crowd:run(function()
				crowd.fighters.endProtection(a:fighter())
				crowd:get("Fight.Hits").hurt(a:fighter(), 10, "M1_1", true, partner)
			end)
			learn(crowd, a)
			T.eq(mayHurt(crowd, partner, a:fighter()), false)
			a:ask("Lesson", "Stop")
			crowd:wait(0.5)
			isHome(crowd, a)
			b:hurt(a, 10)
			for _, guest in { a, b } do -- whoever was hit, and whoever did it
				guest:ask("Learn", "Gotham")
				crowd:wait(0.5)
				T.eq(guest.state.Tutorial, nil)
				T.truthy(guest:toast("Error"))
			end
			clean(crowd)
		end)
	end)

	T.describe("The first visit", function()
		T.it("the choice begins the lesson, and afterwards one stands beside the first partner", function()
			local crowd = Crowd.new({ guests = 1, lonely = true, map = true })
			local guest = crowd.guests[1]
			guest:ask("Begin")
			crowd:wait(0.5)
			learn(crowd, guest, "Anna")
			T.eq(guest.state.Character, "Anna")
			T.eq(guest.state.Phase, "Playing")
			guest:ask("Lesson", "Stop")
			crowd:wait(0.5)
			isHome(crowd, guest)
			T.truthy(
				crowd:waitFor(20, function()
					for _, fighter in crowd.fighters.all() do
						if string.find(fighter.Name, "^Clockwork") then
							local way = fighter.Root.Position - guest:fighter().Root.Position
							if way.Magnitude < Game.Spawn.PartnerStuds * 2 then
								return true
							end
						end
					end
					return false
				end),
				"somebody to fight with is near"
			)
			clean(crowd)
		end)

		T.it("another character: one line, once, and never after a K.O. with them", function()
			local crowd, guests = town(1)
			local guest = guests[1]
			local function play(id: string): any
				guest:ask("OpenChoosing")
				crowd:wait(0.3)
				guest:ask("Play", id)
				crowd:wait(0.5)
				T.eq(guest:fighter().Character.Id, id)
				return guest:toast("Offer")
			end
			local offer = play("Witty")
			T.eq(offer and offer.Character, "Witty")
			T.eq(play("Gotham"), nil)
			T.eq(play("Witty"), nil)
			crowd:run(function()
				crowd.profiles.change(guest.player, function(data)
					data.Characters.Magnus = { Knockouts = 1, Falls = 0, Deeds = {} }
				end)
			end)
			T.eq(play("Magnus"), nil)
			clean(crowd)
		end)
	end)
end
