--[[
	The first combo as somebody new does it: with every character, a player whose finger follows whatever lights up, a
	reaction late, on a connection of 100 ms. The whole of it must land, and the server must have counted it.
]]

local roblox = require("@lune/roblox")

local Cast = require("../../tools/viewer/lib/Cast")
local Config = require("../../src/shared/Config")
local FirstCombo = require("../../src/shared/Core/FirstCombo")
local Roster = require("../Roster")
local Stage = require("../../tools/viewer/lib/Stage")

local CFrame = roblox.CFrame

local KEYS = { M1 = "M1", Skill1 = "One", Skill2 = "Two", Skill3 = "Three", Skill4 = "Four", Special = "R" }
local FRAME = 1 / 30
local REACTION = 0.13 -- seconds from the light to the finger
local TRIES_SECONDS = 25
local NEAR = 4.5

return function(T)
	local stage = Stage.new({
		players = { { name = "Newbie", fps = 30 } },
		ping = 0.1,
		set = { "Place.Empty=true", "Game.LonelyServer.FewerThan=0" },
	})
	local me = stage:player("Newbie")
	local cast = Cast.find(stage)
	local coach = stage:module(me, "Shared.ComboCoach")
	local state = stage:module(me, "Modes.ClientState").State
	local numbers, cooldowns = stage:module(me, "Control.Own"), stage:module(me, "Core.Cooldowns")

	local function wait(seconds: number)
		local till = stage:now() + seconds
		while stage:now() < till - 1e-6 do
			stage:advance(math.min(FRAME, till - stage:now()))
		end
	end

	T.describe("live first combo", function()
		for _, id in Roster.Ids do
			T.it(`{id}: whoever presses what lights up lands all of it`, function()
				local combo = FirstCombo.of(Roster.All[id])
				local own = cast:become(me, id, CFrame.new(0, 0, 8))
				wait(1)
				local foe = cast:opponent(cast:feet(own), 7, "Dummy", "Idle")
				cast:onServer(function()
					foe.State.maxHp, foe.State.hp = 1000, 1000
				end)
				local landed: number? = nil
				local began = stage:now()
				local listening = coach.Landed:Connect(function(route)
					landed = landed or route.Damage
				end)
				local walks, nextPress = false, 0
				while not landed and stage:now() - began < TRIES_SECONDS do
					local body = cast:of(me)
					me:aim(foe.Root.Position)
					local far = (foe.Root.Position - body.Root.Position).Magnitude > NEAR
					if far ~= walks then
						walks = far
						if far then
							me:hold("W")
						else
							me:release("W")
						end
					end
					if coach.Lit and stage:now() >= nextPress then
						wait(REACTION)
						if coach.Lit then
							me:press(KEYS[coach.Lit])
							nextPress = stage:now() + 0.2
						end
					end
					wait(FRAME)
				end
				listening:Disconnect()
				me:release("W")
				T.truthy(landed, `{table.concat(combo, " ")} never landed`)
				local skill = combo[4] -- the first one, right out of three punches: Config.Fight.SetUp
				local full = Roster.All[id].Moves[skill].Cooldown
				local left = cooldowns.remaining(numbers.Cooldowns, skill, numbers.time())
				T.truthy(left > 0 and left <= full * Config.Fight.SetUp.CooldownLeft, `{left} of {full} s left`)
				wait(0.4)
				T.eq(state.Profile.Combos[id], 1)
				cast:onServer(function()
					cast.fighters.remove(foe)
				end)
			end)
		end
	end)
end
