-- Somebody new, alone in town: the partners come to them, one at a time, grow with them, and the first goals are paid once.

local Config = require("../../src/shared/Config")
local Crowd = require("./Crowd")

local Game = Config.Game
local LADDER = Config.Practice.Sparring.Ladder
local REACH = 10 -- studs: close enough to have a go

return function(T)
	local crowd, guest -- one evening in one town for all of it: partners only come where there is a map, and that takes a while

	local function begin()
		if not crowd then
			crowd = Crowd.new({ guests = 1, lonely = true, map = true })
			guest = crowd.guests[1]
			guest:ask("Begin")
			crowd:wait(0.3)
			guest:ask("Lesson", "Skip")
		end
	end

	local function partners(): { any }
		local list = {}
		for _, fighter in crowd.fighters.all() do
			if
				string.find(fighter.Name, "^Clockwork")
				and fighter.Root.Position.Magnitude < 120
				and not fighter.State.dead
			then
				table.insert(list, fighter)
			end
		end
		return list
	end

	local function comes(count: number): boolean
		return crowd:waitFor(20, function()
			return #partners() >= count
		end)
	end

	local function near(list: { any }): number
		local count = 0
		for _, partner in list do
			if (partner.Root.Position - guest:fighter().Root.Position).Magnitude < REACH then
				count += 1
			end
		end
		return count
	end

	local function knockOut(victim: any, by: any)
		crowd:run(function()
			crowd.fighters.endProtection(victim)
			crowd:get("Fight.Hits").hurt(victim, 1e7, "M1_4", true, by)
		end)
		crowd:wait(0.3)
	end

	local function clean()
		T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
	end

	T.describe("The first evening", function()
		T.it("a partner comes to whoever stands at the first spawn, and only one", function()
			begin()
			crowd:run(function()
				guest:fighter().State.maxHp, guest:fighter().State.hp = 1e6, 1e6 -- here to watch, not to fall
			end)
			local at = Config.Place.FirstSpawn
			guest:stand(at[1], at[2])
			T.truthy(
				crowd:waitFor(20, function()
					return near(partners()) > 0
				end),
				"nobody came"
			)
			local both = 0
			for _ = 1, 50 do
				crowd:wait(0.1)
				both += if near(partners()) > 1 then 1 else 0
			end
			T.eq(both, 0, `both at once in {both} of 50 looks`)
			clean()
		end)

		T.it(
			"whoever wins gets stronger partners, the first goal and its pay, once; whoever loses weaker ones",
			function()
				begin()
				T.truthy(comes(2))
				local before = guest:data().Pawns
				knockOut(partners()[1], guest:fighter())
				T.eq(guest.state.Rung, 2)
				T.truthy(table.find(guest.state.Profile.FirstSteps, "Knockout"))
				T.truthy(guest:data().Pawns >= before + Game.FirstSteps[1].Pawns + Game.Pawns.Partner)
				before = guest:data().Pawns
				knockOut(partners()[1], guest:fighter())
				T.eq(guest.state.Rung, 3)
				T.eq(#guest.state.Profile.FirstSteps, 1)
				T.eq(guest:data().Pawns, before + Game.Pawns.Partner)
				T.truthy(comes(1))
				local winner = partners()[1]
				knockOut(guest:fighter(), winner)
				T.eq(guest.state.Rung, 2)
				T.eq(guest.state.Knockout.ByName, winner.Name)
				T.truthy(guest.state.Knockout.Left > 0)
				clean()
			end
		)

		T.it("G awakens in the middle of a punch", function()
			local town = Crowd.new({ guests = 1 })
			local one = town.guests[1]
			one:ask("Begin")
			town:wait(0.3)
			one:ask("Lesson", "Skip")
			local fighter = one:fighter()
			fighter.Eval.value = Config.Fight.Eval.Max
			one:press("M1")
			T.truthy(
				town:waitFor(1, function()
					return fighter.Cast ~= nil
				end),
				"no punch"
			)
			one:press("Awaken")
			town:wait(0.2)
			T.truthy(town:get("Fight.Awakenings").isAwake(fighter))
			T.truthy(table.find(one:data().FirstSteps, "Awaken"))
			T.eq(#town:errors(), 0, table.concat(town:errors(), "\n"))
		end)

		T.it("the last goal is a win against the strongest", function()
			begin()
			T.truthy(crowd:waitFor(10, function()
				return guest:fighter() ~= nil and not guest:fighter().State.dead
			end))
			for rung = guest.state.Rung, #LADDER do
				T.truthy(comes(1))
				T.eq(table.find(guest:data().FirstSteps, "Strongest"), nil, `already at {rung}`)
				knockOut(partners()[1], guest:fighter())
			end
			T.truthy(table.find(guest:data().FirstSteps, "Strongest"))
			T.eq(guest.state.Rung, #LADDER)
			clean()
		end)
	end)
end
