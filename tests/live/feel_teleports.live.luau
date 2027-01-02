--[[
	Put somewhere else by the server (docs/v3/FEEL.md, section 10): from that moment one strikes from there and is struck there,
	however long one's own screen takes to hear of it. And whoever has walked on since then is where they are.
	A block covers the side it looks to, seen from where both really stand (section 6).
	Without any kit: every teleport of a character ends in Fighters.place.
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local PINGS = { 0, 0.1, 0.2 }
local PUNCH = Feel.M1.Hits[1].Startup / Feel.FPS
local GAP = 13 -- studs between the two at first
local CLOSE, FAR = 4, 10 -- studs at which a punch lands for certain, and at which it only just does
local WALKED = 0.27 -- seconds
local RAISED = 0.5 -- seconds a block has been up, so that it is no parry any more
local NORTH, SOUTH = Vector3.new(0, 0, -100), Vector3.new(0, 0, 100) -- B stands to the north of A

return function(T: any)
	local function duelAt(ping: number): any
		return Duel.new({ ping = ping, pingB = 0, distance = GAP })
	end

	-- Feet there from now on, looking south (+z) or north.
	local function put(duel: any, side: any, z: number, south: boolean)
		local turned = CFrame.Angles(0, if south then math.pi else 0, 0)
		duel.cast:onServer(
			duel.stage:module("server", "Fight.Fighters").place,
			side.fighter,
			CFrame.new(0, 0, z) * turned
		)
	end

	-- A stands there from now on, looking along -z.
	local function place(duel: any, z: number)
		put(duel, duel.a, z, false)
	end

	-- A looks one way and B, who has had the block up for a while, another.
	local function against(ping: number, pingB: number, lookA: any, lookB: any): any
		local duel = Duel.new({ ping = ping, pingB = pingB, distance = GAP })
		duel.a.player:aim(lookA)
		duel.b.player:aim(lookB)
		duel:run(0.1)
		duel.b.player:hold("F")
		duel:run(RAISED + pingB)
		return duel
	end

	-- What became of every blow, as A's machine heard it.
	local function outcomes(duel: any): string
		local all = {}
		for _, entry in duel.a.messages do
			if entry.m.Kind == "Hit" then
				table.insert(all, entry.m.Outcome)
			end
		end
		return table.concat(all, " ")
	end

	local function lost(side: any): number
		return side.fighter.State.maxHp - side.fighter.State.hp
	end

	local function clean(duel: any)
		T.eq(duel:problems(), "")
	end

	T.describe("a teleport", function()
		for _, ping in PINGS do
			local at = `{ping * 1000} ms`

			T.it(`a blow right after it comes from the new place, {at}`, function()
				local duel = duelAt(ping)
				duel.a:script("0 M1")
				duel:run(ping / 2 + PUNCH / 2)
				place(duel, -GAP + CLOSE)
				duel:run(0.6)
				T.truthy(lost(duel.b) > 0, "the punch came from the old place")
				clean(duel)
			end)

			T.it(`nobody is hit where they no longer stand, {at}`, function()
				local duel = duelAt(ping)
				place(duel, -GAP + CLOSE)
				duel:run(0.6)
				duel.b:script("0 M1")
				duel:run(PUNCH / 2)
				place(duel, 20)
				duel:run(0.6)
				T.eq(lost(duel.a), 0, "struck at the old place")
				clean(duel)
			end)

			T.it(`they can be hit at once where they come out, {at}`, function()
				local duel = duelAt(ping)
				duel.b:script("0 M1")
				duel:run(PUNCH / 2)
				place(duel, -GAP + CLOSE)
				duel:run(0.6)
				T.truthy(lost(duel.a) > 0, "nobody was there yet")
				clean(duel)
			end)

			-- From where B stands a punch just reaches the new place, and nobody who has walked back from it.
			T.it(`whoever has walked on since then is where they are, {at}`, function()
				local duel = duelAt(ping)
				place(duel, -GAP + FAR)
				duel:run(ping / 2)
				duel.a:script("0 S:0.8")
				duel.b:script(`{ping / 2 + WALKED - PUNCH} M1`)
				duel:run(1 + ping)
				T.eq(lost(duel.a), 0, "struck at the place they had left")
				clean(duel)
			end)
		end
	end)

	T.describe("a block", function()
		for _, ping in PINGS do
			local at = `{ping * 1000} ms`

			T.it(`doesn't help against somebody who has come out behind it, {at}`, function()
				local duel = against(ping, 0, SOUTH, SOUTH)
				duel.a:script("0 M1")
				duel:run(ping / 2 + PUNCH / 2)
				put(duel, duel.a, -GAP - CLOSE, true)
				duel:run(0.6)
				T.eq(outcomes(duel), "Hit")
				clean(duel)
			end)

			T.it(`holds against somebody who has come out in front of it, {at}`, function()
				local duel = against(ping, 0, SOUTH, NORTH)
				duel.a:script("0 M1")
				duel:run(ping / 2 + PUNCH / 2)
				put(duel, duel.a, -GAP - CLOSE, true)
				duel:run(0.6)
				T.eq(outcomes(duel), "Blocked")
				clean(duel)
			end)

			T.it(`covers the same side when the blocker is the one put elsewhere, {at}`, function()
				for look, outcome in { [NORTH] = "Blocked", [SOUTH] = "Hit" } do
					local duel = against(0, ping, SOUTH, look)
					duel.a:script("0 M1")
					duel:run(PUNCH / 2)
					put(duel, duel.b, CLOSE, look == SOUTH)
					duel:run(0.6)
					T.eq(outcomes(duel), outcome)
					clean(duel)
				end
			end)

			-- The blow lands here before the press arrives, which was in time on B's own screen.
			T.it(`pressed in time holds, wherever the other one has gone since, {at}`, function()
				local duel = duelAt(ping)
				duel.b.player.client.ping = ping
				put(duel, duel.a, -GAP + CLOSE, false)
				duel:run(0.6 + ping)
				duel:watch()
				duel.a:script("0 M1")
				duel.b:script(`{ping / 2 + PUNCH - 0.02} F:0.6`)
				duel:run(ping / 2 + PUNCH + 0.05)
				put(duel, duel.a, -GAP - CLOSE, true)
				duel:run(0.6 + ping)
				T.eq(lost(duel.b), 0, "the block was up in time, and the blow came from the front")
				clean(duel)
			end)

			T.it(`covers the front and not the back when nobody is put anywhere, {at}`, function()
				for look, outcome in { [SOUTH] = "Blocked", [NORTH] = "Hit" } do
					local duel = Duel.new({ ping = ping, distance = CLOSE })
					duel.b.player:aim(look)
					duel:run(0.1)
					duel.b.player:hold("F")
					duel:run(RAISED + ping)
					duel.a:script("0 M1")
					duel:run(0.6 + ping)
					T.eq(outcomes(duel), outcome)
					clean(duel)
				end
			end)
		end
	end)
end
