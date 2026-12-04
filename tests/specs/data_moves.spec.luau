--[[ Validates every character's move data against the spec's anti-abuse rules. ]]
local Config = require("../../src/shared/Config")
local MoveDefs = require("../../src/shared/Characters/MoveDefs")
local Gotham = require("../../src/shared/Characters/Gotham")
local TrainingDummy = require("../../src/shared/Characters/TrainingDummy")
local StreamChat = require("../../src/shared/Characters/GothamStreamChat")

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
			T.it("only the domain cast (or an evasive move) is invulnerable during startup", function()
			for charId, def in characters do
				for moveId, m in def.Moves do
					if m.IFrames and m.Startup > 0 and m.IFrames.From <= m.Startup then
						T.truthy(
							m.Category == "Domain" or m.Category == "Evasive",
							charId .. "." .. moveId .. " has startup i-frames"
						)
					end
				end
			end
		end)
		T.it("every Gotham input slot points at a real move", function()
			local g = characters.Gotham
			for _, slotName in { "Skill1", "Skill2", "Skill3", "Domain" } do
				local id = g.Slots[slotName]
				T.truthy(id ~= nil and g.Moves[id] ~= nil, slotName .. " has no move")
			end
		end)
		T.it("Guess the Elo: invulnerable for the whole 1.5s cast, matching its cutscene", function()
			local m = characters.Gotham.Moves.GuessTheElo
			local D = Config.Characters.Gotham.Domain
			T.eq(m.Category, "Domain")
			T.eq(m.Startup, D.CastFrames)
			T.eq(m.IFrames.From, 1)
			T.eq(m.IFrames.To, D.CastFrames)
			T.truthy(m.AllowStartupIFrames)
			T.eq(m.CooldownKey, "Domain")
			local total = 0
			for _, shot in Config.Cutscenes.DomainCast.Shots do
				total += shot.Seconds
			end
			T.near(total, D.CastFrames / Config.FPS, 1e-6)
		end)
		T.it("stream chat and subtitles stay inside the content guardrails", function()
			local banned = { "cheat", "engine", "bead", "niemann", "hans", "buzz", "vibrat", "sus" }
			local texts = {}
			for _, list in StreamChat do
				for _, line in list do
					table.insert(texts, line)
				end
			end
			for _, snd in Config.Sounds do
				if snd.Subtitle then
					table.insert(texts, snd.Subtitle)
				end
			end
			table.insert(texts, Config.Characters.Gotham.Domain.FinisherText)
			for _, text in texts do
				local lower = string.lower(text)
				for _, word in banned do
					T.truthy(string.find(lower, word, 1, true) == nil, "guardrail word '" .. word .. "' in: " .. text)
				end
			end
		end)
end)
end
