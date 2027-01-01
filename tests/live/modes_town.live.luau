--[[
	Coming in, K.O.s, streaks and leaving, with a server full of guests (Crowd.luau).
]]

local Config = require("../../src/shared/Config")
local Crowd = require("./Crowd")

local Game = Config.Game
local FIRST_KNOCKOUT = Game.FirstSteps[2].Pawns -- the first one ever is a first step as well

return function(T)
	T.describe("Coming in", function()
		T.it("the first visit starts with the title and ends in the town", function()
			local crowd = Crowd.new({ guests = 1 })
			local guest = crowd.guests[1]
			T.eq(guest.state.Phase, "Title")
			T.eq(guest.state.Character, Game.Spawn.FirstCharacter)
			T.eq(guest.state.ProfileSafe, true)
			T.eq(guest.state.Profile.Pawns, Game.Pawns.FirstDay)
			T.eq(guest.state.Profile.Level, 1)
			T.eq(guest.state.Profile.RankName, "Pawn")
			T.eq(guest.state.Profile.Receipts, nil)
			T.eq(#guest.state.Tasks, Game.TasksPerDay)
			T.eq(#guest.state.Players, 1)
			T.truthy(guest:fighter().Safe, "nobody can be hit behind the title")
			guest:ask("Begin")
			crowd:wait(Game.Spawn.SafeSeconds + 0.5)
			T.eq(guest.state.Phase, "Introduction")
			T.truthy(guest:fighter().Safe, "nor while they choose")
			guest:ask("JustPlay", "Nobody")
			crowd:wait(0.3)
			T.eq(guest.state.Phase, "Introduction", "there is no such character")
			guest:ask("JustPlay", "Witty")
			crowd:wait(0.3)
			T.eq(guest.state.Phase, "Playing")
			T.eq(guest:fighter().Character.Id, "Witty")
			T.eq(guest:toast("Offer"), nil, "whoever wanted no lesson isn't asked again at once")
			crowd:wait(Game.Spawn.SafeSeconds + 0.2)
			T.eq(guest:fighter().Safe, false)
			T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
		end)

		T.it("without a word from the client the title comes anyway, and goes by itself", function()
			local crowd = Crowd.new({ guests = 1, notReady = true })
			local guest = crowd.guests[1]
			T.eq(guest:session().Phase, "Loading")
			T.eq(guest.state.Phase, nil)
			T.truthy(crowd:waitFor(Game.Join.ReadyWithinSeconds + 1, function()
				return guest:session().Phase == "Title"
			end))
			T.truthy(crowd:waitFor(Game.Join.TitleSeconds + 1, function()
				return guest:session().Phase == "Introduction"
			end))
			guest:ask("Ready")
			crowd:wait(0.3)
			T.eq(guest.state.Phase, "Introduction")
		end)

		T.it("whoever leaves before the choice makes it the next time", function()
			local crowd = Crowd.new({ guests = { { name = "A", userId = 5 } } })
			crowd.guests[1]:ask("Begin")
			crowd:wait(0.5)
			crowd:leave(crowd.guests[1])
			crowd:wait(3)
			local again = crowd:join({ name = "A", userId = 5 })
			crowd:wait(1.5)
			T.eq(again.state.Phase, "Title")
			T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
		end)

		T.it("the second visit is straight into the game, with everything kept", function()
			local crowd = Crowd.new({ guests = { { name = "A", userId = 5 } } })
			local guest = crowd.guests[1]
			crowd:run(function()
				local data = guest:data()
				data.LastCharacter, data.Knockouts, data.Pawns = "Witty", 60, 777
				data.Lessons.Witty = "Done"
			end)
			crowd:leave(guest)
			crowd:wait(3)
			local again = crowd:join({ name = "A", userId = 5 })
			crowd:wait(1.5)
			T.eq(again.state.Phase, "Playing")
			T.eq(again.state.Character, "Witty")
			T.eq(again:fighter().Character.Id, "Witty")
			T.eq(again.state.Profile.Pawns, 777)
			T.eq(again.state.Profile.RankName, "Knight")
			T.eq(again.state.Players[1].Rank, "Knight")
			T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
		end)

		T.it("a real client gets there by itself", function()
			local crowd = Crowd.new({ guests = { { name = "Real", scripts = true } } })
			crowd:wait(3)
			local guest = crowd.guests[1]
			local state = crowd.stage:module(guest.seat, "Modes.ClientState").State
			T.eq(state.Phase, "Title")
			T.eq(state.Profile.Pawns, Game.Pawns.FirstDay)
			T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
		end)
	end)

	T.describe("K.O.s in town", function()
		local function three(): (any, any, any, any)
			local crowd = Crowd.new({ guests = 3 })
			for _, guest in crowd.guests do
				guest:enter()
			end
			crowd:wait(0.3)
			for i, guest in crowd.guests do
				guest:stand(i * 6, 0)
			end
			crowd:wait(0.2)
			return crowd, crowd.guests[1], crowd.guests[2], crowd.guests[3]
		end

		T.it("pay whoever did most and thank the other", function()
			local crowd, a, b, c = three()
			local start = a.state.Profile.Pawns
			c:hurt(b, 25)
			crowd:wait(0.2)
			a:knockOut(b)
			crowd:wait(0.3)
			T.eq(a:session().Knockouts, 1)
			T.eq(a:session().Streak, 1)
			T.eq(b:session().Falls, 1)
			T.truthy(table.find(a:data().FirstSteps, "Knockout"))
			T.eq(a.state.Profile.Pawns, start + Game.Pawns.Knockout + FIRST_KNOCKOUT)
			T.eq(a.state.Profile.Knockouts, 1)
			T.eq(c.state.Profile.Assists, 1)
			T.eq(b.state.Phase, "KnockedOut")
			T.eq(b.state.Knockout.By, a.id)
			T.eq(b.state.Knockout.ByName, "G1")
			T.eq(b.state.Knockout.Moves[1].Name, Game.KnockoutCard.Punches)
			T.eq(b.state.Knockout.Move, Game.KnockoutCard.Punches)
			-- too early, then early enough
			b:ask("Again")
			crowd:wait(0.3)
			T.eq(b.state.Phase, "KnockedOut")
			crowd:wait(1)
			b:ask("Again")
			crowd:wait(0.3)
			T.eq(b.state.Phase, "Playing")
			T.eq(b.state.Knockout, nil)
			T.truthy(b:fighter().Safe, "safe after coming back")
			T.eq(b:fighter().State.hp, b:fighter().State.maxHp)
			T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
		end)

		T.it("bring them back by themselves after three seconds", function()
			local crowd, a, b, third = three()
			a:knockOut(b)
			crowd:wait(Game.Spawn.RespawnSeconds - 0.3)
			T.eq(b.state.Phase, "KnockedOut")
			crowd:wait(0.7)
			T.eq(b.state.Phase, "Playing")
			T.truthy(not b:fighter().State.dead)
			-- Near the next fight, not at the other end of the town.
			local at = b:fighter().Root.Position
			local away =
				math.min((at - a:fighter().Root.Position).Magnitude, (at - third:fighter().Root.Position).Magnitude)
			T.truthy(away > Game.Spawn.MinEnemyDistance - 4 and away < Game.Spawn.MinEnemyDistance + 60, `{away} studs`)
		end)

		T.it("five in a row are a crown, and ending it pays", function()
			local crowd, a, b, c = three()
			for i = 1, Game.Streaks.CrownAt do
				a:knockOut(if i % 2 == 0 then b else c)
				crowd:wait(Game.Spawn.RespawnSeconds + 0.4)
			end
			T.eq(a:session().Streak, 5)
			T.eq(b:toast("Crown").On, true)
			T.eq(b:toast("Streak").Count, 5)
			T.eq(a.state.Profile.BestStreak, 5)
			T.truthy(table.find(a:data().Badges, "Crown"))
			local before = b.state.Profile.Pawns
			b:knockOut(a)
			crowd:wait(0.3)
			T.eq(b.state.Profile.Pawns, before + Game.Pawns.Knockout + FIRST_KNOCKOUT + Game.Streaks.BountyPer * 5)
			T.eq(c:toast("Crown").On, false)
			T.eq(a:session().Streak, 0)
			T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
		end)

		T.it("the same person over and over is soon worth hardly anything", function()
			local crowd, a, b = three()
			for _ = 1, Game.Xp.SamePlayerFull + 2 do
				a:knockOut(b)
				crowd:wait(Game.Spawn.RespawnSeconds + 0.4)
			end
			T.eq(a.state.Profile.Knockouts, Game.Xp.SamePlayerFull)
			T.eq(a.state.Profile.Xp, 5 * Game.Xp.Knockout + 2 * Game.Xp.Knockout * Game.Xp.SamePlayerRest)
		end)

		T.it("leaving in the middle of a fight is one", function()
			local crowd, a, b, c = three()
			a:hurt(b, 30)
			crowd:wait(1)
			crowd:leave(b)
			crowd:wait(0.3)
			T.eq(a:session().Knockouts, 1)
			crowd:wait(Game.CombatLogSeconds)
			crowd:leave(c)
			crowd:wait(0.3)
			T.eq(a:session().Knockouts, 1)
			T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
		end)

		T.it("the Express counts for whoever pushed them in front of it", function()
			local crowd, a, b = three()
			a:hurt(b, 10)
			crowd:run(function()
				local hits = crowd:get("Fight.Hits")
				hits.hurt(b:fighter(), 1000, "RookExpress", true)
			end)
			crowd:wait(0.3)
			T.eq(b.state.Knockout.Move, Game.KnockoutCard.Sources.RookExpress)
			T.eq(b.state.Knockout.By, a.id)
			T.eq(a:session().Knockouts, 1)
		end)

		T.it("Roblox's reset button lays down the king, also in a fight", function()
			local crowd, a, b = three()
			a:hurt(b, 10)
			b:ask("Reset")
			crowd:wait(0.3)
			T.eq(b.state.Phase, "KnockedOut")
			T.eq(b.state.Knockout.Move, Game.KnockoutCard.Sources.Reset)
			T.eq(a:session().Knockouts, 1)
		end)
	end)

	T.describe("A server with hardly anybody on it", function()
		T.it("has partners of clockwork until enough people have come", function()
			local crowd =
				Crowd.new({ guests = 1, lonely = true, map = true, set = { "Game.LonelyServer.AfterSeconds=1" } })
			local function partners(): number
				local count = 0
				for _, fighter in crowd.fighters.all() do
					if not fighter.Player and string.find(fighter.Name, "^Clockwork") and fighter.Arena == "Town" then
						count += 1
					end
				end
				return count
			end
			T.truthy(crowd:waitFor(6, function()
				return partners() == 3 -- one of them lives in the bays
			end))
			for i = 2, 4 do
				crowd:join(`G{i}`)
			end
			T.truthy(crowd:waitFor(30, function()
				return partners() == 1
			end))
			T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
		end)
	end)
end
