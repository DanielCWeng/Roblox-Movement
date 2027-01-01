--[[
	Put somewhere else by the server (docs/v3/FEEL.md, section 10): from that moment one strikes from there and is struck there,
	however long one's own screen takes to hear of it. And whoever has walked on since then is where they are.
	Without any kit: every teleport of a character ends in Fighters.place.
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local CFrame = roblox.CFrame
local PINGS = { 0, 0.1, 0.2 }
local PUNCH = Feel.M1.Hits[1].Startup / Feel.FPS
local GAP = 13 -- studs between the two at first
local CLOSE, FAR = 4, 10 -- studs at which a punch lands for certain, and at which it only just does
local WALKED = 0.27 -- seconds

return function(T: any)
	local function duelAt(ping: number): any
		return Duel.new({ ping = ping, pingB = 0, distance = GAP })
	end

	-- A stands there from now on, looking along -z.
	local function place(duel: any, z: number)
		duel.cast:onServer(duel.stage:module("server", "Fight.Fighters").place, duel.a.fighter, CFrame.new(0, 0, z))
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
end
