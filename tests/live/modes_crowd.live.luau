--[[
	Servers of 2 to 20 people who do everything at once: run into each other, fight, ask for duels, change character, watch,
	shop, practise, leave and come back. After every second it must still make sense (Crowd.luau).
]]

local Config = require("../../src/shared/Config")
local Crowd = require("./Crowd")

local Game = Config.Game
local BAY = Config.Place.Training.Bays[1].At
local OUT_OF_REACH = 25 -- seconds without a way to act: longer than any scene, card or result
local PHASES = {
	Loading = true,
	Title = true,
	Introduction = true,
	Choosing = true,
	Playing = true,
	KnockedOut = true,
	Watching = true,
}

return function(T)
	-- The same numbers every time.
	local function dice(seed: number): (number, number) -> number
		local state = seed
		return function(low: number, high: number): number
			state = (state * 1103515245 + 12345) % 2 ^ 31
			return low + math.floor(state / 65536) % (high - low + 1)
		end
	end

	local function simulate(count: number, seconds: number, seed: number)
		local roll = dice(seed)
		local crowd = Crowd.new({ guests = count })
		local duels, rules = crowd:get("Modes.Duels"), crowd:get("Core.FighterState")
		local gone: { any } = {} -- ids of those who have left and may come back
		local joined = count
		local knockouts, most = 0, 0
		crowd:run(function()
			crowd:get("Server.Events").KnockedOut:Connect(function()
				knockouts += 1
			end)
		end)

		local function somebody(except: any?): any
			local other = crowd.guests[roll(1, #crowd.guests)]
			return if other ~= except then other else nil
		end

		local function act(guest: any)
			if guest.state.Tutorial and roll(1, 10) == 1 then
				guest:ask("Lesson", "Stop") -- nobody in a lesson can be fought: about five seconds of it will do here
			end
			local fighter = guest:fighter()
			local other = somebody(guest)
			local target = other and other:fighter()
			local what = roll(1, 100)
			if fighter and target and what <= 55 then
				if (target.Root.Position - fighter.Root.Position).Magnitude > 7 and target.Arena == fighter.Arena then
					local at = target.Root.Position
					guest:stand(at.X + roll(-4, 4), at.Z + 4, at)
				end
				guest:press(({ "M1", "M1", "M1", "Skill1", "Skill2", "Skill3", "Skill4", "Dash" })[roll(1, 8)], target)
			elseif what <= 60 then
				guest:press(({ "Awaken", "Special", "Escape", "Block", "Jump" })[roll(1, 5)], target)
			elseif what <= 70 and other then
				guest:ask("Duel", other.id)
			elseif what <= 80 then
				guest:ask("DuelAnswer", roll(1, 4) > 1)
				guest:ask("DuelRematch", roll(1, 3) == 1)
			elseif what <= 83 then
				guest:ask("OpenChoosing")
				guest:ask("Play", "Gotham")
			elseif what <= 85 then
				guest:ask("CloseChoosing")
			elseif what <= 87 and other then
				guest:ask("Watch", other.id)
			elseif what <= 90 then
				guest:ask("Watch", 0)
			elseif what <= 92 then
				guest:ask("Emote", "Wave")
			elseif what == 93 and other and target then
				guest:ask("JoinEmote", target.Id)
			elseif what == 94 and fighter and fighter.Arena == "Town" then
				guest:stand(BAY[1] + roll(-5, 5), BAY[2])
				guest:ask("Sparring", "Easy")
			elseif what == 95 then
				if roll(1, 2) == 1 then
					guest:ask("Learn", ({ "Gotham", "Tal", "Polgar" })[roll(1, 3)])
				else
					guest:ask("Lesson", ({ "Next", "Stop" })[roll(1, 2)])
				end
			elseif what == 96 then
				guest:ask("DuelCancel")
			elseif what == 97 then
				guest:ask("Reset")
			elseif what == 98 and #crowd.guests > 2 then
				table.insert(gone, guest.id)
				crowd:leave(guest)
			elseif what == 99 and #crowd.guests < 20 then
				joined += 1
				local back = if #gone > 0 then table.remove(gone, 1) else nil
				crowd:join({ name = `N{joined}`, userId = back })
			else
				guest:ask("Again")
				guest:enter()
			end
		end

		-- What has to be true at any time. unable: since when somebody couldn't do anything.
		local unable: { [any]: number } = {}
		local function look(second: number)
			local bodies: { [any]: number } = {}
			for _, fighter in crowd.fighters.all() do
				if fighter.Player then
					bodies[fighter.Player] = (bodies[fighter.Player] or 0) + 1
					T.truthy(crowd.sessions.of(fighter.Player), `{fighter.Name} has left, their body hasn't`)
				end
			end
			for _, guest in crowd.guests do
				local session = guest:session()
				if not session then
					continue
				end
				T.truthy(PHASES[session.Phase], session.Phase)
				T.truthy((bodies[guest.player] or 0) <= 1, `{guest.name} has two bodies`)
				local fighter = guest:fighter()
				if session.Phase == "Watching" then
					T.eq(fighter, nil, "a watcher has no body")
				end
				local isWell = session.Phase == "Choosing"
					or session.Phase == "Watching"
					or (fighter and rules.canAct(fighter.State, crowd.fighters.time(fighter)))
				if isWell then
					unable[guest] = nil
				else
					unable[guest] = unable[guest] or second
					if second - unable[guest] > OUT_OF_REACH then
						unable[guest] = math.huge
						T.truthy(false, `{guest.name} is stuck in {session.Phase}, in a duel: {duels.of(guest.player)}`)
					end
				end
			end
			local boards = {}
			for _, duel in duels.all() do
				if duel.Board > 0 then
					T.falsy(boards[duel.Board], "two duels on one board")
					boards[duel.Board] = true
				end
			end
		end

		local started = os.clock()
		for second = 1, seconds do
			for _ = 1, 4 do
				for _, guest in table.clone(crowd.guests) do
					if guest.isHere and roll(1, 2) == 1 then
						act(guest)
					end
				end
				crowd:wait(0.25)
			end
			look(second)
			most = math.max(most, #crowd.guests)
		end

		-- Everybody lets go of the keyboard: a minute later the server is calm and everybody stands in town.
		for _, guest in crowd.guests do
			guest:ask("Lesson", "Stop")
			guest:ask("DuelCancel")
		end
		crowd:wait(3)
		for _, guest in crowd.guests do
			guest:ask("DuelCancel")
			guest:ask("DuelRematch", false)
			guest:ask("CloseChoosing")
			guest:ask("Watch", 0)
			guest:enter()
		end
		crowd:wait(OUT_OF_REACH)
		T.eq(next(duels.all()), nil, "no duel is left over")
		for _, guest in crowd.guests do
			local session, fighter = guest:session(), guest:fighter()
			T.eq(session.Phase, "Playing", guest.name)
			T.truthy(fighter and not fighter.State.dead, `{guest.name} stands`)
			T.eq(fighter and fighter.Arena, "Town")
			T.eq(guest.state.Phase, "Playing", "and their client knows it")
			T.eq(guest.state.Duel, nil)
		end
		T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
		T.truthy(knockouts > 0, "somebody was knocked out")
		print(
			`  {count} people, {seconds} s: {knockouts} K.O.s, {joined - count} came later, {most} at most, `
				.. `{math.round(os.clock() - started)} s to run`
		)
	end

	T.describe("A server of", function()
		for _, plan in { { 2, 60, 1 }, { 6, 60, 2 }, { 12, 40, 3 }, { 20, 20, 4 } } do
			T.it(`{plan[1]}`, function()
				simulate(plan[1], plan[2], plan[3])
			end)
		end
	end)
end
