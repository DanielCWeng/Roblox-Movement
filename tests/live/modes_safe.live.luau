--[[
	Saved data, purchases, private servers, the end of a server, and clients that lie (Crowd.luau).
]]

local Config = require("../../src/shared/Config")
local Crowd = require("./Crowd")

local Game = Config.Game

return function(T)
	local function clean(crowd: any)
		T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
	end

	T.describe("Saved data", function()
		T.it("two servers never have the same profile at once, and nothing gets lost on the way", function()
			local first = Crowd.new({ guests = { { name = "A", userId = 77 } } })
			first:run(function()
				first.guests[1]:data().Pawns = 4321
			end)
			first:leave(first.guests[1])
			first:wait(3)
			local second = Crowd.new({
				guests = { { name = "A", userId = 77 } },
				dataStores = first.stage.world.dataStores,
			})
			second:wait(1)
			T.eq(second.guests[1].state.Profile.Pawns, 4321)
			clean(first)
			clean(second)
		end)

		T.it(
			"a data store that doesn't answer: one plays with an empty profile, is told so, and nothing is written",
			function()
				local crowd = Crowd.new({ guests = 0, set = { "Game.Data.LoadTimeoutSeconds=4" } })
				crowd.server.world.dataStoresDown = true
				local a = crowd:join("A")
				crowd:wait(4)
				T.truthy(a:fighter(), "there is a body although nothing has loaded")
				crowd:wait(2.5)
				T.eq(a.state.ProfileSafe, false)
				T.eq(a.state.Profile.Level, 1)
				crowd.server.world.dataStoresDown = false
				crowd:leave(a)
				crowd:wait(3)
				for name, values in crowd:saved() do
					T.eq(next(values), nil, name)
				end
			end
		)

		T.it("what is earned while it loads isn't forgotten", function()
			local crowd = Crowd.new({ guests = 0 })
			crowd.server.world.dataStoresDown = true
			local a = crowd:join("A")
			crowd:wait(3)
			crowd:run(function()
				crowd.profiles.give(a.player, { Pawns = 11, Xp = 0, Reason = "Knockout" })
			end)
			T.eq(a:data(), nil)
			crowd.server.world.dataStoresDown = false
			T.truthy(crowd:waitFor(15, function()
				return a:data() ~= nil
			end))
			T.eq(a:data().Pawns, 11 + Game.Pawns.FirstDay)
		end)

		T.it("old profiles get the new fields, and can be deleted for good", function()
			local crowd = Crowd.new({ guests = { { name = "A", userId = 9 } } })
			local a = crowd.guests[1]
			crowd:run(function()
				a:data().RatedToday = nil
				a:data().Duels = { Won = 3, Rated = 0 }
			end)
			T.eq(
				crowd:run(function()
					return crowd.profiles.erase(9)
				end),
				false
			)
			crowd:leave(a)
			crowd:wait(3)
			local again = crowd:join({ name = "A", userId = 9 })
			crowd:wait(1.5)
			T.eq(again:data().Duels.Won, 3)
			T.eq(again:data().Duels.Rating, Game.Duel.Rating.Start)
			T.truthy(again:data().RatedToday)
			crowd:leave(again)
			crowd:wait(3)
			local erased = crowd:later(function()
				return crowd.profiles.erase(9)
			end)
			crowd:wait(1)
			T.eq(erased.value, true)
			local fresh = crowd:join({ name = "A", userId = 9 })
			crowd:wait(1.5)
			T.eq(fresh.state.Phase, "Title")
			clean(crowd)
		end)
	end)

	T.describe("Purchases", function()
		T.it("are paid out once, however often Roblox asks, and only when saved", function()
			local crowd = Crowd.new({ guests = 1 })
			local a = crowd.guests[1]
			local purchases = crowd:get("Modes.Purchases")
			crowd:run(function()
				crowd:get("Shared.Config").Game.Products.PawnsSmall.Id = 555
			end)
			local before = a:data().Pawns
			local function buy(product: number, who: number): any
				local result = crowd:later(function()
					return purchases.process({ PlayerId = who, ProductId = product, PurchaseId = "P-1" })
				end)
				crowd:waitFor(Game.Data.SaveWaitSeconds + 2, function()
					return result.done
				end)
				return result.value and result.value.Name
			end
			crowd.stage.world.dataStoresDown = true
			T.eq(buy(555, a.id), "NotProcessedYet")
			crowd.stage.world.dataStoresDown = false
			T.eq(buy(555, a.id), "PurchaseGranted")
			T.eq(buy(555, a.id), "PurchaseGranted")
			T.eq(a:data().Pawns, before + Game.Products.PawnsSmall.Pawns)
			T.eq(buy(556, a.id), "NotProcessedYet")
			T.eq(buy(555, 1), "NotProcessedYet")
		end)
	end)

	T.describe("A private server", function()
		T.it("its owner sets the rules; with other rules nothing counts", function()
			local crowd = Crowd.new({
				guests = { { name = "Owner", userId = 50 }, { name = "Friend", userId = 51 } },
				privateOwner = 50,
				map = true, -- partners only come where there is a town
			})
			local owner, friend = crowd.guests[1], crowd.guests[2]
			owner:enter()
			friend:enter()
			crowd:wait(0.3)
			T.eq(owner.state.PrivateServer.Mine, true)
			T.eq(friend.state.PrivateServer.Mine, false)
			T.eq(owner.state.PrivateServer.Counts, true)
			friend:ask("PrivateOption", "Health=2")
			owner:ask("PrivateOption", "Health=7")
			owner:ask("PrivateOption", "Nonsense=1")
			crowd:wait(0.3)
			T.eq(owner.state.PrivateServer.Options.Health, 1)
			owner:ask("PrivateOption", "Health=2")
			owner:ask("PrivateOption", "Bots=2")
			owner:ask("PrivateOption", "Breakables=false")
			crowd:wait(0.3)
			T.eq(friend.state.PrivateServer.Options.Health, 2)
			T.eq(crowd:get("Fight.Rules").ThingsBreak, false)
			T.eq(friend.state.PrivateServer.Counts, false)
			local before, health = owner:data().Pawns, friend:fighter().State.maxHp
			owner:knockOut(friend)
			crowd:wait(4)
			T.eq(friend:fighter().State.maxHp, health * 2)
			T.eq(owner:data().Pawns, before)
			T.eq(owner:data().Knockouts, 0)
			T.eq(owner:session().Knockouts, 1, "the list still counts")
			local partners = 0
			for _, fighter in crowd.fighters.all() do
				if string.find(fighter.Name, "^Clockwork") and fighter.Arena == "Town" then
					partners += 1
				end
			end
			T.truthy(partners >= 3, "two partners came, and one lives in the bays")
			clean(crowd)
		end)
	end)

	T.describe("The end of a server", function()
		T.it("a card, duels without a result, everything saved", function()
			local crowd = Crowd.new({ guests = 3 })
			local a, b = crowd.guests[1], crowd.guests[2]
			for _, guest in crowd.guests do
				guest:enter()
			end
			crowd:wait(0.3)
			a:ask("Duel", b.id)
			crowd:wait(0.5)
			b:ask("DuelAnswer", true)
			crowd:wait(5)
			T.eq(a.state.Duel.Stage, "Fighting")
			crowd:run(function()
				a:data().Pawns = 999
			end)
			crowd.stage.world:close()
			crowd:wait(1)
			T.truthy(a.state.Closing)
			T.eq(a.state.Profile.Duels.Won + a.state.Profile.Duels.Lost, 0)
			crowd:wait(Game.Server.ClosingSeconds + 2)
			local saved
			for _, values in crowd:saved() do
				for key, value in values do
					if string.find(key, tostring(a.id), 1, true) and type(value) == "table" and value.Data then
						saved = value
					end
				end
			end
			T.truthy(saved)
			T.eq(saved.Data.Pawns, 999)
			T.eq(saved.MetaData.ActiveSession, nil, "free for the next server")
		end)
	end)

	T.describe("Clients that lie", function()
		T.it("every wish with every kind of value, in every phase, breaks nothing", function()
			local crowd = Crowd.new({ guests = 3 })
			local names = {}
			crowd:run(function()
				local source = crowd:get("Modes.Asks")
				for name in source.names() do
					table.insert(names, name)
				end
			end)
			table.sort(names)
			T.truthy(#names > 25)
			local values: { any } = {
				0,
				-1,
				1,
				1e15,
				0.5,
				0 / 0,
				math.huge,
				"",
				"x",
				":",
				"9:Wave",
				"Worn:",
				"a/b:c",
				"=",
				"Shake=",
				'Shake="',
				"M1:::",
				string.rep("9", 64),
				string.rep("x", 65),
				true,
				false,
				{},
				{ 1, 2 },
			}
			local liar, other = crowd.guests[1], crowd.guests[2]
			local before = other:data().Pawns
			for _, phase in { "Title", "Introduction", "Playing", "KnockedOut" } do
				if phase == "Introduction" then
					liar:ask("Begin")
					crowd:wait(0.3)
				elseif phase == "Playing" then
					liar:enter()
					other:enter()
				elseif phase == "KnockedOut" then
					other:knockOut(liar)
				end
				for _, name in names do
					for _, value in values do
						crowd:run(function() -- past the limits on how often, but never past the checks
							local check = crowd:get("Shared.Net")
							local message = {
								Name = name,
								Text = if type(value) == "string" then value else nil,
								Number = if type(value) == "number" then value else nil,
								Flag = if type(value) == "boolean" then value else nil,
							}
							if check.isFine("Ask", message) then
								crowd:get("Modes.Asks").take(liar.player, message)
							end
						end)
					end
				end
				crowd:wait(2)
			end
			T.eq(other:data().Pawns >= before, true)
			clean(crowd)
		end)

		T.it("rubbish and floods are ignored, and thousands of them end the visit", function()
			local crowd = Crowd.new({ guests = 2 })
			local liar, other = crowd.guests[1], crowd.guests[2]
			liar.seat:fire("Ask")
			liar.seat:fire("Ask", 5, 6)
			liar.seat:fire("Ask", { Name = "Buy" })
			liar.seat:fire("Ask", { Name = 7, Text = "KoBox" })
			liar.seat:fire("Ask", { Name = "Buy", Text = "KoBox", Extra = true })
			crowd:wait(0.3)
			T.truthy(liar:session())
			for _ = 1, 3 do
				for _ = 1, 900 do
					liar.seat:fire("Ask", { Name = "Emote", Text = "Wave" })
				end
				crowd:wait(3)
			end
			crowd:wait(Game.Server.RefusedWindowSeconds)
			T.eq(liar:session(), nil, "asked to leave")
			T.truthy(other:session())
		end)
	end)
end
