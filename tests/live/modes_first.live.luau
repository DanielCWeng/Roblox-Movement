-- Somebody new, alone in town: the partners come to them, one at a time, grow with them, and the first goals are paid once.

local Config = require("../../src/shared/Config")
local Crowd = require("./Crowd")

local Game = Config.Game
local LADDER = Config.Practice.Sparring.Ladder
local REACH = 10 -- studs: close enough to have a go

return function(T)
	local function newcomer(): (any, any)
		local crowd = Crowd.new({ guests = 1, lonely = true })
		local guest = crowd.guests[1]
		guest:ask("Begin")
		crowd:wait(0.3)
		guest:ask("Lesson", "Skip")
		return crowd, guest
	end

	local function partners(crowd: any): { any }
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

	local function near(guest: any, list: { any }): number
		local count = 0
		for _, partner in list do
			if (partner.Root.Position - guest:fighter().Root.Position).Magnitude < REACH then
				count += 1
			end
		end
		return count
	end

	local function knockOut(crowd: any, victim: any, by: any)
		crowd:run(function()
			crowd.fighters.endProtection(victim)
			crowd:get("Fight.Hits").hurt(victim, 1000, "M1_4", true, by)
		end)
		crowd:wait(0.3)
	end

	local function clean(crowd: any)
		T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
	end

	T.describe("The first evening", function()
		T.it("a partner comes to whoever stands at the first spawn, and only one", function()
			local crowd, guest = newcomer()
			crowd:run(function()
				guest:fighter().State.maxHp, guest:fighter().State.hp = 1e6, 1e6 -- here to watch, not to fall
			end)
			local at = Config.Place.FirstSpawn
			guest:stand(at[1], at[2])
			T.truthy(
				crowd:waitFor(20, function()
					return near(guest, partners(crowd)) > 0
				end),
				"nobody came"
			)
			local both = 0
			for _ = 1, 50 do
				crowd:wait(0.1)
				both += if near(guest, partners(crowd)) > 1 then 1 else 0
			end
			T.eq(both, 0, `both at once in {both} of 50 looks`)
			clean(crowd)
		end)

		T.it(
			"whoever wins gets stronger partners, the first goal and its pay, once; whoever loses weaker ones",
			function()
				local crowd, guest = newcomer()
				T.truthy(crowd:waitFor(Game.LonelyServer.AfterSeconds + 3, function()
					return #partners(crowd) == 2
				end))
				local before = guest:data().Pawns
				knockOut(crowd, partners(crowd)[1], guest:fighter())
				T.eq(guest.state.Rung, 2)
				T.truthy(table.find(guest.state.Profile.FirstSteps, "Knockout"))
				T.truthy(guest:data().Pawns >= before + Game.FirstSteps[1].Pawns + Game.Pawns.Partner)
				before = guest:data().Pawns
				knockOut(crowd, partners(crowd)[1], guest:fighter())
				T.eq(guest.state.Rung, 3)
				T.eq(#guest.state.Profile.FirstSteps, 1)
				T.eq(guest:data().Pawns, before + Game.Pawns.Partner)
				T.truthy(crowd:waitFor(12, function()
					return #partners(crowd) > 0
				end))
				local winner = partners(crowd)[1]
				knockOut(crowd, guest:fighter(), winner)
				T.eq(guest.state.Rung, 2)
				T.eq(guest.state.Knockout.ByName, winner.Name)
				T.truthy(guest.state.Knockout.Left > 0)
				clean(crowd)
			end
		)

		T.it("the last goal is a win against the strongest", function()
			local crowd, guest = newcomer()
			for rung = 1, #LADDER do
				T.truthy(crowd:waitFor(15, function()
					return #partners(crowd) > 0
				end))
				T.eq(table.find(guest:data().FirstSteps, "Strongest"), nil, `already at {rung}`)
				knockOut(crowd, partners(crowd)[1], guest:fighter())
			end
			T.truthy(table.find(guest:data().FirstSteps, "Strongest"))
			T.eq(guest.state.Rung, #LADDER)
			clean(crowd)
		end)
	end)
end
