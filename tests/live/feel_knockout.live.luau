--[[
	Knocked out in the middle of something, and back with the next body (docs/v3/FEEL.md, section 5).
]]

local Duel = require("./Duel")
local Config = require("../../src/shared/Config/Game")
local Feel = require("../../src/shared/Config/Feel")

return function(T: any)
	-- What B is busy with when the punch comes that ends it, 0.3 s after the start.
	local BUSY = {
		["standing"] = "",
		["walking"] = "0.1 W:3",
		["jumping"] = "0.15 Space:3",
		["punching"] = "0.25 M1:3",
	}

	-- B is knocked out by A; gives back when B heard of it.
	local function knockedOut(ping: number, busy: string): (any, number)
		local duel = Duel.new({ ping = ping, distance = 5, lock = true })
		duel.b.fighter.State.hp = 1
		duel.b:script(busy)
		duel.a:script("0.1 M1")
		duel:run(1)
		for _, entry in duel.b.messages do
			if entry.m.Kind == "Knockout" then
				return duel, entry.t
			end
		end
		error("nobody was knocked out")
	end

	T.describe("knocked out", function()
		for what, busy in BUSY do
			T.it(`while {what}: the body stays where it fell and does nothing more`, function()
				local duel, at = knockedOut(0.2, busy)
				local b = duel.b
				b:script("0.2 M1, 0.5 Q+D, 0.9 Space, 1.2 F:0.3")
				duel:run(1.6)
				T.near(b:covered("own", at + 0.25, duel:now()), 0, 0.1, "studs after the K.O.")
				T.near((b.own[#b.own].at - b.server[#b.server].at).Magnitude, 0, 0.1, "own screen against the server")
				for _, one in b.own do
					T.truthy(one.t < at + 0.1 or not (one.cast or one.kind), `{one.cast or one.kind} at {one.t}`)
				end
				T.eq(duel:problems(), "")
			end)
		end
	end)

	T.describe("the next body", function()
		for _, ping in { 0, 0.2 } do
			T.it(`answers at once, {ping * 1000} ms`, function()
				local duel, at = knockedOut(ping, "")
				local b = duel.b
				local old = b.fighter
				b:script("0.5 W:4") -- held from before
				duel:run(Config.Spawn.RespawnSeconds + 1)
				for _, fighter in duel.stage:module("server", "Fight.Fighters").all() do
					b.fighter = if fighter.Player == old.Player then fighter else b.fighter
				end
				T.truthy(b.fighter ~= old, "no new body")
				local back = b:first("own", function(one)
					return one.t > at + 1 and (one.at - b:at("own", at + 1).at).Magnitude > 20
				end)
				T.truthy(back, "the own screen has no new body")
				T.near(b:covered("own", back + 0.7, back + 0.8) / 0.1, Feel.Walk.SprintSpeed, 1, "studs per second")
				T.near(
					Duel.turn(b:at("own", back + 0.05).yaw, b:at("own", back + 0.05).camera),
					0,
					5,
					"camera behind them"
				)
				T.truthy(duel.stage:module(b.player, "Control.ShiftLock").isOn(), "the lock is gone")
				b:script("0 M1, 0.8 Q+D")
				duel:run(0.1)
				T.eq(b.own[#b.own].cast, "M1_1")
				duel:run(0.8)
				T.eq(b.own[#b.own].kind, "DashSide")
				duel:run(1)
				T.near((b.own[#b.own].at - b.fighter.Root.Position).Magnitude, 0, 0.2)
				T.eq(duel:problems(), "")
			end)
		end
	end)
end
