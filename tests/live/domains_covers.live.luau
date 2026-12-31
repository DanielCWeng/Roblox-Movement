-- What a domain leaves standing: nothing. Every way it can end or never begin, on the real server code and on the screen of
-- somebody who watches from outside, on a slow line that loses packets.
local roblox = require("@lune/roblox")
local Arena = require("./Arena")

local Roster = require("../Roster")

local CFrame = roblox.CFrame

local OWNERS = {}
for _, id in Roster.Ids do
	if Roster.All[id].Domain then
		table.insert(OWNERS, id)
	end
end
local FALLS_WITHIN = 1.5 -- seconds from the moment nobody is left to the free street
local WAYS = { "is knocked out", "leaves the game", "is taken out", "time" }
local ON_SCREEN = 0.8 -- more for the watcher: the way there, and a picture or two

return function(T)
	-- The watcher's pictures come slowly, or this takes all day.
	local arena = Arena.new({
		players = { { name = "Watcher", ping = 0.2, fps = 6 } },
		ping = 0.2,
		jitter = 0.02,
		loss = 0.03,
	})
	local stage = arena.stage
	local domains, scenes = arena:get("Fight.Domains"), arena:get("Fight.Scenes")
	local awakenings, clash = arena:get("Fight.Awakenings"), arena:get("Fight.Clash")
	local config = arena:get("Shared.Config")
	local expected: { string } = {} -- warnings that a test provokes

	local function watcher(name: string): any
		return stage:module(stage:player("Watcher"), name)
	end

	local function untilTrue(what: string, most: number, holds: () -> any): number
		local began = stage:now()
		while not holds() do
			if stage:now() - began > most then
				error(`{what}: not within {most} s`, 2)
			end
			arena:frames(2)
		end
		return stage:now() - began
	end

	-- What still stands anywhere, in words; "" if nothing does.
	local function leftOnServer(): string
		local list = {}
		for _, child in arena.server.globals.workspace.Interiors:GetChildren() do
			table.insert(list, child.Name)
		end
		for thing in arena:get("Fight.Things").all() do
			if thing.Radius == config.Fight.Domain.ShellRadius then
				table.insert(list, "a cover to strike")
			end
		end
		for _, fighter in arena.fighters.all() do
			if not fighter.State.dead and (fighter.Arena ~= "Town" or scenes.isLocked(fighter)) then
				table.insert(list, `{fighter.Character.Id} in {fighter.Arena}`)
			end
			if awakenings.isHeld(fighter) then
				table.insert(list, `the clock of {fighter.Character.Id}`)
			end
		end
		return table.concat(list, ", ")
	end
	local function leftOnScreen(): string
		local list = {}
		for _, room in watcher("Interior").standing() do
			table.insert(list, `room {room.Slot}, covered {room.Covered}`)
		end
		for _, child in stage:player("Watcher").client.globals.workspace.Domains:GetChildren() do
			table.insert(list, child.Name)
		end
		return table.concat(list, ", ")
	end
	-- Until nothing is left, on the server or on the screen.
	local function gone(what: string, most: number, left: () -> string): number
		local began = stage:now()
		while left() ~= "" do
			if stage:now() - began > most then
				error(`{what}: after {most} s there is still {left()}`, 2)
			end
			arena:frames(2)
		end
		return stage:now() - began
	end
	local function covered(): boolean
		for _, room in watcher("Interior").standing() do
			if room.Covered then
				return true
			end
		end
		return false
	end

	local function clear()
		untilTrue("nobody stays out of reach", 5, function()
			for _, fighter in arena.fighters.all() do
				if fighter.Safe and not fighter.State.dead then
					return false
				end
			end
			return true
		end)
		for _, fighter in table.clone(arena.fighters.all()) do
			arena:run(function()
				arena.fighters.remove(fighter)
			end)
		end
		untilTrue("the street is free", 4, function()
			return leftOnServer() == "" and leftOnScreen() == ""
		end)
	end

	local function pair(owner: string, victim: string?, studs: number?): (any, any)
		clear()
		local a = arena:fighter(owner, 0, 0)
		local b = arena:fighter(victim or "Magnus", 0, -(studs or 10), a.Root.Position)
		arena:run(function()
			awakenings.give(a)
		end)
		arena:frames(10)
		return a, b
	end
	local function press(fighter: any): (boolean, string?)
		return arena:run(function()
			return awakenings.press(fighter)
		end)
	end
	local function live(a: any, b: any)
		untilTrue(`the domain of {a.Character.Id}`, 14, function()
			local domain = domains.of(b)
			return domain and domain.Owner == a and not scenes.isLocked(b) and not scenes.isLocked(a)
		end)
	end
	local function opened(owner: string, victim: string?): (any, any)
		local a, b = pair(owner, victim)
		local ok, why = press(a)
		assert(ok, why)
		live(a, b)
		return a, b
	end

	local endings: { [string]: (any, any) -> () } = {
		["is knocked out"] = function(a, b)
			arena:get("Fight.Hits").hurt(b, 1000, "Test", true, a)
		end,
		["leaves the game"] = function(_, b)
			arena.fighters.remove(b)
		end,
		["is taken out"] = function(_, b)
			arena.fighters.setArena(b, "Town")
			arena.fighters.place(b, CFrame.new(0, 0, -50))
		end,
	}

	T.describe("covers", function()
		T.it("nobody near: G says so and costs nothing", function()
			local a = pair("Gotham", "Magnus", 60)
			local before = a.Eval.awakenedUntil
			local ok, why = press(a)
			T.eq(ok, false)
			T.eq(why, "NobodyNear")
			arena:frames(30)
			T.eq(a.Cast, nil)
			T.eq(a.Eval.domainsOpened, 0)
			T.eq(a.Eval.awakenedUntil, before)
			T.eq(leftOnServer(), "")
			T.eq(leftOnScreen(), "")
		end)

		T.it("somebody was there and got away: no cover, no price, and G works again at once", function()
			for _, id in { "Gotham", "Niemann" } do
				local a, b = pair(id)
				local left = a.Eval.awakenedUntil - arena.fighters.time(a)
				T.eq(press(a), true)
				arena:frames(50)
				arena:run(function()
					arena.fighters.place(b, CFrame.new(0, 0, -70))
				end)
				for _ = 1, 60 do
					arena:frames(2)
					T.eq(covered(), false, `a cover of {id}`)
				end
				T.eq(leftOnServer(), "", id)
				T.eq(leftOnScreen(), "", id)
				T.eq(a.Eval.domainsOpened, 0, id)
				T.near(a.Root.Position.Z, 0, 1, id)
				T.near(a.Eval.awakenedUntil - arena.fighters.time(a), left - 1.6, 0.4, "the gesture took no time")
				arena:run(function()
					arena.fighters.place(b, CFrame.new(0, 0, -10))
				end)
				arena:frames(5)
				T.eq(press(a), true, id)
			end
		end)

		T.it("nobody is left inside: it falls within a second and a half, for everybody", function()
			for i, id in OWNERS do -- all ways with all of them: in the twenty below
				local how = WAYS[(i - 1) % 3 + 1]
				local a, b = opened(id)
				T.eq(covered(), true, `the watcher sees the cover of {id}`)
				arena:run(function()
					endings[how](a, b)
				end)
				local what = `{id}, the guest {how}`
				gone(what, FALLS_WITHIN + 0.05, leftOnServer)
				gone(`{what}, on the screen`, ON_SCREEN, leftOnScreen)
				T.eq(a.Arena, "Town")
				T.near(a.Root.Position.Z, 0, 3, `{what}: back where he stood`)
			end
		end)

		T.it("the owner falls, leaves or becomes somebody else, in the gesture and in the scene", function()
			for _, frames in { 30, 100 } do
				for _, way in { "falls", "leaves", "changes" } do
					local a, b = pair("Gotham")
					T.eq(press(a), true)
					arena:frames(frames)
					arena:run(function()
						if way == "falls" then
							arena:get("Fight.Hits").hurt(a, 1000, "Test", true, b)
						else
							arena.fighters.remove(a)
						end
					end)
					if way == "changes" then
						arena:fighter("Hikaru", 0, 0)
					end
					local what = `he {way} after {frames} frames`
					gone(what, FALLS_WITHIN, leftOnServer)
					gone(`{what}, on the screen`, ON_SCREEN + 1, leftOnScreen)
					T.eq(b.State.dead, false)
				end
			end
		end)

		T.it("closed by somebody else in the middle of its scene, it doesn't come back to life", function()
			local a, b = pair("Magnus")
			T.eq(press(a), true)
			untilTrue("the way in", 8, function()
				return domains.of(b)
			end)
			arena:run(function()
				domains.of(b):Close("Duel")
			end)
			gone("the end", FALLS_WITHIN, leftOnServer)
			T.eq(a.Eval.domainsOpened, 0, "nobody has fought in it")
			arena:frames(200)
			T.eq(leftOnServer(), "")
		end)

		T.it("a clash that breaks off before or after the way in lets go of both", function()
			for frames, who in { [5] = "leaves", [30] = "is broken off", [350] = "leaves", [400] = "is broken off" } do
				local a, b = pair("Gotham", "Magnus", 12)
				arena:run(function()
					awakenings.give(b)
				end)
				T.eq(press(a), true)
				arena:frames(20)
				T.eq(press(b), true)
				untilTrue("the clash", 3, function()
					return clash.of(a)
				end)
				arena:frames(frames)
				T.eq(clash.of(a), true)
				arena:run(function()
					if who == "leaves" then
						arena.fighters.remove(b)
					else
						clash.breakOff(a, "Duel")
					end
				end)
				gone(`somebody {who} after {frames} frames`, FALLS_WITHIN, leftOnServer)
				gone("on the screen", ON_SCREEN + 1, leftOnScreen)
			end
		end)

		T.it("whoever joins later sees the cover, and sees it go", function()
			local a, b = opened("Gotham")
			local late = stage:join({ name = "Late", ping = 0.2, fps = 6 })
			local interior
			untilTrue("the late one sees it", 5, function()
				interior = stage:module(late, "Interior")
				if not interior then
					return false
				end
				for _, room in interior.standing() do
					if room.Covered then
						return true
					end
				end
				return false
			end)
			arena:run(function()
				endings["is knocked out"](a, b)
			end)
			untilTrue("it is gone", FALLS_WITHIN + ON_SCREEN, function()
				return #interior.standing() == 0
			end)
			stage:leave(late)
		end)

		T.it("a screen that never hears of the end takes the cover down by itself", function()
			local a, b = opened("Hikaru")
			local net = arena:get("Shared.Net")
			local tell = net.tell
			net.tell = function(channel, players, message)
				if not (type(message) == "table" and message.Kind == "DomainEnd") then
					tell(channel, players, message)
				end
			end
			arena:run(function()
				endings["is knocked out"](a, b)
			end)
			gone("the server's end", FALLS_WITHIN + 0.05, leftOnServer)
			net.tell = tell
			gone("the screen's end", config.Fight.Domain.DoubtSeconds + 1.5, leftOnScreen)
		end)

		T.it("a mistake in a character's rules closes the domain instead of leaving it there", function()
			local a, b = opened("Gotham")
			local rules = a.Kit.Domain
			local step, closed = rules.Step, rules.Closed
			rules.Step = function()
				error("on purpose")
			end
			rules.Closed = rules.Step
			table.insert(expected, "on purpose")
			gone("the end", FALLS_WITHIN, leftOnServer)
			rules.Step, rules.Closed = step, closed
			T.eq(b.Arena, "Town")
		end)

		T.it("twenty in a row leave nothing", function()
			for i = 1, 20 do
				local id = OWNERS[(i - 1) % #OWNERS + 1]
				local way = WAYS[(i - 1) % #WAYS + 1]
				local a, b = opened(id, if i % 2 == 0 then "Witty" else "Dummy")
				arena:run(function()
					if way == "time" then
						domains.of(b):Close("TimeUp")
					else
						endings[way](a, b)
					end
				end)
				untilTrue(`number {i}, {id}, {way}`, FALLS_WITHIN + ON_SCREEN, function()
					return leftOnServer() == "" and leftOnScreen() == ""
				end)
			end
		end)

		T.it("nothing went wrong on the way", function()
			local list = {}
			for _, problem in arena:errors() do
				local known = false
				for _, words in expected do
					known = known or string.find(problem, words, 1, true) ~= nil
				end
				if not known then
					table.insert(list, problem)
				end
			end
			T.eq(table.concat(list, "\n"), "")
		end)
	end)
end
