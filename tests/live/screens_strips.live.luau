--[[
	The line below the strips in a practice bay: it only says that a move has missed once the move is over and has missed. The
	server gives a move that began on the own machine another number, and the hit comes with that one.
]]

local Duel = require("./Duel")

local MISSED = "didn't hit"

return function(T: any)
	-- Everything the line has said, in the order in which it came up.
	local function said(options: { [string]: any }, script: string, seconds: number): ({ string }, any)
		local duel = Duel.new(options)
		local a = duel.a
		local state = duel.stage:module(a.player, "Modes.ClientState")
		a.player.client.scheduler:spawn(function()
			state.State.Phase = "Playing"
			state.State.Training = { InBay = 1, Mine = true, Dummy = "Stand", Options = {} }
			state.Changed:Fire("Phase")
			state.Changed:Fire("Training")
		end)
		duel:run(0.3)
		local gui = a.player.client.player:FindFirstChildOfClass("PlayerGui")
		a:script(script)
		local lines = {}
		for _ = 1, math.ceil(seconds * 60) do
			duel:run(1 / 60)
			local label = gui:FindFirstChild("Sum", true)
			if label and lines[#lines] ~= label.Text then
				table.insert(lines, label.Text)
			end
		end
		T.eq(duel:problems(), "")
		T.truthy(#lines > 0, "the strips aren't there")
		return lines, duel
	end

	T.describe("the strips in a practice bay", function()
		for _, ping in { 0, 0.12 } do
			T.it(`a punch and a skill that hit never read as a miss, at {ping * 1000} ms`, function()
				for _, press in { "0.1 M1", "0.1 1" } do
					local lines = said({ ping = ping, distance = 5 }, press, 1.6)
					local all = table.concat(lines, " | ")
					T.truthy(not string.find(all, MISSED, 1, true), `{press}: {all}`)
					T.truthy(string.find(lines[#lines], "%d"), `{press}: {all}`)
				end
			end)
		end

		T.it("a punch into the air is one, but only afterwards", function()
			local lines = said({ ping = 0.12, distance = 40 }, "0.1 M1", 1.6)
			local all = table.concat(lines, " | ")
			T.truthy(string.find(lines[#lines], MISSED, 1, true), all)
			T.truthy(not string.find(lines[math.max(1, #lines - 1)], MISSED, 1, true), all)
		end)
	end)
end
