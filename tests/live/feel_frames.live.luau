--[[
	The same fight on slow and fast machines: a phone at 30 frames per second and a screen with 144 (docs/v3/FEEL.md, section 3:
	distances don't depend on the frame rate).
]]

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local FRAME = 1 / 60
local STRING = "0.1 M1:2.2"

return function(T: any)
	local function quiet(duel: any)
		T.eq(duel:problems(), "")
		for _, side in { duel.a, duel.b } do
			for _, entry in side.messages do
				T.truthy(entry.m.Kind ~= "Correct", `{side.name} was put back at {entry.t}`)
			end
		end
	end

	-- Studs that the picture is ever off the pace of the flight from one drawn frame to the next.
	local function roughest(side: any, from: number, to: number): number
		local steps = side:speeds("seen", from, to)
		local pace = side:covered("seen", from, to) / (to - from)
		local most, last = 0, from
		for i, step in steps do
			if i > 1 then
				most = math.max(most, math.abs(step.speed - pace) * (step.t - last))
			end
			last = step.t
		end
		return most
	end

	for _, rates in { { 30, 30 }, { 144, 144 }, { 30, 144 }, { 144, 30 } } do
		T.describe(`A at {rates[1]}, B at {rates[2]} frames per second`, function()
			local function new(distance: number): any
				return Duel.new({ ping = 0.08, fps = rates[1], fpsB = rates[2], distance = distance, lock = true })
			end

			T.it("dashes go as far as written, on both screens", function()
				for key, data in { D = Feel.Dash.Side, S = Feel.Dash.Back, W = Feel.Dash.Front } do
					local duel = new(90)
					local a = duel.a
					a:script(`0.1 Q+{key}`)
					duel:run(1.2)
					local own = a:covered("own", 0, 1.2)
					-- The press itself holds the key a little longer than the dash: a step at its end is no fault.
					T.near(own, data.Distance + 0.5, 0.6, key)
					T.near(a:covered("seen", 0, 1.2), own, 0.1, `{key} seen by B`)
					quiet(duel)
				end
			end)
			T.it("the string lands whole and throws to the same place", function()
				local duel = new(5)
				local a, b = duel.a, duel.b
				a:script(STRING)
				duel:run(3.6)
				T.eq(b.fighter.State.hp, 86)
				local thrown
				for _, entry in b.messages do
					thrown = if entry.m.Kind == "Hit" then entry.t else thrown
				end
				local launch = Feel.M1.Finishers.Launcher.Launch
				T.near(b:covered("own", thrown, duel:now()), launch.Distance, 0.3, "own screen")
				T.near(b:covered("seen", thrown, duel:now()), launch.Distance, 0.6, "A's screen")
				local rough = roughest(b, thrown + 0.2, thrown + 0.45)
				T.truthy(rough < 0.5, `{rough} studs off the pace in one frame`)
				-- Once it lies there, the picture lies there too.
				local landed = b:first("seen", function(one)
					return one.t > thrown + 0.45 and one.at.Y < 3.1
				end)
				T.truthy(landed, "never landed")
				-- A last wrong guess of up to half a stud is worn off on the floor; on a slow screen that takes two pictures more.
				local settled = landed + (if rates[1] < 60 then 0.35 else 0.25)
				T.near(b:covered("seen", settled, duel:now()), 0, 0.05, "slid on afterwards")
				quiet(duel)
			end)
		end)
	end
end
