--[[
	The sisters on two machines with 200 ms between them and the server: the clap answers at once and nobody is pulled back,
	the string goes on in the other sister's feet, whoever has been changed places with sees it, and what an answer has to be
	(a dodge out of the ring, a jump over the bass, a block under the tower) works from the other end of the line.
]]

local roblox = require("@lune/roblox")

local Botez = require("../../src/shared/Characters/Botez")
local Duel = require("./Duel")

local Vector3 = roblox.Vector3

local PING, JITTER = 0.2, 0.02
local MOVES = Botez.Moves
local PRESS = 0.2

local function duel(distance: number, who: string?): any
	local new = Duel.new({ ping = PING, jitter = JITTER, characters = { "Botez", "Gotham" }, distance = distance })
	-- Nobody else on the table: the clap takes whoever is nearest to the sights.
	local fighters = new.stage:module("server", "Fight.Fighters")
	for _, fighter in table.clone(fighters.all()) do
		if not fighter.Player then
			new.cast:onServer(fighters.remove, fighter)
		end
	end
	if who then
		new.cast:onServer(new.stage:module("server", "Characters.Botez.Out").hold, new.a.fighter, who)
	end
	new:run(0.6)
	new:watch()
	return new
end

local function heard(side: any, kind: string, test: ((any) -> boolean)?): number?
	for _, entry in side.messages do
		if entry.m.Kind == kind and (not test or test(entry.m)) then
			return entry.t
		end
	end
	return nil
end

local function corrections(side: any): number
	local count = 0
	for _, entry in side.messages do
		count += if entry.m.Kind == "Correct" then 1 else 0
	end
	return count
end

return function(T: any)
	T.describe("the sisters at 200 ms", function()
		T.it("a clap: the other one is out, and her buttons are there before the server has answered", function()
			local d = duel(16)
			d.a:script(`{PRESS} R`)
			d:run(PRESS + MOVES.Clap.Startup / 60 + 0.1)
			T.eq(d.a.modules.Own.Slots[1], "CardTrick", "her buttons, on her own screen")
			d:run(1)
			T.eq(d.a.fighter.Style, "Elder")
			T.eq(d.a.modules.Own.Style, "Elder")
			T.eq(corrections(d.a), 0, "corrections")
			T.eq(d:problems(), "")
		end)

		T.it("three punches, a clap into the third, and Every Card still connects", function()
			local d = duel(5)
			d.a:script("0.2 M1:1.05, 1.25 R, 1.45 Three")
			d:run(3.4)
			local moves = {}
			for _, entry in d.b.messages do
				if entry.m.Kind == "Hit" and entry.m.Move then
					moves[entry.m.Move] = entry.t
				end
			end
			T.truthy(moves["M1_1:Younger"] or moves["M1_2:Younger"], "no punch landed: " .. Duel.text(d.b))
			T.eq(d.a.fighter.Style, "Elder")
			T.truthy(moves.EveryCard, "Every Card didn't land: " .. Duel.text(d.a))
			T.eq(d:problems(), "")
		end)

		T.it("held, they change places: both screens and the server say the same", function()
			local d = duel(22)
			local mine, theirs = d.a.fighter.Root.Position, d.b.fighter.Root.Position
			d.a:script(`{PRESS} R:0.4`)
			d:run(2)
			for _, list in { "server", "own" } do
				T.truthy((d.a:at(list, 9).at - theirs).Magnitude < 4, `she isn't there ({list})`)
				T.truthy((d.b:at(list, 9).at - mine).Magnitude < 4, `they aren't there ({list})`)
			end
			T.truthy((d.b:at("seen", 9).at - mine).Magnitude < 4, "she sees them somewhere else")
			T.truthy((d.a:at("seen", 9).at - theirs).Magnitude < 4, "they see her somewhere else")
			T.eq(d:problems(), "")
		end)

		T.it("whoever dodges when they see the rings stays where they are", function()
			local d = duel(22)
			local theirs = d.b.fighter.Root.Position
			d.a:script(`{PRESS} R:0.4`)
			-- The rings reach them half a ping after the server lays them. An ordinary hand, a quarter of a second later, dashes.
			local rings
			for _ = 1, 90 do
				d:run(1 / 60)
				rings = heard(d.b, "Show", function(m)
					return m.Cue == "ClapRings"
				end)
				if rings then
					break
				end
			end
			T.truthy(rings, "no rings: " .. Duel.text(d.b))
			d:run(0.25)
			d.b:script("0 Q+D")
			d:run(1.4)
			T.truthy((d.b:at("server", 9).at - theirs).Magnitude < 24, "they have been moved")
			T.truthy(
				(d.a:at("server", 9).at - theirs).Magnitude > 14,
				"she stands where they stood: " .. Duel.text(d.b)
			)
			T.eq(d:problems(), "")
		end)

		for _, jumps in { true, false } do
			T.it(
				if jumps then "a jump on their own screen saves them from The Drop" else "without it they fly",
				function()
					local d = duel(6)
					d.a:script(`{PRESS} Two`)
					-- They hear it half a ping later; in the air on their screen from a little before the bass until after it.
					local bass = PRESS + PING / 2 + MOVES.TheDrop.Startup / 60
					if jumps then
						d.b:script(`{bass - 0.14} Space`)
					end
					local health = d.b.fighter.State.hp
					d:run(2)
					if jumps then
						T.eq(d.b.fighter.State.hp, health, "the bass hit somebody in the air: " .. Duel.text(d.b))
					else
						T.truthy(d.b.fighter.State.hp < health, "the bass hit nobody")
					end
					T.eq(d:problems(), "")
				end
			)
		end

		T.it("the tower blocked: she stands open, long enough for whoever is 200 ms away", function()
			local d = duel(9, "Elder")
			d.a:script(`{PRESS} Two`)
			d.b:script(`{PRESS + 0.35} F:0.75`)
			d:run(PRESS + PING / 2 + (MOVES.TheBluff.Startup + 4) / 60 + 0.1)
			local health = d.a.fighter.State.hp
			d.b:script("0.25 M1:0.6")
			d:run(1.6)
			T.truthy(d.a.fighter.State.hp < health, "no free hit: " .. Duel.text(d.b))
			T.eq(d:problems(), "")
		end)
	end)
end
