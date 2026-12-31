--[[
	Duels from the question to the rematch, and somebody leaving at every point of it (Crowd.luau).
]]

local Config = require("../../src/shared/Config")
local Crowd = require("./Crowd")

local Game = Config.Game
local RULES = Game.Duel

return function(T)
	-- count guests in town who can be hurt and are at peace
	local function town(count: number, set: { string }?): (any, { any })
		local crowd = Crowd.new({ guests = count, set = set })
		for _, guest in crowd.guests do
			guest:ask("Begin")
		end
		crowd:wait(0.3)
		return crowd, crowd.guests
	end

	local function stage(guest: any): string?
		return guest.state.Duel and guest.state.Duel.Stage
	end

	local function agree(crowd: any, a: any, b: any)
		a:ask("Duel", b.id)
		crowd:wait(0.5)
		b:ask("DuelAnswer", true)
	end

	-- Until the round runs.
	local function toFight(crowd: any, a: any): boolean
		return crowd:waitFor(RULES.CurtainSeconds + RULES.CountdownSeconds + 6, function()
			return stage(a) == "Fighting"
		end)
	end

	-- The winner's own picture comes before the result, and after that a bad loser's.
	local function toResult(crowd: any, guest: any): boolean
		return crowd:waitFor(10, function()
			return stage(guest) == "Result"
		end)
	end

	local function clean(crowd: any)
		T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
	end

	local function isHome(crowd: any, guest: any)
		local fighter = guest:fighter()
		T.truthy(fighter, `{guest.name} has a body`)
		T.eq(fighter.Arena, "Town")
		T.eq(guest.state.Phase, "Playing")
		T.eq(guest.state.Duel, nil)
		T.falsy(fighter.State.dead)
		T.truthy(crowd:get("Core.FighterState").canAct(fighter.State, crowd.fighters.time(fighter)), "can move again")
	end

	T.describe("A duel", function()
		T.it("asked, answered, two rounds, result, home; it pays and is rated", function()
			local crowd, guests = town(3)
			local a, b, c = guests[1], guests[2], guests[3]
			local pawns = a.state.Profile.Pawns
			a:ask("Duel", b.id)
			crowd:wait(0.5)
			T.eq(stage(a), "Asked")
			T.eq(#b.state.Requests, 1)
			T.eq(b.state.Requests[1].From, a.id)
			b:ask("DuelAnswer", true)
			crowd:wait(0.6)
			T.eq(stage(a), "Countdown")
			T.eq(stage(b), "Countdown")
			T.eq(#b.state.Requests, 0)
			T.truthy(a:fighter().Model:GetAttribute("Emote"), "they bow to each other")
			T.eq(
				crowd:run(function()
					return crowd.fighters.canHurt(c:fighter(), a:fighter())
				end),
				false
			)
			T.truthy(toFight(crowd, a))
			T.eq(a:fighter().Arena, b:fighter().Arena)
			T.eq(a:fighter().State.hp, a:fighter().State.maxHp)
			a:knockOut(b)
			crowd:wait(1)
			T.eq(stage(a), "BetweenRounds")
			T.eq(a.state.Duel.Score[1], 1)
			T.eq(b.state.Duel.Score[2], 1)
			T.eq(b.state.Phase, "Playing")
			b:ask("OpenChoosing")
			crowd:wait(0.2)
			b:ask("Play", "Magnus")
			T.truthy(toFight(crowd, a))
			T.eq(b:fighter().Character.Id, "Magnus")
			a:knockOut(b)
			T.truthy(toResult(crowd, a))
			T.eq(a.state.Duel.Result, "Won")
			T.eq(b.state.Duel.Result, "Lost")
			T.eq(a.state.Duel.RatingChange, 16)
			T.eq(b.state.Duel.RatingChange, -16)
			T.eq(a.state.Profile.Duels.Rating, 1016)
			T.eq(b.state.Profile.Duels.Rating, 984)
			T.eq(a.state.Profile.Duels.Won, 1)
			T.truthy(a.state.Profile.Pawns >= pawns + Game.Pawns.DuelWin, "the winner is paid")
			b:ask("DuelRematch", false)
			crowd:wait(0.6)
			isHome(crowd, a)
			isHome(crowd, b)
			T.eq(a:session().Knockouts, 0, "nothing of it counts as a K.O. in town")
			clean(crowd)
		end)

		T.it("again, if both want it", function()
			local crowd, guests = town(2)
			local a, b = guests[1], guests[2]
			agree(crowd, a, b)
			for _ = 1, 2 do
				T.truthy(toFight(crowd, a))
				b:knockOut(a)
				crowd:wait(1)
			end
			T.truthy(toResult(crowd, b))
			a:ask("DuelRematch", true)
			crowd:wait(0.2)
			T.eq(b.state.Duel.RematchAsked[2], true)
			T.eq(b.state.Duel.RematchAsked[1], false)
			b:ask("DuelRematch", true)
			T.truthy(toFight(crowd, a))
			T.eq(a.state.Duel.Score[2], 0)
			clean(crowd)
		end)

		T.it("a domain or a clash is still on when it is decided: nothing of it is left on the board", function()
			local crowd, guests = town(2, { "Fight.Domain.CastRadius=400", "Fight.Clash.Range=400" }) -- the marks are far apart
			local a, b = guests[1], guests[2]
			local domains, awakenings = crowd:get("Fight.Domains"), crowd:get("Fight.Awakenings")
			local clash, scenes = crowd:get("Fight.Clash"), crowd:get("Fight.Scenes")
			local function open(guest: any)
				crowd:run(function()
					awakenings.give(guest:fighter())
				end)
				local why
				local done = crowd:waitFor(2, function() -- as soon as their feet are on the board
					return crowd:run(function()
						local ok, reason = awakenings.press(guest:fighter())
						why = reason
						return ok
					end)
				end)
				T.truthy(done, tostring(why))
			end
			local function isFree(): boolean
				return #crowd.server.globals.workspace.Interiors:GetChildren() == 0
			end
			agree(crowd, a, b)
			T.truthy(toFight(crowd, a))
			open(a)
			T.truthy(crowd:waitFor(20, function()
				return domains.of(b:fighter()) ~= nil and not scenes.isLocked(b:fighter()) -- nobody falls in the scene itself
			end))
			a:knockOut(b)
			T.truthy(crowd:waitFor(3, isFree), "the domain is gone")
			T.truthy(crowd:waitFor(6, function() -- the round is over, and only then comes the next one
				return stage(a) ~= "Fighting"
			end))
			T.truthy(toFight(crowd, a))
			open(a)
			crowd:wait(0.3)
			open(b)
			T.truthy(crowd:waitFor(3, function()
				return clash.of(a:fighter())
			end))
			crowd:wait(3)
			crowd:leave(b)
			T.truthy(crowd:waitFor(RULES.ResultSeconds + 8, function()
				return stage(a) == nil
			end))
			T.truthy(isFree(), "the clash is gone")
			isHome(crowd, a)
			clean(crowd)
		end)

		T.it("no, silence, taking it back, asking each other", function()
			local crowd, guests = town(3)
			local a, b, c = guests[1], guests[2], guests[3]
			a:ask("Duel", b.id)
			crowd:wait(0.5)
			b:ask("DuelAnswer", false)
			crowd:wait(0.2)
			T.eq(a.state.Duel, nil)
			T.truthy(a:toast("Error"))
			a:ask("Duel", b.id) -- too soon
			crowd:wait(0.5)
			T.eq(#b.state.Requests, 0)
			a:ask("Duel", c.id)
			crowd:wait(0.5)
			T.eq(#c.state.Requests, 1)
			a:ask("DuelCancel")
			crowd:wait(0.2)
			T.eq(#c.state.Requests, 0)
			b:ask("Duel", c.id)
			crowd:wait(RULES.RequestSeconds + 1)
			T.eq(b.state.Duel, nil)
			T.eq(#c.state.Requests, 0)
			crowd:wait(RULES.RequestCooldownSeconds)
			b:ask("Duel", c.id)
			crowd:wait(0.3)
			c:ask("Duel", b.id)
			crowd:wait(0.6)
			T.eq(stage(b), "Countdown")
			clean(crowd)
		end)

		T.it("whoever is muted or not wanted isn't heard, and whoever fights hears it afterwards", function()
			local crowd, guests = town(3)
			local a, b, c = guests[1], guests[2], guests[3]
			b:ask("Mute", a.id)
			crowd:wait(0.2)
			T.eq(b.state.Muted[1], a.id)
			a:ask("Duel", b.id)
			crowd:wait(0.5)
			T.eq(#b.state.Requests, 0)
			c:ask("Setting", 'DuelRequests="Nobody"')
			crowd:wait(0.2)
			a:ask("Duel", c.id)
			crowd:wait(0.5)
			T.eq(#c.state.Requests, 0)
			b:hurt(a, 5)
			crowd:wait(0.1)
			c:ask("Duel", a.id)
			crowd:wait(1)
			T.eq(#a.state.Requests, 0)
			crowd:wait(RULES.CalmSeconds)
			T.eq(#a.state.Requests, 1)
			clean(crowd)
		end)

		T.it("time runs out: both lose health until one falls, and both at once is nobody's round", function()
			local crowd, guests = town(2, { "Game.Duel.RoundSeconds=3", "Game.Duel.SuddenDeathSeconds=4" })
			local a, b = guests[1], guests[2]
			agree(crowd, a, b)
			T.truthy(toFight(crowd, a))
			a:hurt(b, 40)
			T.truthy(crowd:waitFor(5, function()
				return a.state.Duel.SuddenDeath
			end))
			T.truthy(crowd:waitFor(6, function()
				return stage(a) == "BetweenRounds"
			end))
			T.eq(a.state.Duel.Score[1], 1)
			T.truthy(toFight(crowd, a))
			T.truthy(crowd:waitFor(12, function()
				return stage(a) == "BetweenRounds"
			end))
			T.eq(a.state.Duel.Score[1], 1)
			T.eq(a.state.Duel.Score[2], 0)
			clean(crowd)
		end)

		T.it("the fifth waits for a board, and gets one", function()
			local crowd, guests = town(10)
			for i = 1, 9, 2 do
				agree(crowd, guests[i], guests[i + 1])
			end
			crowd:wait(1.5)
			local waiting = nil
			for i = 1, 9, 2 do
				if stage(guests[i]) == "Waiting" then
					waiting = guests[i]
				end
			end
			T.eq(waiting, guests[9])
			T.eq(waiting:fighter().Arena, "Town")
			guests[1]:ask("DuelCancel")
			T.truthy(crowd:waitFor(4, function()
				return stage(waiting) == "Countdown"
			end))
			clean(crowd)
		end)

		T.it("against clockwork, asked for in a bay", function()
			local crowd, guests = town(1)
			local a = guests[1]
			a:ask("DuelPartner", "Easy")
			crowd:wait(0.5)
			T.eq(a.state.Duel, nil, "only from a bay")
			local bay = Config.Place.Training.Bays[1].At
			a:stand(bay[1], bay[2])
			crowd:wait(0.6)
			a:ask("DuelPartner", "Easy")
			T.truthy(toFight(crowd, a))
			T.eq(a.state.Duel.Partner, true)
			T.eq(a.state.Duel.Rated, false)
			for _ = 1, 2 do
				T.truthy(toFight(crowd, a))
				crowd:run(function()
					local duel = crowd:get("Modes.Duels").of(a.player)
					local clockwork = duel.Sides[2].Fighter
					crowd:get("Fight.Hits").hurt(clockwork, 1000, "M1_1", true, a:fighter())
				end)
				crowd:wait(1)
			end
			T.truthy(toResult(crowd, a))
			T.eq(a.state.Duel.Result, "Won")
			T.eq(a.state.Profile.Duels.Rating, RULES.Rating.Start)
			a:ask("DuelRematch", false)
			crowd:wait(0.6)
			isHome(crowd, a)
			local left = 0
			for _, fighter in crowd.fighters.all() do
				if fighter.Arena ~= "Town" then
					left += 1
				end
			end
			T.eq(left, 0, "nobody stays on the board")
			clean(crowd)
		end)
	end)

	T.describe("The pictures of a duel", function()
		T.it("one of each at the start, one of the winner at the end", function()
			local crowd, guests = town(2)
			local a, b = guests[1], guests[2]
			local scenes = crowd:get("Fight.Scenes")
			local shown: { string } = {}
			local play = scenes.play
			scenes.play = function(owner, name, ...)
				local scene = play(owner, name, ...)
				if scene then
					table.insert(shown, `{name} in {stage(a)}`)
				end
				return scene
			end
			agree(crowd, a, b)
			T.truthy(toFight(crowd, a))
			T.eq(table.concat(shown, ", "), "Entrance in Countdown")
			a:knockOut(b)
			crowd:wait(1)
			T.truthy(toFight(crowd, a))
			T.eq(#shown, 1)
			a:knockOut(b)
			T.truthy(toResult(crowd, a))
			T.eq(#shown, 2)
			T.truthy(string.find(shown[2], "^Victory"))
			-- Whoever has lost is there again and shows what they think of it.
			local loser = b:fighter()
			T.truthy(loser and string.find(loser.Model:GetAttribute("Emote") or "", "^Lose/"), "the loser's pose")
			a:ask("DuelRematch", false)
			crowd:wait(0.6)
			isHome(crowd, a)
			isHome(crowd, b)
			clean(crowd)
		end)
		T.it("a bad loser has the last word, and has a body for it that can do nothing", function()
			local crowd, guests = town(2)
			local a, b = guests[1], guests[2]
			b:ask("OpenChoosing")
			crowd:wait(0.2)
			b:ask("Play", "Magnus")
			crowd:wait(0.5)
			local scenes = crowd:get("Fight.Scenes")
			local shown: { string } = {}
			local play = scenes.play
			scenes.play = function(owner, name, ...)
				local scene = play(owner, name, ...)
				if scene then
					table.insert(shown, name)
				end
				return scene
			end
			agree(crowd, a, b)
			T.truthy(toFight(crowd, a))
			a:knockOut(b)
			crowd:wait(1)
			T.truthy(toFight(crowd, a))
			a:knockOut(b)
			T.truthy(crowd:waitFor(8, function()
				return shown[#shown] == "Defeat"
			end))
			T.falsy(crowd:get("Core.FighterState").canAct(b:fighter().State, crowd.fighters.time(b:fighter())))
			T.truthy(toResult(crowd, a))
			T.eq(table.concat(shown, ", "), "Entrance, Victory, Defeat")
			-- That was his defeat: no second one right after it, and none back in town.
			T.falsy(string.find(b:fighter().Model:GetAttribute("Emote") or "", "^Lose/"), "two defeats in a row")
			a:ask("DuelRematch", false)
			crowd:wait(0.6)
			isHome(crowd, a)
			isHome(crowd, b)
			clean(crowd)
		end)
	end)

	T.describe("Somebody leaves", function()
		for _, at in { "Asked", "Countdown", "Fighting", "BetweenRounds", "Second", "Result" } do
			for _, who in { "the one who asked", "the other one" } do
				T.it(`{who}, at {at}`, function()
					local crowd, guests = town(2)
					local a, b = guests[1], guests[2]
					a:ask("Duel", b.id)
					crowd:wait(0.5)
					if at ~= "Asked" then
						b:ask("DuelAnswer", true)
						crowd:wait(0.6)
						T.eq(stage(a), "Countdown")
					end
					if at ~= "Asked" and at ~= "Countdown" then
						T.truthy(toFight(crowd, a))
					end
					if at == "BetweenRounds" or at == "Second" or at == "Result" then
						a:knockOut(b)
						crowd:wait(1)
						T.eq(stage(a), "BetweenRounds")
					end
					if at == "Second" or at == "Result" then
						T.truthy(toFight(crowd, a))
					end
					if at == "Result" then
						a:knockOut(b)
						T.truthy(toResult(crowd, a))
					end
					local leaver, stays = b, a
					if who == "the one who asked" then
						leaver, stays = a, b
					end
					crowd:leave(leaver)
					T.truthy(crowd:waitFor(RULES.ResultSeconds + 4, function()
						return stays.state.Duel == nil
					end))
					crowd:wait(0.3)
					isHome(crowd, stays)
					local won = stays.state.Profile.Duels.Won
					if at == "Asked" or at == "Countdown" then
						T.eq(won, 0)
						T.eq(stays.state.Profile.Duels.Lost, 0)
					elseif at ~= "Result" then
						T.eq(won, 1, "whoever stays has won")
					end
					T.eq(next(crowd:get("Modes.Duels").all()), nil)
					clean(crowd)
				end)
			end
		end

		T.it("both in the same moment", function()
			local crowd, guests = town(3)
			local a, b = guests[1], guests[2]
			agree(crowd, a, b)
			T.truthy(toFight(crowd, a))
			crowd:leave(a)
			crowd:leave(b)
			crowd:wait(RULES.ResultSeconds + 3)
			T.eq(next(crowd:get("Modes.Duels").all()), nil)
			clean(crowd)
		end)
	end)
end
