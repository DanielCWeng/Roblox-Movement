--[[
	The lesson as somebody has it who has read nothing: a real client at 100 ms, every character, and a pupil (Pupil.luau) who
	does what the prompt says and nothing else. Nobody may have to be shown a step, and it must not take long. The first one
	comes through the title and the first choice, the others through "Learn <name>" on the page of the character.
	PICTURES=folder draws every step, and every "now!"; DEVICE=phone plays it with a finger; PING=200 for a bad line; ONLY=id, STEP=n (from there on),
	TELL=1, TRACE=1 while one works on it.
]]

local process = require("@lune/process")

local Crowd = require("./Crowd")
local Game = require("../../src/shared/Config/Game")
local Pupil = require("./Pupil")
local Roster = require("../Roster")
local roblox = require("@lune/roblox")
local deviceNamed = require("../../tools/viewer/lib/Devices")

local Vector2 = roblox.Vector2

local PICTURES, ONLY = process.env.PICTURES, process.env.ONLY
local DEVICE = process.env.DEVICE or "1280x720"
local PING = (tonumber(process.env.PING) or 100) / 1000
local STEP = tonumber(process.env.STEP)
local MOST_SECONDS = 75
local GIVE_UP = 150

return function(T)
	local crowd = Crowd.new({
		ping = PING,
		guests = { { name = "Ann", scripts = true, fps = 30, screen = deviceNamed(DEVICE) } },
	})
	local me = crowd.guests[1]
	local seat = me.seat
	local state = crowd.stage:module(seat, "Modes.ClientState").State
	local pages = crowd.stage:module(seat, "Kit.Pages")
	local pupil = Pupil.new(crowd, me)
	pupil.tell = process.env.TRACE ~= nil
	local times = {}

	local function click(name: string, wait: number)
		seat:tap(name)
		crowd:wait(wait)
	end

	-- Title, the figures, one press to choose, one to begin.
	local function first(id: string)
		crowd:wait(3)
		T.eq(state.Phase, "Title")
		if seat.client.screen.touch then
			seat.client:input("Touch", true, Vector2.new(200, 200))
			crowd:wait(0.1)
			seat.client:input("Touch", false, Vector2.new(200, 200))
		else
			seat:press("Space")
		end
		T.truthy(crowd:waitFor(2, function()
			return state.Phase == "Introduction"
		end))
		crowd:wait(1)
		click(`Pick{id}`, 0.5)
		T.eq(state.Phase, "Introduction", "one press only chooses")
		click(`Pick{id}`, 0.1)
	end

	if process.env.TRACE then
		local moves = crowd:get("Fight.Moves")
		local press = moves.press
		moves.press = function(fighter: any, button: string)
			if fighter.Player then
				local cast = fighter.Cast
				print(
					`      server {crowd.stage:now()}: {button} in {cast and cast.MoveId} frame {cast and cast:Frame()}`
				)
			end
			return press(fighter, button)
		end
		local tries = crowd:get("Modes.LessonTry")
		local judge = tries.blow
		tries.blow = function(try: any, blow: any, now: number)
			print(`      blow {blow.MoveId} on {blow.Victim.Name}: {blow.Outcome}`)
			return judge(try, blow, now)
		end
		local kings = crowd:get("Modes.LessonKing")
		local step, at = kings.step, 0
		kings.step = function(king: any, dt: number)
			local now = crowd.stage:now()
			if now - at > 0.3 then
				at = now
				local where, own = king.Fighter.Root.Position - king.Middle, king.For.Root.Position - king.Middle
				print(
					string.format(
						"      king %.2f at %.0f %.0f %.0f, learner at %.0f %.0f %.0f, there: %s",
						now,
						where.X,
						where.Y,
						where.Z,
						own.X,
						own.Y,
						own.Z,
						tostring(kings.isThere(king))
					)
				)
			end
			return step(king, dt)
		end
	end
	local last = ""
	local function trace(told: any)
		local own, read = me:fighter(), pupil:read()
		local line =
			`{told.Index} {told.Progress} cast {own and own.Cast and own.Cast.MoveId} key {read and read.Key} {read and read.Sentence}`

		if line ~= last then
			last = line
			local king = pupil.king
			local far = if own and king then (own.Root.Position - king.Position).Magnitude else 0
			print(string.format("      %.2f %s (%.1f)", crowd.stage:now(), line, far))
		end
	end

	local function later(id: string)
		T.truthy(crowd:waitFor(8, function()
			return state.Phase == "Playing" and state.Tutorial == nil
		end))
		crowd:wait(Game.Spawn.ChangeOutOfCombatSeconds)
		crowd.stage:module(seat, "Kit.Pages").open("Characters", id)
		crowd:wait(1.2)
		click("Learn", 0.1)
	end

	T.describe(`The lesson, following the screen ({DEVICE}, {PING * 1000} ms)`, function()
		for _, id in Roster.Ids do
			if ONLY and not table.find(string.split(ONLY, ","), id) then
				continue
			end
			T.it(id, function()
				pages.close();
				(if me:session().Phase == "Title" then first else later)(id)
				T.truthy(
					crowd:waitFor(4, function()
						return state.Tutorial ~= nil
					end),
					"it begins"
				)
				T.eq(state.Tutorial.Character, id)
				local skipped = 0
				local began, sentence, since = crowd.stage:now(), "", crowd.stage:now()
				local shown, slow, urgent = {}, {}, {}
				while state.Tutorial and crowd.stage:now() - began < GIVE_UP do
					local told = state.Tutorial
					if STEP and told.Index < STEP and skipped ~= told.Index then
						skipped = told.Index
						me:ask("Lesson", "Next")
					end
					pupil:step()
					if process.env.TRACE then
						trace(told)
					end
					local now = crowd.stage:now()
					if told.Watch and not shown[told.Index] then
						shown[told.Index] = true
						table.insert(slow, `{told.Index} {told.Step}`)
					end
					local read = PICTURES and pupil:read()
					local isUrgent = read and string.find(read.Sentence, "now!") ~= nil
					if isUrgent and not urgent[told.Index] then
						urgent[told.Index] = true
						local path = `{PICTURES}/{DEVICE}-{id}-{told.Index}-{told.Step}-now.png`
						crowd.stage:still(path, seat:shot({ core = true, samples = 1, quick = true }))
					end
					local label = `{told.Index} {told.Step}{if told.Watch then " shown" else ""}`
					if label ~= sentence then
						if process.env.TELL and sentence ~= "" then
							print(string.format("   %s %-18s %.1f s", id, sentence, now - since))
						end
						sentence, since = label, now
						if PICTURES then
							crowd:wait(0.7)
							local path = `{PICTURES}/{DEVICE}-{id}-{told.Index}-{told.Step}.png`
							crowd.stage:still(path, seat:shot({ core = true, samples = 1, quick = true }))
						end
					end
				end
				pupil:letGo()
				local took = crowd.stage:now() - began
				times[id] = took
				print(
					string.format(
						"   %s: %.0f s%s",
						id,
						took,
						if #slow > 0 then ", shown: " .. table.concat(slow, ", ") else ""
					)
				)
				T.eq(state.Tutorial, nil, "it ends")
				T.eq(table.concat(slow, ", "), "", "had to be shown")
				T.truthy(took <= MOST_SECONDS, `it took {took} s`)
				T.truthy(crowd:waitFor(3, function()
					return state.Phase == "Playing" and me:fighter() ~= nil and me:fighter().Arena == "Town"
				end))
				T.eq(state.Character, id)
				T.eq(state.Profile.Lessons[id], "Done")
				T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
			end)
		end
		if PICTURES then
			crowd.stage:draw()
		end
	end)
end
