--[[
	What the clockwork double shows works: for every character it does every step to the king by the same plan, the same lit
	button and the same judgement as the learner. So every step can be done, from where the king stands, by following the screen.
]]

local process = require("@lune/process")

local Arena = require("./Arena")
local LessonPlan = require("../../src/shared/Core/LessonPlan")
local Roster = require("../Roster")
local roblox = require("@lune/roblox")

local CFrame, Vector3 = roblox.CFrame, roblox.Vector3

local MOST_SECONDS = 11
local ONLY = process.env.ONLY -- a character, while one works on it

return function(T)
	T.describe("The double shows every step", function()
		for _, id in Roster.Ids do
			if ONLY and ONLY ~= id then
				continue
			end
			T.it(id, function()
				local arena = Arena.new({ players = {} })
				local stage = arena.stage
				local King, Double = arena:get("Modes.LessonKing"), arena:get("Modes.LessonDouble")
				stage:advance(0.5)
				local late = {}
				for index, step in LessonPlan.of(Roster.All[id]) do
					if step.Id == "Awaken" or (process.env.STEP and tonumber(process.env.STEP) ~= index) then
						continue
					end
					local learner = arena:fighter(id, -4, 16)
					local own, king, double
					arena:run(function()
						own = arena:get("Core.LessonPlan").of(learner.Character)[index]
						arena.fighters.setArena(learner, "Lesson")
						learner.Team = "Learner"
						king = King.new("Lesson", Vector3.zero, CFrame.new(0, 0, 0), learner, own)
						double = Double.new(learner, own)
						King.order(king, double.Fighter, own)
					end)
					local connection = arena:run(function()
						return arena:get("Server.Events").HitLanded:Connect(function(blow)
							if blow.Victim == king.Fighter then
								King.hit(king)
							end
							if blow.Attacker == double.Fighter or blow.Victim == double.Fighter then
								arena:get("Modes.LessonTry").blow(double.Try, blow, stage:now())
							end
						end)
					end)
					local began, goes, last = stage:now(), true, ""
					while goes and not double.LeavesAt and stage:now() - began < MOST_SECONDS do
						arena:run(function()
							King.step(king, 1 / 60)
							goes = Double.step(double, king, 1 / 60)
						end)
						arena:frames(1)
						local cast = double.Fighter.Cast
						local now = if cast then cast.MoveId else "-"
						if process.env.TRACE and now ~= last then
							last = now
							print(
								string.format(
									"   %.2f %s at=%s king %.1f %s",
									stage:now() - began,
									now,
									tostring(double.Try.Cue.At),
									(king.Fighter.Root.Position - double.Fighter.Root.Position).Magnitude,
									tostring(king.Fighter.Guard.blocking) .. tostring(king.Fighter.Held.Block)
								)
							)
						end
					end
					local what = `{index} {step.Move or step.Id}`
					local took = math.floor((stage:now() - began) * 10) / 10
					if process.env.TELL then
						print(
							id,
							what,
							if double.LeavesAt then "done" else "NOT DONE",
							took,
							`missed {double.Try.Missed}`
						)
					end
					if not double.LeavesAt then
						table.insert(late, what)
					end
					connection:Disconnect()
					arena:run(function()
						for _, fighter in table.clone(arena.fighters.all()) do
							arena.fighters.remove(fighter)
						end
					end)
					arena:frames(30)
				end
				T.eq(table.concat(late, ", "), "", "not done")
				T.eq(#arena:errors(), 0, table.concat(arena:errors(), "\n"))
			end)
		end
	end)
end
