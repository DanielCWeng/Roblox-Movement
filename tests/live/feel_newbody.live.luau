--[[
	What the server says about a new body, whatever comes first, the word or the body: Roblox streams models, and messages
	don't wait for them (client/Control/OwnMail).
]]

local Duel = require("./Duel")

return function(T: any)
	-- B is knocked out with the bar full and comes back. Gives B's side with its new fighter.
	local function comeBack(options: { [string]: any }): (any, any)
		options.distance = 5
		local duel = Duel.new(options)
		local b = duel.b
		b.fighter.Eval.value = 100
		local old = b.fighter
		local hits, fighters = duel.stage:module("server", "Fight.Hits"), duel.stage:module("server", "Fight.Fighters")
		duel.stage.server.scheduler:spawn(function()
			hits.hurt(old, 1000, "M1_1", true, duel.a.fighter)
		end)
		for _ = 1, 40 do
			duel:run(0.2)
			for _, fighter in fighters.all() do
				b.fighter = if fighter.Player == old.Player then fighter else b.fighter
			end
			if b.fighter ~= old then
				break
			end
		end
		duel:run(0.5 + (options.ping or 0) + (options.streaming or 0))
		T.truthy(old.State.dead, "no K.O.")
		T.truthy(b.fighter ~= old, "no new body")
		b.vitals = duel.stage:module(b.player, "Client.Vitals")
		return duel, b
	end

	T.describe("a new body and what is said about it", function()
		for _, case in
			{
				{ "body and word together", { ping = 0.05, streaming = 0 } },
				{ "the word first", { ping = 0.05 } },
				{ "the word long before, on a slow line", { ping = 0.3, jitter = 0.05, streaming = 0.4 } },
			} :: { { any } }
		do
			local name, options = case[1], case[2]
			T.it(`{name}: the full bar is there again and G awakens`, function()
				local duel, b = comeBack(table.clone(options))
				T.eq(b.fighter.Eval.value, 100, "the server's bar")
				T.eq(b.vitals.read().Eval, 100, "the bar on the screen")
				T.truthy(b.vitals.read().Awaken.Ready, "G is not offered")
				b:script("0 G")
				duel:run(0.5 + 2 * options.ping)
				T.truthy(b.fighter.Model:GetAttribute("Awake"), "not awake")
				T.eq(duel:problems(), "")
			end)
		end

		T.it("score, passive, locked skills, cooldowns and statuses count as well", function()
			local duel, b = comeBack({ ping = 0.3, streaming = 0.4, characters = { "Gotham", "Niemann" } })
			local own = duel.stage:module(b.player, "Control.Own")
			T.eq(b.vitals.read().Passive.Card, b.fighter.Memory.Card, "the card he has drawn")
			-- Everything else at once, said to a body that nobody has yet.
			local figures, sessions =
				duel.stage:module("server", "Modes.Figures"), duel.stage:module("server", "Modes.Sessions")
			local tell, statuses =
				duel.stage:module("server", "Fight.Tell"), duel.stage:module("server", "Fight.Statuses")
			local fighter
			duel.stage.server.scheduler:spawn(function()
				fighter = figures.give(sessions.of(b.fighter.Player), { At = b.fighter.Root.CFrame })
				local id = fighter.Slots[2]
				tell.vitals(fighter, { Kind = "Meter", Eval = 40, Score = 5 })
				tell.vitals(fighter, { Kind = "Cooldown", Move = id, EndsAt = tell.now() + 9, Seconds = 9 })
				statuses.give(fighter, "Traded", 5, id)
			end)
			duel:run(1.2)
			local now, slot = b.vitals.read(), own.Slots[2]
			T.eq(own.Body.Id, fighter.Id)
			T.eq(now.Score, 5)
			T.eq(now.Eval, 40)
			T.eq(now.Passive.Card, fighter.Memory.Card)
			T.eq(own.Locked[slot], "Traded")
			T.truthy(now.Slots[2].ReadyIn > 5, "the cooldown")
			T.eq(now.Statuses[1] and now.Statuses[1].Id, "Traded")
			T.eq(duel:problems(), "")
		end)

		T.it("the scene before a duel is seen by both, although it begins before their bodies are there", function()
			local duel = Duel.new({ ping = 0.1, streaming = 0.4, distance = 12 })
			local stage = duel.stage
			local figures, sessions = stage:module("server", "Modes.Figures"), stage:module("server", "Modes.Sessions")
			local cuts = stage:module("server", "Fight.Cuts")
			local scene
			stage.server.scheduler:spawn(function()
				local new = {}
				for i, side in { duel.a, duel.b } do
					new[i] = figures.give(sessions.of(side.fighter.Player), { At = side.fighter.Root.CFrame })
				end
				scene = cuts.entrance(new[1], new[2])
			end)
			T.truthy(scene, "no scene")
			duel:run(1)
			for _, side in { duel.a, duel.b } do
				T.truthy(stage:module(side.player, "ScenePlayer").isPlaying(), `{side.name} doesn't see it`)
				local figuresSeen = 0
				local folder = side.player.client:service("Workspace"):FindFirstChild("GothamEntrance")
				for _, item in folder:GetDescendants() do
					figuresSeen += if item.Name == "HumanoidRootPart" then 1 else 0
				end
				T.truthy(figuresSeen >= 2, `{side.name} sees {figuresSeen} of the two`)
			end
			T.eq(duel:problems(), "")
		end)

		T.it("what was said about the old body doesn't touch the new one", function()
			local duel, b = comeBack({ ping = 0.05 })
			local mail = duel.stage:module(b.player, "Control.OwnMail")
			local heard = 0
			mail.hold(b.fighter.Id - 1, function()
				heard += 1
			end)
			T.eq(heard, 0)
			mail.hold(b.fighter.Id, function()
				heard += 1
			end)
			T.eq(heard, 1)
		end)
	end)
end
