-- The lesson while clockwork partners walk about the Board: they neither spoil it nor keep anybody from starting it.

local Config = require("../../src/shared/Config")
local Crowd = require("./Crowd")

local Game = Config.Game
local NEAR = 12 -- studs: close enough to be in the way

return function(T)
	local function town(guests: number, set: { string }?): (any, { any })
		local settings = table.clone(set or {})
		table.insert(settings, "Game.LonelyServer.AfterSeconds=0")
		local crowd = Crowd.new({ guests = guests, lonely = true, map = true, set = settings })
		for _, guest in crowd.guests do
			guest:ask("Begin")
		end
		crowd:wait(3)
		return crowd, crowd.guests
	end

	local function partners(crowd: any): { any }
		local list = {}
		for _, fighter in crowd.fighters.all() do
			for _, plan in Game.LonelyServer.Partners do
				if not fighter.Player and fighter.Name == plan.Name and fighter.Character.Id == plan.Character then
					local bay = fighter.Root.Position.Magnitude > 120 -- the one in the training bays has the same name
					if not bay then
						table.insert(list, fighter)
					end
				end
			end
		end
		return list
	end

	local function hitBy(crowd: any, by: any, victim: any, amount: number)
		crowd:run(function()
			crowd.fighters.endProtection(victim)
			crowd:get("Fight.Hits").hurt(victim, amount, "M1_1", true, by)
		end)
	end

	local function clean(crowd: any)
		T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
	end

	T.describe("The lesson among partners", function()
		T.it("they leave the learner alone through every step", function()
			local crowd, guests = town(1, { "Game.Tutorial.MaxSecondsPerStep=4" })
			local guest = guests[1]
			T.eq(#partners(crowd), 2)
			guest:ask("Lesson", "Start")
			crowd:wait(0.3)
			T.eq(guest.state.Tutorial.Step, "Hit")
			local closest = math.huge
			T.truthy(crowd:waitFor(80, function()
				if guest.state.Tutorial then
					for _, partner in partners(crowd) do
						local way = partner.Root.Position - guest:fighter().Root.Position
						closest = math.min(closest, way.Magnitude)
					end
				end
				return guest.state.Tutorial == nil
			end))
			T.truthy(closest > NEAR, `a partner came as near as {closest}`)
			crowd:wait(0.3)
			T.eq(guest.state.Profile.TutorialDone, true)
			clean(crowd)
		end)

		T.it("can be started in a fight with a partner, not in one with a player", function()
			local crowd, guests = town(2)
			local a, b = guests[1], guests[2]
			hitBy(crowd, partners(crowd)[1], a:fighter(), 10)
			a:ask("Lesson", "Start")
			crowd:wait(0.3)
			T.eq(a.state.Tutorial and a.state.Tutorial.Step, "Hit")
			a:ask("Lesson", "Stop")
			crowd:wait(0.3)
			b:hurt(a, 10)
			for _, guest in { a, b } do -- whoever was hit, and whoever did it
				guest:ask("Lesson", "Start")
				crowd:wait(0.3)
				T.eq(guest.state.Tutorial, nil)
				T.truthy(guest:toast("Error"))
			end
			clean(crowd)
		end)

		T.it("nobody new is attacked while it is on offer; afterwards they are", function()
			local crowd, guests = town(1)
			local guest = guests[1]
			local function mayHurt(): boolean
				return crowd:run(function()
					crowd.fighters.endProtection(guest:fighter())
					return crowd.fighters.canHurt(partners(crowd)[1], guest:fighter())
				end)
			end
			T.eq(mayHurt(), false)
			guest:ask("Lesson", "Skip")
			crowd:wait(0.2)
			T.eq(mayHurt(), true)
			clean(crowd)
		end)

		T.it("whoever is knocked out in it comes back", function()
			local crowd, guests = town(1)
			local guest = guests[1]
			guest:ask("Lesson", "Start")
			crowd:wait(0.3)
			local learner = guest:fighter()
			crowd:run(function()
				crowd.fighters.endProtection(learner)
				crowd.health.take(learner, math.huge, "OffTheMap", true)
				crowd.health.fall(learner, nil, "OffTheMap")
			end)
			crowd:wait(Game.Spawn.RespawnSeconds + 1)
			T.eq(guest.state.Tutorial, nil)
			T.truthy(guest:fighter() ~= learner and not guest:fighter().State.dead, "still lying there")
			clean(crowd)
		end)

		T.it("whoever walks off is told", function()
			local crowd, guests = town(1)
			local guest = guests[1]
			guest:ask("Lesson", "Start")
			crowd:wait(0.3)
			guest:stand(0, guest:fighter().Root.Position.Z + Game.Tutorial.LeaveStuds + 15)
			crowd:wait(0.6)
			T.eq(guest.state.Tutorial, nil)
			T.truthy(guest:toast("Error"))
			clean(crowd)
		end)
	end)
end
