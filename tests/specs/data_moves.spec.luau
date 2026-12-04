--[[ Validates every character's move data against the spec's anti-abuse rules. ]]
local Config = require("../../src/shared/Config")
local MoveDefs = require("../../src/shared/Characters/MoveDefs")
local Gotham = require("../../src/shared/Characters/Gotham")
local TrainingDummy = require("../../src/shared/Characters/TrainingDummy")

return function(T)
	local characters = {
		Gotham = Gotham.build(Config, MoveDefs),
		TrainingDummy = TrainingDummy.build(Config, MoveDefs),
	}

	T.describe("Move data rules", function()
		for charId, def in characters do
			for moveId, m in def.Moves do
				local label = charId .. "." .. moveId
				T.it(label .. ": recovery frames are never invulnerable", function()
					if m.IFrames then
						T.truthy(m.IFrames.To <= m.Startup + m.Active, label .. " i-frames run into recovery")
						T.truthy(m.IFrames.From >= 1, label .. " i-frames start before frame 1")
					end
				end)
				T.it(label .. ": no i-frames on an attack's startup (except the domain cast)", function()
					if m.IFrames and m.Category == "Attack" and not m.AllowStartupIFrames then
						T.truthy(m.IFrames.From > m.Startup, label .. " has i-frames during startup")
					end
				end)
				T.it(label .. ": attacks have a hit spec", function()
					if m.Category == "Attack" and m.Kind ~= "Projectile" then
						T.truthy(m.Hit ~= nil, label .. " is an attack without a hit")
					end
				end)
				T.it(label .. ": id matches its key", function()
					T.eq(m.Id, moveId)
				end)
			end
		end
		T.it("Gotham's M1 string has the spec's frame data", function()
			local g = characters.Gotham
			T.eq(MoveDefs.totalFrames(g.Moves.M1_1), 16)
			T.eq(MoveDefs.totalFrames(g.Moves.M1_3), 19)
			T.eq(MoveDefs.totalFrames(g.Moves.M1_4), 30)
			T.truthy(g.Moves.M1_4.Hit.BreaksGuard)
			T.truthy(g.Moves.M1_4.Hit.Ragdoll)
		end)
		T.it("side dash i-frames sit inside the dash, recovery is vulnerable", function()
			local m = characters.Gotham.Moves.Dash_Side
			T.eq(m.IFrames.From, 3)
			T.eq(m.IFrames.To, 12)
			T.eq(MoveDefs.totalFrames(m), Config.Dash.Side.TotalFrames)
		end)
	end)
end
